# STREAMING LIVE STUDIO BY NOVA — TikTok Edition

Flutter app for Android (landscape) and Windows, focused on TikTok LIVE production.

## Current scope
- TikTok LIVE is the only destination in the app's entry screen.
- TikTok QR Authorization v2 integration scaffold.
- NOVA studio workspace: scenes, sources, camera preview, screen-capture preview, audio controls, chat panel.
- Camera preview uses the device camera after the operating system grants camera permission.
- Screen Capture uses the Android system MediaProjection consent dialog; on Windows it captures the primary desktop screen by default through the screen-share plugin. Users can stop sharing from the preview.
- NOVA SUPER HD GRAPHICS output profiles.

## TikTok connection
See [backend/README.md](backend/README.md) and [docs/TIKTOK_ACCOUNT_CONNECTION.md](docs/TIKTOK_ACCOUNT_CONNECTION.md). The QR login requires a registered TikTok Developer app, Login Kit enabled, Client Key, Client Secret, and a registered Redirect URI configured on the backend. The app must be deployed over HTTPS before real authorization can work.

## Important LIVE limitation
TikTok Login Kit authenticates a TikTok user and grants only the approved Login Kit scopes. It does **not** grant permission to publish a TikTok LIVE broadcast. LIVE publishing requires a separate TikTok-approved integration/API or an authorized streaming workflow. The START LIVE control remains disabled until a real, approved broadcast pipeline is implemented and tested.

## Graphics limitation
Graphics profiles configure NOVA's own preview/stream output. They cannot universally change the internal renderer or unlock higher FPS in arbitrary third-party games.

## Build
GitHub Actions builds Android APK and Windows release artifacts. See Actions for the latest build status.
