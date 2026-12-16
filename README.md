# STREAMING LIVE STUDIO BY NOVA

Cross-platform live-production app concept for Android (landscape) and Windows, built with Flutter.

## Current starter scope
- Platform selection: TikTok LIVE, YouTube LIVE, or both.
- Landscape studio workspace with preview, scenes/sources, chat placeholders, and audio controls.
- NOVA black-and-blue theme.
- NOVA SUPER HD GRAPHICS settings page with device-aware quality profiles.

## Important capability notes
- The graphics page currently configures the app's own preview/stream output profile. It does **not** secretly raise the internal rendering quality of arbitrary third-party games or APKs.
- Direct game graphics enhancement depends on Android/vendor support, game APIs, device capabilities, and permissions. A normal app cannot universally inject higher-resolution textures, unlock FPS, or alter another app's renderer.
- TikTok and YouTube live output require authorized platform access and valid stream credentials/API integration. The starter UI does not claim to be connected or broadcasting until that integration is implemented and tested.

## Build
The GitHub Actions workflow creates the Flutter platform folders and builds:
- Android release APK
- Windows release app bundle

See the Actions tab for build artifacts after a successful run.
