[CmdletBinding()] param([Parameter(Mandatory=$true)][string]$PackageDirectory)
$ErrorActionPreference="Stop"
$exe=Join-Path $PackageDirectory "Qylock.Windows.exe"
$qtHostExe=Join-Path $PackageDirectory "Qylock.ThemeHost.exe"
$themes=Join-Path $PackageDirectory "Themes"
if(-not(Test-Path $exe)){throw "Published WPF executable is missing: $exe"}
if(-not(Test-Path $qtHostExe)){throw "Published Qt Quick theme host is missing: $qtHostExe"}
if(-not(Test-Path $themes)){throw "Theme payload directory is missing: $themes"}
$themeRoot=[IO.Path]::GetFullPath($themes).TrimEnd([IO.Path]::DirectorySeparatorChar)+[IO.Path]::DirectorySeparatorChar
$entries=@(Get-ChildItem -LiteralPath $themes -Force -Recurse)
$reparse=@($entries | Where-Object {($_.Attributes -band [IO.FileAttributes]::ReparsePoint) -ne 0})
if($reparse.Count -gt 0){throw "Theme package contains $($reparse.Count) reparse-point entries; refusing an unsafe theme payload."}
$metadata=@(Get-ChildItem -LiteralPath $themes -Recurse -File -Filter "metadata.desktop")
$previews=@(Get-ChildItem $themes -Recurse -File | Where-Object {$_.Name -in @("preview.jpg","preview.png")})
$main=@(Get-ChildItem $themes -Recurse -File -Filter "Main.qml")
if($metadata.Count -lt 40){throw "Expected all upstream theme entries; found only $($metadata.Count)"}
if($metadata.Count -ne $previews.Count){throw "Theme metadata/preview count mismatch: $($metadata.Count) metadata, $($previews.Count) previews"}
if($metadata.Count -ne $main.Count){throw "Theme metadata/QML count mismatch: $($metadata.Count) metadata, $($main.Count) Main.qml files"}
foreach($item in $metadata){
  $themeDirectory=Split-Path -Parent $item.FullName
  $resolvedDirectory=[IO.Path]::GetFullPath($themeDirectory)
  if(-not $resolvedDirectory.StartsWith($themeRoot,[StringComparison]::OrdinalIgnoreCase)){throw "Theme metadata escaped the packaged theme root: $($item.FullName)"}
  if(-not (Test-Path -LiteralPath (Join-Path $themeDirectory "Main.qml") -PathType Leaf)){throw "Theme is missing Main.qml: $themeDirectory"}
  $preview=@("preview.jpg","preview.png") | Where-Object {Test-Path -LiteralPath (Join-Path $themeDirectory $_) -PathType Leaf}
  if(-not $preview){throw "Theme is missing a supported preview: $themeDirectory"}
}
$unexpected=@(Get-ChildItem $themes -Recurse -File | Where-Object {$_.Extension -in @(".mp4",".png",".jpg",".ttf",".otf")})
if($unexpected.Count -eq 0){throw "Expected original theme media/fonts were not packaged"}
Write-Host "Package validation passed: $($metadata.Count) themes, $($previews.Count) previews, $($main.Count) QML scenes and original theme media."
