# NOVA Live Studio — Cloudflare Worker

This Worker replaces the Express/Railway deployment path.

## Cloudflare setup
1. Create a KV namespace named `NOVA_SESSIONS`.
2. In the Worker settings, bind that namespace using variable name `NOVA_SESSIONS`.
3. Add these Worker secrets: `TIKTOK_CLIENT_KEY`, `TIKTOK_CLIENT_SECRET`, `TIKTOK_REDIRECT_URI`.
4. Set `TIKTOK_QR_SCOPES=user.info.basic` as a variable if needed.
5. Deploy this Worker. Check `https://YOUR-WORKER-DOMAIN/health`; it must return `{"ok":true,...}`.
6. Set the GitHub Actions repository variable `NOVA_API_BASE_URL` to the Worker HTTPS URL, then build the APK again.

## Routes
- `GET /health`
- `POST /api/tiktok/qr`
- `GET /api/tiktok/qr/:id`

## Important
This is a development integration scaffold. It does not persist TikTok access/refresh tokens and does not implement a production account/session system or distributed rate limiting. Do not use it for public production accounts until those controls are implemented. TikTok Login Kit access also does not grant permission to publish TikTok LIVE; that permission requires separate TikTok approval.
