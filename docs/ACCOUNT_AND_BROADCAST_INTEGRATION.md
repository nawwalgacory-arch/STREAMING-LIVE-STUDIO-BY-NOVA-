# NOVA Live Account and Broadcast Integration

## Current app behavior
- Destination selection routes to an account-connection gate.
- TikTok LIVE requires TikTok authorization.
- YouTube LIVE requires Google/YouTube authorization.
- Simultaneous mode requires both accounts.
- The studio-entry button stays disabled until required account states are genuinely verified.
- The current buttons intentionally explain that provider authorization is not configured yet. They do not fake a successful connection.

## TikTok
1. Register NOVA in TikTok for Developers.
2. Enable the appropriate Login Kit product and request only the scopes actually needed.
3. Configure Android package/signing fingerprints and redirect handling; configure desktop OAuth with PKCE.
4. Implement a backend authorization-code exchange and token refresh. Never embed a client secret in the Flutter app or commit it to Git.
5. Validate OAuth state and PKCE, store tokens securely on the server, and expose a minimal session status to the app.
6. Separately request any approved TikTok LIVE publishing API/SDK access. Login Kit authorization alone does not grant permission to start a LIVE broadcast or retrieve a stream URL/key.

## YouTube
1. Create a Google Cloud project and configure the OAuth consent screen.
2. Enable YouTube Data API v3 and request the minimum required scope for live broadcast management.
3. Register Android and desktop OAuth clients as appropriate.
4. Use authorization-code flow with PKCE for public clients; keep confidential credentials on the backend.
5. After authorization, verify the channel identity and required live-streaming eligibility before enabling broadcast controls.

## Broadcast pipeline
- Implement camera/microphone capture and Android screen capture using the platform's supported permission flows.
- Add a real encoder and streaming transport compatible with each provider's approved ingest method.
- Keep platform credentials and stream destinations out of logs and client-side source.
- GO LIVE must remain disabled until capture, encoder, destination authorization, and provider readiness checks all pass.
- For simultaneous streaming, verify both destinations independently and handle partial failure safely.

## Graphics feature limits
NOVA can select its own preview/output resolution, bitrate, and frame rate within device and network capabilities. It cannot universally force third-party games to render at higher resolution or FPS; that requires support from Android, the device vendor, or the game.

## Official references
- TikTok Login Kit: https://developers.tiktok.com/docs/en/login-kit-overview
- TikTok token management: https://developers.tiktok.com/docs/en/login-kit-manage-user-access-tokens
- TikTok developer guidelines: https://developers.tiktok.com/docs/en/our-guidelines-developer-guidelines
- YouTube Live Streaming API: https://developers.google.com/youtube/v3/live
- Google OAuth for installed apps: https://developers.google.com/identity/protocols/oauth2/native-app

## TikTok QR authorization (requested NOVA sign-in method)
Use TikTok Login Kit QR Code Authorization v2 for the desktop/TV-style QR flow:
1. Backend calls `POST https://open.tiktokapis.com/v2/oauth/get_qrcode/` with the registered `client_key`, requested scopes, and a CSRF-protected state.
2. Backend generates and persists a unique `client_ticket`, inserts it into the returned `scan_qrcode_url`, and returns only the QR image payload plus a short-lived session identifier to NOVA.
3. NOVA renders the QR code and displays instructions to scan it in TikTok.
4. Backend polls `POST https://open.tiktokapis.com/v2/oauth/check_qrcode/` using the QR token and server-side `client_secret`. Validate the returned `client_ticket` against the stored ticket.
5. Handle `new`, `scanned`, `confirmed`, `expired`, and error states. On `confirmed`, extract the authorization code and exchange it server-side for tokens.
6. Show the connected account only after token exchange and profile verification succeed. Never expose the QR polling token, client secret, access token, or refresh token in logs or app source.

The QR authorization endpoints require a registered TikTok developer app and backend service. The QR itself is for account authorization only; it does not grant TikTok LIVE broadcast privileges. Request any LIVE publishing access separately and keep GO LIVE gated until the provider's approved publishing path is available.

Official QR guide: https://developers.tiktok.com/docs/en/login-kit-qr-code-authorization
