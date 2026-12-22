[CmdletBinding()] param([ValidateSet("win-x64")][string]$Runtime="win-x64",[switch]$SkipInstaller)
$ErrorActionPreference="Stop"
$root=Split-Path -Parent $PSScriptRoot
$project=Join-Path $root "src/Qylock.Windows/Qylock.Windows.csproj"
$publish=Join-Path $root "artifacts/publish/$Runtime"
$qtBuild=Join-Path $root "artifacts/qt-build"
$qtOut=Join-Path $root "artifacts/qt-host"
$hostBuildExe=Join-Path $qtBuild "bin/Qylock.ThemeHost.exe"
$hostExe=Join-Path $qtOut "Qylock.ThemeHost.exe"
$zip=Join-Path $root "artifacts/Qylock-Windows-$Runtime-portable.zip"
if(-not (Get-Command cmake -ErrorAction SilentlyContinue)){throw "CMake is required to build the Qt Quick host"}
if(-not $env:QT_ROOT_DIR){throw "QT_ROOT_DIR is missing. Install the Qt 6.8 MSVC kit first."}
cmake -S (Join-Path $root "qt-host") -B $qtBuild -DCMAKE_PREFIX_PATH="$env:QT_ROOT_DIR"
if($LASTEXITCODE -ne 0){throw "Qt CMake configure failed"}
cmake --build $qtBuild --config Release
if($LASTEXITCODE -ne 0){throw "Qt Quick host compilation failed"}
if(-not (Test-Path $hostBuildExe)){throw "Qt Quick host executable was not produced: $hostBuildExe"}
if(Test-Path $qtOut){Remove-Item $qtOut -Recurse -Force}
New-Item -ItemType Directory -Force $qtOut|Out-Null
Copy-Item $hostBuildExe $qtOut
Copy-Item (Join-Path $qtBuild "bin/qml") $qtOut -Recurse -Force
$windeploy=Get-Command windeployqt.exe -ErrorAction SilentlyContinue
if(-not $windeploy){throw "windeployqt.exe was not found; install the Qt MSVC kit"}
& $windeploy.Source --release --qmldir (Join-Path $root "themes") --dir $qtOut $hostExe
if($LASTEXITCODE -ne 0){throw "Qt theme module deployment failed"}
& $windeploy.Source --release --qmldir (Join-Path $root "qt-host/qml") --dir $qtOut $hostExe
if($LASTEXITCODE -ne 0){throw "Qt runtime deployment failed"}
$env:QT_QPA_PLATFORM="offscreen"
& $hostExe --validate-all (Join-Path $root "themes")
$validationExit=$LASTEXITCODE
Remove-Item Env:\QT_QPA_PLATFORM -ErrorAction SilentlyContinue
if($validationExit -ne 0){throw "One or more upstream QML themes failed import/syntax validation"}
dotnet publish $project -c Release -r $Runtime --self-contained true -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -p:EnableCompressionInSingleFile=true -o $publish
if($LASTEXITCODE -ne 0){throw "dotnet publish failed"}
Copy-Item (Join-Path $qtOut "*") $publish -Recurse -Force
& (Join-Path $PSScriptRoot "validate-windows-package.ps1") -PackageDirectory $publish
if($LASTEXITCODE -ne 0){throw "Windows package validation failed"}
if(Test-Path $zip){Remove-Item $zip -Force}
Compress-Archive -Path (Join-Path $publish "*") -DestinationPath $zip -CompressionLevel Optimal
if(-not $SkipInstaller){$iscc=Get-Command ISCC.exe -ErrorAction SilentlyContinue;if($iscc){& $iscc.Source "/DAppVersion=0.2.0" "/DPublishDir=$publish" (Join-Path $root "installer/qylock-windows.iss");if($LASTEXITCODE -ne 0){throw "Inno Setup failed"}}else{Write-Warning "Inno Setup 6 not found; portable ZIP was built."}}
Write-Host "Portable package: $zip"

# Emit a SHA-256 manifest for distribution integrity checks.
$manifest=Join-Path $root "artifacts/SHA256SUMS.txt"
$files=@($zip)
$installer=Join-Path $root "artifacts/Qylock-Windows-Setup.exe"
if(Test-Path $installer){$files+= $installer}
$lines=foreach($file in $files){
    $hash=(Get-FileHash -Algorithm SHA256 $file).Hash.ToLowerInvariant()
    "$hash  $(Split-Path $file -Leaf)"
}
$lines | Set-Content -Path $manifest -Encoding ascii
Write-Host "SHA-256 manifest: $manifest"
