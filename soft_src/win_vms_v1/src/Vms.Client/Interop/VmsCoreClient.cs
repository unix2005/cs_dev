using System.Runtime.CompilerServices;
using System.Runtime.InteropServices;
using Microsoft.UI.Dispatching;
using Vms.Client.Models;

namespace Vms.Client.Interop;

/// <summary>native 库的可用性探测结果，供 UI 决定是否降级到内置模拟数据。</summary>
public sealed record NativeProbeResult(bool Success, string Message, string? DllPath, string? Version)
{
    public static NativeProbeResult Fail(string message) => new(false, message, null, null);
}

/// <summary>
/// 登录参数（M1）。口令只在 <see cref="VmsCoreClient.Login"/> 调用期间存在于栈上结构体，
/// 调用结束即清零 —— 调用方不要自行缓存/落盘。
/// </summary>
/// <param name="Host">netd 主机（IPv4 / 域名）</param>
/// <param name="Port">netd 端口（默认 18099）</param>
/// <param name="User">用户名</param>
/// <param name="Password">口令（不外发，仅本地派生 PBKDF2-SM3）</param>
/// <param name="Otp">动态口令；服务端未启用校验时可留空</param>
/// <param name="DeviceIdHex">设备指纹 hex（偶数长度）；留空用 native 内置值</param>
/// <param name="ServerPubKeyPath">服务端静态 SM2 公钥 DER 路径（必填，抗中间人）</param>
/// <param name="KnockEndpoint">knockd 的 “ip:port”；未部署端口隐身时留空</param>
/// <param name="SpaKeyPath">SPA 密钥文件路径（16B），随 KnockEndpoint 使用</param>
/// <param name="Pbkdf2Iterations">派生迭代次数；0 = 用协议默认 100000</param>
public sealed record LoginOptions(
    string Host,
    int Port,
    string User,
    string Password,
    string? Otp = null,
    string? DeviceIdHex = null,
    string? ServerPubKeyPath = null,
    string? KnockEndpoint = null,
    string? SpaKeyPath = null,
    int Pbkdf2Iterations = 0);

/// <summary>
/// 对 native 核心库的高层托管封装：负责
///   1. ABI 自检（版本 + 结构体尺寸）；
///   2. 生命周期（SafeHandle 语义的 create/destroy）；
///   3. 把 native 工作线程的推送回调，**编组回 UI 线程**再抛事件。
///
/// 线程模型（WinUI3 上最容易翻车的地方）：
///   native 的推送回调跑在 C 侧自己创建的线程上。该线程里 <b>绝对不能</b>碰任何
///   XAML 对象 —— 不是"可能出错"，是必然抛 RPC_E_WRONG_THREAD / 直接崩。
///   所以这里的做法是：回调内只做数据拷贝（不动 UI），然后通过捕获的
///   <see cref="DispatcherQueue"/> 切回 UI 线程再触发 <see cref="VehiclesPushed"/>。
///
/// 回调指针用的是 <c>[UnmanagedCallersOnly]</c> + 函数指针，而不是
/// Marshal.GetFunctionPointerForDelegate：
///   - 不需要持有委托实例（避免"忘了 _callback 字段被 GC 回收"这类经典崩溃）；
///   - 没有每次调用的 marshalling 分配，热路径更干净；
///   - 只用 static 方法 + GCHandle 找回实例，无状态依赖。
/// </summary>
internal sealed unsafe class VmsCoreClient : IDisposable
{
    private const uint ExpectedAbiVersion = 8;   // v8：M5 实时推送（vms_alarm + 独立推送长连接）

    private readonly DispatcherQueue? _uiQueue;
    private GCHandle _selfHandle;
    private IntPtr _ctx;
    private bool _subscribed;
    private bool _disposed;
    private bool _loggedIn;      // M1：是否通过真实后台认证（false = 仍在用 Mock 数据）

    // M4：重登所需的口令缓存。
    // 注意：这是**内存**缓存，进程退出即消失；生产版应换成 Windows 凭据管理器 / DPAPI
    // （见《win_vms_v1与后台交互调用方案.md》M4）。内核里**不存**口令也不存派生值，
    // 每次重登都由本回调现派生 —— 这样"口令"只有一个副本，且始终在 UI 侧手里。
    private string? _password;
    private uint    _pbkdf2Iter;

    private VmsCoreClient(IntPtr ctx, DispatcherQueue? uiQueue)
    {
        _ctx = ctx;
        _uiQueue = uiQueue;
    }

    /// <summary>native 推送到达时触发；已在 UI 线程上。</summary>
    public event EventHandler<IReadOnlyList<VehicleRow>>? VehiclesPushed;

    /// <summary>M5：native 报警推送到达时触发（与轨迹独立）；已在 UI 线程上。</summary>
    public event EventHandler<IReadOnlyList<AlarmRecord>>? AlarmsPushed;

    public bool IsConnected => _ctx != IntPtr.Zero && NativeMethods.vms_is_connected(_ctx) == 1;

    // ============================== ABI 守卫 ==============================

    public static NativeProbeResult Probe()
    {
        NativeLibraryResolver.EnsureRegistered();

        try
        {
            var abi = NativeMethods.vms_abi_version();
            if (abi != ExpectedAbiVersion)
                return NativeProbeResult.Fail($"native ABI 版本不匹配：DLL={abi}，客户端期望 {ExpectedAbiVersion}");

            var mismatches = new List<string>();
            Check(NativeStructKind.AbiInfo, sizeof(NativeAbiInfo), nameof(NativeAbiInfo), mismatches);
            Check(NativeStructKind.Stats, sizeof(NativeStats), nameof(NativeStats), mismatches);
            Check(NativeStructKind.Company, sizeof(NativeCompany), nameof(NativeCompany), mismatches);
            Check(NativeStructKind.Vehicle, sizeof(NativeVehicle), nameof(NativeVehicle), mismatches);
            Check(NativeStructKind.Query, sizeof(NativeQuery), nameof(NativeQuery), mismatches);
            Check(NativeStructKind.Credentials, sizeof(NativeCredentials), nameof(NativeCredentials), mismatches);
            Check(NativeStructKind.SessionInfo, sizeof(NativeSessionInfo), nameof(NativeSessionInfo), mismatches);
            Check(NativeStructKind.KeeperCfg, sizeof(NativeKeeperCfg), nameof(NativeKeeperCfg), mismatches);
            Check(NativeStructKind.ClientConf, sizeof(NativeClientConf), nameof(NativeClientConf), mismatches);
            Check(NativeStructKind.Alarm, sizeof(NativeAlarm), nameof(NativeAlarm), mismatches);

            if (mismatches.Count > 0)
                return NativeProbeResult.Fail("结构体布局与 native 不一致：" + string.Join("; ", mismatches));

            var version = Marshal.PtrToStringUTF8(NativeMethods.vms_version_string()) ?? "unknown";
            return new NativeProbeResult(true, $"native 核心库 v{version}，ABI {abi} 校验通过", NativeLibraryResolver.ResolvedPath, version);
        }
        catch (DllNotFoundException)
        {
            return NativeProbeResult.Fail("未找到 vms_core.dll（已探测 exe 目录 / runtimes\\win-x64\\native / native\\build / VMS_NATIVE_DIR）");
        }
        catch (EntryPointNotFoundException ex)
        {
            return NativeProbeResult.Fail($"DLL 导出符号缺失：{ex.Message}");
        }
        catch (BadImageFormatException ex)
        {
            // 典型的"架构不匹配"：例如 x64 的 vms_core.dll 被 arm64ec 进程加载。
            // 这种必须降级，否则会带着进程一起崩。
            return NativeProbeResult.Fail($"vms_core.dll 架构不匹配（应为与进程一致的位数）：{ex.Message}");
        }
        catch (Exception ex)
        {
            // 任何其它加载/调用异常都走"降级 + 如实告知"，不静默吞掉，也不打崩进程。
            return NativeProbeResult.Fail($"native 探针异常，已降级：{ex.Message}");
        }

        static void Check(NativeStructKind kind, int managedSize, string name, List<string> sink)
        {
            var nativeSize = (long)NativeMethods.vms_struct_size((int)kind);
            if (nativeSize != managedSize)
                sink.Add($"{name}: native={nativeSize}B / managed={managedSize}B");
        }
    }

    public static VmsCoreClient Create(string? configJson = null, string? endpoint = null)
    {
        NativeLibraryResolver.EnsureRegistered();

        var rc = NativeMethods.vms_create(configJson, out var ctx);
        if (rc != 0 || ctx == IntPtr.Zero)
            throw new InvalidOperationException($"vms_create 失败：{NativeMethods.DescribeError(IntPtr.Zero, rc)}");

        var client = new VmsCoreClient(ctx, DispatcherQueue.GetForCurrentThread());
        try
        {
            var crc = NativeMethods.vms_connect(ctx, endpoint);
            if (crc != 0)
                throw new InvalidOperationException($"vms_connect 失败：{NativeMethods.DescribeError(ctx, crc)}");

            // M4：会话回调要**早于**登录注册，才能收到"会话建立 / 重连 / 掉线"全过程。
            // GCHandle 在这里统一分配（Dispose 释放），推送与会话两个回调共用同一句柄。
            client._selfHandle = GCHandle.Alloc(client, GCHandleType.Normal);
            client.RegisterSessionCallbacks();
            // M5：报警回调（与轨迹回调 vms_subscribe 相互独立）也早于登录注册。
            client.RegisterPushCallbacks();
            return client;
        }
        catch
        {
            client.Dispose();
            throw;
        }
    }

    // ============================ M1：真实登录 ============================

    /// <summary>登录结果。<see cref="Code"/>：0 成功；&gt;0 服务端结果码（Q_IPC_R_*，3=Token/凭据问题）；&lt;0 本库错误码。</summary>
    public sealed record LoginResult(bool Success, int Code, string Message);

    /// <summary>
    /// 真实登录：SPA 敲门（可选）→ SM2 握手 → HELLO → 取 salt → 本地 PBKDF2-SM3 → LOGIN。
    /// 口令只在本结构体内存留到调用结束（native 侧派生后即清零），**不要**记录到日志/配置。
    /// </summary>
    public LoginResult Login(LoginOptions opt)
    {
        ObjectDisposedException.ThrowIf(_disposed, this);
        ArgumentNullException.ThrowIfNull(opt);
        if (string.IsNullOrWhiteSpace(opt.ServerPubKeyPath))
            throw new ArgumentException("必须提供服务端 SM2 公钥路径（用于校验服务端身份，抗中间人）", nameof(opt));
        if (opt.Port is <= 0 or > 65535) throw new ArgumentOutOfRangeException(nameof(opt), "端口非法");

        var native = new NativeCredentials
        {
            Port = (ushort)opt.Port,
            Pbkdf2Iter = (uint)Math.Max(0, opt.Pbkdf2Iterations),
        };
        Utf8.Write(native.Host, NativeCredentials.HostMax, opt.Host);
        Utf8.Write(native.User, NativeCredentials.UserMax, opt.User);
        Utf8.Write(native.Otp, NativeCredentials.OtpMax, opt.Otp);
        Utf8.Write(native.DevIdHex, NativeCredentials.DevIdHexMax, opt.DeviceIdHex);
        Utf8.Write(native.PubKeyPath, NativeCredentials.PathMax, opt.ServerPubKeyPath);
        Utf8.Write(native.Knock, NativeCredentials.HostMax, opt.KnockEndpoint);
        Utf8.Write(native.SpaKeyPath, NativeCredentials.PathMax, opt.SpaKeyPath);

        int rc;
        try
        {
            Utf8.Write(native.Password, NativeCredentials.PassMax, opt.Password);
            rc = NativeMethods.vms_login(_ctx, in native);
        }
        finally
        {
            // 口令用完即清：结构体在栈上，但仍显式清零，避免被后续栈帧/崩溃转储带走
            Utf8.Write(native.Password, NativeCredentials.PassMax, null);
        }

        _loggedIn = rc == 0;
        if (rc == 0)
        {
            // M4：留存口令**仅供**断线/Token 过期时现派生（一次性口令 OTP 不留存）。
            // 内核侧不保存口令也不保存派生值，每次重登都经回调向这里索取。
            _password   = opt.Password;
            _pbkdf2Iter = (uint)Math.Max(0, opt.Pbkdf2Iterations);
            return new LoginResult(true, 0, "登录成功");
        }

        _password = null;
        if (rc == 0) return new LoginResult(true, 0, "登录成功");

        var msg = rc > 0
            ? $"服务端拒绝登录：结果码 {rc}" + (rc == 3 ? "（Token/凭据问题，需重新登录）" : "")
            : NativeMethods.DescribeError(_ctx, rc);
        return new LoginResult(false, rc, msg);
    }

    /// <summary>
    /// 用**配置文件**直接登录（v8/M5 必经路径）。
    ///
    /// 与 <see cref="Login"/> 的差别：这条路径会调用 native 的 <c>vms_login_with_config</c>，
    /// 它除了登录，还会把配置里的 <c>push_host</c> / <c>push_port</c> / <c>push_knock</c>
    /// 写进上下文。**只调 vms_login 的话这三个字段永远是空的**，推送会回退到命令连接的
    /// host/port（本工程命令栈 18099、推送栈 18098），表现为"推送连上了但连的是命令端口、
    /// 收不到任何轨迹/报警"，而且不报错——很难查。
    /// </summary>
    public LoginResult LoginWithConfig(string configPath)
    {
        ObjectDisposedException.ThrowIf(_disposed, this);

        var rc = NativeMethods.vms_load_config(configPath, out var conf);
        if (rc != 0)
            return new LoginResult(false, rc, $"加载配置失败（{configPath}）：{NativeMethods.DescribeError(_ctx, rc)}");

        string pwd;
        uint iter;
        try
        {
            /* 口令/迭代次数要留给 keeper 重登用，必须在 vms_config_free 之前取走。
               局部变量本身已固定，直接取地址即可（不能套 fixed，会报 CS0213）。 */
            NativeClientConf* p = &conf;
            pwd  = Utf8.Read(p->Password, NativeClientConf.PassMax);
            iter = p->Pbkdf2Iter;
            rc = NativeMethods.vms_login_with_config(_ctx, in conf);
        }
        finally
        {
            NativeMethods.vms_config_free(ref conf);   /* native 侧结构和口令副本一并清零 */
        }

        _loggedIn = rc == 0;
        if (rc == 0)
        {
            _password   = pwd;
            _pbkdf2Iter = iter;
            return new LoginResult(true, 0, "登录成功");
        }

        _password = null;
        var msg = rc > 0
            ? $"服务端拒绝登录：结果码 {rc}" + (rc == 3 ? "（Token/凭据问题，需重新登录）" : "")
            : NativeMethods.DescribeError(_ctx, rc);
        return new LoginResult(false, rc, msg);
    }

    public void Logout()
    {
        ObjectDisposedException.ThrowIf(_disposed, this);
        NativeMethods.vms_keeper_stop(_ctx);      // M4：先停心跳线程，再登出
        NativeMethods.vms_logout(_ctx);
        _loggedIn = false;
        _password = null;                          // 口令不再需要，立即弃用
    }

    /// <summary>
    /// 心跳保活。注意：后台心跳**不续期** Token（TTL 1800s），
    /// 到期后业务请求会返回结果码 3，上层需自动重登。
    /// </summary>
    public int Heartbeat()
    {
        ObjectDisposedException.ThrowIf(_disposed, this);
        return NativeMethods.vms_heartbeat(_ctx);
    }

    /// <summary>是否已通过真实后台认证（false 表示仍在用内置 Mock 数据）。</summary>
    public bool IsLoggedIn => _loggedIn;

    // ============================ M4：会话治理 ============================

    /// <summary>
    /// native 会话状态变化（已在 UI 线程）。<see cref="SessionStatus.State"/> 见
    /// <see cref="NativeSessionState"/>；<see cref="SessionStatus.Code"/>：0 正常、
    /// &gt;0 服务端结果码、&lt;0 断连。UI 用它驱动状态栏的"在线 / 重连中 / 已断开"。
    /// </summary>
    public event EventHandler<SessionStatus>? SessionStateChanged;

    /// <summary>
    /// 注册会话状态回调与重登凭据回调。**必须在 Login 之前**（Create 里已自动完成）。
    /// </summary>
    private void RegisterSessionCallbacks()
    {
        if (_ctx == IntPtr.Zero || !_selfHandle.IsAllocated) return;
        var ud = GCHandle.ToIntPtr(_selfHandle);

        var fpState = (IntPtr)(delegate* unmanaged[Cdecl]<int, int, IntPtr, IntPtr, void>)&OnNativeSessionState;
        NativeMethods.vms_set_session_callback(_ctx, fpState, ud);

        var fpRelogin = (IntPtr)(delegate* unmanaged[Cdecl]<IntPtr, nuint, uint, IntPtr, IntPtr, int>)&OnNativeRelogin;
        NativeMethods.vms_set_relogin_callback(_ctx, fpRelogin, ud);
    }

    /// <summary>
    /// M5：注册报警推送回调（与轨迹回调相互独立）。**必须在 Login 之前**（Create 里已自动完成）。
    /// 轨迹回调由 <see cref="Subscribe"/>（vms_subscribe）注册；报警回调走单独的 vms_set_alarm_callback。
    /// </summary>
    private void RegisterPushCallbacks()
    {
        if (_ctx == IntPtr.Zero || !_selfHandle.IsAllocated) return;
        var ud = GCHandle.ToIntPtr(_selfHandle);

        var fpAlarm = (IntPtr)(delegate* unmanaged[Cdecl]<IntPtr, IntPtr, void>)&OnNativeAlarm;
        NativeMethods.vms_set_alarm_callback(_ctx, fpAlarm, ud);
    }

    /// <summary>
    /// 启动/预设会话治理。登录**前**调用 = 只记录参数（登录成功后按其启动）；
    /// 登录**后**调用 = 立即启动。cfg 为 null 时全走 native 默认
    /// （60s 心跳 / 1s 起 30s 封顶退避 / 无限重连）。
    /// </summary>
    public int StartKeeper(NativeKeeperCfg? cfg = null)
    {
        ObjectDisposedException.ThrowIf(_disposed, this);
        var native = cfg ?? default;
        return NativeMethods.vms_keeper_start(_ctx, in native);
    }

    /// <summary>停止会话治理（登出/销毁会自动调用）。</summary>
    public int StopKeeper()
    {
        ObjectDisposedException.ThrowIf(_disposed, this);
        return NativeMethods.vms_keeper_stop(_ctx);
    }

    /// <summary>立即唤醒治理线程（立即心跳 / 立即重连；OFFLINE 时再给一轮重试机会）。</summary>
    public int WakeKeeper()
    {
        ObjectDisposedException.ThrowIf(_disposed, this);
        return NativeMethods.vms_keeper_wake(_ctx);
    }

    /// <summary>读取会话状态与统计（心跳次数、重连/重登次数、最近事件描述）。</summary>
    public SessionStatus GetSessionStatus()
    {
        ObjectDisposedException.ThrowIf(_disposed, this);
        var rc = NativeMethods.vms_get_session_info(_ctx, out var s);
        if (rc != 0) throw new InvalidOperationException(NativeMethods.DescribeError(_ctx, rc));

        byte* d = s.Detail;
        var detail = Utf8.Read(d, NativeSessionInfo.DetailMax);

        return new SessionStatus(s.State, s.Attempts, s.HbSent, s.HbFailed,
                                 s.Reconnects, s.Relogins, detail,
                                 s.PushConnected, s.PushSubs);
    }

    /// <summary>
    /// native 心跳线程发来的状态变化：只做数据拷贝，经 DispatcherQueue 编组回 UI 线程。
    /// 回调里**绝对不能**直接碰 XAML 对象（RPC_E_WRONG_THREAD / 直接崩）。
    /// </summary>
    [UnmanagedCallersOnly(CallConvs = [typeof(CallConvCdecl)])]
    private static void OnNativeSessionState(int state, int rc, IntPtr msg, IntPtr userData)
    {
        if (userData == IntPtr.Zero) return;

        var client = GCHandle.FromIntPtr(userData).Target as VmsCoreClient;
        if (client is null || client._disposed) return;

        try
        {
            var text = msg == IntPtr.Zero ? string.Empty : Marshal.PtrToStringUTF8(msg) ?? string.Empty;
            client.PostSession(state, rc, text);
        }
        catch (Exception ex)
        {
            System.Diagnostics.Debug.WriteLine($"[VmsCoreClient] session state failed: {ex}");
        }
    }

    /// <summary>
    /// native 重登凭据回调：拿缓存的口令 + 服务端下发的新 salt 现派生 pwd_hash。
    /// 返回 0 = 已填好（可继续重登）；非 0 = 无法提供，native 会把会话转 OFFLINE，
    /// UI 应弹登录框让用户重新输入。
    /// </summary>
    [UnmanagedCallersOnly(CallConvs = [typeof(CallConvCdecl)])]
    private static int OnNativeRelogin(IntPtr salt, nuint saltLen, uint iter,
                                       IntPtr pwdHashOut, IntPtr userData)
    {
        if (userData == IntPtr.Zero || salt == IntPtr.Zero || pwdHashOut == IntPtr.Zero || saltLen == 0)
            return -1;

        var client = GCHandle.FromIntPtr(userData).Target as VmsCoreClient;
        if (client is null || client._disposed) return -1;

        try
        {
            var pwd = client._password;
            if (string.IsNullOrEmpty(pwd)) return -1;   // 没有可用口令：交回 UI 处理
            return NativeMethods.vms_derive_pwd_hash(pwd, salt, saltLen,
                                                     iter != 0 ? iter : client._pbkdf2Iter,
                                                     pwdHashOut) == 0 ? 0 : -1;
        }
        catch (Exception ex)
        {
            System.Diagnostics.Debug.WriteLine($"[VmsCoreClient] relogin derive failed: {ex}");
            return -1;
        }
    }

    private void PostSession(int state, int rc, string message)
    {
        var status = new SessionStatus(state, 0, 0, 0, 0, 0, message);
        if (_uiQueue is null)
        {
            SessionStateChanged?.Invoke(this, status);
            return;
        }
        _uiQueue.TryEnqueue(DispatcherQueuePriority.Normal, () =>
        {
            if (!_disposed) SessionStateChanged?.Invoke(this, status);
        });
    }

    // ================================ 数据 ================================

    /// <summary>同步读取状态栏统计。调用方负责放到后台线程（见上层 Service）。</summary>
    public SystemStats GetStats()
    {
        ObjectDisposedException.ThrowIf(_disposed, this);
        var rc = NativeMethods.vms_get_stats(_ctx, out var s);
        if (rc != 0) throw new InvalidOperationException(NativeMethods.DescribeError(_ctx, rc));
        return new SystemStats(s.Total, s.Online, s.Offline, s.Excluded, s.AlarmUnhandled, s.OnlineRate);
    }

    public CompanyRecord[] GetCompanies()
    {
        ObjectDisposedException.ThrowIf(_disposed, this);

        // 两次调用范式：先用 cap=0 问总数，再一次性取回，避免"SIZE 猜小了截断"。
        var rc = NativeMethods.vms_get_companies(_ctx, IntPtr.Zero, 0, out var total);
        if (total == 0) return [];
        if (rc != (int)NativeStatus.BufferSmall && rc != 0)
            throw new InvalidOperationException(NativeMethods.DescribeError(_ctx, rc));

        var buffer = new NativeCompany[(int)total];
        fixed (NativeCompany* p = buffer)
        {
            rc = NativeMethods.vms_get_companies(_ctx, (IntPtr)p, total, out var written);
            if (rc != 0) throw new InvalidOperationException(NativeMethods.DescribeError(_ctx, rc));

            var result = new CompanyRecord[(int)written];
            for (nuint i = 0; i < written; i++)
            {
                var node = &p[i];
                result[(int)i] = new CompanyRecord(
                    node->Id,
                    node->ParentId,
                    node->Online,
                    node->Count,
                    Utf8.Read(node->Name, NativeCompany.TextMax),
                    Utf8.Read(node->OrgId, NativeCompany.KeyMax));
            }
            return result;
        }
    }

    public VehicleRow[] QueryVehicles(VehicleQuery query, out int totalCount)
    {
        ObjectDisposedException.ThrowIf(_disposed, this);
        ArgumentNullException.ThrowIfNull(query);

        // 强制空结果：未勾选任何车辆/组织时，定位数据栏保持空、不加载（需求：未勾选前不加载车辆）。
        // 纯托管短路，不进 native 查询，避免把 3 万台车灌进列表。
        if (query.NoResults)
        {
            totalCount = 0;
            return [];
        }

        var native = new NativeQuery
        {
            CompanyId = query.CompanyId,
            Offset = query.Offset,
            Limit = query.Limit,
            OnlineOnly = query.OnlineOnly ? 1u : 0u,
            AlarmOnly = query.AlarmOnly ? 1u : 0u,
            AlarmMask = query.AlarmMask,
        };
        Utf8.Write(native.Keyword, NativeVehicle.TextMax, query.Keyword);
        Utf8.Write(native.OrgId, NativeVehicle.KeyMax, query.OrgId);

        // ids 精确过滤。v5：元素是「库表主键字符串」d_vehicleinfo.vehicle_id（车牌+颜色），
        // 直接拷 VehicleRow.VehicleId 即可；id_count==0 时 native 端不过滤。
        // 注意：native 是栈上局部变量，fixed buffer 直接退化为 byte*，不能再套 fixed（CS0213）。
        var ids = query.Ids;
        int n = ids.Count < NativeQuery.QueryMaxIds ? ids.Count : NativeQuery.QueryMaxIds;
        byte* slot = native.Ids;
        for (var i = 0; i < n; i++)
            Utf8.Write(slot + i * NativeVehicle.KeyMax, NativeVehicle.KeyMax, ids[i]);
        native.IdCount = (uint)n;

        var buffer = new NativeVehicle[query.Limit];
        fixed (NativeVehicle* p = buffer)
        {
            var rc = NativeMethods.vms_query_vehicles(_ctx, in native, (IntPtr)p, query.Limit, out var matched);
            totalCount = (int)matched;

            if (rc is not 0 and not (int)NativeStatus.BufferSmall)
                throw new InvalidOperationException(NativeMethods.DescribeError(_ctx, rc));

            // 实际写入条数 = min(cap, 剩余)
            var written = Math.Min((int)query.Limit, Math.Max(0, totalCount - (int)query.Offset));
            var rows = new VehicleRow[written];
            for (var i = 0; i < written; i++)
                rows[i] = ToRow(&p[i]);
            return rows;
        }
    }

    /// <summary>
    /// 通用 biz 调用：把 paramJson 经 netd → bizd → biz 服务发到 nginx 网关，返回业务 JSON 原文。
    /// 这是阻塞调用（native 内部 lockstep 请求/响应），调用方必须放线程池（见 NativeVehicleDataSource）。
    /// </summary>
    public string BizRequest(string bizType, string paramJson)
    {
        const int cap = 4 * 1024 * 1024 + 256 + 1;   // 对齐 vms_api.h 的 VMS_BIZ_RESP_CAP(4MiB+256)，多 1 字节给 NUL
        var buffer = new byte[cap];
        fixed (byte* p = buffer)
        {
            var rc = NativeMethods.vms_biz_request(_ctx, bizType, paramJson, p, (nuint)cap);
            if (rc != 0)
            {
                var detail = rc > 0
                    ? $"服务端结果码 {rc}"
                    : NativeMethods.DescribeError(_ctx, rc);
                throw new InvalidOperationException($"biz 调用「{bizType}」失败：{detail}");
            }
            return Utf8.Read(p, cap);
        }
    }

    private static VehicleRow ToRow(NativeVehicle* v) => new()
    {
        Id = v->Id,
        VehicleId = Utf8.Read(v->VehicleId, NativeVehicle.KeyMax),
        OrgId = Utf8.Read(v->OrgId, NativeVehicle.KeyMax),
        SelfCode = Utf8.Read(v->SelfCode, NativeVehicle.CodeMax),
        Plate = Utf8.Read(v->Plate, NativeVehicle.PlateMax),
        Time = Utf8.Read(v->Time, NativeVehicle.TimeMax),
        SpeedKph = v->SpeedKph,
        Location = Utf8.Read(v->Location, NativeVehicle.TextMax),
        Online = v->Online != 0,
        OfflineSeconds = v->OfflineSeconds,
        Day = Utf8.Read(v->Day, NativeVehicle.TimeMax),
        Issue = Utf8.Read(v->Issue, NativeVehicle.IssueMax),
        Alarm = (AlarmFlags)v->AlarmFlags,
        Lon = v->Lon,
        Lat = v->Lat,
    };

    // ============================== 实时推送 ==============================

    public void Subscribe()
    {
        ObjectDisposedException.ThrowIf(_disposed, this);
        if (_subscribed) return;
        // 句柄由 Create 统一分配（会话回调也要用），这里只在缺失时兜底
        if (!_selfHandle.IsAllocated)
            _selfHandle = GCHandle.Alloc(this, GCHandleType.Normal);

        var fp = (IntPtr)(delegate* unmanaged[Cdecl]<IntPtr, nuint, IntPtr, void>)&OnNativePush;

        var rc = NativeMethods.vms_subscribe(_ctx, fp, GCHandle.ToIntPtr(_selfHandle));
        if (rc != 0)
            throw new InvalidOperationException($"vms_subscribe 失败：{NativeMethods.DescribeError(_ctx, rc)}");
        _subscribed = true;
    }

    public void Unsubscribe()
    {
        if (!_subscribed || _ctx == IntPtr.Zero) return;
        NativeMethods.vms_unsubscribe(_ctx);
        _subscribed = false;
    }

    /// <summary>native 线程入口。只做数据拷贝，禁止触碰 UI。</summary>
    [UnmanagedCallersOnly(CallConvs = [typeof(CallConvCdecl)])]
    private static void OnNativePush(IntPtr items, nuint count, IntPtr userData)
    {
        if (userData == IntPtr.Zero || items == IntPtr.Zero || count == 0) return;

        var client = GCHandle.FromIntPtr(userData).Target as VmsCoreClient;
        if (client is null || client._disposed) return;

        try
        {
            var src = (NativeVehicle*)items;
            var batch = new VehicleRow[(int)count];
            for (nuint i = 0; i < count; i++)
                batch[(int)i] = ToRow(&src[i]);

            client.Post(batch);
        }
        catch (Exception ex)
        {
            // 回调里绝不能让异常跨回 native —— 那会直接把进程打崩
            System.Diagnostics.Debug.WriteLine($"[VmsCoreClient] push failed: {ex}");
        }
    }

    private void Post(VehicleRow[] batch)
    {
        if (_uiQueue is null)
        {
            VehiclesPushed?.Invoke(this, batch);
            return;
        }
        // TryEnqueue 不阻塞 native 线程；队列满时丢弃本帧（实时监控宁可丢帧也不卡采集）
        _uiQueue.TryEnqueue(DispatcherQueuePriority.Normal, () =>
        {
            if (!_disposed) VehiclesPushed?.Invoke(this, batch);
        });
    }

    // ============================== M5：独立推送长连接 ==============================

    /// <summary>
    /// 启动真实推送长连接（第二条独立 TCP）。会阻塞（敲门 + 握手 + 登录多个往返），
    /// 调用方须放后台线程。<see cref="Subscribe"/>（vms_subscribe）注册轨迹回调须在之前完成。
    /// 连不上真实推送服务时 native 转本地 mock 退化、不抛错；仅未登录 / password 空才返回错误。
    /// </summary>
    public int PushStart(string password, string? otp = null)
    {
        ObjectDisposedException.ThrowIf(_disposed, this);
        return NativeMethods.vms_push_start(_ctx, password, otp ?? string.Empty);
    }

    /// <summary>停止推送长连接（幂等）。订阅集合保留，下次 PushStart 重连后自动全量重放。</summary>
    public int PushStop()
    {
        if (_ctx == IntPtr.Zero) return 0;
        return NativeMethods.vms_push_stop(_ctx);
    }

    /// <summary>
    /// M5：增量订阅（车辆树勾选/取消时调用）。op: <see cref="NativePushOp.Add"/> / Remove；
    /// ids 为车辆主键字符串（"车牌+颜色"）。大集合 native 端自动分片，调用方无需分批。
    /// 未启动推送时仅记录到本地订阅集合（启动/重连后自动重放）。
    /// </summary>
    public void SubscribeDelta(int op, IReadOnlyList<string> ids)
    {
        ObjectDisposedException.ThrowIf(_disposed, this);
        if (ids is null || ids.Count == 0) return;

        // 每辆车编成 UTF-8（自带 \0），再把指针数组钉住 → 传给 native 的 const char* const*。
        var handles = new IntPtr[ids.Count];
        var pinned = GCHandle.Alloc(handles, GCHandleType.Pinned);
        try
        {
            for (var i = 0; i < ids.Count; i++)
                handles[i] = Marshal.StringToCoTaskMemUTF8(ids[i]);
            var rc = NativeMethods.vms_push_subscribe_delta(_ctx, op, pinned.AddrOfPinnedObject(), (nuint)ids.Count);
            if (rc != 0)
                throw new InvalidOperationException($"vms_push_subscribe_delta 失败：{NativeMethods.DescribeError(_ctx, rc)}");
        }
        finally
        {
            foreach (var h in handles) if (h != IntPtr.Zero) Marshal.FreeCoTaskMem(h);
            if (pinned.IsAllocated) pinned.Free();
        }
    }

    /// <summary>native 报警线程入口。只做数据拷贝，禁止触碰 UI。</summary>
    [UnmanagedCallersOnly(CallConvs = [typeof(CallConvCdecl)])]
    private static void OnNativeAlarm(IntPtr alarm, IntPtr userData)
    {
        if (userData == IntPtr.Zero || alarm == IntPtr.Zero) return;

        var client = GCHandle.FromIntPtr(userData).Target as VmsCoreClient;
        if (client is null || client._disposed) return;

        try
        {
            var a = (NativeAlarm*)alarm;
            var rec = client.ToAlarmRecord(a);
            client.PostAlarm(rec);
        }
        catch (Exception ex)
        {
            System.Diagnostics.Debug.WriteLine($"[VmsCoreClient] alarm push failed: {ex}");
        }
    }

    private AlarmRecord ToAlarmRecord(NativeAlarm* a)
    {
        var vidStr = Utf8.Read(a->VehicleId, NativeAlarm.KeyMax);
        uint vid = StableHash(vidStr);
        var (type, level) = MapAlarm(a->AlarmType);
        var time = Utf8.Read(a->Time, NativeAlarm.TimeMax);
        return new AlarmRecord
        {
            Id = vid * 31u + a->AlarmType,
            VehicleId = vid,
            Plate = Utf8.Read(a->Plate, NativeAlarm.PlateMax),
            DeviceCode = $"T{vid % 900000u + 100000u:D6}",
            AlarmCode = a->AlarmType,   // 保留原始枚举值：去重键要用，展示层用 AlarmType 文案
            AlarmTime = string.IsNullOrEmpty(time) ? DateTime.Now.ToString("yyyy-MM-dd HH:mm:ss") : time,
            AlarmType = type,
            Level = level,
            Lon = a->Lon,
            Lat = a->Lat,
            Address = Utf8.Read(a->Address, NativeAlarm.TextMax),
        };
    }

    /// <summary>报警类型单值（VMS_ALARM_*）→ 展示文案 / 等级。</summary>
    private static (string Type, string Level) MapAlarm(uint type) => type switch
    {
        0x0001u => ("超速", "一级"),
        0x0002u => ("疲劳驾驶", "一级"),
        0x0004u => ("离线超时", "三级"),
        0x0008u => ("越界", "二级"),
        0x0010u => ("GNSS丢失", "三级"),
        _ => ("其他", "三级"),
    };

    /// <summary>把车辆主键字符串稳定映射成 uint（用于 AlarmRecord.VehicleId / 去重键）。
    /// 轨迹回调与报警回调必须用同一个映射，否则同一条报警会来自两路、各算一个键。</summary>
    internal static uint StableHash(string s)
    {
        uint h = 2166136261u;
        foreach (var c in s)
        {
            h ^= (byte)c;
            h *= 16777619u;
        }
        return h;
    }

    private void PostAlarm(AlarmRecord rec)
    {
        if (_uiQueue is null)
        {
            AlarmsPushed?.Invoke(this, new[] { rec });
            return;
        }
        _uiQueue.TryEnqueue(DispatcherQueuePriority.Normal, () =>
        {
            if (!_disposed) AlarmsPushed?.Invoke(this, new[] { rec });
        });
    }

    // =============================== 释放 ===============================

    public void Dispose()
    {
        if (_disposed) return;
        _disposed = true;

        Unsubscribe();
        if (_ctx != IntPtr.Zero)
        {
            NativeMethods.vms_push_stop(_ctx);     // M5：先停推送连接，再销毁上下文
            NativeMethods.vms_keeper_stop(_ctx);   // M4：先停心跳线程，再销毁上下文
            NativeMethods.vms_destroy(_ctx);
            _ctx = IntPtr.Zero;
        }
        _password = null;                          // M4：口令副本不再需要
        if (_selfHandle.IsAllocated) _selfHandle.Free();
        VehiclesPushed = null;
        AlarmsPushed = null;
        SessionStateChanged = null;
    }
}
