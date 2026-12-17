# STREAMING LIVE STUDIO BY NOVA — TikTok Edition

Flutter app focused on TikTok LIVE production for Android (landscape).

## Current Android scope
- TikTok LIVE is the only destination in the app's entry screen.
- TikTok QR Authorization v2 integration scaffold.
- NOVA studio workspace: scenes, sources, camera preview, Android screen-capture preview, audio controls, and chat panel.
- Camera preview uses the device camera after the operating system grants camera permission.
- Screen Capture uses the Android system MediaProjection consent dialog.
- NOVA SUPER HD GRAPHICS output profiles.

## TikTok connection
See [backend/README.md](backend/README.md) and [docs/TIKTOK_ACCOUNT_CONNECTION.md](docs/TIKTOK_ACCOUNT_CONNECTION.md). QR login requires a registered TikTok Developer app, Login Kit enabled, Client Key, Client Secret, and a registered Redirect URI configured on the backend.

The Android release workflow passes the GitHub Actions repository variable `NOVA_API_BASE_URL` to Flutter as `--dart-define=NOVA_API_BASE_URL=...`. Configure that variable with the public HTTPS base URL of the deployed NOVA backend. If it is empty, the APK can still build, but TikTok QR connection will show that the server is not configured.

The backend must be deployed over HTTPS and configured with its TikTok credentials before real authorization can work. Never put TikTok Client Secret in the APK or commit it to this repository.

## Important LIVE limitation
TikTok Login Kit authenticates a TikTok user and grants only the approved Login Kit scopes. It does **not** grant permission to publish a TikTok LIVE broadcast. LIVE publishing requires a separate TikTok-approved integration/API or an authorized streaming workflow. The START LIVE control remains disabled until a real, approved broadcast pipeline is implemented and tested.

## Graphics limitation
Graphics profiles configure NOVA's own preview/stream output. They cannot universally change the internal renderer or unlock higher FPS in arbitrary third-party games.

## Build
GitHub Actions builds the Android release APK and checks backend JavaScript syntax. See Actions for the latest build status.
