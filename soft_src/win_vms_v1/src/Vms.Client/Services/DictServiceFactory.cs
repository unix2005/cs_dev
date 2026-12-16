namespace Vms.Client.Services;

/// <summary>
/// 按环境变量选择字典通道：
///   · VMS_DICT_TRANSPORT=http（默认）→ C# 直连 HTTP（保留原有能力）
///   · VMS_DICT_TRANSPORT=biz          → 经 biz 服务 / nginx 网关转发
///     VMS_DICT_BIZ_TYPE=http（默认）→ biz 服务通用网关子类型；=dict 兼容旧版服务
/// biz 通道依赖 native 已建立的 netd/bizd 会话；当前端降级为 Mock 数据源时
/// 自动回退直连 HTTP，并在界面上如实标注，避免"以为走 biz 其实没走"。
/// </summary>
internal static class DictServiceFactory
{
    public const string TransportEnvVar = "VMS_DICT_TRANSPORT";

    public static (IDictService Service, string DisplayName) Create(IBizTransport? bizTransport)
    {
        var pref = Environment.GetEnvironmentVariable(TransportEnvVar);
        var wantBiz = string.Equals(pref, "biz", StringComparison.OrdinalIgnoreCase);

        if (wantBiz && bizTransport is not null)
        {
            var bizType = Environment.GetEnvironmentVariable("VMS_DICT_BIZ_TYPE");
            if (string.IsNullOrWhiteSpace(bizType)) bizType = "http";
            return (new BizDictService(bizTransport, bizType),
                    $"biz 服务（netd → bizd → {bizType.Trim()} → 网关）");
        }

        if (wantBiz)
            return (new DictService(), "HTTP 直连（biz 通道不可用，已自动降级）");

        return (new DictService(), "HTTP 直连");
    }
}
