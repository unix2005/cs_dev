namespace Vms.Client.Services;

/// <summary>
/// biz 通道抽象：调用方只看到"发一个 biz_type + 一段 JSON，拿回一段 JSON"，
/// 不关心底层是 netd/bizd/native 还是测试替身。这样 BizDictService 可以单测，
/// 也能在 native 不可用时干脆不注册这条通道。
/// </summary>
internal interface IBizTransport
{
    Task<string> CallAsync(string bizType, string paramJson, CancellationToken ct = default);
}
