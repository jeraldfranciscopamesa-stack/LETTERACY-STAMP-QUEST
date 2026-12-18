LETTERACY for macOS

This is a native macOS app shell that displays the bundled game in Apple's
WKWebView. The game files and fonts are included locally. Offline play, music,
and the coach work without internet. Class sharing/email and configured AI
services need internet access.

The app serves its bundled files only on 127.0.0.1. WKWebView uses its
persistent app-private website-data store, so accounts, settings, and progress
survive app restarts. Clearing app website data or removing the app may remove
that data; it is not written back into the app bundle.

Build without owning a Mac (hosted GitHub Actions):
1. Upload the contents of this letteracy-macos folder to a GitHub repository.
2. Open Actions and run "Build macOS app", or push a commit to start it.
3. Download and unzip the LETTERACY-macOS artifact from the completed run.
   The ZIP contains the built Letteracy.app.

The automated build is unsigned. For local personal use, macOS may require
Control-click > Open the first time. Gatekeeper may still block unsigned apps
under stricter settings. For distribution to other people without warnings,
sign and notarize the app with an Apple Developer ID.

Build locally on a Mac:
1. Open Letteracy.xcodeproj with Xcode 14 or newer.
2. Select the Letteracy target and choose My Mac as the run destination.
3. Set your Apple development team under Signing & Capabilities, then press
   Run. For distribution, use Product > Archive and sign/export the app.

This project was prepared on Windows, which does not include Xcode or the
macOS SDK. The .app must be built and signed on a Mac.
