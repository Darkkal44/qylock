using System.Diagnostics;
using System.IO;
using System.Windows;
using System.Windows.Controls;
using System.Windows.Media.Imaging;

namespace Qylock.Windows;

public partial class MainWindow : Window
{
    private readonly List<ThemeItem> all;
    private readonly UserSettings settings;

    public MainWindow()
    {
        InitializeComponent();
        all = ThemeCatalog.Load(Path.Combine(AppContext.BaseDirectory, "Themes")).ToList();
        settings = UserSettings.Load();
        ThemeList.ItemsSource = all;
        ThemeList.SelectedItem = all.FirstOrDefault(t =>
            t.Id.Equals(settings.SelectedThemeId, StringComparison.OrdinalIgnoreCase))
            ?? all.FirstOrDefault();
        Status.Text = all.Count == 0
            ? "No theme previews found. Run from the published package."
            : $"{all.Count} original theme previews available";
    }

    private void Theme_Changed(object sender, SelectionChangedEventArgs e)
    {
        if (ThemeList.SelectedItem is not ThemeItem theme) return;
        ThemeName.Text = theme.Name;
        ThemeDescription.Text = theme.Description;
        ThemeAuthor.Text = "Designed by " + theme.Author;
        ThemeId.Text = theme.Id;
        try
        {
            var bitmap = new BitmapImage();
            bitmap.BeginInit();
            bitmap.CacheOption = BitmapCacheOption.OnLoad;
            bitmap.UriSource = new Uri(theme.PreviewPath);
            bitmap.EndInit();
            Preview.Source = bitmap;
        }
        catch (Exception ex)
        {
            Preview.Source = null;
            Status.Text = "Preview failed: " + ex.Message;
        }
        settings.SelectedThemeId = theme.Id;
        try { settings.Save(); }
        catch (IOException ex) { Status.Text = "Could not save selection: " + ex.Message; }
    }

    private void Search_Changed(object sender, TextChangedEventArgs e)
    {
        var query = SearchBox.Text.Trim();
        var matches = string.IsNullOrEmpty(query)
            ? all
            : all.Where(t => t.Name.Contains(query, StringComparison.OrdinalIgnoreCase)
                || t.Description.Contains(query, StringComparison.OrdinalIgnoreCase)
                || t.Id.Contains(query, StringComparison.OrdinalIgnoreCase)).ToList();
        var selectedId = (ThemeList.SelectedItem as ThemeItem)?.Id;
        ThemeList.ItemsSource = matches;
        ThemeList.SelectedItem = matches.FirstOrDefault(t => t.Id == selectedId) ?? matches.FirstOrDefault();
        Status.Text = $"{matches.Count} of {all.Count} themes";
    }

    private void Lock_Click(object sender, RoutedEventArgs e)
    {
        try { WindowsLockService.Lock(); }
        catch (Exception ex)
        {
            MessageBox.Show(this, ex.Message, "Unable to lock Windows",
                MessageBoxButton.OK, MessageBoxImage.Error);
        }
    }

    private void Settings_Click(object sender, RoutedEventArgs e) => Open("ms-settings:lockscreen");

    private void OpenTheme_Click(object sender, RoutedEventArgs e)
    {
        if (ThemeList.SelectedItem is ThemeItem theme) Open(theme.DirectoryPath);
    }

    private void LivePreview_Click(object sender, RoutedEventArgs e)
    {
        if (ThemeList.SelectedItem is not ThemeItem theme) return;
        var host = Path.Combine(AppContext.BaseDirectory, "Qylock.ThemeHost.exe");
        if (!File.Exists(host))
        {
            MessageBox.Show(this, "The Qt Quick theme host is missing. Rebuild or reinstall Qylock.",
                "Live preview unavailable", MessageBoxButton.OK, MessageBoxImage.Warning);
            return;
        }
        if (!File.Exists(Path.Combine(theme.DirectoryPath, "Main.qml")))
        {
            MessageBox.Show(this, "This theme does not contain a Main.qml file.",
                "Live preview unavailable", MessageBoxButton.OK, MessageBoxImage.Information);
            return;
        }
        try
        {
            var start = new ProcessStartInfo(host)
            {
                UseShellExecute = false,
                WorkingDirectory = AppContext.BaseDirectory
            };
            start.ArgumentList.Add(theme.DirectoryPath);
            Process.Start(start);
        }
        catch (Exception ex)
        {
            MessageBox.Show(this, ex.Message, "Could not start live preview",
                MessageBoxButton.OK, MessageBoxImage.Error);
        }
    }

    private void Open(string path)
    {
        try { Process.Start(new ProcessStartInfo(path) { UseShellExecute = true }); }
        catch (Exception ex)
        {
            MessageBox.Show(this, ex.Message, "Could not open",
                MessageBoxButton.OK, MessageBoxImage.Warning);
        }
    }
}
