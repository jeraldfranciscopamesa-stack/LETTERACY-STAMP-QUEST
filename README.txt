LETTERACY - offline Android app with GeckoView

The Android app bundles Mozilla GeckoView (its own browser engine) and the
game's web files and fonts inside the APK. It does not use Android System
WebView. The engine is ARM64-only; the app supports Android 8.0 (API 26) and
newer.

Build an APK with GitHub Actions:
1. Upload all files from this folder, including .github, to a GitHub repository.
2. Open Actions and run "Build APK" (or push a commit to start it).
3. Download the letteracy-apk artifact from the completed workflow and unzip it.
   The debug APK is named app-debug.apk.

Offline play, accounts, settings, and progress are stored on the device in
GeckoView's app-private browser profile. They persist across app restarts, but
are removed if Android clears the app's data or the app is uninstalled. They
are not written back into the installed APK. Class sharing/email and configured
AI services need an internet connection; the local game and coach do not.
