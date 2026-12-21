LETTERACY for Windows

The Windows app is packaged with Electron. Its portable EXE includes the
Chromium engine and the game's local assets; it does not use Windows WebView2,
Microsoft Edge, or a separately installed browser. The landscape desktop
edition has a horizontal world map, a courier dashboard, and a side navigation
bar.

The app and mascot artwork are bundled for offline play. Player accounts,
settings, and progress are saved in the Windows app's private user-data folder,
not inside the EXE. The portable EXE is unsigned, so Windows SmartScreen may
show a warning when it is first opened.

Build with GitHub Actions:
1. Push the repository to GitHub or open Actions in the LETTERACY repository.
2. Run "Build Windows app" (pushes also start the workflow).
3. Download the LETTERACY-Windows artifact. It contains the portable x64 EXE.

To build locally, install Node.js 24 or newer, open this folder in a terminal,
run `npm install`, then run `npm run dist:win`.
