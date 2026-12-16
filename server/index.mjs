import { createServer } from 'node:http';
import { randomBytes, randomUUID } from 'node:crypto';

const PORT = Number(process.env.PORT || 8080);
const sessions = new Map();
const config = () => {
  const { TIKTOK_CLIENT_KEY: key, TIKTOK_CLIENT_SECRET: secret, TIKTOK_REDIRECT_URI: redirect } = process.env;
  if (!key || !secret || !redirect) throw Object.assign(new Error('TikTok developer credentials are not configured.'), { status: 503 });
  return { key, secret, redirect };
};
const send = (res, status, body) => {
  res.writeHead(status, { 'content-type': 'application/json', 'cache-control': 'no-store',
    'access-control-allow-origin': process.env.CORS_ORIGIN || '*' });
  res.end(JSON.stringify(body));
};
async function postForm(url, data) {
  const response = await fetch(url, { method: 'POST',
    headers: { 'content-type': 'application/x-www-form-urlencoded' },
    body: new URLSearchParams(data) });
  const body = await response.json();
  if (!response.ok || body.error) throw new Error(body.error_description || body.error || 'TikTok API error');
  return body;
}
const server = createServer(async (req, res) => {
  if (req.method === 'OPTIONS') {
    res.writeHead(204, { 'access-control-allow-origin': process.env.CORS_ORIGIN || '*',
      'access-control-allow-methods': 'GET,POST,OPTIONS', 'access-control-allow-headers': 'content-type' });
    return res.end();
  }
  const url = new URL(req.url, 'http://localhost');
  try {
    if (req.method === 'GET' && url.pathname === '/health') return send(res, 200, { ok: true });
    if (req.method === 'POST' && url.pathname === '/api/tiktok/qr') {
      const { key } = config();
      const state = randomBytes(24).toString('hex');
      const ticket = randomBytes(18).toString('hex');
      const qr = await postForm('https://open.tiktokapis.com/v2/oauth/get_qrcode/', {
        client_key: key, scope: 'user.info.basic', state });
      const qrUrl = new URL(qr.scan_qrcode_url);
      qrUrl.searchParams.set('client_ticket', ticket);
      const id = randomUUID();
      sessions.set(id, { token: qr.token, ticket, state, status: 'new', created: Date.now() });
      return send(res, 200, { session_id: id, qr_url: qrUrl.toString(), status: 'new' });
    }
    const match = url.pathname.match(/^\/api\/tiktok\/qr\/([0-9a-f-]+)$/i);
    if (req.method === 'GET' && match) {
      const { key, secret, redirect } = config();
      const session = sessions.get(match[1]);
      if (!session) return send(res, 404, { error: 'QR session not found' });
      if (Date.now() - session.created > 300000) {
        sessions.delete(match[1]); return send(res, 200, { status: 'expired' });
      }
      if (session.status !== 'confirmed') {
        const check = await postForm('https://open.tiktokapis.com/v2/oauth/check_qrcode/', {
          client_key: key, client_secret: secret, token: session.token });
        if (check.client_ticket && check.client_ticket !== session.ticket) throw new Error('client_ticket verification failed');
        session.status = check.status || 'new';
        if (session.status === 'confirmed') {
          if (check.client_ticket !== session.ticket || check.state !== session.state) throw new Error('TikTok QR integrity check failed');
          let code = null;
          const callbackValue = check.redirect_uri || check.code;
          if (callbackValue) {
            if (callbackValue.startsWith('http://') || callbackValue.startsWith('https://')) {
              code = new URL(callbackValue).searchParams.get('code');
            } else {
              code = callbackValue;
            }
          }
          if (!code) throw new Error('Authorization code missing');
          const tokens = await postForm('https://open.tiktokapis.com/v2/oauth/token/', {
            client_key: key, client_secret: secret, code, grant_type: 'authorization_code', redirect_uri: redirect });
          session.accessToken = tokens.access_token;
          session.refreshToken = tokens.refresh_token;
          session.openId = tokens.open_id;
          const profileResponse = await fetch('https://open.tiktokapis.com/v2/user/info/?fields=display_name,avatar_url,open_id', {
            headers: { authorization: 'Bearer ' + tokens.access_token } });
          const profile = await profileResponse.json();
          session.displayName = profile?.data?.user?.display_name || 'TikTok account connected';
        }
      }
      return send(res, 200, { status: session.status,
        display_name: session.status === 'confirmed' ? session.displayName : undefined });
    }
    return send(res, 404, { error: 'Not found' });
  } catch (err) { return send(res, err.status || 502, { error: err.message || 'Internal error' }); }
});
server.listen(PORT, () => process.stdout.write('NOVA TikTok auth backend listening on ' + PORT + '\n'));
