# Windows 11 Runtime Acceptance Checklist

This checklist supplements the Windows CI and package-content validation. CI compilation and QML import checks do not replace a hands-on Windows 11 runtime test.

## Test environment

- [ ] Record Windows 11 edition/build, architecture, display scale, GPU, and Qt/.NET package version.
- [ ] Test from a clean install or fresh VM snapshot.
- [ ] Use the latest published installer/portable ZIP; record release URL and SHA-256.
- [ ] Preserve the native Windows sign-in/lock-screen behavior; do not attempt to replace credential UI.

## Installer and app lifecycle

- [ ] Installer launches, completes, and creates expected Start Menu shortcut.
- [ ] Per-user install succeeds without requiring administrator rights (unless installer explicitly documents otherwise).
- [ ] App launches from shortcut and installed executable.
- [ ] App closes cleanly; relaunch does not leave a renderer process hanging.
- [ ] Uninstall removes app files and shortcuts while preserving user settings unless user opts to remove them.
- [ ] Portable ZIP launches when extracted to a path containing spaces.

## Theme library and previews

- [ ] Theme catalog loads without an empty list or unhandled exception.
- [ ] Search by theme name and ID filters the list; clearing search restores all entries.
- [ ] Select a theme, close/reopen app, and verify selection persistence.
- [ ] Preview images display correctly at 100%, 125%, and 150% display scaling.
- [ ] Missing or corrupt preview media shows a readable error and does not crash the app.
- [ ] Open theme folder targets the selected theme directory.

## Live Qt Quick renderer

- [ ] Live preview launches the Qt host for the selected theme.
- [ ] Test representative static, animated, video, font-heavy, and QtGraphicalEffects themes.
- [ ] Verify relative asset paths resolve from the packaged theme directory.
- [ ] Missing optional font/media produces a clear fallback or error instead of a crash.
- [ ] Close renderer and relaunch multiple times; verify no orphan processes.
- [ ] Confirm no Linux shell, SDDM, Quickshell, PAM, or theme-provided power operation executes on Windows.

## Windows security and lock behavior

- [ ] Lock Windows button invokes the native workstation lock API.
- [ ] Win+L still displays the normal protected Windows lock screen.
- [ ] Sign-in remains controlled by Windows Hello/PIN/password.
- [ ] Windows lock-screen settings button opens the correct Settings page.
- [ ] No theme preview accepts, captures, stores, or forwards Windows credentials.

## Evidence required before calling runtime acceptance complete

Attach screenshots of the app, at least three distinct live themes, installer/uninstaller result, and Win+L behavior. Record any failing theme IDs and logs. Mark each check pass/fail/not tested; do not treat CI success as proof of visual correctness.


## Package validation hardening — 2026-12-20

The Windows package validation script now rejects any reparse-point entry in the bundled Themes tree and checks each discovered metadata directory stays beneath the package theme root and contains both Main.qml and a supported preview. This is an automated packaging/filesystem-boundary check; it does not replace the manual live Qt rendering, install/uninstall, DPI, or Win+L acceptance checks below. The push-triggered Windows build and installer workflows are the verification gate for the script change.
