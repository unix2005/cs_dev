using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;
using Microsoft.UI.Xaml.Input;
using Vms.Client.Models;
using Vms.Client.ViewModels;

namespace Vms.Client.Views;

/// <summary>
/// 数据字典管理页。事件处理器只做两件事：取行 / 弹对话框，业务全部交给 ViewModel。
/// 服务实例由 App 上的 MainViewModel 统一持有，与监控页共用"单窗口一个实例"的约定。
/// </summary>
public sealed partial class DictManagementPage : Page
{
    public DictManagementViewModel ViewModel { get; }

    private DictItem? _pendingDelete;

    public DictManagementPage()
    {
        var main = ((App)Application.Current).ViewModel;
        ViewModel = new DictManagementViewModel(main.DictService, main.DictTransportName);
        InitializeComponent();
        Loaded += OnPageLoaded;
    }

    private async void OnPageLoaded(object sender, RoutedEventArgs e)
    {
        Loaded -= OnPageLoaded;
        await ViewModel.InitializeAsync();
    }

    private async void Search_Click(object sender, RoutedEventArgs e)
        => await ViewModel.SearchAsync(0);

    private async void Reset_Click(object sender, RoutedEventArgs e)
    {
        ViewModel.ResetFilters();
        await ViewModel.SearchAsync(0);
    }

    /// <summary>过滤框回车即查询，键盘操作不必在输入框和按钮之间来回切换。</summary>
    private async void Filter_KeyDown(object sender, KeyRoutedEventArgs e)
    {
        if (e.Key != Windows.System.VirtualKey.Enter) return;
        await ViewModel.SearchAsync(0);
    }

    private async void Refresh_Click(object sender, RoutedEventArgs e)
        => await ViewModel.SearchAsync(ViewModel.Offset);

    private async void PrevPage_Click(object sender, RoutedEventArgs e)
        => await ViewModel.PrevPageAsync();

    private async void NextPage_Click(object sender, RoutedEventArgs e)
        => await ViewModel.NextPageAsync();

    private async void Create_Click(object sender, RoutedEventArgs e)
    {
        ViewModel.BeginCreate();
        await ShowEditDialogAsync();
    }

    private async void EditRow_Click(object sender, RoutedEventArgs e)
    {
        if ((sender as Button)?.DataContext is not DictItem item) return;
        ViewModel.BeginEdit(item);
        await ShowEditDialogAsync();
    }

    private async Task ShowEditDialogAsync()
    {
        EditDialog.XamlRoot = XamlRoot;
        await EditDialog.ShowAsync();
    }

    private async void EditDialog_PrimaryButtonClick(ContentDialog sender, ContentDialogButtonClickEventArgs e)
    {
        // 校验/写库是异步的：拿 deferral 拖住对话框，失败时 e.Cancel 阻止关闭，
        // 让用户能直接看到 FormError，不必重新填一遍。
        var deferral = e.GetDeferral();
        try
        {
            if (!await ViewModel.SaveAsync())
                e.Cancel = true;
        }
        finally
        {
            deferral.Complete();
        }
    }

    private async void DeleteRow_Click(object sender, RoutedEventArgs e)
    {
        if ((sender as Button)?.DataContext is not DictItem item) return;

        _pendingDelete = item;
        DeleteTargetText.Text = $"ID {item.IdNo} · {item.DictType} / {item.DictCode} · {item.DictLabel}";
        DeleteDialog.XamlRoot = XamlRoot;
        var result = await DeleteDialog.ShowAsync();
        if (result == ContentDialogResult.Primary && _pendingDelete is not null)
            await ViewModel.DeleteAsync(_pendingDelete);
        _pendingDelete = null;
    }
}
