using System.Text.Json;
using System.Text.Json.Serialization;
using Vms.Client.Models;

namespace Vms.Client.Services;

/// <summary>
/// 走 biz 服务的字典通道：
///
///   C# → vms_core.dll(vms_biz_request) → netd:18099 → bizd(UDS) → biz:9003
///       → nginx:8080/api/dict → dict-service
///
/// 与 <see cref="DictService"/>（C# 直连 HTTP）实现同一个 <see cref="IDictService"/>，
/// 上层 ViewModel 完全不感知差异。请求体里只传网关<b>相对路径</b>，真正的
/// nginx 地址在 biz 服务端配置，避免客户端把任意 URL 透进去造成 SSRF。
/// </summary>
internal sealed class BizDictService : IDictService
{
    /// <summary>biz 服务子类型：通用网关用 "http"；"dict" 是旧版服务兼容别名。</summary>
    private readonly string _bizType;

    private static readonly JsonSerializerOptions ParamOptions = new()
    {
        PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull,
    };

    private static readonly JsonSerializerOptions ReadOptions = new()
    {
        PropertyNameCaseInsensitive = true,
    };

    private readonly IBizTransport _transport;

    public BizDictService(IBizTransport transport, string bizType)
    {
        _transport = transport;
        _bizType = string.IsNullOrWhiteSpace(bizType) ? "http" : bizType.Trim();
    }

    /// <summary>仅用于界面展示；真正的网关地址由 biz 服务端持有。</summary>
    public string BaseUrl => "biz 服务 → nginx 网关（网关地址由 biz 服务端配置）";

    public async Task<IReadOnlyList<string>> GetTypesAsync(CancellationToken ct = default)
        => await CallAsync<List<string>>("GET", DictEndpoint.Types(), null, ct);

    public async Task<DictSearchResult> SearchAsync(DictQuery query, CancellationToken ct = default)
        => await CallAsync<DictSearchResult>("GET", DictEndpoint.Search(query), null, ct);

    public async Task<DictItem> GetByIdAsync(int id, CancellationToken ct = default)
        => await CallAsync<DictItem>("GET", DictEndpoint.Item(id), null, ct);

    public async Task<int> CreateAsync(DictWriteRequest request, CancellationToken ct = default)
    {
        ArgumentNullException.ThrowIfNull(request);
        var result = await CallAsync<DictWriteResult>("POST", DictEndpoint.Root(), request, ct);
        return result.Id;
    }

    public async Task UpdateAsync(int id, DictWriteRequest request, CancellationToken ct = default)
    {
        ArgumentNullException.ThrowIfNull(request);
        _ = await CallAsync<DictWriteResult>("PUT", DictEndpoint.Item(id), request, ct);
    }

    public async Task DeleteAsync(int id, CancellationToken ct = default)
        => _ = await CallAsync<DictWriteResult>("DELETE", DictEndpoint.Item(id), null, ct);

    private sealed record BizHttpRequest(string Method, string Path, object? Body);

    private async Task<T> CallAsync<T>(string method, string path, object? body, CancellationToken ct)
    {
        var param = JsonSerializer.Serialize(new BizHttpRequest(method, path, body), ParamOptions);

        string response;
        try
        {
            response = await _transport.CallAsync(_bizType, param, ct);
        }
        catch (Exception ex) when (ex is not DictServiceException)
        {
            throw new DictServiceException($"biz 通道调用失败：{ex.Message}", ex);
        }

        if (string.IsNullOrWhiteSpace(response))
            throw new DictServiceException("biz 通道返回空响应");

        JsonDocument doc;
        try
        {
            doc = JsonDocument.Parse(response);
        }
        catch (JsonException ex)
        {
            var preview = response.Length > 300 ? response[..300] + "…" : response;
            throw new DictServiceException($"biz 返回了无法解析的 JSON：{preview}", ex);
        }

        using (doc)
        {
            var root = doc.RootElement;

            // 外层是 biz 微服务信封：{"ver":1,"id":..,"result":0,"message":"ok","data":{...}}
            if (root.TryGetProperty("result", out var result) &&
                result.ValueKind == JsonValueKind.Number &&
                result.GetInt32() != 0)
            {
                var bizMsg = root.TryGetProperty("message", out var m) ? m.GetString() : null;
                var rc = result.GetInt32();
                throw new DictServiceException($"biz 服务拒绝请求（result={rc}）：{bizMsg}");
            }
            if (!root.TryGetProperty("data", out var data))
                throw new DictServiceException("biz 响应缺少 data 字段");

            // data 里装的是 dict-service 原始信封 {"code":0,"data":{...}}
            return UnwrapEnvelope<T>(data.GetRawText());
        }
    }

    private static T UnwrapEnvelope<T>(string json)
    {
        DictApiEnvelope<T>? envelope;
        try
        {
            envelope = JsonSerializer.Deserialize<DictApiEnvelope<T>>(json, ReadOptions);
        }
        catch (JsonException ex)
        {
            var preview = json.Length > 300 ? json[..300] + "…" : json;
            throw new DictServiceException($"dict-service 返回了无法解析的响应：{preview}", ex);
        }

        if (envelope is null)
            throw new DictServiceException("dict-service 返回空响应");
        if (envelope.Code != 0)
            throw new DictServiceException($"dict-service 返回错误（code={envelope.Code}）：{envelope.Msg}");
        if (envelope.Data is null)
            throw new DictServiceException("dict-service 返回的 data 为空");

        return envelope.Data;
    }
}
