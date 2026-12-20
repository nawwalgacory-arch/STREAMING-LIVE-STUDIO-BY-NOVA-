const JSON_HEADERS = { "content-type": "application/json; charset=utf-8", "cache-control": "no-store" };
const corsHeaders = { "access-control-allow-origin": "*", "access-control-allow-methods": "GET,POST,OPTIONS", "access-control-allow-headers": "content-type" };
const json = (data, status = 200) => new Response(JSON.stringify(data), { status, headers: { ...JSON_HEADERS, ...corsHeaders } });
const randomId = (bytes = 32) => {
  const data = new Uint8Array(bytes);
  crypto.getRandomValues(data);
  return btoa(String.fromCharCode(...data)).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/g, "");
};
async function postForm(url, fields) {
  const response = await fetch(url, {
    method: "POST",
    headers: { "content-type": "application/x-www-form-urlencoded", "cache-control": "no-cache" },
    body: new URLSearchParams(fields),
    signal: AbortSignal.timeout(15000)
  });
  const body = await response.json();
  if (!response.ok || body.error) throw new Error(body.error_description || body.error || "TikTok request failed");
  return body;
}
function configOk(env) {
  return Boolean(env.TIKTOK_CLIENT_KEY && env.TIKTOK_CLIENT_SECRET && env.TIKTOK_REDIRECT_URI &&
    /^https:\/\//i.test(env.TIKTOK_REDIRECT_URI));
}
export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (request.method === "OPTIONS") return new Response(null, { headers: corsHeaders });
    if (url.pathname === "/health" && request.method === "GET") {
      return json({ ok: true, service: "nova-tiktok-auth-cloudflare" });
    }
    if (!url.pathname.startsWith("/api/tiktok/")) return json({ error: "Not found" }, 404);
    if (!configOk(env)) return json({ error: "TikTok Client Key, Client Secret, atau Redirect URI belum diatur pada Cloudflare Worker Secrets/Variables." }, 503);
    if (!env.NOVA_SESSIONS) return json({ error: "KV binding NOVA_SESSIONS belum dipasang." }, 503);

    if (url.pathname === "/api/tiktok/qr" && request.method === "POST") {
      try {
        const state = randomId(24);
        const qr = await postForm("https://open.tiktokapis.com/v2/oauth/get_qrcode/", {
          client_key: env.TIKTOK_CLIENT_KEY,
          scope: env.TIKTOK_QR_SCOPES || "user.info.basic",
          state
        });
        if (!qr.scan_qrcode_url || !qr.token) throw new Error("TikTok tidak mengembalikan QR URL dan token polling.");
        const id = randomId();
        const ticket = randomId(24);
        const qrUrl = new URL(qr.scan_qrcode_url);
        qrUrl.searchParams.set("client_ticket", ticket);
        await env.NOVA_SESSIONS.put("session:" + id, JSON.stringify({
          token: qr.token, ticket, state, status: "new", createdAt: Date.now()
        }), { expirationTtl: 300 });
        return json({ session_id: id, qr_url: qrUrl.toString(), expires_in: 300 });
      } catch (e) {
        return json({ error: e.message || "Gagal meminta QR TikTok." }, 502);
      }
    }

    const match = url.pathname.match(/^\/api\/tiktok\/qr\/([A-Za-z0-9_-]+)$/);
    if (match && request.method === "GET") {
      const id = match[1];
      const raw = await env.NOVA_SESSIONS.get("session:" + id);
      if (!raw) return json({ error: "QR session tidak ditemukan atau kedaluwarsa." }, 404);
      const session = JSON.parse(raw);
      if (session.status === "confirmed") return json({ status: "confirmed", display_name: session.displayName });
      try {
        const result = await postForm("https://open.tiktokapis.com/v2/oauth/check_qrcode/", {
          client_key: env.TIKTOK_CLIENT_KEY,
          client_secret: env.TIKTOK_CLIENT_SECRET,
          token: session.token
        });
        if (result.client_ticket && result.client_ticket !== session.ticket) {
          return json({ error: "Verifikasi QR gagal." }, 409);
        }
        if (result.status === "expired") return json({ status: "expired" });
        if (result.status !== "confirmed") return json({ status: result.status || "new" });
        if (result.client_ticket !== session.ticket) return json({ error: "TikTok confirmation ticket tidak cocok." }, 409);
        const callback = result.redirect_uri || result.code;
        if (!callback) throw new Error("Kode otorisasi TikTok tidak ditemukan.");
        let code = null;
        if (String(callback).startsWith("http")) code = new URL(callback).searchParams.get("code");
        else code = String(callback);
        if (!code) throw new Error("Kode otorisasi TikTok tidak valid.");
        if (result.state && result.state !== session.state) throw new Error("Validasi state TikTok gagal.");
        const tokens = await postForm("https://open.tiktokapis.com/v2/oauth/token/", {
          client_key: env.TIKTOK_CLIENT_KEY,
          client_secret: env.TIKTOK_CLIENT_SECRET,
          code,
          grant_type: "authorization_code",
          redirect_uri: env.TIKTOK_REDIRECT_URI
        });
        const profileResponse = await fetch("https://open.tiktokapis.com/v2/user/info/?fields=display_name,avatar_url", {
          headers: { authorization: "Bearer " + tokens.access_token },
          signal: AbortSignal.timeout(15000)
        });
        const profile = await profileResponse.json();
        if (!profileResponse.ok || profile.error?.code !== "ok") {
          throw new Error(profile.error?.message || "Profil TikTok tidak dapat diverifikasi.");
        }
        session.status = "confirmed";
        session.displayName = profile.data?.user?.display_name || "Akun TikTok";
        // Tokens are deliberately not persisted in this starter worker.
        await env.NOVA_SESSIONS.put("session:" + id, JSON.stringify(session), { expirationTtl: 300 });
        return json({ status: "confirmed", display_name: session.displayName });
      } catch (e) {
        return json({ error: e.message || "Gagal memeriksa status TikTok." }, 502);
      }
    }
    return json({ error: "Not found" }, 404);
  }
};