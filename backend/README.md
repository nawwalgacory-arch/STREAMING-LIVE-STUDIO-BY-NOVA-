# NOVA TikTok QR Auth Service

Node.js 20+ backend for TikTok Login Kit QR Code Authorization v2.

## Setup
1. Copy `.env.example` to `.env`.
2. Set `TIKTOK_CLIENT_KEY`, `TIKTOK_CLIENT_SECRET`, and `TIKTOK_REDIRECT_URI` to the values registered for NOVA in TikTok for Developers. The redirect URI must exactly match the registered value.
3. Set `ALLOWED_ORIGINS` to a comma-separated allow-list of exact browser origins. Native Android requests without an Origin header are accepted; browser origins are rejected unless listed.
4. Run `npm install`, then `npm start`.
5. Set Flutter build define `NOVA_API_BASE_URL=https://your-server`.
6. For GitHub Actions APK builds, add the repository Actions variable `NOVA_API_BASE_URL` with the deployed HTTPS backend base URL. Without this variable, the APK builds but TikTok QR login will show that the NOVA server is not configured.

## Routes
- `GET /health`
- `POST /api/tiktok/qr` creates a short-lived QR session.
- `GET /api/tiktok/qr/:id` polls TikTok and completes authorization after ticket validation.

## Important deployment gate
This service is an integration scaffold. Its session and account maps are in-memory and are lost on restart; they are not suitable for production or multiple instances. Before real users, replace them with a persistent encrypted database, encrypt tokens at rest, add session ownership/device binding, a shared rate-limit store for multi-instance deployments, audit logging with secret redaction, HTTPS, and operational monitoring. The current per-process rate limits are a development safeguard only. Do not deploy public production auth with the in-memory store.

TikTok Login Kit authorization is not permission to publish TikTok LIVE. Live publishing access must be separately approved by TikTok.
