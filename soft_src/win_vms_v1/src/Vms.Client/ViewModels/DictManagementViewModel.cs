using System.Collections.ObjectModel;
using Vms.Client.Models;
using Vms.Client.Services;

namespace Vms.Client.ViewModels;

/// <summary>
/// 「系统管理 · 数据字典管理」页面视图模型。
///
/// 项目约定：不使用 ICommand/RelayCommand，页面事件处理器直接 await 这里的
/// XxxAsync 方法；属性变更统一走 ObservableObject.SetProperty。
/// 所有 HTTP 错误都收敛成 Message + IsError，由页面底部提示条显示，
/// 不让网络异常捅到 App.UnhandledException（那会弹致命错误框）。
/// </summary>
public sealed class DictManagementViewModel : ObservableObject
{
    /// <summary>接口规定 /dict/search 的 size 上限是 200；页面每页取 20 条。</summary>
    public const int PageSize = 20;

    private readonly IDictService _service;
    private readonly string _transportName;

    private string _dictTypeFilter = "";
    private string _dictCodeFilter = "";
    private string _labelFilter = "";
    private int _dictTypeIndex;
    private int _statusFilterIndex;
    private int _total;
    private int _offset;
    private bool _isBusy;
    private string _message = "就绪";
    private bool _isError;

    // ---- 编辑表单状态 ----
    private int _editingId;
    private string _formDictType = "";
    private string _formDictCode = "";
    private string _formDictLabel = "";
    private string _formDictSort = "0";
    private string _formParentId = "0";
    private int _formDefaultIndex;
    private int _formStatusIndex = 1;
    private string _formNoteMsg = "";
    private string _formExtJson = "";
    private string _formOperator = "admin";
    private string _formError = "";

    public DictManagementViewModel(IDictService service, string transportName = "HTTP 直连")
    {
        _service = service;
        _transportName = transportName;
        var op = Environment.GetEnvironmentVariable("VMS_DICT_OPERATOR");
        if (!string.IsNullOrWhiteSpace(op))
            _formOperator = op;
        Types.Add("（全部类型）");
    }

    // ------------------------------- 列表 -------------------------------

    public ObservableCollection<DictItem> Items { get; } = [];

    /// <summary>字典类型下拉：第 0 项是"（全部类型）"，其余来自 /dict/types。</summary>
    public ObservableCollection<string> Types { get; } = [];

    public string DictTypeFilter
    {
        get => _dictTypeFilter;
        set => SetProperty(ref _dictTypeFilter, value);
    }

    public string DictCodeFilter
    {
        get => _dictCodeFilter;
        set => SetProperty(ref _dictCodeFilter, value);
    }

    public string LabelFilter
    {
        get => _labelFilter;
        set => SetProperty(ref _labelFilter, value);
    }

    public int DictTypeIndex
    {
        get => _dictTypeIndex;
        set
        {
            if (!SetProperty(ref _dictTypeIndex, value)) return;
            DictTypeFilter = value <= 0 || value >= Types.Count ? "" : Types[value];
        }
    }

    /// <summary>0=全部，1=启用，2=停用。</summary>
    public int StatusFilterIndex
    {
        get => _statusFilterIndex;
        set => SetProperty(ref _statusFilterIndex, value);
    }

    public int Total
    {
        get => _total;
        private set
        {
            if (!SetProperty(ref _total, value)) return;
            OnPropertyChanged(nameof(PageText));
            OnPropertyChanged(nameof(CanGoPrev));
            OnPropertyChanged(nameof(CanGoNext));
        }
    }

    public int Offset
    {
        get => _offset;
        private set
        {
            if (!SetProperty(ref _offset, value)) return;
            OnPropertyChanged(nameof(PageText));
            OnPropertyChanged(nameof(CanGoPrev));
            OnPropertyChanged(nameof(CanGoNext));
        }
    }

    public int PageIndex => Offset / PageSize + 1;

    public int PageCount => Math.Max(1, (Total + PageSize - 1) / PageSize);

    public string PageText => $"第 {PageIndex} / {PageCount} 页 · 共 {Total} 条";

    public bool CanGoPrev => Offset > 0;

    public bool CanGoNext => Offset + PageSize < Total;

    public bool IsBusy
    {
        get => _isBusy;
        private set
        {
            if (!SetProperty(ref _isBusy, value)) return;
            OnPropertyChanged(nameof(IsEmpty));
        }
    }

    /// <summary>列表为空且不在加载中 —— 用于显示空状态占位（而不是一片空白表格）。</summary>
    public bool IsEmpty => !IsBusy && Items.Count == 0;

    /// <summary>页头 KPI：当前结果总数 / 本页行数 / 字典类型数。</summary>
    public int PageRowCount => Items.Count;

    public int TypeCount => Math.Max(0, Types.Count - 1);

    public string Message
    {
        get => _message;
        private set => SetProperty(ref _message, value);
    }

    public bool IsError
    {
        get => _isError;
        private set => SetProperty(ref _isError, value);
    }

    /// <summary>底部提示条显示服务地址，便于现场确认连的是直连还是 biz 通道。</summary>
    public string EndpointText => _service.BaseUrl;

    /// <summary>当前通道（直连 HTTP / biz → nginx），由 MainViewModel 传入。</summary>
    public string TransportText => _transportName;

    // ------------------------------- 表单 -------------------------------

    /// <summary>0 表示新增；非 0 为正在编辑的 id_no。</summary>
    public int EditingId
    {
        get => _editingId;
        private set
        {
            if (!SetProperty(ref _editingId, value)) return;
            OnPropertyChanged(nameof(FormTitle));
        }
    }

    public string FormTitle => EditingId == 0 ? "新增字典项" : $"编辑字典项（ID {EditingId}）";

    public string FormDictType { get => _formDictType; set => SetProperty(ref _formDictType, value); }
    public string FormDictCode { get => _formDictCode; set => SetProperty(ref _formDictCode, value); }
    public string FormDictLabel { get => _formDictLabel; set => SetProperty(ref _formDictLabel, value); }

    /// <summary>用字符串承载数字输入，便于先校验再转换，避免 TextBox 绑定 int 时的输入中断。</summary>
    public string FormDictSort { get => _formDictSort; set => SetProperty(ref _formDictSort, value); }

    public string FormParentId { get => _formParentId; set => SetProperty(ref _formParentId, value); }

    public int FormDefaultIndex { get => _formDefaultIndex; set => SetProperty(ref _formDefaultIndex, value); }
    public int FormStatusIndex { get => _formStatusIndex; set => SetProperty(ref _formStatusIndex, value); }
    public string FormNoteMsg { get => _formNoteMsg; set => SetProperty(ref _formNoteMsg, value); }
    public string FormExtJson { get => _formExtJson; set => SetProperty(ref _formExtJson, value); }
    public string FormOperator { get => _formOperator; set => SetProperty(ref _formOperator, value); }

    public string FormError
    {
        get => _formError;
        private set
        {
            if (!SetProperty(ref _formError, value)) return;
            OnPropertyChanged(nameof(HasFormError));
        }
    }

    public bool HasFormError => !string.IsNullOrWhiteSpace(FormError);

    // ------------------------------- 操作 -------------------------------

    /// <summary>首次进入页面时加载类型下拉 + 第一页数据。</summary>
    public async Task InitializeAsync(CancellationToken ct = default)
    {
        await LoadTypesAsync(ct);
        await SearchAsync(0, ct);
    }

    private async Task LoadTypesAsync(CancellationToken ct)
    {
        try
        {
            var types = await _service.GetTypesAsync(ct);
            foreach (var old in Types.Skip(1).ToList())
                Types.Remove(old);
            foreach (var t in types)
                Types.Add(t);
            OnPropertyChanged(nameof(TypeCount));
        }
        catch (Exception ex)
        {
            // 类型下拉失败不阻断列表查询：用户仍可用编码/标签条件检索。
            ReportError("加载字典类型失败", ex);
        }
    }

    /// <summary>按当前过滤条件查询指定 offset 的一页。</summary>
    public async Task SearchAsync(int offset = 0, CancellationToken ct = default)
    {
        IsBusy = true;
        try
        {
            var status = StatusFilterIndex switch { 1 => 1, 2 => 0, _ => (int?)null };
            var result = await _service.SearchAsync(
                new DictQuery(
                    DictTypeFilter.Trim(),
                    DictCodeFilter.Trim(),
                    LabelFilter.Trim(),
                    status,
                    Math.Max(0, offset),
                    PageSize),
                ct);

            Items.Clear();
            foreach (var item in result.Items)
                Items.Add(item);
            OnPropertyChanged(nameof(PageRowCount));
            OnPropertyChanged(nameof(IsEmpty));

            Total = result.Total;
            Offset = result.Offset;
            ReportOk($"查询完成，共 {Total} 条");
        }
        catch (Exception ex)
        {
            ReportError("查询失败", ex);
        }
        finally
        {
            IsBusy = false;
        }
    }

    public async Task NextPageAsync(CancellationToken ct = default) => await SearchAsync(Offset + PageSize, ct);

    public async Task PrevPageAsync(CancellationToken ct = default) => await SearchAsync(Math.Max(0, Offset - PageSize), ct);

    public void ResetFilters()
    {
        DictTypeIndex = 0;
        DictTypeFilter = "";
        DictCodeFilter = "";
        LabelFilter = "";
        StatusFilterIndex = 0;
    }

    public void BeginCreate()
    {
        EditingId = 0;
        FormDictType = "";
        FormDictCode = "";
        FormDictLabel = "";
        FormDictSort = "0";
        FormParentId = "0";
        FormDefaultIndex = 0;
        FormStatusIndex = 1; // 接口默认 isStatus = 1
        FormNoteMsg = "";
        FormExtJson = "";
        FormError = "";
    }

    public void BeginEdit(DictItem item)
    {
        ArgumentNullException.ThrowIfNull(item);
        EditingId = item.IdNo;
        FormDictType = item.DictType;
        FormDictCode = item.DictCode;
        FormDictLabel = item.DictLabel;
        FormDictSort = item.DictSort.ToString();
        FormParentId = item.ParentId.ToString();
        FormDefaultIndex = item.IsDefault == 1 ? 1 : 0;
        FormStatusIndex = item.IsStatus == 1 ? 1 : 0;
        FormNoteMsg = item.NoteMsg ?? "";
        FormExtJson = item.ExtJson ?? "";
        FormError = "";
    }

    /// <summary>
    /// 提交新增/编辑。返回 true 表示成功（页面据此关闭对话框）。
    /// PUT 是整行覆盖：未填的可选字段一律传 null，由服务端写成 NULL。
    /// </summary>
    public async Task<bool> SaveAsync(CancellationToken ct = default)
    {
        var error = ValidateForm();
        if (error is not null)
        {
            FormError = error;
            return false;
        }

        var isCreate = EditingId == 0;
        var request = new DictWriteRequest
        {
            DictType = FormDictType.Trim(),
            DictCode = FormDictCode.Trim(),
            DictLabel = FormDictLabel.Trim(),
            DictSort = int.Parse(FormDictSort.Trim()),
            ParentId = int.Parse(FormParentId.Trim()),
            IsDefault = FormDefaultIndex == 1 ? 1 : 0,
            IsStatus = FormStatusIndex == 1 ? 1 : 0,
            NoteMsg = string.IsNullOrWhiteSpace(FormNoteMsg) ? null : FormNoteMsg.Trim(),
            ExtJson = string.IsNullOrWhiteSpace(FormExtJson) ? null : FormExtJson.Trim(),
            CreateBy = isCreate ? FormOperator.Trim() : null,
            ModifyBy = isCreate ? null : FormOperator.Trim(),
        };

        IsBusy = true;
        try
        {
            if (isCreate)
            {
                var id = await _service.CreateAsync(request, ct);
                await LoadTypesAsync(ct);   // 新建的可能是全新类型，下拉要同步
                await SearchAsync(0, ct);   // 新记录排序未知，回到第一页保证能看到
                ReportWriteResult($"新增成功，ID = {id}");
            }
            else
            {
                await _service.UpdateAsync(EditingId, request, ct);
                await LoadTypesAsync(ct);
                await SearchAsync(Offset, ct);
                ReportWriteResult($"更新成功，ID = {EditingId}");
            }
            FormError = "";
            return true;
        }
        catch (Exception ex)
        {
            FormError = ex.Message;
            ReportError(isCreate ? "新增失败" : "更新失败", ex);
            return false;
        }
        finally
        {
            IsBusy = false;
        }
    }

    /// <summary>删除一行；删掉本页最后一条时自动退回上一页，避免停在本页空列表。</summary>
    public async Task DeleteAsync(DictItem item, CancellationToken ct = default)
    {
        ArgumentNullException.ThrowIfNull(item);
        IsBusy = true;
        try
        {
            await _service.DeleteAsync(item.IdNo, ct);
            var target = Items.Count == 1 && Offset > 0 ? Offset - PageSize : Offset;
            await SearchAsync(Math.Max(0, target), ct);
            ReportWriteResult($"已删除 ID = {item.IdNo}");
        }
        catch (Exception ex)
        {
            ReportError("删除失败", ex);
        }
        finally
        {
            IsBusy = false;
        }
    }

    private string? ValidateForm()
    {
        if (string.IsNullOrWhiteSpace(FormDictType)) return "字典类型不能为空";
        if (FormDictType?.Trim().Length > 64) return "字典类型最长 64 字符";
        if (string.IsNullOrWhiteSpace(FormDictCode)) return "字典编码不能为空";
        if (FormDictCode?.Trim().Length > 64) return "字典编码最长 64 字符";
        if (string.IsNullOrWhiteSpace(FormDictLabel)) return "字典标签不能为空";
        if (FormDictLabel?.Trim().Length > 128) return "字典标签最长 128 字符";
        if (!TryParseRange(FormDictSort, 0, 99_999_999, out _)) return "排序值需为 0..99999999 的整数";
        if (!TryParseRange(FormParentId, 0, 99_999_999, out _)) return "父级 ID 需为 0..99999999 的整数（0=根节点）";
        if (string.IsNullOrWhiteSpace(FormOperator)) return "操作人不能为空（写入 create_by / modify_by）";
        if (FormOperator?.Trim().Length > 32) return "操作人最长 32 字符";
        if (FormNoteMsg?.Trim().Length > 512) return "备注最长 512 字符";
        return null;
    }

    private static bool TryParseRange(string text, int min, int max, out int value)
        => int.TryParse(text?.Trim(), out value) && value >= min && value <= max;

    private void ReportOk(string text)
    {
        Message = text;
        IsError = false;
    }

    /// <summary>写操作成功后紧跟着的列表刷新若失败，仍然要让用户知道"数据已写入"。</summary>
    private void ReportWriteResult(string success)
    {
        if (IsError)
            Message = $"{success}；但列表刷新失败：{Message}";
        else
            ReportOk(success);
    }

    private void ReportError(string context, Exception ex)
    {
        Message = $"{context}：{ex.Message}";
        IsError = true;
        System.Diagnostics.Debug.WriteLine($"[DictManagement] {context}: {ex}");
    }
}
