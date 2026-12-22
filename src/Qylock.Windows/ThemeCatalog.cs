using System.IO;
using System.Text;
namespace Qylock.Windows;
public static class ThemeCatalog {
 public static IReadOnlyList<ThemeItem> Load(string root) {
  if(!Directory.Exists(root)) return [];
  var rootPath=Path.GetFullPath(root);
  if((File.GetAttributes(rootPath)&FileAttributes.ReparsePoint)!=0) return [];
  var options=new EnumerationOptions {
   RecurseSubdirectories=true,
   AttributesToSkip=FileAttributes.ReparsePoint,
   IgnoreInaccessible=true,
   ReturnSpecialDirectories=false
  };
  return Directory.EnumerateFiles(rootPath,"metadata.desktop",options)
   .Select(path=>Create(rootPath,Path.GetDirectoryName(path)!,path))
   .Where(x=>x is not null).Cast<ThemeItem>()
   .OrderBy(x=>x.Name,StringComparer.CurrentCultureIgnoreCase).ToArray();
 }
 static ThemeItem? Create(string root,string dir,string metadata) {
  var relative=Path.GetRelativePath(root,Path.GetFullPath(dir));
  if(Path.IsPathRooted(relative)||relative==".."||relative.StartsWith(".."+Path.DirectorySeparatorChar,StringComparison.Ordinal)) return null;
  if((File.GetAttributes(metadata)&FileAttributes.ReparsePoint)!=0) return null;
  var id=relative.Replace(Path.DirectorySeparatorChar,'/');
  var data=Parse(metadata);
  var preview=new[]{"preview.jpg","preview.png","screenshot.png","background.png"}
   .Select(x=>Path.Combine(dir,x)).FirstOrDefault(File.Exists);
  if(preview is null||(File.GetAttributes(preview)&FileAttributes.ReparsePoint)!=0)return null;
  var fallback=Path.GetFileName(dir);
  return new ThemeItem { Id=id, Name=data.GetValueOrDefault("Name",Humanize(fallback)),
   Description=data.GetValueOrDefault("Description","Original Qylock theme preview."),
   Author=data.GetValueOrDefault("Author","Qylock contributor"),DirectoryPath=dir,PreviewPath=preview };
 }
 static Dictionary<string,string> Parse(string path) {
  var d=new Dictionary<string,string>(StringComparer.OrdinalIgnoreCase);
  foreach(var line in File.ReadLines(path,Encoding.UTF8)){var s=line.Trim();if(s.Length==0||s.StartsWith('#')||s.StartsWith('['))continue;var i=s.IndexOf('=');if(i>0)d[s[..i].Trim()]=s[(i+1)..].Trim();}
  return d;
 }
 static string Humanize(string id)=>string.Join(' ',id.Replace('_','-').Split('-',StringSplitOptions.RemoveEmptyEntries).Select(x=>char.ToUpperInvariant(x[0])+x[1..]));
}