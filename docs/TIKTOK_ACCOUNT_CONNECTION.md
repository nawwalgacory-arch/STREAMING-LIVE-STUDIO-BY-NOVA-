# TikTok account connection and GO LIVE flow

## Required user journey

1. User selects **TikTok LIVE** (or TikTok + YouTube).
2. NOVA shows a dedicated **Connect TikTok account** screen before opening the studio.
3. User taps **Connect with TikTok** and completes TikTok's official authorization/consent flow.
4. NOVA shows the authorized account identity and a clear connected/disconnected state.
5. Only after account connection and live-destination readiness checks does NOVA enable **GO LIVE**.
6. GO LIVE starts the configured broadcast and reports real connection/stream status. It must never show "LIVE" just because the button was tapped.
7. User can disconnect the account; tokens must be revoked/deleted safely where supported.

## Security requirements

- Use TikTok Login Kit / OAuth 2.0, not a password field that asks users to type their TikTok password into NOVA.
- Validate OAuth state; use PKCE for public clients where required.
- Exchange authorization codes and manage/refresh tokens through a secure backend.
- Never embed a TikTok client secret or long-lived refresh token in the Flutter app, APK, or Windows executable.
- Request only approved scopes and only the minimum permissions needed.
- Store credentials securely; redact tokens from logs and diagnostics.

## Important distinction: login is not live-stream permission

TikTok Login Kit can authenticate a user and provide the scopes approved for the registered app. That alone does not grant NOVA permission to create a TikTok LIVE broadcast or obtain a stream destination/key. Live streaming must use an officially available and approved TikTok LIVE integration for the app/account. If TikTok has not approved that capability, NOVA must explain the limitation and must not pretend a broadcast has started.

## Developer setup required before production OAuth

The app owner must register NOVA in TikTok for Developers, enable Login Kit, configure platform details and redirect URIs, and complete any required review/approval. Client credentials must be provisioned to the secure backend through server-side environment secrets, never committed to this repository.

Official references:
- https://developers.tiktok.com/docs/en/login-kit-overview
- https://developers.tiktok.com/docs/en/login-kit-manage-user-access-tokens
- https://developers.tiktok.com/docs/en/our-guidelines-developer-guidelines
