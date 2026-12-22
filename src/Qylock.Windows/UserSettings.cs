using System.IO;
using System.Text.Json;
namespace Qylock.Windows;
public sealed class UserSettings {
 public string? SelectedThemeId {get;set;}
 static string PathName=>Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData),"Qylock","settings.json");
 public static UserSettings Load(){try{if(File.Exists(PathName))return JsonSerializer.Deserialize<UserSettings>(File.ReadAllText(PathName))??new();}catch(IOException){}catch(JsonException){}return new();}
 public void Save(){var dir=Path.GetDirectoryName(PathName)!;Directory.CreateDirectory(dir);var tmp=PathName+".tmp";File.WriteAllText(tmp,JsonSerializer.Serialize(this,new JsonSerializerOptions{WriteIndented=true}));File.Move(tmp,PathName,true);}
}