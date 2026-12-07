namespace Vms.Client.Services;

/// <summary>
/// dict-service 的请求目标构造：直连 HTTP 与 biz 转发共用同一份规则，
/// 避免两条通道各写一份查询串、改一处漏一处。
///
/// biz 通道固定使用<b>网关路径</b>（/api/dict/...），由 biz 服务拼到 nginx 地址前；
/// 直连通道则按 BaseUrl 形态决定是否补 /dict 前缀（见 DictService）。
/// </summary>
internal static class DictEndpoint
{
    public const string GatewayPrefix = "/api/dict";

    public static string Types() => GatewayPrefix + "/types";

    public static string Root() => GatewayPrefix;

    public static string Item(int id) => $"{GatewayPrefix}/{id}";

    public static string Search(DictQuery query) => GatewayPrefix + "/search" + BuildQuery(query);

    public static string BuildQuery(DictQuery q)
    {
        var parts = new List<string>();

        void Add(string key, string? value)
        {
            if (!string.IsNullOrWhiteSpace(value))
                parts.Add($"{key}={Uri.EscapeDataString(value)}");
        }

        Add("dictType", q.DictType);
        Add("dictCode", q.DictCode);
        Add("label", q.Label);
        if (q.Status is int status)
            parts.Add($"status={status}");
        parts.Add($"offset={Math.Max(0, q.Offset)}");
        parts.Add($"size={Math.Clamp(q.Size, 1, 200)}"); // 接口上限 200

        return "?" + string.Join("&", parts);
    }
}
