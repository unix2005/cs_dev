using Vms.Client.Models;

namespace Vms.Client.Services;

/// <summary>GET /dict/search 的查询条件（status 为 null 表示不过滤）。</summary>
public sealed record DictQuery(
    string? DictType,
    string? DictCode,
    string? Label,
    int? Status,
    int Offset,
    int Size);

/// <summary>
/// 数据字典 REST 服务。契约见 interface/s_dict_README.md；
/// 客户端只负责 HTTP + JSON 信封解包，不直接碰数据库。
/// </summary>
public interface IDictService
{
    /// <summary>实际使用的服务地址（写入诊断/状态栏，不含口令）。</summary>
    string BaseUrl { get; }

    Task<IReadOnlyList<string>> GetTypesAsync(CancellationToken ct = default);

    Task<DictSearchResult> SearchAsync(DictQuery query, CancellationToken ct = default);

    Task<DictItem> GetByIdAsync(int id, CancellationToken ct = default);

    /// <summary>返回新记录的 id_no。</summary>
    Task<int> CreateAsync(DictWriteRequest request, CancellationToken ct = default);

    Task UpdateAsync(int id, DictWriteRequest request, CancellationToken ct = default);

    Task DeleteAsync(int id, CancellationToken ct = default);
}

/// <summary>服务返回 code != 0、HTTP 非成功或响应不是合法 JSON 时抛出。</summary>
public sealed class DictServiceException : Exception
{
    public DictServiceException(string message) : base(message) { }
    public DictServiceException(string message, Exception inner) : base(message, inner) { }
}
