using System.Net;
using System.Net.Http;
using System.Text;
using System.Text.Json;
using System.Text.Json.Serialization;
using Vms.Client.Models;

namespace Vms.Client.Services;

/// <summary>
/// dict-service 的 HttpClient 客户端。
///
/// Base URL 两种写法都支持（与 s_dict_README.md 一致）：
///   · 服务直连：VMS_DICT_BASE_URL=http://127.0.0.1:8085        → 请求 /dict/...
///   · nginx 网关：VMS_DICT_BASE_URL=http://网关IP:8080/api/dict → 请求 /types、/search ...
/// 未配置时默认直连本机 8085。不把任何口令写进源码或配置。
/// </summary>
public sealed class DictService : IDictService
{
    /// <summary>覆盖服务地址的环境变量；网关地址要带 /api/dict 后缀。</summary>
    public const string BaseUrlEnvVar = "VMS_DICT_BASE_URL";

    private const string DefaultBaseUrl = "http://127.0.0.1:8085";

    private static readonly JsonSerializerOptions ReadOptions = new()
    {
        PropertyNameCaseInsensitive = true,
    };

    private static readonly JsonSerializerOptions WriteOptions = new()
    {
        PropertyNamingPolicy = JsonNamingPolicy.CamelCase,
        DefaultIgnoreCondition = JsonIgnoreCondition.WhenWritingNull,
    };

    private readonly HttpClient _http;
    private readonly string _root;

    public string BaseUrl { get; }

    public DictService(HttpClient? httpClient = null)
    {
        var configured = Environment.GetEnvironmentVariable(BaseUrlEnvVar);
        BaseUrl = string.IsNullOrWhiteSpace(configured) ? DefaultBaseUrl : configured.TrimEnd('/');

        var trimmed = BaseUrl.TrimEnd('/');
        _root = trimmed.EndsWith("/api/dict", StringComparison.OrdinalIgnoreCase)
            ? trimmed
            : trimmed + "/dict";

        _http = httpClient ?? new HttpClient { Timeout = TimeSpan.FromSeconds(15) };
    }

    public async Task<IReadOnlyList<string>> GetTypesAsync(CancellationToken ct = default)
        => await SendAsync<List<string>>(HttpMethod.Get, _root + "/types", null, ct);

    public async Task<DictSearchResult> SearchAsync(DictQuery query, CancellationToken ct = default)
        => await SendAsync<DictSearchResult>(HttpMethod.Get, _root + "/search" + DictEndpoint.BuildQuery(query), null, ct);

    public async Task<DictItem> GetByIdAsync(int id, CancellationToken ct = default)
    {
        ValidateId(id);
        return await SendAsync<DictItem>(HttpMethod.Get, _root + "/" + id, null, ct);
    }

    public async Task<int> CreateAsync(DictWriteRequest request, CancellationToken ct = default)
    {
        ArgumentNullException.ThrowIfNull(request);
        var result = await SendAsync<DictWriteResult>(HttpMethod.Post, _root, request, ct);
        return result.Id;
    }

    public async Task UpdateAsync(int id, DictWriteRequest request, CancellationToken ct = default)
    {
        ValidateId(id);
        ArgumentNullException.ThrowIfNull(request);
        _ = await SendAsync<DictWriteResult>(HttpMethod.Put, _root + "/" + id, request, ct);
    }

    public async Task DeleteAsync(int id, CancellationToken ct = default)
    {
        ValidateId(id);
        _ = await SendAsync<DictWriteResult>(HttpMethod.Delete, _root + "/" + id, null, ct);
    }

    private static void ValidateId(int id)
    {
        if (id <= 0 || id > 99_999_999)
            throw new DictServiceException($"字典 ID 非法：{id}（应为 1..99999999）");
    }

    private async Task<T> SendAsync<T>(HttpMethod method, string url, object? body, CancellationToken ct)
    {
        using var request = new HttpRequestMessage(method, url);
        if (body is not null)
        {
            request.Content = new StringContent(
                JsonSerializer.Serialize(body, WriteOptions), Encoding.UTF8, "application/json");
        }

        string json;
        HttpStatusCode status;
        try
        {
            using var response = await _http.SendAsync(request, ct);
            status = response.StatusCode;
            json = await response.Content.ReadAsStringAsync(ct);
        }
        catch (HttpRequestException ex)
        {
            throw new DictServiceException($"无法连接字典服务 {BaseUrl}：{ex.Message}", ex);
        }
        catch (OperationCanceledException) when (!ct.IsCancellationRequested)
        {
            throw new DictServiceException($"请求字典服务超时（{BaseUrl}）");
        }

        DictApiEnvelope<T>? envelope;
        try
        {
            envelope = JsonSerializer.Deserialize<DictApiEnvelope<T>>(json, ReadOptions);
        }
        catch (JsonException ex)
        {
            var preview = json.Length > 300 ? json[..300] + "…" : json;
            throw new DictServiceException(
                $"字典服务返回了无法解析的响应（HTTP {(int)status}）：{preview}", ex);
        }

        if (envelope is null)
            throw new DictServiceException($"字典服务返回空响应（HTTP {(int)status}）");

        if (envelope.Code != 0 || (int)status < 200 || (int)status >= 300)
        {
            var detail = string.IsNullOrWhiteSpace(envelope.Msg) ? "" : $"：{envelope.Msg}";
            throw new DictServiceException(
                $"字典服务返回错误（HTTP {(int)status}, code={envelope.Code}）{detail}");
        }

        if (envelope.Data is null)
            throw new DictServiceException("字典服务返回的 data 为空");

        return envelope.Data;
    }
}
