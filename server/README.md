# NOVA TikTok QR OAuth backend

This service implements TikTok Login Kit QR Authorization v2 for the NOVA client.

## Configure

1. Register NOVA in TikTok for Developers.
2. Add the Login Kit product and enable QR Code Authorization for the app.
3. Set the registered redirect URI and required scopes in the developer console.
4. Copy `.env.example` to `.env` on the server host and fill:
   - `TIKTOK_CLIENT_KEY`
   - `TIKTOK_CLIENT_SECRET`
   - `TIKTOK_REDIRECT_URI` (must match the URI registered with TikTok)
5. Run with Node.js 20 or newer: `npm start`.
6. Build Flutter with `--dart-define=NOVA_API_BASE_URL=https://YOUR-BACKEND-HOST`.

Never put the TikTok client secret in the Flutter app, Git repository, or a public build.

## Endpoints

- `POST /api/tiktok/qr`: requests a real QR URL from TikTok and returns a short-lived session ID.
- `GET /api/tiktok/qr/:sessionId`: polls TikTok's QR status, validates `client_ticket` and OAuth `state`, exchanges a confirmed authorization code, and returns the authorized display name.
- `GET /health`: health check.

The QR session expires after five minutes. The client polls every three seconds. TikTok QR statuses include `new`, `scanned`, `confirmed`, and `expired`.

## Important production hardening

The included server is an integration starter, not a production deployment. It keeps temporary QR sessions and tokens in process memory, so a restart loses them. Before public production use, add authenticated app sessions, rate limiting, persistent encrypted token storage, secure refresh-token rotation, disconnect/revoke handling, audit-safe logging, and a strict CORS origin if a browser client is used. Do not expose the QR session endpoint as an unauthenticated public service.

Login Kit authorization only grants the approved identity scopes. It does not by itself grant TikTok LIVE publishing permission or a stream key. LIVE publishing requires separate eligible/approved TikTok capabilities.
