using System.Text.Json.Serialization;

namespace Vms.Client.Models;

/// <summary>
/// 字典行：对应 dict-service 查询接口返回的 snake_case 字段
/// （GET /dict/search 的 items 元素、GET /dict/:id 的 data）。
/// 写接口用 <see cref="DictWriteRequest"/>，字段名是 camelCase，不能混用。
/// </summary>
public sealed class DictItem
{
    [JsonPropertyName("id_no")]
    public int IdNo { get; set; }

    [JsonPropertyName("dict_type")]
    public string DictType { get; set; } = "";

    [JsonPropertyName("dict_code")]
    public string DictCode { get; set; } = "";

    [JsonPropertyName("dict_label")]
    public string DictLabel { get; set; } = "";

    [JsonPropertyName("dict_sort")]
    public int DictSort { get; set; }

    [JsonPropertyName("parent_id")]
    public int ParentId { get; set; }

    [JsonPropertyName("is_default")]
    public int IsDefault { get; set; }

    [JsonPropertyName("is_status")]
    public int IsStatus { get; set; }

    [JsonPropertyName("note_msg")]
    public string? NoteMsg { get; set; }

    [JsonPropertyName("ext_json")]
    public string? ExtJson { get; set; }

    [JsonPropertyName("create_time")]
    public string? CreateTime { get; set; }

    [JsonPropertyName("modify_time")]
    public string? ModifyTime { get; set; }

    [JsonPropertyName("create_by")]
    public string? CreateBy { get; set; }

    [JsonPropertyName("modify_by")]
    public string? ModifyBy { get; set; }

    // ---- 仅界面展示用，服务不序列化这些属性 ----

    [JsonIgnore]
    public string StatusText => IsStatus == 1 ? "启用" : "停用";

    [JsonIgnore]
    public bool IsEnabledStatus => IsStatus == 1;

    [JsonIgnore]
    public bool IsDisabledStatus => !IsEnabledStatus;

    [JsonIgnore]
    public string DefaultText => IsDefault == 1 ? "是" : "否";

    [JsonIgnore]
    public string ParentText => ParentId == 0 ? "根节点" : ParentId.ToString();

    [JsonIgnore]
    public string CreateTimeText => string.IsNullOrWhiteSpace(CreateTime) ? "-" : CreateTime;

    [JsonIgnore]
    public string ModifyTimeText => string.IsNullOrWhiteSpace(ModifyTime) ? "-" : ModifyTime;

    [JsonIgnore]
    public string NoteText => string.IsNullOrWhiteSpace(NoteMsg) ? "-" : NoteMsg;
}

/// <summary>
/// 写接口（POST /dict、PUT /dict/:id、批量接口）的请求体。
/// 字段按接口约定使用 camelCase；可为 null 的可选字段由序列化器忽略，
/// 避免 PUT 整行覆盖时把"未填写"错误地写成空串。
/// </summary>
public sealed class DictWriteRequest
{
    public string DictType { get; set; } = "";
    public string DictCode { get; set; } = "";
    public string DictLabel { get; set; } = "";
    public int DictSort { get; set; }
    public int ParentId { get; set; }
    public int IsDefault { get; set; }
    public int IsStatus { get; set; } = 1;
    public string? NoteMsg { get; set; }
    public string? ExtJson { get; set; }
    public string? CreateBy { get; set; }
    public string? ModifyBy { get; set; }
}

/// <summary>GET /dict/search 的 data 结构。</summary>
public sealed class DictSearchResult
{
    [JsonPropertyName("total")]
    public int Total { get; set; }

    [JsonPropertyName("offset")]
    public int Offset { get; set; }

    [JsonPropertyName("size")]
    public int Size { get; set; }

    [JsonPropertyName("items")]
    public List<DictItem> Items { get; set; } = [];
}

/// <summary>POST /dict 成功返回的 data 结构；PUT/DELETE 也复用（忽略 affected）。</summary>
public sealed class DictWriteResult
{
    [JsonPropertyName("id")]
    public int Id { get; set; }

    [JsonPropertyName("affected")]
    public int Affected { get; set; }
}

/// <summary>dict-service 统一响应信封：{"code":0,"msg":"","data":{...}}。</summary>
internal sealed class DictApiEnvelope<T>
{
    [JsonPropertyName("code")]
    public int Code { get; set; }

    [JsonPropertyName("msg")]
    public string? Msg { get; set; }

    [JsonPropertyName("data")]
    public T? Data { get; set; }
}
