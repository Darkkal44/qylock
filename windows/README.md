# Qylock for Windows 11

Qylock for Windows is a native Windows companion for browsing and previewing the original Qylock lock-screen themes. It includes a searchable theme library, saved theme selection, preview images, theme-folder access, and a live Qt Quick renderer that loads a theme's upstream `Main.qml`, configuration, local images, fonts, and supported media.

> **Important:** The current Windows port does not replace or skin the protected Windows lock screen. Pressing **Win + L** displays the normal Windows lock screen. The Qylock theme is currently shown in the companion app's preview window only.

## Security and Windows sign-in

Windows remains responsible for the real lock screen and authentication through Windows Hello, PIN, password, or configured security keys.

- **Lock Windows** invokes the native Windows workstation lock API.
- The live QML renderer is a read-only preview, not the protected Windows sign-in desktop.
- Qylock's SDDM compatibility facade ignores login requests. It does not authenticate, store, or forward credentials and provides no PAM service.
- Reboot, suspend, and power-off calls from a theme are no-ops.
- The Windows port does not execute Linux shell commands, SDDM, Quickshell, or PAM.

A separate idle-screen/screensaver experience is a possible safe way to display selected themes while Windows is idle, but it is distinct from replacing the native lock screen and must return control to Windows for secure sign-in. Do not assume this feature is included in the current build unless it is explicitly listed in the release notes.

## Use the app

1. Install or extract the Windows package.
2. Launch `Qylock.Windows.exe`.
3. Browse or search the theme library and select a design. The selection is saved in your user settings.
4. Use **Live QML preview** to open the selected theme in the Qt renderer.
5. Use **Windows lock-screen settings** to open Windows personalization settings, or **Lock Windows** to lock the workstation normally.

## Build from source

### Requirements

- Windows 11
- .NET 8 SDK
- Visual Studio 2022 C++ build tools
- CMake
- Inno Setup 6 (optional, for the installer)
- Qt 6.8 MSVC kit with Qt Quick, Qt Quick Widgets, Qt Quick Controls 2, Qt Shader Tools, Qt Multimedia, and Qt5Compat.GraphicalEffects

From Developer PowerShell at the repository root:

```powershell
./scripts/build-windows.ps1
```

The build compiles the Qt host, deploys its Qt/QML runtime, publishes the WPF companion, and validates the QML source/imports for all included themes. It produces a portable ZIP and, when Inno Setup is installed, a per-user installer. The complete theme tree is bundled, including QML, images, fonts, and videos; package size can be substantial.

For a portable package without the installer:

```powershell
./scripts/build-windows.ps1 -SkipInstaller
```

## Package validation

The Windows package validation script checks that the WPF app, Qt renderer, theme metadata, previews, QML scenes, and original theme media are present:

```powershell
./scripts/validate-windows-package.ps1 -PackageDirectory ./artifacts/publish/win-x64
```

QML compile/import validation is useful for catching build issues, but it is not a substitute for visually testing each theme on Windows.

## Download a repository-hosted installer

Large installers and portable ZIPs are published as GitHub Release assets rather than committed to Git history. Browse the [Qylock Releases page](https://github.com/Asadullah-shz/qylock/releases) for packages that have actually been published.

The Windows build workflow can create downloadable CI artifacts from pushes to the Windows development branch. A successful CI build artifact is not the same as a published GitHub Release; check the workflow and release pages for the current status.

## Compatibility notes

The host supplies Windows-safe user/session models and an SDDM compatibility facade. Themes that depend on Linux-only APIs, custom Quickshell imports, or unavailable optional fonts may need individual adjustments. A theme compiling successfully does not guarantee that every animation, media feature, or layout will render identically on Windows.


## Runtime acceptance

Before describing the Windows port as runtime-tested, complete the hands-on [Windows 11 runtime acceptance checklist](./WINDOWS-11-RUNTIME-ACCEPTANCE.md). CI currently proves compilation, package structure, and QML import validation; it does not verify visual fidelity for every theme or behavior on a live Windows 11 desktop.


## Theme catalog filesystem boundary — 2026-12-19

- Hardened Windows theme discovery to skip reparse-point directories during recursive enumeration, reject a reparse-point theme root/metadata/preview, and verify each theme directory remains beneath the configured theme root.
- This prevents a packaged theme junction or symlink from redirecting catalog discovery or preview loading outside the bundled theme directory. It does not grant theme QML additional privileges; the renderer remains a preview host and still requires Windows runtime acceptance.
- Change pushed to the existing `windows11-port` branch. Windows build CI must confirm compilation/package validation; no live Windows desktop execution was available in this run.
- Exact next task: verify Windows build and installer workflows, then run the hands-on acceptance checklist on Windows 11.
