/* =============================================================================
 * vms_core.c — vms_api.h 的参考实现
 * -----------------------------------------------------------------------------
 * 两套数据源并存（按是否登录自动切换）：
 *   1. **未登录**：内置 Mock 数据 —— 让 C# + WinUI3 客户端在**没有真实后端**时
 *      也能端到端跑起来（压 UI、调布局、演示）。
 *   2. **已登录**（vms_login 成功）：会话由 l_4 的 qc_* 门面承载，
 *      数据面在 M2/M3 逐步替换为真实业务请求；M1 先打通登录闭环。
 *
 * M5：登录成功后可再建**第二条独立长连接**（推送）：独立 knockd/netd 实例、
 *    独立 q_chan/seq 空间、独立线程，轨迹走 vms_subscribe 的 push_cb、
 *    报警走 vms_set_alarm_callback 的 alarm_cb。真实推送启动后 mock 让位。
 *
 * 会话链路（M1）：
 *   C# -> vms_login -> libqclientcomm(qc_*) -> q_chan/q_net/q_codec/q_crypto
 *       -> [UDP SPA 敲门] -> netd:18099 -> UDS bizd -> 登录微服务 9002
 *   UI 层绝不直接 P/Invoke 底层 q_* 库（帧封装与 seq 窗口由库管理，手拼必错）。
 *
 * 编译（llvm-mingw / MinGW-w64，x64）：见 shell/build_vmscore_win.sh
 *   （需链接 libqclientcomm 及闭包 + Tongsuo libcrypto）
 *
 * 数据规模刻意与真实系统对齐：34554 台车、18714 台归属运输公司，用于压 UI。
 * ===========================================================================*/
#define VMS_BUILD_DLL 1
#include "vms_api.h"

#include <stdlib.h>
#include <string.h>
#include <stdio.h>

#include "qc_client.h"        /* l_4 跨三端共享的客户端通信门面（qc_*） */
#include "qc_push.h"          /* M5：推送长连接（第二条独立 TCP）*/
#include "include_ipc_proto.h" /* Q_PBKDF2_ITER_DEFAULT / Q_IPC_R_* 结果码 / 业务参数 tag */
#include "q_codec.h"          /* q_codec_tlv_decode：解析业务响应 TLV */
#include "cJSON.h"            /* 下游 JSON 解析（**不走** include_xml.h：后者依赖 libxml2） */

#ifdef _WIN32
#  include <windows.h>
#endif

/* --------------------------------- 常量 ----------------------------------- */
#define VMS_MOCK_TOTAL_VEHICLES  34554u
#define VMS_MOCK_TOTAL_ONLINE    10846u
#define VMS_MOCK_TOTAL_OFFLINE   23708u
#define VMS_MOCK_ALARM_UNHANDLED 46343u
/* 组织机构缓存上限：真实系统省级单位 + 地市级配送中心可到几百个，
   64 会在拉全量建树时被截断，故抬到 512（512 * sizeof(vms_company) = 64KB，随 ctx 一次分配）。 */
#define VMS_MAX_COMPANY          512u
#define VMS_PUSH_INTERVAL_MS     800u
#define VMS_PUSH_BATCH           24u

/* —— M5：预启动订阅暂存 ——
 * push 对象只由 vms_push_start 创建（创建时要带入本次登录的 OTP），
 * 而 UI 可能在 push_start 之前就勾选车辆。先把这些 delta 按**调用顺序**
 * 存在这里，启动成功後一次性灌入推送对象（qc_push_sub_delta 在未连接时
 * 也维护本地集合，灌入后由重连重放兜底）。顺序必须保留：
 * ADD a,b 再 REMOVE b 的最终集合是 {a}，乱序会错。 */
#define VMS_PUSH_PENDING_MAX     32u    /* 暂存批次数上限（树勾选一批算一次） */
#define VMS_PUSH_PENDING_FLUSH   256u   /* 灌入时每批分片的指针数组长度 */

typedef struct vms_push_pending {
    int      op;                          /* Q_PUSH_OP_ADD / Q_PUSH_OP_REMOVE */
    uint32_t n;                           /* 有效键个数 */
    char     (*ids)[VMS_KEY_MAX];         /* 键副本（调用方数组只在本调用内有效） */
} vms_push_pending_t;

/* 线程本地错误串：不分配堆、不需要调用方 free */
#ifdef _MSC_VER
#  define VMS_TLS __declspec(thread)
#else
#  define VMS_TLS __thread
#endif

static VMS_TLS char g_last_error[256] = { 0 };

static void set_error(const char* fmt, int32_t code)
{
    (void)code;
    snprintf(g_last_error, sizeof(g_last_error), "%s", fmt ? fmt : "");
}

/* ------------------------------- 上下文定义 -------------------------------- */
struct vms_context {
    uint32_t   abi_version;
    int32_t    connected;
    vms_stats  stats;

    vms_company companies[VMS_MAX_COMPANY];
    size_t      company_count;

    vms_vehicle* vehicles;      /* 连续内存，一次分配，便于作为数组 blit 给 C# */
    size_t       vehicle_count;

    /* 每台车归属的公司 id（0 = 未分配） */
    uint32_t*    vehicle_company;

    vms_push_cb  push_cb;
    void*        push_user;
    vms_log_cb   log_cb;
    void*        log_user;

    /* —— M1：真实会话（qc_* 门面）—— 未登录时 sess==NULL，数据面走 mock —— */
    qc_session_t* sess;
    int32_t       logged_in;
    uint8_t       token[32];      /* 会话 Token（业务请求随带；本进程内留存，不外泄） */
    char          host[VMS_HOST_MAX];  /* 重连用：不保存口令，只保存地址与账号 */
    uint16_t      port;
    char          user[VMS_USER_MAX];
    char          pubkey_path[VMS_PATH_MAX];
    char          knock[VMS_HOST_MAX];
    char          spa_key_path[VMS_PATH_MAX];
    uint32_t      pbkdf2_iter;

    /* —— M4：会话治理 —— */
    vms_keeper_cfg keeper_cfg;      /* UI 预设的治理参数（vms_keeper_start 传入） */
    int32_t        keeper_cfg_set;  /* 1 = UI 已预设，login 后按其启动；0 = 用全默认 */
    int32_t        keeper_on;       /* keeper 线程是否在运行 */
    int32_t        keeper_auto_start; /* v7：配置可显式关掉自动治理（默认 1 = 开） */
    vms_session_cb session_cb;      /* 状态变化回调（由 native 心跳线程发出） */
    void*          session_user;
    vms_relogin_cb relogin_cb;      /* 重登取 pwd_hash（令牌过期时用） */
    void*          relogin_user;
    /* 重连材料（**不含口令**）：SPA 密钥与设备指纹，供断线自动重连时重新敲门/登录 */
    uint8_t        spa_key[32];
    size_t         spa_key_len;
    uint8_t        devid[32];
    size_t         devid_len;
    uint32_t       last_hb_rc;      /* 最近一次心跳结果（keeper 运行时由线程更新） */

    /* —— M5：实时推送（第二条独立长连接）—— */
    qc_push_t*     push;            /* l_4 推送对象（含独立连接/线程/订阅集合） */
    vms_alarm_cb   alarm_cb;        /* 报警回调（与 push_cb 轨迹相互独立） */
    void*          alarm_user;
    char           push_host[VMS_HOST_MAX];   /* 推送寻址（vms_login_with_config 填入原始配置值） */
    char           push_knock[VMS_HOST_MAX];
    uint16_t       push_port;
    int32_t        push_started;    /* 1 = 推送对象已成功启动过（订阅 delta 直通对象） */
    int32_t        push_real_on;    /* 1 = 真实推送在跑（mock 线程让位，且不再恢复） */
    char           push_otp[VMS_OTP_MAX];     /* 本次登录的 OTP（对象创建时带入） */
    vms_push_pending_t push_pending[VMS_PUSH_PENDING_MAX]; /* 预启动订阅暂存 */
    size_t         push_pending_n;

#ifdef _WIN32
    CRITICAL_SECTION lock;
    HANDLE           push_thread;
    volatile LONG    push_stop;
#endif
};

/* v8：wire 级报警类型（Q_PUSH_ALARM_*，定义在 include_ipc_proto.h，三端共用）
   与 ABI 的 VMS_ALARM_* 必须同值 —— 静态断言把守，一端改另一端编译期即失败，
   不会出现"服务端发 0x0002、UI 显示未知类型"这种静默错位。 */
#define VMS_C_ASSERT_EQ(a, b) typedef char vms_cassert_##a[(a) == (b) ? 1 : -1]
VMS_C_ASSERT_EQ(VMS_ALARM_OVERSPEED, Q_PUSH_ALARM_OVERSPEED);
VMS_C_ASSERT_EQ(VMS_ALARM_FATIGUE,   Q_PUSH_ALARM_FATIGUE);
VMS_C_ASSERT_EQ(VMS_ALARM_OFFLINE,   Q_PUSH_ALARM_OFFLINE);
VMS_C_ASSERT_EQ(VMS_ALARM_GEOFENCE,  Q_PUSH_ALARM_GEOFENCE);
VMS_C_ASSERT_EQ(VMS_ALARM_GNSS_LOST, Q_PUSH_ALARM_GNSS_LOST);

/* M1：真实会话释放（定义在下方「M1：真实登录闭环」段，此处提前声明供 destroy/disconnect 使用） */
static void vms_session_close(struct vms_context* ctx);

/* --------------------------------- 工具 ----------------------------------- */
static uint64_t xorshift64(uint64_t* s)
{
    uint64_t x = *s;
    x ^= x << 13;
    x ^= x >> 7;
    x ^= x << 17;
    *s = x;
    return x;
}

static uint32_t rnd_range(uint64_t* s, uint32_t lo, uint32_t hi)
{
    if (hi <= lo) return lo;
    return lo + (uint32_t)(xorshift64(s) % (uint64_t)(hi - lo + 1));
}

static void now_string(char* dst, size_t cap, int offset_sec)
{
#ifdef _WIN32
    SYSTEMTIME st;
    GetLocalTime(&st);
    /* 允许回退若干秒，模拟"最后定位时间" */
    if (offset_sec > 0) {
        FILETIME ft;
        ULARGE_INTEGER u;
        SystemTimeToFileTime(&st, &ft);
        u.LowPart  = ft.dwLowDateTime;
        u.HighPart = ft.dwHighDateTime;
        u.QuadPart -= (ULONGLONG)offset_sec * 10000000ULL;
        ft.dwLowDateTime  = u.LowPart;
        ft.dwHighDateTime = u.HighPart;
        FileTimeToSystemTime(&ft, &st);
    }
    snprintf(dst, cap, "%04u-%02u-%02u %02u:%02u:%02u",
             st.wYear, st.wMonth, st.wDay, st.wHour, st.wMinute, st.wSecond);
#else
    (void)offset_sec;
    snprintf(dst, cap, "2026-10-16 10:03:49");
#endif
}

static void day_string(char* dst, size_t cap)
{
#ifdef _WIN32
    SYSTEMTIME st;
    GetLocalTime(&st);
    snprintf(dst, cap, "%04u-%02u-%02u", st.wYear, st.wMonth, st.wDay);
#else
    snprintf(dst, cap, "2026-10-16");
#endif
}

/* --------------------------------- 种子数据 -------------------------------- */
/* 组织机构：数值取自现有系统截图（截图右侧被截断的分公司用了合理估算值）。
 * 说明：root=(8960/18714) 小于所有分公司 count 之和(9392)之外的部分，
 * 语义上归入"未分配车辆"，因此分公司之和不必等于根节点 —— 这是真实系统的常态。 */
typedef struct seed_company { uint32_t id, parent, online, count; const char* name; } seed_company;

static const seed_company k_company_seed[] = {
    {  1, 0, 8960, 18714, "运输公司"      },
    {  2, 1,  293,   886, "塔运司"        },
    {  3, 1,  110,   464, "沙运司"        },
    {  4, 1,   89,   862, "一公司"        },
    {  5, 1, 1844,  2038, "长庆运输公司"  },
    {  6, 1,    0,   876, "华北运输公司"  },
    {  7, 1,   70,   450, "准噶尔分公司"  },
    {  8, 1,   87,   130, "冀东运输公司"  },
    {  9, 1,  316,   500, "黑龙江分公司"  },
    { 10, 1,  332,   615, "吉林分公司"    },
    { 11, 1,  269,   470, "辽宁分公司"    },
    { 12, 1,   93,   158, "大连分公司"    },
    { 13, 1,  210,   520, "内蒙古分公司"  },
    { 14, 1,  149,   398, "北京分公司"    },
    { 15, 1,  215,   272, "河北分公司"    },
    { 16, 1,   57,   107, "天津分公司"    },
    { 17, 1,  116,   167, "山西分公司"    },
    { 18, 1,  272,   344, "山东分公司"    },
    { 19, 1,   82,   135, "江苏分公司"    },

    /* —— 三级组织：省级分公司 → 地市级"配送中心" ——
     * 北京 / 河北 / 辽宁 三个省级单位下设配送中心，用于验证组织树的**多层**展开与
     * "点父节点只看下级单位、点叶子单位才加载车辆"这条交互约定。
     * 计数刻意让子项之和 == 父项（online 也同样对齐），这样父节点的聚合值与下级自洽。 */
    { 1101, 11, 150,  250, "沈阳配送中心"     },
    { 1102, 11, 119,  220, "大连配送中心"     },
    { 1401, 14,  80,  210, "北京朝阳配送中心" },
    { 1402, 14,  69,  188, "北京海淀配送中心" },
    { 1501, 15, 120,  160, "石家庄配送中心"   },
    { 1502, 15,  95,  112, "保定配送中心"     },
};

static const char* k_plate_prefix[] = { "京", "津", "冀", "晋", "蒙", "辽", "吉", "黑", "鲁", "苏", "陕", "甘" };
static const char* k_cities[] = {
    "北京市朝阳区", "北京市海淀区", "天津市滨海新区", "石家庄市裕华区", "太原市小店区",
    "呼和浩特市赛罕区", "沈阳市铁西区", "长春市朝阳区", "哈尔滨市南岗区", "济南市历下区",
    "西安市雁塔区", "兰州市城关区", "保定市莲池区", "唐山市路北区", "青岛市市南区",
    "银川市金凤区", "乌海市海勃湾区", "鄂尔多斯市东胜区", "榆林市榆阳区", "克拉玛依市克拉玛依区"
};
static const char* k_issues[] = {
    "超速报警", "疲劳驾驶", "越界报警", "掉线告警", "GNSS 失锁", "夜间行驶", "急加速", "急减速"
};

/* 经度 113.57 / 纬度 42.44 附近（截图中心点）撒点 */
static void seed_vehicle(vms_vehicle* v, uint32_t idx, uint64_t* rs)
{
    char plate_letter;
    memset(v, 0, sizeof(*v));
    v->id = idx + 1;

    snprintf(v->self_code, sizeof(v->self_code), "QC%05u", idx % 100000u);
    plate_letter = (char)('A' + rnd_range(rs, 0, 25));
    snprintf(v->plate, sizeof(v->plate), "%s%c%05u",
             k_plate_prefix[rnd_range(rs, 0, (uint32_t)(sizeof(k_plate_prefix) / sizeof(char*)) - 1)],
             plate_letter, rnd_range(rs, 1000, 99999));

    /* v5：主键按 d_vehicleinfo.vehicle_id 的真实语义生成 —— **车牌号+颜色**。
       库表注释原文：「车辆ID，车牌号+颜色 最后整-V的为外单位导入车辆」，
       所以是 `京A12345-1` 这种非数字串。Mock 必须与真实形状一致，
       否则 ids 过滤在 Mock 下能过、接真库就全废。 */
    snprintf(v->vehicle_id, sizeof(v->vehicle_id), "%s-%u", v->plate, rnd_range(rs, 1, 5));

    /* 前 10846 台在线，其余离线 —— 与状态栏统计严格对齐 */
    v->online = (idx < VMS_MOCK_TOTAL_ONLINE) ? 1u : 0u;
    v->offline_seconds = v->online ? 0u : rnd_range(rs, 60, 86400 * 7);
    v->speed_kph = v->online ? (float)rnd_range(rs, 0, 95) : 0.0f;
    v->lon = 113.572906 + ((double)rnd_range(rs, 0, 4000) - 2000.0) / 10000.0;
    v->lat = 42.443101 + ((double)rnd_range(rs, 0, 3000) - 1500.0) / 10000.0;
    now_string(v->time, sizeof(v->time), v->online ? 0 : (int)rnd_range(rs, 60, 86400));
    day_string(v->day, sizeof(v->day));
    snprintf(v->location, sizeof(v->location), "%s",
             k_cities[rnd_range(rs, 0, (uint32_t)(sizeof(k_cities) / sizeof(char*)) - 1)]);
    v->alarm_flags = (rnd_range(rs, 0, 100) < 12) ? (1u << rnd_range(rs, 0, 4)) : VMS_ALARM_NONE;
    if (v->alarm_flags) {
        snprintf(v->issue, sizeof(v->issue), "%s",
                 k_issues[rnd_range(rs, 0, (uint32_t)(sizeof(k_issues) / sizeof(char*)) - 1)]);
    }
}

/* 该组织下面是否还挂着下级组织（决定它是不是"叶子单位"） */
static int has_company_children(const struct vms_context* ctx, uint32_t id)
{
    size_t k;
    for (k = 0; k < ctx->company_count; ++k) {
        if (ctx->companies[k].id != id && ctx->companies[k].parent_id == id)
            return 1;
    }
    return 0;
}

static void build_company_assignment(struct vms_context* ctx)
{
    /* 按各分公司 count 顺序切分车辆索引区间；超出公司覆盖范围的归 0（未分配）。
     *
     * 关键一条：**有下级组织的节点不单独分配车辆**。
     * 它的 count 是下级之和（如 北京分公司 = 朝阳 + 海淀 配送中心），
     * 车辆实体挂在叶子单位上；否则父节点会把同一批车再认领一遍，
     * "点北京分公司"和"点它下面的配送中心"就会查出两套互不相干的车辆。 */
    uint32_t cursor = 0;
    size_t   i;
    for (i = 1; i < ctx->company_count; ++i) {
        uint32_t n, k;
        if (has_company_children(ctx, ctx->companies[i].id)) continue;

        n = ctx->companies[i].count;
        for (k = 0; k < n && cursor < ctx->vehicle_count; ++k, ++cursor)
        {
            ctx->vehicle_company[cursor] = ctx->companies[i].id;
            /* v5：同步填字符串主键，让 Mock 路径下按 org_id 过滤也能命中 */
            snprintf(ctx->vehicles[cursor].org_id, sizeof(ctx->vehicles[cursor].org_id),
                     "%s", ctx->companies[i].org_id);
        }
    }
}

/* -------------------------------- 推送线程 --------------------------------- */
#ifdef _WIN32
static DWORD WINAPI push_thread_proc(LPVOID param)
{
    struct vms_context* ctx = (struct vms_context*)param;
    vms_vehicle batch[VMS_PUSH_BATCH];
    uint64_t rs = 0x9E3779B97F4A7C15ULL;

    while (InterlockedCompareExchange(&ctx->push_stop, 0, 0) == 0) {
        size_t n = 0;
        size_t i;

        Sleep(VMS_PUSH_INTERVAL_MS);
        if (InterlockedCompareExchange(&ctx->push_stop, 0, 0) != 0) break;
        /* M5：真实推送已启动 —— mock 让位。push_real_on 是**粘性**的：
           一旦真实推送成功起过就不再恢复 mock（要停就由 UI 显式
           vms_push_stop），避免"停了真实推送又冒出假数据"的困惑。 */
        if (ctx->push_real_on) continue;
        if (!ctx->push_cb) continue;

        /* 在锁内只做数据快照，回调放到锁外调用 —— 回调里若再调本库 API 不会自锁死 */
        EnterCriticalSection(&ctx->lock);
        for (i = 0; i < VMS_PUSH_BATCH && ctx->vehicle_count > 0; ++i) {
            /* 偏向低位索引：客户端首屏加载的是前 200 行，让推送落在可见行上，
             * "实时"才看得出来。真实系统是后端按需推全量，这里只是 mock 的取舍。 */
            uint64_t pick = xorshift64(&rs);
            size_t idx = (pick % 4 == 0) ? (size_t)(pick % ctx->vehicle_count) : (size_t)(pick % 400);
            vms_vehicle* v = &ctx->vehicles[idx];
            v->speed_kph = v->online ? (float)rnd_range(&rs, 0, 95) : 0.0f;
            v->lon += ((double)rnd_range(&rs, 0, 200) - 100.0) / 100000.0;
            v->lat += ((double)rnd_range(&rs, 0, 200) - 100.0) / 100000.0;
            now_string(v->time, sizeof(v->time), 0);
            batch[n++] = *v;
        }
        LeaveCriticalSection(&ctx->lock);

        ctx->push_cb(batch, n, ctx->push_user);
    }
    return 0;
}
#endif

/* ================================ 导出实现 ================================ */
uint32_t VMS_CALL vms_abi_version(void) { return VMS_ABI_VERSION; }

const char* VMS_CALL vms_version_string(void)
{
    static char ver[32];
    if (!ver[0]) snprintf(ver, sizeof(ver), "%u.%u.%u", VMS_VER_MAJOR, VMS_VER_MINOR, VMS_VER_PATCH);
    return ver;
}

size_t VMS_CALL vms_struct_size(int32_t kind)
{
    switch (kind) {
    case VMS_STRUCT_ABI_INFO: return sizeof(vms_abi_info);
    case VMS_STRUCT_STATS:    return sizeof(vms_stats);
    case VMS_STRUCT_COMPANY:  return sizeof(vms_company);
    case VMS_STRUCT_VEHICLE:  return sizeof(vms_vehicle);
    case VMS_STRUCT_QUERY:    return sizeof(vms_query);
    case VMS_STRUCT_CREDENTIALS: return sizeof(vms_credentials);
    case VMS_STRUCT_SESSION_INFO: return sizeof(vms_session_info);
    case VMS_STRUCT_KEEPER_CFG:  return sizeof(vms_keeper_cfg);
    case VMS_STRUCT_CLIENT_CONF: return sizeof(vms_client_conf);   /* v7 */
    case VMS_STRUCT_ALARM:      return sizeof(vms_alarm);          /* v8 */
    default:                  return 0;
    }
}

int32_t VMS_CALL vms_create(const char* config_json, vms_context** out_ctx)
{
    struct vms_context* ctx;
    uint64_t rs = 0xC0FFEE123456789ULL;
    size_t   i;
    (void)config_json;

    if (!out_ctx) { set_error("out_ctx is null", VMS_ERR_INVALID_ARG); return VMS_ERR_INVALID_ARG; }
    *out_ctx = NULL;

    ctx = (struct vms_context*)calloc(1, sizeof(*ctx));
    if (!ctx) return VMS_ERR_NO_MEMORY;

    ctx->abi_version  = VMS_ABI_VERSION;
    ctx->vehicle_count = VMS_MOCK_TOTAL_VEHICLES;

    ctx->vehicles = (vms_vehicle*)calloc(ctx->vehicle_count, sizeof(vms_vehicle));
    ctx->vehicle_company = (uint32_t*)calloc(ctx->vehicle_count, sizeof(uint32_t));
    if (!ctx->vehicles || !ctx->vehicle_company) {
        free(ctx->vehicles); free(ctx->vehicle_company); free(ctx);
        return VMS_ERR_NO_MEMORY;
    }

    /* 组织机构 */
    ctx->company_count = sizeof(k_company_seed) / sizeof(k_company_seed[0]);
    if (ctx->company_count > VMS_MAX_COMPANY) ctx->company_count = VMS_MAX_COMPANY;
    for (i = 0; i < ctx->company_count; ++i) {
        const seed_company* s = &k_company_seed[i];
        ctx->companies[i].id = s->id;
        ctx->companies[i].parent_id = s->parent;
        ctx->companies[i].online = s->online;
        ctx->companies[i].count = s->count;
        snprintf(ctx->companies[i].name, sizeof(ctx->companies[i].name), "%s", s->name);
        /* v5：Mock 也填字符串主键（d_org_info.org_id），让按 org_id 过滤在 Mock 下同样可用。
           Mock 的 org_id 就取 UI 序号的十进制，与服务端桩数据的编码规则一致。 */
        snprintf(ctx->companies[i].org_id, sizeof(ctx->companies[i].org_id), "%u", s->id);
    }
    for (i = 0; i < ctx->company_count; ++i) {
        size_t k;
        uint32_t child = 0;
        for (k = 0; k < ctx->company_count; ++k)
            if (ctx->companies[k].parent_id == ctx->companies[i].id) ++child;
        ctx->companies[i].child_count = child;
    }

    for (i = 0; i < ctx->vehicle_count; ++i)
        seed_vehicle(&ctx->vehicles[i], (uint32_t)i, &rs);

    build_company_assignment(ctx);

    ctx->stats.total           = VMS_MOCK_TOTAL_VEHICLES;
    ctx->stats.online          = VMS_MOCK_TOTAL_ONLINE;
    ctx->stats.offline         = VMS_MOCK_TOTAL_OFFLINE;
    ctx->stats.excluded        = 0;
    ctx->stats.alarm_unhandled = VMS_MOCK_ALARM_UNHANDLED;
    ctx->stats.online_rate     = (float)VMS_MOCK_TOTAL_ONLINE * 100.0f / (float)VMS_MOCK_TOTAL_VEHICLES;

    /* v7：默认开启自动会话治理；仅配置显式 auto_start=0 时关闭 */
    ctx->keeper_auto_start = 1;

#ifdef _WIN32
    InitializeCriticalSection(&ctx->lock);
    ctx->push_stop = 0;
#endif

    *out_ctx = ctx;
    return VMS_OK;
}

void VMS_CALL vms_destroy(vms_context* ctx)
{
    if (!ctx) return;
#ifdef _WIN32
    vms_unsubscribe(ctx);
    DeleteCriticalSection(&ctx->lock);
#endif
    vms_session_close(ctx);          /* M1：真实会话（含 Token 清零） */
    free(ctx->vehicles);
    free(ctx->vehicle_company);
    free(ctx);
}

int32_t VMS_CALL vms_connect(vms_context* ctx, const char* endpoint)
{
    if (!ctx) return VMS_ERR_INVALID_ARG;
    /* 真实实现里此处做 TCP/HTTP 握手；mock 直接置位 */
    (void)endpoint;
    ctx->connected = 1;
    return VMS_OK;
}

int32_t VMS_CALL vms_disconnect(vms_context* ctx)
{
    if (!ctx) return VMS_ERR_INVALID_ARG;
    vms_unsubscribe(ctx);
    vms_session_close(ctx);          /* M1：断开即释放会话与 Token */
    ctx->connected = 0;
    return VMS_OK;
}

int32_t VMS_CALL vms_is_connected(const vms_context* ctx)
{
    return (ctx && ctx->connected) ? 1 : 0;
}

/* ======================= M1：真实登录闭环（qc_* 门面） ======================= */

static uint8_t* vms_read_file(const char* path, size_t* out_len)
{
    FILE*    f;
    uint8_t* buf;
    long     sz;

    if (!path || !out_len) return NULL;
    *out_len = 0;
    f = fopen(path, "rb");
    if (!f) return NULL;
    if (fseek(f, 0, SEEK_END) != 0 || (sz = ftell(f)) < 0) { fclose(f); return NULL; }
    rewind(f);
    buf = (uint8_t*)malloc((size_t)sz + 1u);
    if (!buf) { fclose(f); return NULL; }
    if (fread(buf, 1, (size_t)sz, f) != (size_t)sz) { free(buf); fclose(f); return NULL; }
    fclose(f);
    *out_len = (size_t)sz;
    return buf;
}

static int vms_hexval(char c)
{
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

/* hex -> 字节；返回字节数，失败 -1 */
static int vms_from_hex(const char* hex, uint8_t* out, size_t cap)
{
    size_t i, n;
    if (!hex || !out) return -1;
    n = strlen(hex) / 2u;
    if (n == 0u || n > cap || (strlen(hex) % 2u) != 0u) return -1;
    for (i = 0u; i < n; i++)
    {
        int hi = vms_hexval(hex[2u * i]);
        int lo = vms_hexval(hex[2u * i + 1]);
        if (hi < 0 || lo < 0) return -1;
        out[i] = (uint8_t)((hi << 4) | lo);
    }
    return (int)n;
}

/* "ip:port" -> host + port */
static int vms_split_ep(const char* s, char* host, size_t cap, int* port)
{
    const char* p;
    if (!s || !host || !port || !(p = strrchr(s, ':')) || p == s) return -1;
    if ((size_t)(p - s) >= cap) return -1;
    memcpy(host, s, (size_t)(p - s));
    host[p - s] = '\0';
    *port = atoi(p + 1);
    return (*port > 0) ? 0 : -1;
}

/* ---------------------- M5：推送连接装卸（内部辅助） ---------------------- */

/* 预启动暂存清空（释放各批键副本；幂等） */
static void vms_push_pending_clear(struct vms_context* ctx)
{
    size_t i;
    if (!ctx) return;
    for (i = 0; i < ctx->push_pending_n; ++i)
        free(ctx->push_pending[i].ids);
    memset(ctx->push_pending, 0, sizeof(ctx->push_pending));
    ctx->push_pending_n = 0u;
}

/* 把暂存的 delta 按**调用顺序**灌入推送对象（每 256 键一个分片指针数组，栈上）。
   必须在 qc_push_start 成功之后调用：此时已连接，灌入即发给服务端；
   即使连接尚未就绪，qc_push_sub_delta 也只会改本地集合，由重连重放兜底。 */
static void vms_push_pending_flush(struct vms_context* ctx)
{
    size_t i;

    if (!ctx || !ctx->push) return;
    for (i = 0; i < ctx->push_pending_n; ++i)
    {
        vms_push_pending_t* b = &ctx->push_pending[i];
        uint32_t off = 0u;
        while (off < b->n)
        {
            const char* ptrs[VMS_PUSH_PENDING_FLUSH];
            uint32_t   cnt = (b->n - off > VMS_PUSH_PENDING_FLUSH)
                             ? (uint32_t)VMS_PUSH_PENDING_FLUSH : (b->n - off);
            uint32_t   k;
            for (k = 0; k < cnt; ++k)
                ptrs[k] = b->ids[off + k];
            (void)qc_push_sub_delta(ctx->push, b->op, ptrs, cnt);
            off += cnt;
        }
    }
    vms_push_pending_clear(ctx);
}

/* 停并销毁推送对象 + 清暂存（幂等）。命令会话关闭/销毁时调用：
   推送连接持有自己的一次登录 Token，命令会话都没了，它没有存在意义。 */
static void vms_push_teardown(struct vms_context* ctx)
{
    if (!ctx) return;
    if (ctx->push)
    {
        qc_push_destroy(ctx->push);     /* 内部先停接收线程再释放，顺序不能反 */
        ctx->push = NULL;
    }
    vms_push_pending_clear(ctx);
    ctx->push_started = 0;
    ctx->push_real_on = 0;
    ctx->push_otp[0]  = '\0';
    ctx->push_host[0] = '\0';
    ctx->push_knock[0] = '\0';
    ctx->push_port    = 0u;
}

/* 关闭并释放真实会话（幂等）；Token 与 SPA 密钥立即清零。
   M4：先停 keeper 线程 —— 否则心跳线程会继续摸这条正在销毁的连接。
   M5：推送长连接随命令会话一并拆除（它持有独立 Token，会话没了它也没意义）。 */
static void vms_session_close(struct vms_context* ctx)
{
    if (!ctx) return;
    vms_push_teardown(ctx);
    if (ctx->sess)
    {
        qc_keeper_stop(ctx->sess);
        qc_session_destroy(ctx->sess);
        ctx->sess = NULL;
    }
    ctx->logged_in  = 0;
    ctx->keeper_on  = 0;
    ctx->connected  = 0;
    ctx->last_hb_rc = 0;
    memset(ctx->token, 0, sizeof(ctx->token));
    memset(ctx->spa_key, 0, sizeof(ctx->spa_key));
    ctx->spa_key_len = 0u;
}

/* ==================== M4：会话治理（心跳 / 重连 / 重登） ==================== */

/* native -> UI 的重登凭据回调适配：pwd_hash 由 UI 提供，内核不碰口令 */
static int vms_on_relogin(void* ud, const uint8_t* salt, size_t salt_len,
                          uint32_t iter, uint8_t pwd_hash_out[32])
{
    struct vms_context* ctx = (struct vms_context*)ud;
    if (!ctx || !ctx->relogin_cb)
        return -1;
    return ctx->relogin_cb(salt, salt_len, iter, pwd_hash_out, ctx->relogin_user);
}

/* keeper 线程 -> UI 的状态回调适配。
   注意：本函数跑在 native 心跳线程上，UI 侧实现必须自行编组到 UI 线程
   （C# 用 DispatcherQueue，GTK 用 g_idle_add），直接碰控件必然崩。 */
static void vms_on_state(void* ud, int state, int rc, const char* msg)
{
    struct vms_context* ctx = (struct vms_context*)ud;
    if (!ctx) return;
    if (state == VMS_SS_ONLINE)
        ctx->last_hb_rc = (rc > 0) ? (uint32_t)rc : 0u;
    if (ctx->session_cb)
        ctx->session_cb((int32_t)state, (int32_t)rc, msg ? msg : "", ctx->session_user);
}

/* 把重连材料（**不含口令**）登记到通信内核 */
static void vms_keeper_fill_reconnect(struct vms_context* ctx)
{
    qc_reconnect_t ri;

    if (!ctx || !ctx->sess) return;
    memset(&ri, 0, sizeof(ri));
    snprintf(ri.host, sizeof(ri.host), "%s", ctx->host);
    ri.port = ctx->port;
    snprintf(ri.user, sizeof(ri.user), "%s", ctx->user);
    snprintf(ri.knock, sizeof(ri.knock), "%s", ctx->knock);
    if (ctx->spa_key_len > 0u && ctx->spa_key_len <= sizeof(ri.spa_key))
    {
        memcpy(ri.spa_key, ctx->spa_key, ctx->spa_key_len);
        ri.spa_key_len = ctx->spa_key_len;
    }
    if (ctx->devid_len > 0u && ctx->devid_len <= sizeof(ri.devid))
    {
        memcpy(ri.devid, ctx->devid, ctx->devid_len);
        ri.devid_len = ctx->devid_len;
    }
    snprintf(ri.cver, sizeof(ri.cver), "vms_core/%d.%d", VMS_VER_MAJOR, VMS_VER_MINOR);
    ri.pbkdf2_iter = ctx->pbkdf2_iter;
    (void)qc_set_reconnect_info(ctx->sess, &ri);
    memset(&ri, 0, sizeof(ri));   /* 含 SPA 密钥，用完即清 */
}

/* 登录成功后启动会话治理；cfg 来自 UI 预设（vms_keeper_start）或全默认 */
static int32_t vms_keeper_boot(struct vms_context* ctx)
{
    qc_keeper_cfg_t kc;
    int             rc;

    if (!ctx || !ctx->sess) return VMS_ERR_NOT_CONNECTED;

    memset(&kc, 0, sizeof(kc));
    kc.hb_interval_sec  = (ctx->keeper_cfg_set && ctx->keeper_cfg.hb_interval_sec)
                          ? ctx->keeper_cfg.hb_interval_sec : 60u;
    kc.backoff_base_sec = (ctx->keeper_cfg_set && ctx->keeper_cfg.backoff_base_sec)
                          ? ctx->keeper_cfg.backoff_base_sec : 1u;
    kc.backoff_max_sec  = (ctx->keeper_cfg_set && ctx->keeper_cfg.backoff_max_sec)
                          ? ctx->keeper_cfg.backoff_max_sec : 30u;
    kc.max_retry        = (ctx->keeper_cfg_set) ? ctx->keeper_cfg.max_retry : 0u;
    kc.tick_ms          = (ctx->keeper_cfg_set && ctx->keeper_cfg.tick_ms)
                          ? ctx->keeper_cfg.tick_ms : 500u;
    kc.fault            = (ctx->keeper_cfg_set) ? ctx->keeper_cfg.fault : 0u;
    kc.on_relogin       = ctx->relogin_cb ? vms_on_relogin : NULL;
    kc.relogin_ud       = ctx;
    kc.on_state         = ctx->session_cb ? vms_on_state : NULL;
    kc.state_ud         = ctx;

    rc = qc_keeper_start(ctx->sess, &kc);
    if (rc != 0)
    {
        /* 线程创建失败只是"失去自动治理"，门面仍可用 —— 降级但不致命，
           故不写 g_last_error（否则一次成功的登录会带着一条错误串） */
        if (ctx->log_cb)
            ctx->log_cb(2, "会话治理线程启动失败，已降级为无自动心跳/重连", ctx->log_user);
        return (rc == -2) ? VMS_ERR_INTERNAL : VMS_ERR_NOT_CONNECTED;
    }

    ctx->keeper_on = 1;
    return VMS_OK;
}

int32_t VMS_CALL vms_login(vms_context* ctx, const vms_credentials* cred)
{
    uint8_t* pub = NULL;
    size_t   pub_len = 0u;
    uint8_t  devid[32];
    size_t   devid_len = 0u;
    uint8_t  salt[64];
    size_t   salt_len = 0u;
    uint8_t  pwd_hash[32];
    uint32_t iter;
    int      rc;

    if (!ctx || !cred) return VMS_ERR_INVALID_ARG;
    if (!cred->host[0] || cred->port == 0 || !cred->user[0] || !cred->pubkey_path[0])
    {
        set_error("凭据不完整：host/port/user/pubkey_path 必填", VMS_ERR_INVALID_ARG);
        return VMS_ERR_INVALID_ARG;
    }

    /* 已登录则先关闭旧会话（一连接 = 一会话，不复用） */
    vms_session_close(ctx);

    /* 设备指纹：缺省用内置固定值（真实部署应取硬件指纹并妥善保管） */
    if (cred->devid_hex[0])
    {
        int n = vms_from_hex(cred->devid_hex, devid, sizeof(devid));
        if (n <= 0) { set_error("devid_hex 非法", VMS_ERR_INVALID_ARG); return VMS_ERR_INVALID_ARG; }
        devid_len = (size_t)n;
    }
    else
    {
        memcpy(devid, "QV_WIN_0001", 11);
        devid_len = 11u;
    }
    iter = cred->pbkdf2_iter ? cred->pbkdf2_iter : Q_PBKDF2_ITER_DEFAULT;

    /* M4：留存设备指纹，供断线自动重连时重新登录（口令**不**留存） */
    memcpy(ctx->devid, devid, devid_len);
    ctx->devid_len = devid_len;

    /* 服务端静态公钥：握手时校验服务端身份，抗中间人 —— 必须内置/随客户端分发 */
    pub = vms_read_file(cred->pubkey_path, &pub_len);
    if (!pub || pub_len == 0u)
    {
        free(pub);
        set_error("读取服务端 SM2 公钥失败", VMS_ERR_INVALID_ARG);
        return VMS_ERR_INVALID_ARG;
    }

    ctx->sess = qc_session_create(pub, pub_len, 1u, 1u);
    free(pub);
    if (!ctx->sess)
    {
        set_error("qc_session_create 失败（公钥非法或内存不足）", VMS_ERR_INTERNAL);
        return VMS_ERR_INTERNAL;
    }

    /* SPA 敲门（可选）：未部署 knockd 时跳过 */
    if (cred->knock[0])
    {
        char        khost[VMS_HOST_MAX];
        int         kport = 0;
        const char* keyp  = cred->spa_key_path[0] ? cred->spa_key_path : NULL;
        uint8_t     key[32];
        size_t      keylen = 0u;
        uint8_t     uid[32];
        size_t      ulen;

        if (vms_split_ep(cred->knock, khost, sizeof(khost), &kport) != 0 || !keyp)
        {
            set_error("knock 参数非法（需 ip:port 且给出 spa_key_path）", VMS_ERR_INVALID_ARG);
            vms_session_close(ctx);
            return VMS_ERR_INVALID_ARG;
        }
        {
            uint8_t* kb = vms_read_file(keyp, &keylen);
            if (!kb || keylen == 0u || keylen > sizeof(key))
            {
                free(kb);
                set_error("SPA 密钥读取失败（需 16 字节）", VMS_ERR_INVALID_ARG);
                vms_session_close(ctx);
                return VMS_ERR_INVALID_ARG;
            }
            memcpy(key, kb, keylen);
            memset(kb, 0, keylen);
            free(kb);
            /* M4：留存 SPA 密钥，断线重建时要重新敲门（放行条目有 TTL，过期就连不上） */
            memcpy(ctx->spa_key, key, keylen);
            ctx->spa_key_len = keylen;
        }
        memset(uid, 0, sizeof(uid));
        ulen = strlen(cred->user);
        if (ulen > sizeof(uid)) ulen = sizeof(uid);
        memcpy(uid, cred->user, ulen);

        rc = qc_knock(khost, kport, key, keylen, 0, uid,
                      cred->port, 300);
        memset(key, 0, sizeof(key));
        if (rc != 0)
        {
            set_error("SPA 敲门发送失败", VMS_ERR_NOT_CONNECTED);
            vms_session_close(ctx);
            return VMS_ERR_NOT_CONNECTED;
        }
    }

    rc = qc_connect(ctx->sess, cred->host, (int)cred->port);
    if (rc != 0)
    {
        set_error("TCP 连接或 SM2 握手失败（未敲门 / 端口不通 / 公钥不匹配？）", VMS_ERR_NOT_CONNECTED);
        vms_session_close(ctx);
        return VMS_ERR_NOT_CONNECTED;
    }

    rc = qc_hello(ctx->sess);
    if (rc != 0)
    {
        set_error("HELLO 失败", VMS_ERR_NOT_CONNECTED);
        vms_session_close(ctx);
        return (rc > 0) ? rc : VMS_ERR_NOT_CONNECTED;
    }

    memset(salt, 0, sizeof(salt));
    rc = qc_fetch_salt(ctx->sess, cred->user, salt, sizeof(salt), &salt_len);
    if (rc != 0 || salt_len == 0u)
    {
        set_error("拉取账号 salt 失败", VMS_ERR_NOT_CONNECTED);
        vms_session_close(ctx);
        return (rc > 0) ? rc : VMS_ERR_NOT_CONNECTED;
    }

    /* 本地派生：口令**不出进程**，外发的只是 32B 派生值 */
    rc = qc_pbkdf2_sm3((const uint8_t*)cred->password, strlen(cred->password),
                       salt, salt_len, iter, pwd_hash);
    if (rc != 0)
    {
        set_error("PBKDF2-SM3 派生失败", VMS_ERR_INTERNAL);
        vms_session_close(ctx);
        return VMS_ERR_INTERNAL;
    }

    rc = qc_login(ctx->sess, cred->user, pwd_hash,
                  cred->otp[0] ? cred->otp : "000000",
                  devid, devid_len, "vms_core/1.1", ctx->token);
    memset(pwd_hash, 0, sizeof(pwd_hash));   /* 派生值不滞留 */
    memset(salt, 0, sizeof(salt));
    if (rc != 0)
    {
        if (rc > 0)
            snprintf(g_last_error, sizeof(g_last_error), "登录被拒绝：结果码 %d", rc);
        else
            set_error("登录失败：连接中断", VMS_ERR_NOT_CONNECTED);
        vms_session_close(ctx);
        return (rc > 0) ? rc : VMS_ERR_NOT_CONNECTED;
    }

    ctx->logged_in = 1;
    ctx->connected = 1;
    /* 保存重连所需的最小信息（**不含口令**） */
    snprintf(ctx->host, sizeof(ctx->host), "%s", cred->host);
    ctx->port = cred->port;
    snprintf(ctx->user, sizeof(ctx->user), "%s", cred->user);
    snprintf(ctx->pubkey_path, sizeof(ctx->pubkey_path), "%s", cred->pubkey_path);
    snprintf(ctx->knock, sizeof(ctx->knock), "%s", cred->knock);
    snprintf(ctx->spa_key_path, sizeof(ctx->spa_key_path), "%s", cred->spa_key_path);
    ctx->pbkdf2_iter = iter;
    g_last_error[0] = '\0';

    /* M4：登记重连材料（不含口令）+ 启动会话治理（心跳 / 退避重连 / Token 失效重登）。
       治理线程启动失败不影响登录结果，只是失去自动保活 —— 已由内部记录日志。 */
    vms_keeper_fill_reconnect(ctx);
    /* 配置可显式关闭自动治理（keeper.auto_start=0）：多连接场景（定位/视频各一条）里
       UI 可能想自己决定何时起 keeper，而不是每次 login 都无条件起一条。 */
    if (ctx->keeper_auto_start)
        (void)vms_keeper_boot(ctx);
    return VMS_OK;
}

int32_t VMS_CALL vms_logout(vms_context* ctx)
{
    int rc;

    if (!ctx) return VMS_ERR_INVALID_ARG;
    if (!ctx->sess) { ctx->logged_in = 0; return VMS_OK; }

    rc = qc_logout(ctx->sess);
    vms_session_close(ctx);
    ctx->connected = 0;
    return (rc <= 0) ? VMS_OK : rc;
}

int32_t VMS_CALL vms_heartbeat(vms_context* ctx)
{
    if (!ctx || !ctx->sess) return VMS_ERR_NOT_CONNECTED;

    /* M4：keeper 已接管心跳时，本函数只汇报最近状态 ——
       再发一次心跳会和 keeper 抢 gate，且 UI 拿到的也不是它自己触发的那次结果。 */
    if (ctx->keeper_on)
    {
        qc_keeper_stat_t st;
        if (qc_keeper_state(ctx->sess, &st) != 0)
            return VMS_ERR_INTERNAL;
        if (st.state == QC_STATE_ONLINE)     return VMS_OK;
        if (st.state == QC_STATE_OFFLINE)    return VMS_ERR_NOT_CONNECTED;
        return (int32_t)ctx->last_hb_rc;     /* 重连/重登进行中：汇报最近的结果码 */
    }

    {
        int rc;
        qc_keeper_lock(ctx->sess);
        rc = qc_heartbeat(ctx->sess);
        qc_keeper_unlock(ctx->sess);
        if (rc < 0) return VMS_ERR_NOT_CONNECTED;
        ctx->last_hb_rc = (uint32_t)rc;
        return rc;
    }
}

/* ---------------------- M4：会话治理对外函数实现 ---------------------- */

int32_t VMS_CALL vms_keeper_start(vms_context* ctx, const vms_keeper_cfg* cfg)
{
    if (!ctx) return VMS_ERR_INVALID_ARG;

    /* 允许在 login 之前预设参数：记下来，登录成功后按此启动 */
    if (cfg)
    {
        memset(&ctx->keeper_cfg, 0, sizeof(ctx->keeper_cfg));
        memcpy(&ctx->keeper_cfg, cfg, sizeof(ctx->keeper_cfg));
        ctx->keeper_cfg_set = 1;
    }

    if (!ctx->sess || !ctx->logged_in)
        return VMS_OK;                  /* 尚未登录：参数已记下，登录后自动生效 */

    return vms_keeper_boot(ctx);
}

int32_t VMS_CALL vms_keeper_stop(vms_context* ctx)
{
    if (!ctx) return VMS_ERR_INVALID_ARG;
    if (!ctx->sess) return VMS_OK;
    qc_keeper_stop(ctx->sess);
    ctx->keeper_on = 0;
    return VMS_OK;
}

int32_t VMS_CALL vms_keeper_wake(vms_context* ctx)
{
    if (!ctx || !ctx->sess) return VMS_ERR_NOT_CONNECTED;
    return (qc_keeper_wake(ctx->sess) == 0) ? VMS_OK : VMS_ERR_NOT_CONNECTED;
}

int32_t VMS_CALL vms_get_session_info(vms_context* ctx, vms_session_info* out_info)
{
    qc_keeper_stat_t st;

    if (!ctx || !out_info) return VMS_ERR_INVALID_ARG;
    memset(out_info, 0, sizeof(*out_info));

    /* M5：推送面状态。放在 sess 判断之前 —— 推送是独立连接，
       命令会话未建时它也可能在跑（各自独立登录）。 */
    out_info->push_connected = (ctx->push && ctx->push_started)
                               ? (uint32_t)qc_push_connected(ctx->push) : 0u;
    out_info->push_subs      = ctx->push ? qc_push_sub_count(ctx->push) : 0u;

    if (!ctx->sess)
    {
        out_info->state = VMS_SS_IDLE;
        return VMS_OK;
    }
    if (qc_keeper_state(ctx->sess, &st) != 0)
        return VMS_ERR_INTERNAL;

    out_info->state         = (int32_t)st.state;
    out_info->attempts      = st.attempts;
    out_info->hb_sent       = st.hb_sent;
    out_info->hb_failed     = st.hb_failed;
    out_info->reconnects    = st.reconnects;
    out_info->relogins      = st.relogins;
    out_info->last_ok_ms    = st.last_ok_ms;
    out_info->next_hb_ms    = st.next_hb_ms;
    out_info->next_retry_ms = st.next_retry_ms;
    snprintf(out_info->detail, sizeof(out_info->detail), "%s", st.detail);
    return VMS_OK;
}

int32_t VMS_CALL vms_set_session_callback(vms_context* ctx, vms_session_cb cb, void* user_data)
{
    if (!ctx) return VMS_ERR_INVALID_ARG;
    ctx->session_cb   = cb;
    ctx->session_user = user_data;
    return VMS_OK;
}

int32_t VMS_CALL vms_set_relogin_callback(vms_context* ctx, vms_relogin_cb cb, void* user_data)
{
    if (!ctx) return VMS_ERR_INVALID_ARG;
    ctx->relogin_cb   = cb;
    ctx->relogin_user = user_data;
    return VMS_OK;
}

int32_t VMS_CALL vms_lock(vms_context* ctx)
{
    if (!ctx || !ctx->sess) return VMS_ERR_NOT_CONNECTED;
    return (qc_keeper_lock(ctx->sess) == 0) ? VMS_OK : VMS_ERR_INTERNAL;
}

int32_t VMS_CALL vms_unlock(vms_context* ctx)
{
    if (!ctx || !ctx->sess) return VMS_ERR_NOT_CONNECTED;
    return (qc_keeper_unlock(ctx->sess) == 0) ? VMS_OK : VMS_ERR_INTERNAL;
}

int32_t VMS_CALL vms_derive_pwd_hash(const char* password, const uint8_t* salt, size_t salt_len,
                                     uint32_t iter, uint8_t out_hash[32])
{
    if (!password || !salt || salt_len == 0u || !out_hash) return VMS_ERR_INVALID_ARG;
    if (qc_pbkdf2_sm3((const uint8_t*)password, strlen(password),
                      salt, salt_len,
                      iter ? iter : (uint32_t)Q_PBKDF2_ITER_DEFAULT, out_hash) != 0)
    {
        set_error("PBKDF2-SM3 派生失败", VMS_ERR_INTERNAL);
        return VMS_ERR_INTERNAL;
    }
    return VMS_OK;
}

/* ==================== v7：客户端配置（XML，三端共用） ==================== */

/* 内核结构 -> ABI 结构：逐字段拷贝，不 memcpy 整体。
   两层结构**故意不同**：qc_client_conf_t 是内核内部结构（会随需求演进），
   vms_client_conf 是 ABI 承诺（只能增字段、不能改布局）。
   直接 memcpy 等于把内部结构体的布局变化直接暴露给 C# —— 那正是 ABI 要防的事。 */
static void vms_conf_from_qc(vms_client_conf* d, const qc_client_conf_t* s)
{
    memset(d, 0, sizeof(*d));

    snprintf(d->host, sizeof(d->host), "%s", s->server.host);
    d->port = s->server.port;
    snprintf(d->pubkey_path, sizeof(d->pubkey_path), "%s", s->server.pubkey_path);

    snprintf(d->user, sizeof(d->user), "%s", s->auth.user);
    snprintf(d->password, sizeof(d->password), "%s", s->auth.password);
    snprintf(d->otp, sizeof(d->otp), "%s", s->auth.otp);
    snprintf(d->devid_hex, sizeof(d->devid_hex), "%s", s->auth.devid_hex);
    d->pbkdf2_iter = s->auth.pbkdf2_iter;

    snprintf(d->knock, sizeof(d->knock), "%s", s->knock.endpoint);
    snprintf(d->spa_key_path, sizeof(d->spa_key_path), "%s", s->knock.spa_key_path);

    d->heartbeat_ms    = s->keeper.heartbeat_ms;
    d->backoff_base_ms = s->keeper.backoff_base_ms;
    d->backoff_max_ms  = s->keeper.backoff_max_ms;
    d->max_retry       = s->keeper.max_retry;
    d->auto_start      = s->keeper.auto_start;

    d->connect_timeout_ms = s->app.connect_timeout_ms;
    snprintf(d->client_version, sizeof(d->client_version), "%s", s->app.client_version);
    snprintf(d->log_level, sizeof(d->log_level), "%s", s->app.log_level);
    snprintf(d->source_path, sizeof(d->source_path), "%s", s->source_path);
    d->flags = s->flags;

    /* v8（M5）：推送段寻址。原样透传（空/0 = 回退语义由使用方解释） */
    snprintf(d->push_host, sizeof(d->push_host), "%s", s->push.host);
    snprintf(d->push_knock, sizeof(d->push_knock), "%s", s->push.knock);
    d->push_port = s->push.port;
}

int32_t VMS_CALL vms_load_config(const char* path, vms_client_conf* out_conf)
{
    qc_client_conf_t k;
    int rc;

    if (!out_conf) return VMS_ERR_INVALID_ARG;

    rc = qc_conf_load(path, &k);
    if (rc != 0)
    {
        /* 区分两类失败：路径问题 vs 内容问题。混在一起报，运维会先怀疑 XML 写错了。 */
        if (rc == -2)
        {
            set_error("配置文件不存在（传路径或设 VMS_CLIENT_CONF；"
                      "默认路径见 vms_config_default_path）", VMS_ERR_NOT_FOUND);
            return VMS_ERR_NOT_FOUND;
        }
        set_error("XML 解析失败", VMS_ERR_INTERNAL);
        return VMS_ERR_INTERNAL;
    }

    vms_conf_from_qc(out_conf, &k);
    /* 内核侧的口令副本必须就地销毁：ABI 结构体已有一份，
       两份长期驻留内存等于把泄露面翻倍。 */
    qc_conf_free(&k);
    return VMS_OK;
}

int32_t VMS_CALL vms_config_default_path(char* out_path, size_t cap)
{
    if (!out_path || cap == 0u) return VMS_ERR_INVALID_ARG;
    out_path[0] = '\0';
    if (qc_conf_default_path(out_path, cap) != 0)
    {
        set_error("无法确定默认配置路径", VMS_ERR_INTERNAL);
        return VMS_ERR_INTERNAL;
    }
    return VMS_OK;
}

/* ABI 结构 -> 内核结构：校验规则只存在一份（在 qc_conf_validate 里），
   这里做反向映射而不是重新写一遍判断 —— 否则两处规则迟早分叉。 */
static void vms_conf_to_qc(qc_client_conf_t* d, const vms_client_conf* s)
{
    memset(d, 0, sizeof(*d));
    snprintf(d->server.host, sizeof(d->server.host), "%s", s->host);
    d->server.port = s->port;
    snprintf(d->server.pubkey_path, sizeof(d->server.pubkey_path), "%s", s->pubkey_path);
    snprintf(d->auth.user, sizeof(d->auth.user), "%s", s->user);
    snprintf(d->auth.password, sizeof(d->auth.password), "%s", s->password);
    snprintf(d->auth.otp, sizeof(d->auth.otp), "%s", s->otp);
    snprintf(d->auth.devid_hex, sizeof(d->auth.devid_hex), "%s", s->devid_hex);
    d->auth.pbkdf2_iter = s->pbkdf2_iter;
    snprintf(d->knock.endpoint, sizeof(d->knock.endpoint), "%s", s->knock);
    snprintf(d->knock.spa_key_path, sizeof(d->knock.spa_key_path), "%s", s->spa_key_path);

    /* v8（M5）：推送段（回退语义：空 host -> server.host；port 0 -> server.port；
       空 knock -> knock.endpoint）。这里就地把回退解掉，下游只用"解后的值"。 */
    snprintf(d->push.host, sizeof(d->push.host), "%s",
             s->push_host[0] ? s->push_host : s->host);
    d->push.port = s->push_port ? s->push_port : s->port;
    snprintf(d->push.knock, sizeof(d->push.knock), "%s",
             s->push_knock[0] ? s->push_knock : s->knock);
}

int32_t VMS_CALL vms_config_validate(const vms_client_conf* conf, char* err, size_t err_cap)
{
    qc_client_conf_t k;
    int              rc;

    if (!conf) return VMS_ERR_INVALID_ARG;
    if (err && err_cap > 0u) err[0] = '\0';

    vms_conf_to_qc(&k, conf);
    rc = qc_conf_validate(&k, err, err_cap);
    qc_conf_free(&k);          /* 内含口令副本 */
    if (rc < 0) return VMS_ERR_INVALID_ARG;
    return (int32_t)rc;        /* 0 合法；>0 第一个不合法项编号 */
}

void VMS_CALL vms_config_free(vms_client_conf* conf)
{
    if (!conf) return;
    memset(conf->password, 0, sizeof(conf->password));
    memset(conf->otp, 0, sizeof(conf->otp));
    memset(conf, 0, sizeof(*conf));
}

int32_t VMS_CALL vms_login_with_config(vms_context* ctx, const vms_client_conf* conf)
{
    vms_credentials cred;
    char            err[256];
    int32_t         rc;

    if (!ctx || !conf) return VMS_ERR_INVALID_ARG;

    /* 逐项校验后再登录：缺 pubkey 时直接握手等于"跟谁都能握手"，
       必须在这一步拦下，而不是等中间人出现。 */
    if (!conf->host[0] || conf->port == 0u || !conf->pubkey_path[0])
    {
        set_error("配置不完整：server.host / port / pubkey_path 必填", VMS_ERR_INVALID_ARG);
        return VMS_ERR_INVALID_ARG;
    }
    if (!conf->user[0] || !conf->password[0])
    {
        set_error("配置未含口令：请在登录框输入后调用 vms_login", VMS_ERR_INVALID_ARG);
        return VMS_ERR_INVALID_ARG;
    }
    if (vms_config_validate(conf, err, sizeof(err)) > 0)
    {
        set_error(err[0] ? err : "配置校验未通过", VMS_ERR_INVALID_ARG);
        return VMS_ERR_INVALID_ARG;
    }

    memset(&cred, 0, sizeof(cred));
    snprintf(cred.host, sizeof(cred.host), "%s", conf->host);
    cred.port = conf->port;
    snprintf(cred.user, sizeof(cred.user), "%s", conf->user);
    snprintf(cred.password, sizeof(cred.password), "%s", conf->password);
    snprintf(cred.otp, sizeof(cred.otp), "%s", conf->otp);
    snprintf(cred.devid_hex, sizeof(cred.devid_hex), "%s", conf->devid_hex);
    snprintf(cred.pubkey_path, sizeof(cred.pubkey_path), "%s", conf->pubkey_path);
    snprintf(cred.knock, sizeof(cred.knock), "%s", conf->knock);
    snprintf(cred.spa_key_path, sizeof(cred.spa_key_path), "%s", conf->spa_key_path);
    cred.pbkdf2_iter = conf->pbkdf2_iter;

    /* keeper 参数必须在 login **之前**预设（login 成功后会按它自动起治理线程）。
       配置用毫秒、ABI 的 vms_keeper_cfg 用秒：向上取整且保底 1 秒 ——
       向下取整会把 500ms 变成 0 秒，0 在 boot 里被当成"未设置"而走默认，
       表现为"我配了 500ms，实际 60s"，且没有任何报错。 */
    memset(&ctx->keeper_cfg, 0, sizeof(ctx->keeper_cfg));
    ctx->keeper_cfg.hb_interval_sec  = (conf->heartbeat_ms + 999u) / 1000u;
    ctx->keeper_cfg.backoff_base_sec = (conf->backoff_base_ms + 999u) / 1000u;
    ctx->keeper_cfg.backoff_max_sec  = (conf->backoff_max_ms + 999u) / 1000u;
    if (ctx->keeper_cfg.hb_interval_sec == 0u)  ctx->keeper_cfg.hb_interval_sec = 60u;
    if (ctx->keeper_cfg.backoff_base_sec == 0u) ctx->keeper_cfg.backoff_base_sec = 1u;
    if (ctx->keeper_cfg.backoff_max_sec == 0u)  ctx->keeper_cfg.backoff_max_sec = 30u;
    ctx->keeper_cfg.max_retry = conf->max_retry;
    ctx->keeper_cfg.tick_ms   = 500u;
    ctx->keeper_cfg.fault     = 0u;
    ctx->keeper_cfg_set     = 1;
    ctx->keeper_auto_start  = conf->auto_start ? 1 : 0;

    rc = vms_login(ctx, &cred);
    /* 凭据是栈上副本，用完即清 —— 口令不在 native 留第二份 */
    memset(&cred, 0, sizeof(cred));
    if (rc != VMS_OK) return rc;

    /* v8（M5）：推送寻址存**原始配置值**（空 = 回退命令连接参数，回退解析统一在
       vms_push_addr 做，规则只有一份）。vms_login 里的 session_close 已清掉旧值。 */
    snprintf(ctx->push_host, sizeof(ctx->push_host), "%s", conf->push_host);
    snprintf(ctx->push_knock, sizeof(ctx->push_knock), "%s", conf->push_knock);
    ctx->push_port = conf->push_port;
    return VMS_OK;
}

/* ==================== M2：真实业务查询（BIZ_QUERY + cJSON） ==================== */

/* 业务响应缓冲上限：TLV(RESULT) + TLV(BODY) 中 BODY 为下游 JSON，8KB 对 stats 足够 */
#define VMS_BIZ_RESP_MAX  8192u

/* 在明文响应 TLV 里找指定 tag（返回 val 指针与长度；未找到返回 NULL） */
static const uint8_t* vms_tlv_find(const uint8_t* buf, size_t len, uint16_t tag, uint32_t* out_len)
{
    size_t off = 0u;

    while (off + Q_CODEC_TLV_HDR_LEN <= len)
    {
        uint16_t t = 0u;
        uint32_t vlen = 0u;
        const uint8_t* val = NULL;
        size_t used = 0u;

        if (q_codec_tlv_decode(buf + off, len - off, &t, &val, &vlen, &used) != 0)
            break;
        off += used;
        if (t == tag)
        {
            if (out_len) *out_len = vlen;
            return val;
        }
    }
    return NULL;
}

/* 用下游 JSON 的 data 段刷新 ctx->stats；成功 0，失败 -1（错误信息已 set_error） */
static int vms_stats_from_json(struct vms_context* ctx, const char* json)
{
    cJSON* root = cJSON_Parse(json);
    cJSON* data;
    cJSON* it;

    if (!root) { set_error("业务响应 JSON 解析失败", VMS_ERR_INTERNAL); return -1; }

    /* 下游 result：bizd 通用转发只回"转发成功"，真实业务结果在下游 JSON 里 */
    it = cJSON_GetObjectItem(root, "result");
    if (it && cJSON_IsNumber(it) && (int)it->valuedouble != 0)
    {
        int r = (int)it->valuedouble;
        const char* msg = "";
        cJSON* m = cJSON_GetObjectItem(root, "message");
        if (m && cJSON_IsString(m) && m->valuestring) msg = m->valuestring;
        snprintf(g_last_error, sizeof(g_last_error), "业务查询被拒绝：结果码 %d %s", r, msg);
        cJSON_Delete(root);
        return r > 0 ? r : -1;
    }

    data = cJSON_GetObjectItem(root, "data");
    if (!data || !cJSON_IsObject(data))
    {
        cJSON_Delete(root);
        set_error("业务响应缺少 data 段", VMS_ERR_INTERNAL);
        return -1;
    }

#define VMS_PICK_NUM(field, dst)                                        \
    do {                                                                \
        cJSON* f = cJSON_GetObjectItem(data, (field));                  \
        if (f && cJSON_IsNumber(f)) (dst) = (uint32_t)f->valuedouble;    \
    } while (0)

    VMS_PICK_NUM("total",           ctx->stats.total);
    VMS_PICK_NUM("online",          ctx->stats.online);
    VMS_PICK_NUM("offline",         ctx->stats.offline);
    VMS_PICK_NUM("excluded",        ctx->stats.excluded);
    VMS_PICK_NUM("alarm_unhandled", ctx->stats.alarm_unhandled);
#undef VMS_PICK_NUM

    it = cJSON_GetObjectItem(data, "online_rate");
    if (it && cJSON_IsNumber(it))
        ctx->stats.online_rate = (float)it->valuedouble;
    else if (ctx->stats.total > 0u)
        ctx->stats.online_rate = (float)ctx->stats.online * 100.0f / (float)ctx->stats.total;

    cJSON_Delete(root);
    return 0;
}

/* 拉一次真实统计；成功 0；>0 服务端结果码；<0 本地错误 */
static int32_t vms_fetch_stats(struct vms_context* ctx)
{
    uint8_t  resp[VMS_BIZ_RESP_MAX];
    size_t   rlen = 0u;
    uint32_t blen = 0u;
    const uint8_t* body;
    char     json[VMS_BIZ_RESP_MAX];
    int      rc;

    rc = qc_biz_query(ctx->sess, "stats", NULL, 0u, 0u, resp, sizeof(resp), &rlen);
    if (rc < 0)
    {
        set_error("业务查询失败：连接中断", VMS_ERR_NOT_CONNECTED);
        return VMS_ERR_NOT_CONNECTED;
    }
    if (rc > 0)
    {
        snprintf(g_last_error, sizeof(g_last_error), "业务查询被拒绝：结果码 %d", rc);
        return (int32_t)rc;
    }

    body = vms_tlv_find(resp, rlen, Q_IPC_T_BODY, &blen);
    if (!body || blen == 0u)
    {
        set_error("业务响应缺少 BODY", VMS_ERR_INTERNAL);
        return VMS_ERR_INTERNAL;
    }
    if ((size_t)blen >= sizeof(json))
    {
        set_error("业务响应过长", VMS_ERR_BUFFER_SMALL);
        return VMS_ERR_BUFFER_SMALL;
    }
    memcpy(json, body, blen);
    json[blen] = '\0';

    rc = vms_stats_from_json(ctx, json);
    if (rc < 0)
        return VMS_ERR_INTERNAL;
    return (int32_t)rc;   /* 0 或下游结果码 */
}

/* ==================== M3：业务列表（companies / vehicles + cJSON） ====================
 *
 * 与 M2 的 stats 同一套约定：
 *   - 已登录：走 qc_biz_query -> 下游 JSON（data 域字段 = 库表列名的 camelCase）；
 *   - 失败**不**回退 Mock（宁可让 UI 报错，也不能给运维看假数字）；
 *   - 未登录：仍走内置 Mock，保证无后端时 UI 可跑。
 *
 * 字段映射见《biz微服务接口约定.md》，这里只做"列名 -> 结构体字段"的搬运，
 * 不做任何业务聚合（聚合是下游微服务的事）。
 */

/* 单帧 BIZ 响应上限：TLV val 上限 Q_IPC_TLV_MAX(4MiB) + RESULT/TOKEN 余量 */
#define VMS_BIZ_BUF_MAX   VMS_BIZ_RESP_CAP

/* 一次业务响应 JSON 的打开结果：root 持有所有权，data/items 是借用指针 */
typedef struct
{
    cJSON *root;
    cJSON *data;
    cJSON *items;
} vms_json_t;

static void vms_json_close(vms_json_t *j)
{
    if (!j) return;
    if (j->root) cJSON_Delete(j->root);
    j->root = NULL; j->data = NULL; j->items = NULL;
}

/* 打开下游响应：0=成功；>0=下游结果码；<0=本地解析错误（错误串已 set_error） */
static int vms_json_open(const char *json, vms_json_t *j)
{
    cJSON *root, *r, *data;

    memset(j, 0, sizeof(*j));
    root = cJSON_Parse(json);
    if (!root) { set_error("业务响应 JSON 解析失败", VMS_ERR_INTERNAL); return -1; }
    j->root = root;

    /* 下游 result：bizd 通用转发只回"转发成功"，真实业务结果在下游 JSON 里 */
    r = cJSON_GetObjectItem(root, "result");
    if (r && cJSON_IsNumber(r) && (int)r->valuedouble != 0)
    {
        int rc = (int)r->valuedouble;
        const char *msg = "";
        cJSON *m = cJSON_GetObjectItem(root, "message");
        if (m && cJSON_IsString(m) && m->valuestring) msg = m->valuestring;
        snprintf(g_last_error, sizeof(g_last_error), "业务查询被拒绝：结果码 %d %s", rc, msg);
        return rc > 0 ? rc : -1;
    }

    data = cJSON_GetObjectItem(root, "data");
    if (!data || !cJSON_IsObject(data))
    {
        set_error("业务响应缺少 data 段", VMS_ERR_INTERNAL);
        return -1;
    }
    j->data  = data;
    j->items = cJSON_GetObjectItem(data, "items");
    return 0;
}

static const char *js_str(const cJSON *o, const char *k)
{
    cJSON *v = o ? cJSON_GetObjectItem(o, k) : NULL;
    return (v && cJSON_IsString(v) && v->valuestring) ? v->valuestring : NULL;
}

static double js_num(const cJSON *o, const char *k, double def)
{
    cJSON *v = o ? cJSON_GetObjectItem(o, k) : NULL;
    return (v && cJSON_IsNumber(v)) ? v->valuedouble : def;
}

static void copy_str(char *dst, size_t cap, const char *src)
{
    if (!src) { dst[0] = '\0'; return; }
    snprintf(dst, cap, "%s", src);
}

/* 字符串主键 -> uint32 UI 序号：纯数字串直接转；非数字（UUID / "车牌+颜色"）用 fallback 行号。
   注：真实系统若主键不是数字，UI 勾选应改用字符串主键（vms_vehicle.vehicle_id）。 */
static uint32_t key_id(const char *key, uint32_t fallback)
{
    const char *p;
    uint32_t    v = 0u;

    if (!key || !key[0]) return fallback;
    for (p = key; *p; p++)
    {
        if (*p < '0' || *p > '9') return fallback;
        v = v * 10u + (uint32_t)(*p - '0');
    }
    return v;
}

/* company_id(uint32 序号) -> 库表字符串 org_id（用于向后台发过滤条件） */
static const char *org_id_of(const struct vms_context *ctx, uint32_t company_id)
{
    size_t i;
    for (i = 0; i < ctx->company_count; ++i)
        if (ctx->companies[i].id == company_id)
            return ctx->companies[i].org_id;
    return NULL;
}

/* 反查：库表字符串 org_id -> uint32 序号（v5：vms_query.org_id 落地用）。
   查不到返回 0 —— 调用方按"不属于任何已加载组织"处理。 */
static uint32_t company_id_of_org(const struct vms_context *ctx, const char *org_id)
{
    size_t i;
    if (!org_id || !org_id[0]) return 0u;
    for (i = 0; i < ctx->company_count; ++i)
        if (strcmp(ctx->companies[i].org_id, org_id) == 0)
            return ctx->companies[i].id;
    return 0u;
}

/* 发一次 BIZ_QUERY 并取回下游 JSON 原文（malloc，调用方 free）；
   失败返回 NULL，*out_rc 为本地错误码（<0）或服务端结果码（>0） */
static char *vms_biz_call(struct vms_context *ctx, const char *biz_type,
                          const char *param_json, uint32_t offset, uint32_t limit,
                          int32_t *out_rc)
{
    uint8_t      *resp;
    size_t        rlen = 0u;
    uint32_t      blen = 0u;
    const uint8_t *body;
    char         *json;
    int           rc;

    *out_rc = VMS_OK;
    resp = (uint8_t *)malloc(VMS_BIZ_BUF_MAX);
    if (!resp) { set_error("内存不足", VMS_ERR_NO_MEMORY); *out_rc = VMS_ERR_NO_MEMORY; return NULL; }

    /*
     * M4：整次请求-响应都在 gate 内完成 ——
     *   1) 与心跳线程互斥，保证 lockstep 不被并发插入破坏；
     *   2) 结果码 3（Token 失效）时能在**同一段互斥区**里同步重新登录并原样重试一次，
     *      调用方感知不到"Token 过期"这回事（这对运维体验是关键：不该让人手动重登）。
     */
    qc_keeper_lock(ctx->sess);
    rc = qc_biz_query(ctx->sess, biz_type, param_json, offset, limit,
                      resp, VMS_BIZ_BUF_MAX, &rlen);
    if (rc == (int)Q_IPC_R_UNAUTHORIZED)
    {
        int r2 = qc_keeper_note_result(ctx->sess, rc);
        if (r2 == 0)
            rc = qc_biz_query(ctx->sess, biz_type, param_json, offset, limit,
                              resp, VMS_BIZ_BUF_MAX, &rlen);   /* 重登成功：重试一次 */
        else
            rc = (r2 > 0) ? r2 : -1;                            /* 重登失败：如实上报 */
    }
    qc_keeper_unlock(ctx->sess);

    if (rc < 0)
    {
        free(resp);
        set_error("业务查询失败：连接中断", VMS_ERR_NOT_CONNECTED);
        *out_rc = VMS_ERR_NOT_CONNECTED;
        return NULL;
    }
    if (rc > 0)
    {
        free(resp);
        snprintf(g_last_error, sizeof(g_last_error), "业务查询被拒绝：结果码 %d", rc);
        *out_rc = (int32_t)rc;
        return NULL;
    }

    body = vms_tlv_find(resp, rlen, Q_IPC_T_BODY, &blen);
    if (!body || blen == 0u)
    {
        free(resp);
        set_error("业务响应缺少 BODY", VMS_ERR_INTERNAL);
        *out_rc = VMS_ERR_INTERNAL;
        return NULL;
    }
    json = (char *)malloc((size_t)blen + 1u);
    if (!json) { free(resp); set_error("内存不足", VMS_ERR_NO_MEMORY); *out_rc = VMS_ERR_NO_MEMORY; return NULL; }
    memcpy(json, body, blen);
    json[blen] = '\0';
    free(resp);
    return json;
}

/* 拉全量组织机构（不分页：组织树要一次建好）并刷新 ctx->companies */
static int32_t vms_fetch_companies(struct vms_context *ctx)
{
    char      *json;
    int32_t    rc = VMS_OK;
    int        r;
    vms_json_t j;
    size_t     i, n;

    json = vms_biz_call(ctx, "companies", NULL, 0u, 0u, &rc);
    if (!json) return rc;
    r = vms_json_open(json, &j);
    free(json);
    if (r != 0)
    {
        vms_json_close(&j);
        return (r > 0) ? (int32_t)r : VMS_ERR_INTERNAL;
    }
    if (!j.items || !cJSON_IsArray(j.items))
    {
        vms_json_close(&j);
        set_error("companies 响应缺少 items 数组", VMS_ERR_INTERNAL);
        return VMS_ERR_INTERNAL;
    }

    n = (size_t)cJSON_GetArraySize(j.items);
    if (n > VMS_MAX_COMPANY) n = VMS_MAX_COMPANY;

    memset(ctx->companies, 0, sizeof(ctx->companies));
    for (i = 0; i < n; ++i)
    {
        cJSON       *it    = cJSON_GetArrayItem(j.items, (int)i);
        vms_company *c     = &ctx->companies[i];
        const char  *oid   = js_str(it, "orgId");
        const char  *pid   = js_str(it, "parentOrgId");
        const char  *sname = js_str(it, "orgShortName");
        const char  *lname = js_str(it, "orgLongName");

        if (!it) break;
        copy_str(c->org_id, sizeof(c->org_id), oid);
        c->id = key_id(oid, (uint32_t)(i + 1u));
        /* d_org_info 约定：根节点 parent_org_id = "-1"；统一映射成 0（= 无父级） */
        c->parent_id    = (!pid || !pid[0] || strcmp(pid, "-1") == 0) ? 0u : key_id(pid, 0u);
        copy_str(c->name, sizeof(c->name),
                 (sname && sname[0]) ? sname : ((lname && lname[0]) ? lname : ""));
        c->count       = (uint32_t)js_num(it, "vehicleCount", 0.0);
        c->online      = (uint32_t)js_num(it, "onlineCount", 0.0);
        c->child_count = (uint32_t)js_num(it, "childCount", 0.0);
    }
    ctx->company_count = n;

    /* 服务端没给 childCount 时按 parent 关系补算（树控件依赖它判断叶子） */
    for (i = 0; i < ctx->company_count; ++i)
    {
        size_t k;
        uint32_t child = 0u;
        if (ctx->companies[i].child_count) continue;
        for (k = 0; k < ctx->company_count; ++k)
            if (ctx->companies[k].parent_id == ctx->companies[i].id) ++child;
        ctx->companies[i].child_count = child;
    }

    vms_json_close(&j);
    return VMS_OK;
}

/* 构造 vehicles 的 biz_param JSON（malloc，调用方 free） */
static char *vms_build_veh_param(const struct vms_context *ctx, const vms_query *q)
{
    cJSON *o = cJSON_CreateObject();
    char  *s;

    if (!o) return NULL;

    /* v5：优先用字符串主键 org_id（调用方直接给库表主键，无需本机组织树）；
        为空才回退 company_id 的 uint32 序号翻译。 */
    if (q && q->org_id[0])
        cJSON_AddStringToObject(o, "org_id", q->org_id);
    else if (q && q->company_id)
    {
        const char *oid = org_id_of(ctx, q->company_id);
        if (oid && oid[0])
            cJSON_AddStringToObject(o, "org_id", oid);
    }
    cJSON_AddNumberToObject(o, "recursive", 1);   /* 按组织过滤 = 该组织及其所有下级 */
    if (q && q->keyword[0])
        cJSON_AddStringToObject(o, "keyword", q->keyword);
    if (q && q->online_only)
        cJSON_AddNumberToObject(o, "online_only", 1);
    if (q && q->alarm_only)
    {
        cJSON_AddNumberToObject(o, "alarm_only", 1);
        cJSON_AddNumberToObject(o, "alarm_mask",
                                (double)(q->alarm_mask ? q->alarm_mask : 0xFFFFFFFFu));
    }
    if (q && q->id_count)
    {
        cJSON *arr = cJSON_CreateArray();
        uint32_t k;
        if (arr)
        {
            /* v5：ids 就是 d_vehicleinfo.vehicle_id 字符串，原样下发，不做任何编码转换
               （v4 曾用 "%06u" 把 uint32 行号拼成主键 —— 真实主键是"车牌+颜色"，拼不出来）。 */
            for (k = 0; k < q->id_count && k < VMS_QUERY_MAX_IDS; ++k)
            {
                if (q->ids[k][0])
                    cJSON_AddItemToArray(arr, cJSON_CreateString(q->ids[k]));
            }
            cJSON_AddItemToObject(o, "ids", arr);
        }
    }

    s = cJSON_PrintUnformatted(o);
    cJSON_Delete(o);
    return s;
}

/* 一条车辆 JSON -> vms_vehicle */
static void vms_vehicle_from_json(vms_vehicle *v, const cJSON *it, size_t row)
{
    const char *s;

    memset(v, 0, sizeof(*v));

    s = js_str(it, "vehicleId");
    copy_str(v->vehicle_id, sizeof(v->vehicle_id), s);
    v->id = key_id(s, (uint32_t)(row + 1u));

    s = js_str(it, "orgId");
    copy_str(v->org_id, sizeof(v->org_id), s);

    /* 自编号：user_defined_code 优先（UI 语义），空则退到 erp_code，再空用主键 */
    s = js_str(it, "userDefinedCode");
    if (!s || !s[0]) s = js_str(it, "erpCode");
    copy_str(v->self_code, sizeof(v->self_code), s && s[0] ? s : v->vehicle_id);

    copy_str(v->plate, sizeof(v->plate), js_str(it, "lisPlate"));

    /* 时间：扩展字段 lastTime（定位时间）-> time / day */
    s = js_str(it, "lastTime");
    copy_str(v->time, sizeof(v->time), s);
    if (s && strlen(s) >= 10u)
    {
        memcpy(v->day, s, 10u);
        v->day[10] = '\0';
    }
    copy_str(v->location, sizeof(v->location), js_str(it, "location"));
    copy_str(v->issue,    sizeof(v->issue),    js_str(it, "alarmText"));

    v->online          = (uint32_t)js_num(it, "online", 0.0);
    v->offline_seconds = (uint32_t)js_num(it, "offlineSeconds", 0.0);
    v->alarm_flags     = (uint32_t)js_num(it, "alarmFlags", 0.0);
    v->speed_kph       = (float)js_num(it, "speedKph", 0.0);
    v->lon             = js_num(it, "lon", 0.0);
    v->lat             = js_num(it, "lat", 0.0);
}

/* 拉一页车辆：total 进 *out_count，命中行写 buf（最多 cap 条） */
static int32_t vms_fetch_vehicles(struct vms_context *ctx, const vms_query *q,
                                  vms_vehicle *buf, size_t cap, size_t *out_count)
{
    char      *param, *json;
    int32_t    rc = VMS_OK;
    int        r;
    vms_json_t j;
    uint32_t   offset, limit, total;
    size_t     i, n, written = 0u;

    offset = q ? q->offset : 0u;
    limit  = (q && q->limit) ? q->limit : (uint32_t)(cap ? cap : 50u);
    if (limit == 0u)  limit = 50u;
    /* 单页上限 100：与 biz 服务默认 page_limit_max 保持业务策略一致。
       TLV 上限已扩至 4MiB，不再因 60000B 上限导致响应被截断。 */
    if (limit > 100u) limit = 100u;

    param = vms_build_veh_param(ctx, q);
    if (!param) { set_error("内存不足", VMS_ERR_NO_MEMORY); return VMS_ERR_NO_MEMORY; }
    json = vms_biz_call(ctx, "vehicles", param, offset, limit, &rc);
    free(param);
    if (!json) return rc;

    r = vms_json_open(json, &j);
    free(json);
    if (r != 0)
    {
        vms_json_close(&j);
        return (r > 0) ? (int32_t)r : VMS_ERR_INTERNAL;
    }

    total = (uint32_t)js_num(j.data, "total", 0.0);
    if (j.items && cJSON_IsArray(j.items))
    {
        n = (size_t)cJSON_GetArraySize(j.items);
        for (i = 0; i < n && written < cap; ++i)
        {
            cJSON *it = cJSON_GetArrayItem(j.items, (int)i);
            if (!it) break;
            vms_vehicle_from_json(&buf[written], it, offset + written);
            ++written;
        }
    }
    vms_json_close(&j);

    *out_count = (size_t)total;
    /* 还有剩余（buf 装不下或本页之后还有）-> 沿用既有约定：BUFFER_SMALL */
    if (written < cap && (size_t)total > (size_t)offset + written)
        return VMS_ERR_BUFFER_SMALL;
    if (written >= cap && (size_t)total > (size_t)offset + written)
        return VMS_ERR_BUFFER_SMALL;
    return VMS_OK;
}

int32_t VMS_CALL vms_get_stats(vms_context* ctx, vms_stats* out_stats)
{
    if (!ctx || !out_stats) return VMS_ERR_INVALID_ARG;

    if (ctx->logged_in && ctx->sess)
    {
        int32_t rc = vms_fetch_stats(ctx);
        if (rc != VMS_OK) return rc;   /* 已登录：失败即报错，不回退 Mock */
    }

    *out_stats = ctx->stats;
    return VMS_OK;
}

int32_t VMS_CALL vms_get_companies(const vms_context* ctx, vms_company* buf, size_t cap, size_t* out_count)
{
    if (!ctx || !out_count) return VMS_ERR_INVALID_ARG;

    /* 已登录：向后台拉全量组织树（失败即报错，不回退 Mock） */
    if (ctx->logged_in && ctx->sess)
    {
        int32_t rc = vms_fetch_companies((struct vms_context*)ctx);
        if (rc != VMS_OK) return rc;
    }

    *out_count = ctx->company_count;
    if (!buf || cap < ctx->company_count) return VMS_ERR_BUFFER_SMALL;
    memcpy(buf, ctx->companies, ctx->company_count * sizeof(vms_company));
    return VMS_OK;
}

/* 车辆/组织是否落在 root_id 这棵子树里（root_id==0 表示"全部"）。
 *
 * 语义（也是产品语义）：按组织过滤 = **该组织及其所有下级组织**。
 * 真实系统里车辆挂在最末级单位（配送中心/车队），
 * 若按 id 精确匹配，点"北京分公司"会一台车都查不到 —— 显然不对。
 * 这里沿 parent_id 逐级上溯（深度一般在 3 层内），不用额外建索引。 */
static int company_in_subtree(const struct vms_context* ctx, uint32_t company_id, uint32_t root_id)
{
    int guard = 0;
    if (root_id == 0) return 1;

    while (company_id != 0 && guard++ < (int)VMS_MAX_COMPANY) {
        size_t i;
        if (company_id == root_id) return 1;

        for (i = 0; i < ctx->company_count; ++i) {
            if (ctx->companies[i].id == company_id) {
                company_id = ctx->companies[i].parent_id;
                break;
            }
        }
        if (i == ctx->company_count) break;   /* 组织表里查不到这个 id：按"不属于"处理 */
    }
    return 0;
}

static int vehicle_match(const struct vms_context* ctx, size_t idx, const vms_query* q)
{
    const vms_vehicle* v = &ctx->vehicles[idx];
    uint32_t root = q->company_id;

    /* v5：org_id 非空时优先 —— 反查成 uint32 序号后仍走同一套"子树"逻辑，
       保持与后台 recursive=1 完全一致的语义（车挂在叶子单位，父组织要含下级）。
       组织树里查不到该 org_id 时按"不属于"处理，不静默退化成全量。 */
    if (q->org_id[0])
    {
        root = company_id_of_org(ctx, q->org_id);
        if (root == 0u) return 0;
    }
    if (root && !company_in_subtree(ctx, ctx->vehicle_company[idx], root)) return 0;
    if (q->online_only && !v->online) return 0;
    if (q->alarm_only && (v->alarm_flags & q->alarm_mask) == 0) return 0;
    if (q->keyword[0] && !strstr(v->plate, q->keyword) && !strstr(v->self_code, q->keyword)) return 0;
    /* 按车辆主键精确过滤（树上勾选若干车辆）。id_count==0 不过滤。
       v5：比较的是字符串主键 vehicle_id（"车牌-颜色"），不再是 uint32 行号。 */
    if (q->id_count) {
        uint32_t k, hit = 0;
        for (k = 0; k < q->id_count; ++k)
            if (q->ids[k][0] && strcmp(q->ids[k], v->vehicle_id) == 0) { hit = 1; break; }
        if (!hit) return 0;
    }
    return 1;
}

int32_t VMS_CALL vms_query_vehicles(const vms_context* ctx, const vms_query* q,
                                    vms_vehicle* buf, size_t cap, size_t* out_count)
{
    size_t idx, matched = 0, written = 0;
    if (!ctx || !out_count) return VMS_ERR_INVALID_ARG;
    if (q && q->limit == 0) return VMS_ERR_INVALID_ARG;

    /* 已登录：交给后台做过滤 + 分页（本地只搬数据）。
       v5：只有回退到 company_id（uint32 序号）时才需要先加载组织树做翻译；
       调用方直接给 org_id 就不必多这一趟往返。 */
    if (ctx->logged_in && ctx->sess)
    {
        struct vms_context* m = (struct vms_context*)ctx;
        if (m->company_count == 0 && !(q && q->org_id[0]) && q && q->company_id)
        {
            int32_t rc = vms_fetch_companies(m);
            if (rc != VMS_OK) return rc;
        }
        if (!buf || cap == 0)
        {
            /* 仅探测条数：limit 取 1，只取 total */
            vms_vehicle probe;
            return vms_fetch_vehicles(m, q, &probe, 1u, out_count);
        }
        return vms_fetch_vehicles(m, q, buf, cap, out_count);
    }

    for (idx = 0; idx < ctx->vehicle_count; ++idx) {
        if (q && !vehicle_match(ctx, idx, q)) continue;
        if (matched >= (q ? q->offset : 0) && written < cap)
            buf[written++] = ctx->vehicles[idx];
        ++matched;
    }

    *out_count = matched;
    if (written < cap) return VMS_OK;
    /* cap 用尽：继续统计总数后以 BUFFER_SMALL 告知调用方"还有剩余" */
    for (; idx < ctx->vehicle_count; ++idx) {
        if (!q || vehicle_match(ctx, idx, q)) ++matched;
    }
    *out_count = matched;
    return VMS_ERR_BUFFER_SMALL;
}

int32_t VMS_CALL vms_subscribe(vms_context* ctx, vms_push_cb cb, void* user_data)
{
    if (!ctx || !cb) return VMS_ERR_INVALID_ARG;
    ctx->push_cb = cb;
    ctx->push_user = user_data;
#ifdef _WIN32
    if (!ctx->push_thread) {
        InterlockedExchange(&ctx->push_stop, 0);
        ctx->push_thread = CreateThread(NULL, 0, push_thread_proc, ctx, 0, NULL);
        if (!ctx->push_thread) { ctx->push_cb = NULL; return VMS_ERR_INTERNAL; }
    }
#endif
    return VMS_OK;
}

int32_t VMS_CALL vms_unsubscribe(vms_context* ctx)
{
    if (!ctx) return VMS_ERR_INVALID_ARG;
#ifdef _WIN32
    if (ctx->push_thread) {
        InterlockedExchange(&ctx->push_stop, 1);
        WaitForSingleObject(ctx->push_thread, 3000);
        CloseHandle(ctx->push_thread);
        ctx->push_thread = NULL;
    }
#endif
    ctx->push_cb = NULL;
    ctx->push_user = NULL;
    return VMS_OK;
}

/* ==================== M5：实时推送（第二条独立长连接） ==================== */

/* 接收线程 -> UI 的轨迹回调适配：qc_traj_t（一车一点一帧）-> vms_vehicle 批量。
   跑在 l_4 推送接收线程上：UI 侧实现必须自行编组到 UI 线程
   （C# DispatcherQueue / GTK g_idle_add），直接碰控件必崩。 */
static void vms_on_push_traj(const qc_traj_t* t, void* ud)
{
    struct vms_context* ctx = (struct vms_context*)ud;
    vms_vehicle         v;

    if (!ctx || !t || !ctx->push_cb) return;
    memset(&v, 0, sizeof(v));
    snprintf(v.vehicle_id, sizeof(v.vehicle_id), "%s", t->vehicle_id);
    v.online      = t->online;
    v.alarm_flags = t->alarm_flags;
    v.speed_kph   = (float)t->speed_kph;
    v.lon         = t->lon;
    v.lat         = t->lat;
    snprintf(v.time, sizeof(v.time), "%s", t->time);
    snprintf(v.location, sizeof(v.location), "%s", t->address);
    /* day 取 time 前 10 字节（"YYYY-MM-DD"）：UI 按天分组时不必再切一遍。
       注意 vms_vehicle.day 与 time 同为 VMS_TIME_MAX，不会截断。 */
    if (t->time[0])
    {
        size_t n = strlen(t->time);
        if (n > 10u) n = 10u;
        memcpy(v.day, t->time, n);
        v.day[n] = '\0';
    }
    ctx->push_cb(&v, 1u, ctx->push_user);
}

/* 接收线程 -> UI 的报警回调适配：qc_alarm_t -> vms_alarm。
   逐字段拷贝（两层结构故意不同，禁 memcpy 跨结构 —— ABI 布局与内核解耦）。 */
static void vms_on_push_alarm(const qc_alarm_t* a, void* ud)
{
    struct vms_context* ctx = (struct vms_context*)ud;
    vms_alarm           out;

    if (!ctx || !a || !ctx->alarm_cb) return;
    memset(&out, 0, sizeof(out));
    snprintf(out.vehicle_id, sizeof(out.vehicle_id), "%s", a->vehicle_id);
    snprintf(out.org_id, sizeof(out.org_id), "%s", a->org_id);
    snprintf(out.plate, sizeof(out.plate), "%s", a->plate);
    out.alarm_type = a->alarm_type;
    out.lon        = a->lon;
    out.lat        = a->lat;
    snprintf(out.time, sizeof(out.time), "%s", a->time);
    snprintf(out.text, sizeof(out.text), "%s", a->text);
    snprintf(out.address, sizeof(out.address), "%s", a->address);
    ctx->alarm_cb(&out, ctx->alarm_user);
}

/* 推送连接断线重连时向 UI 索取 pwd_hash（与 keeper 同一约定：
   内核不存口令、不存派生值；UI 无法提供则本轮重建放弃，退避后重试）。 */
static int vms_on_push_relogin(void* ud, const uint8_t* salt, size_t salt_len,
                               uint32_t iter, uint8_t pwd_hash_out[32])
{
    struct vms_context* ctx = (struct vms_context*)ud;
    if (!ctx || !ctx->relogin_cb)
        return -1;
    return ctx->relogin_cb(salt, salt_len, iter, pwd_hash_out, ctx->relogin_user);
}

/* 推送寻址解析（**回退语义唯一出处**）：push 段缺省时用命令连接的 server / knock 参数。
   vms_login_with_config 存的是原始配置值（空 = 未配置），回退在此统一解，
   避免"登录时解一次、推送启动时再解一次"两套规则打架。 */
static void vms_push_addr(const struct vms_context* ctx, char* host, size_t host_cap,
                          uint16_t* port, char* knock, size_t knock_cap)
{
    snprintf(host, host_cap, "%s", ctx->push_host[0] ? ctx->push_host : ctx->host);
    *port = ctx->push_port ? ctx->push_port : ctx->port;
    snprintf(knock, knock_cap, "%s", ctx->push_knock[0] ? ctx->push_knock : ctx->knock);
}

int32_t VMS_CALL vms_push_start(vms_context* ctx, const char* password, const char* otp)
{
    qc_push_cfg_t pc;
    uint8_t*      pub = NULL;
    size_t        pub_len = 0u;
    char          phost[VMS_HOST_MAX];
    char          pknock[VMS_HOST_MAX];
    uint16_t      pport = 0u;
    int           rc;

    if (!ctx) return VMS_ERR_INVALID_ARG;
    /* 推送连接复用命令连接的账号、服务端公钥与 SPA 密钥：未登录时这些一样都没有 */
    if (!ctx->sess || !ctx->logged_in)
    {
        set_error("尚未登录：推送连接需要命令连接的账号与服务端公钥", VMS_ERR_NOT_CONNECTED);
        return VMS_ERR_NOT_CONNECTED;
    }
    if (!password || !password[0])
    {
        set_error("password 不能为空（初始建连需瞬态口令，内核不存储）", VMS_ERR_INVALID_ARG);
        return VMS_ERR_INVALID_ARG;
    }

    /* OTP 记忆：推送对象只创建一次，重连时 cfg.otp 沿用本次登录的值。
       换 OTP 意味着换一次登录（重新登录会整体重建推送对象）。 */
    snprintf(ctx->push_otp, sizeof(ctx->push_otp), "%s", (otp && otp[0]) ? otp : "000000");

    if (!ctx->push)
    {
        /* 服务端静态公钥：与命令连接**共用一套身份密钥**（两个 netd 实例同密钥），
           所以这里直接复用登录时校验过的那份公钥路径。 */
        pub = vms_read_file(ctx->pubkey_path, &pub_len);
        if (!pub || pub_len == 0u || pub_len > QC_PUSH_PUB_DER_MAX)
        {
            free(pub);
            set_error("读取服务端 SM2 公钥失败（推送与命令连接共用）", VMS_ERR_INVALID_ARG);
            return VMS_ERR_INVALID_ARG;
        }

        memset(&pc, 0, sizeof(pc));
        vms_push_addr(ctx, phost, sizeof(phost), &pport, pknock, sizeof(pknock));
        snprintf(pc.host, sizeof(pc.host), "%s", phost);
        pc.port = pport;
        snprintf(pc.knock, sizeof(pc.knock), "%s", pknock);
        if (ctx->spa_key_len > 0u && ctx->spa_key_len <= sizeof(pc.spa_key))
        {
            memcpy(pc.spa_key, ctx->spa_key, ctx->spa_key_len);
            pc.spa_key_len = ctx->spa_key_len;
        }
        pc.spa_key_id = 0u;                    /* 与命令连接一致（同一 knockd 密钥版本） */
        memcpy(pc.pub_der, pub, pub_len);
        pc.pub_len  = pub_len;
        free(pub);
        pc.seq0     = 1u;                      /* 必须与 netd 一致（仅用于会话密钥派生） */
        pc.key_id   = 1u;                      /* 必须与 netd 配置一致 */
        snprintf(pc.user, sizeof(pc.user), "%s", ctx->user);
        snprintf(pc.otp, sizeof(pc.otp), "%s", ctx->push_otp);
        if (ctx->devid_len > 0u && ctx->devid_len <= sizeof(pc.devid))
        {
            memcpy(pc.devid, ctx->devid, ctx->devid_len);
            pc.devid_len = ctx->devid_len;
        }
        snprintf(pc.cver, sizeof(pc.cver), "vms_core/%d.%d", VMS_VER_MAJOR, VMS_VER_MINOR);
        pc.pbkdf2_iter     = ctx->pbkdf2_iter;
        pc.backoff_base_ms = 1000u;
        pc.backoff_max_ms  = 30000u;

        ctx->push = qc_push_create(&pc);
        memset(&pc, 0, sizeof(pc));            /* cfg 内含 SPA 密钥，用完即清 */
        if (!ctx->push)
        {
            set_error("创建推送对象失败（寻址/账号不完整？）", VMS_ERR_INTERNAL);
            return VMS_ERR_INTERNAL;
        }
        (void)qc_push_set_callbacks(ctx->push, vms_on_push_traj, vms_on_push_alarm,
                                    vms_on_push_relogin, ctx);
    }

    /* 已在跑：qc_push_start 内部先停旧接收线程再重连，订阅集合原样保留、
       连上后自动全量重放。阻塞（含 knock/握手/登录多个往返），调用方放后台线程。 */
    rc = qc_push_start(ctx->push, password);
    if (rc != 0)
    {
        /* 连不上**不判失败**：对象与暂存都保留，native 继续走本地 mock 退化
           （见 vms_subscribe），UI 照常能动；是否重试由 UI 决定
           （轮询 vms_get_session_info.push_connected 即可感知）。 */
        if (ctx->log_cb)
        {
            char msg[160];
            snprintf(msg, sizeof(msg),
                     "推送连接建立失败（rc=%d），订阅已保留，可重试 vms_push_start", rc);
            ctx->log_cb(2, msg, ctx->log_user);
        }
        return VMS_OK;
    }

    ctx->push_started = 1;
    ctx->push_real_on = 1;                     /* mock 让位（粘性，见 push_thread_proc） */

    /* 预启动暂存的订阅灌入对象：此时已连接，灌入即发给服务端 */
    vms_push_pending_flush(ctx);
    return VMS_OK;
}

int32_t VMS_CALL vms_push_stop(vms_context* ctx)
{
    if (!ctx) return VMS_ERR_INVALID_ARG;
    if (!ctx->push) return VMS_OK;             /* 从未启动：幂等 */

    /* 只停连接与接收线程，**不销毁对象**：订阅集合保留，下次 vms_push_start
       重连后自动全量重放。要连根清（登出/断开）走 vms_logout/vms_disconnect。 */
    (void)qc_push_stop(ctx->push);
    return VMS_OK;
}

int32_t VMS_CALL vms_push_subscribe_delta(vms_context* ctx, int32_t op,
                                          const char* const* ids, size_t n)
{
    if (!ctx) return VMS_ERR_INVALID_ARG;
    if (op != (int32_t)Q_PUSH_OP_ADD && op != (int32_t)Q_PUSH_OP_REMOVE)
    {
        set_error("op 非法：1=ADD / 2=REMOVE", VMS_ERR_INVALID_ARG);
        return VMS_ERR_INVALID_ARG;
    }
    if (n > 0u && !ids)
    {
        set_error("ids 为 NULL 而 n>0", VMS_ERR_INVALID_ARG);
        return VMS_ERR_INVALID_ARG;
    }
    if (n > 0xFFFFFFFFu)
    {
        set_error("n 超出范围", VMS_ERR_INVALID_ARG);
        return VMS_ERR_INVALID_ARG;
    }

    /* 已启动：直通推送对象。未连接时 l_4 也只改本地集合（唯一真相），
       连接恢复后由 qc_push_connect 全量重放 —— 调用方无需感知连接状态。 */
    if (ctx->push && ctx->push_started)
        return (qc_push_sub_delta(ctx->push, (int)op, ids, (uint32_t)n) == 0)
               ? VMS_OK : VMS_ERR_NOT_CONNECTED;

    /* 未启动：按调用顺序暂存（顺序即语义：ADD a,b 再 REMOVE b 的最终集合是 {a}），
       vms_push_start 成功后一次性灌入。 */
    if (ctx->push_pending_n >= VMS_PUSH_PENDING_MAX)
    {
        set_error("预启动订阅暂存已满（尚未调用 vms_push_start？）", VMS_ERR_INTERNAL);
        return VMS_ERR_INTERNAL;
    }
    {
        vms_push_pending_t* b = &ctx->push_pending[ctx->push_pending_n];
        uint32_t k = 0u;
        size_t   i;

        b->op  = (int)op;
        b->n   = 0u;
        b->ids = NULL;
        if (n > 0u)
        {
            b->ids = (char (*)[VMS_KEY_MAX])malloc(n * sizeof(*b->ids));
            if (!b->ids)
            {
                set_error("内存不足", VMS_ERR_NO_MEMORY);
                return VMS_ERR_NO_MEMORY;
            }
            for (i = 0; i < n; ++i)
            {
                size_t len;
                /* 空键/超长键跳过 —— 与 l_4 本地集合规则一致（规则只有一份），
                   超长键不截断：截断会订到另一台车上，比不订更糟。 */
                if (!ids[i] || !ids[i][0]) continue;
                len = strlen(ids[i]);
                if (len >= VMS_KEY_MAX || len >= QC_PUSH_KEY_LEN) continue;
                memset(b->ids[k], 0, VMS_KEY_MAX);
                memcpy(b->ids[k], ids[i], len);
                ++k;
            }
        }
        b->n = k;
        ++ctx->push_pending_n;
        /* 整批皆非法键时批次保留（n=0），灌入时是无害空操作 —— 少一条特判分支 */
    }
    return VMS_OK;
}

int32_t VMS_CALL vms_set_alarm_callback(vms_context* ctx, vms_alarm_cb cb, void* user_data)
{
    if (!ctx) return VMS_ERR_INVALID_ARG;
    ctx->alarm_cb   = cb;
    ctx->alarm_user = user_data;
    return VMS_OK;
}

int32_t VMS_CALL vms_set_log_callback(vms_context* ctx, vms_log_cb cb, void* user_data)
{
    if (!ctx) return VMS_ERR_INVALID_ARG;
    ctx->log_cb = cb;
    ctx->log_user = user_data;
    return VMS_OK;
}

/* 通用业务调用：复用内部 vms_biz_call（qc_biz_query + keeper 互斥 + token 失效重试），
   只把"下游 JSON 原文"透给上层。新增 biz 子类型（如 dict）不必再改 ABI 结构，
   因此无需抬 VMS_ABI_VERSION。 */
int32_t VMS_CALL vms_biz_request(vms_context* ctx, const char* biz_type,
                                 const char* param_json, char* out_json, size_t cap)
{
    int32_t rc = VMS_OK;
    char   *json;
    size_t  len;

    if (!ctx || !biz_type || !biz_type[0] || !param_json || !out_json || cap == 0u)
    {
        set_error("vms_biz_request 入参非法", VMS_ERR_INVALID_ARG);
        return VMS_ERR_INVALID_ARG;
    }

    json = vms_biz_call(ctx, biz_type, param_json, 0u, 0u, &rc);
    if (!json) return rc;

    len = strlen(json) + 1u;
    if (len > cap)
    {
        free(json);
        set_error("业务响应超出输出缓冲区", VMS_ERR_INTERNAL);
        return VMS_ERR_INTERNAL;
    }
    memcpy(out_json, json, len);
    free(json);
    return VMS_OK;
}

const char* VMS_CALL vms_last_error(const vms_context* ctx) { (void)ctx; return g_last_error; }

void VMS_CALL vms_free(void* p) { free(p); }
