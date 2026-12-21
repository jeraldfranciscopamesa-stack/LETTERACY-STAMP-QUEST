LETTERACY - offline Android app with GeckoView

The Android app bundles Mozilla GeckoView (its own browser engine) and the
game's web files and fonts inside the APK. It does not use Android System
WebView. The engine is ARM64-only; the app supports Android 8.0 (API 26) and
newer.

The macOS desktop app source is in `macOS`. Every push also starts the
`Build macOS app` GitHub Actions workflow. Download `LETTERACY-macOS` from the
completed run's Artifacts section to get the unsigned macOS app ZIP. No Mac is
needed to start or download the hosted build. For trusted distribution without
Gatekeeper warnings, the app must be signed and notarized with an Apple
Developer ID.

Build an APK with GitHub Actions:
1. Open Actions and run "Build APK" (or push a commit to start it).
2. Download the letteracy-apk artifact from the completed workflow and unzip it.
   The debug APK is named app-debug.apk.

Offline play, accounts, settings, and progress are stored on the device in
GeckoView's app-private browser profile. They persist across app restarts, but
are removed if Android clears the app's data or the app is uninstalled. They
are not written back into the installed APK. Class sharing/email and configured
AI services need an internet connection; the local game and coach do not.

The postman designer and its outfits work offline. Uniform, hat, face, bag,
badge, and postman name choices are saved with the player's local progress.

After the first sign-in, a postman-led walkthrough introduces the map, stamp
quests, ink, hints, shop, and final quest. Use the `?` button to replay it. The
mascot artwork is bundled with the game for offline use.

The quest hub includes a tall, scrollable anime-inspired world map with shaded
terrain, a winding road, world mailboxes, and the Final Boss castle. The
postman advances to the next checkpoint when a new stamp is earned. Stops
unlock in order, and the Final Boss opens after all nine stamps are collected.

The `windows` folder contains a portable x64 Windows app built with Electron.
Its EXE includes its own Chromium engine and a landscape-first interface; it
does not depend on WebView2 or a separately installed browser. Run the "Build
Windows app" GitHub Actions workflow and download the LETTERACY-Windows
artifact to get the EXE. The portable app is unsigned, so SmartScreen may show
a first-run warning.
