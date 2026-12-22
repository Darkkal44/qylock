; Qylock Windows installer
#ifndef AppVersion
#define AppVersion "0.1.0"
#endif
#ifndef PublishDir
#define PublishDir "..\artifacts\publish\win-x64"
#endif
[Setup]
AppId={{B4E8A2A1-61E1-4B20-9A6B-7B3F8C2D1101}
AppName=Qylock for Windows
AppVersion={#AppVersion}
AppPublisher=Qylock contributors
DefaultDirName={localappdata}\Programs\Qylock
DefaultGroupName=Qylock
UninstallDisplayIcon={app}\Qylock.Windows.exe
ArchitecturesInstallIn64BitMode=x64compatible
PrivilegesRequired=lowest
OutputDir=..\artifacts
OutputBaseFilename=Qylock-Windows-Setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
[Files]
Source: "{#PublishDir}\*"; DestDir: "{app}"; Flags: recursesubdirs ignoreversion
[Icons]
Name: "{group}\Qylock for Windows"; Filename: "{app}\Qylock.Windows.exe"
Name: "{autodesktop}\Qylock for Windows"; Filename: "{app}\Qylock.Windows.exe"; Tasks: desktopicon
[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"
[Run]
Filename: "{app}\Qylock.Windows.exe"; Description: "Launch Qylock for Windows"; Flags: postinstall nowait skipifsilent
