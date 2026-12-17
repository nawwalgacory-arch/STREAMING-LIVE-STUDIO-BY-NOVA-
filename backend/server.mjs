import 'dotenv/config';
import crypto from 'node:crypto';
import express from 'express';
import helmet from 'helmet';
import cors from 'cors';

const app = express();
app.disable('x-powered-by');
app.use(helmet());
app.use(express.json({ limit: '16kb' }));
const allowedOrigins = (process.env.ALLOWED_ORIGINS || '').split(',').map(x => x.trim()).filter(Boolean);
// Native Android requests may omit Origin. Browser origins must be explicitly allow-listed.
app.use(cors({ origin(origin, cb) {
  if (!origin || allowedOrigins.includes(origin)) return cb(null, true);
  return cb(new Error('Origin not allowed'));
}}));
app.use('/api/tiktok', (_req, res, next) => {
  res.set('Cache-Control', 'no-store, max-age=0');
  res.set('Pragma', 'no-cache');
  next();
});

// Lightweight per-process abuse protection. Use a shared rate-limit store for multi-instance deployments.
const requestBuckets = new Map();
function rateLimit({ windowMs, max, keyPrefix }) {
  return (req, res, next) => {
    const key = keyPrefix + ':' + (req.ip || req.socket.remoteAddress || 'unknown');
    const now = Date.now();
    let bucket = requestBuckets.get(key);
    if (!bucket || bucket.resetAt <= now) {
      bucket = { count: 0, resetAt: now + windowMs };
      requestBuckets.set(key, bucket);
    }
    bucket.count += 1;
    if (bucket.count > max) {
      res.set('Retry-After', String(Math.ceil((bucket.resetAt - now) / 1000)));
      return res.status(429).json({ error: 'Terlalu banyak permintaan. Coba lagi sebentar.' });
    }
    next();
  };
}

const CLIENT_KEY = process.env.TIKTOK_CLIENT_KEY;
const CLIENT_SECRET = process.env.TIKTOK_CLIENT_SECRET;
const REDIRECT_URI = process.env.TIKTOK_REDIRECT_URI;
const SCOPES = process.env.TIKTOK_QR_SCOPES || 'user.info.basic';
const TTL_MS = Math.max(60, Number(process.env.SESSION_TTL_SECONDS || 300)) * 1000;
const sessions = new Map();
const accounts = new Map();

function requiredConfig(res) {
  if (!CLIENT_KEY || !CLIENT_SECRET || !REDIRECT_URI) {
    res.status(503).json({ error: 'TikTok Client Key, Client Secret, or Redirect URI is not configured on the NOVA server.' });
    return false;
  }
  let redirect;
  try { redirect = new URL(REDIRECT_URI); } catch {
    res.status(503).json({ error: 'TikTok Redirect URI on the NOVA server is invalid.' });
    return false;
  }
  if (redirect.protocol !== 'https:') {
    res.status(503).json({ error: 'TikTok Redirect URI must use HTTPS.' });
    return false;
  }
  return true;
}
function randomId(bytes = 32) { return crypto.randomBytes(bytes).toString('base64url'); }
function cleanExpired() {
  const now = Date.now();
  for (const [id, s] of sessions) if (s.expiresAt < now) sessions.delete(id);
}
async function postForm(url, fields) {
  const response = await fetch(url, {
    method: 'POST',
    headers: { 'Content-Type': 'application/x-www-form-urlencoded', 'Cache-Control': 'no-cache' },
    body: new URLSearchParams(fields),
    signal: AbortSignal.timeout(15000),
  });
  const body = await response.json();
  if (!response.ok || body.error) throw new Error(body.error_description || body.error || 'TikTok request failed');
  return body;
}

app.get('/health', (_req, res) => res.json({ ok: true, service: 'nova-tiktok-auth' }));

app.post('/api/tiktok/qr', rateLimit({ windowMs: 10 * 60 * 1000, max: 8, keyPrefix: 'qr-create' }), async (_req, res) => {
  if (!requiredConfig(res)) return;
  cleanExpired();
  try {
    const state = randomId(24);
    const qr = await postForm('https://open.tiktokapis.com/v2/oauth/get_qrcode/', {
      client_key: CLIENT_KEY,
      scope: SCOPES,
      state,
    });
    if (!qr.scan_qrcode_url || !qr.token) throw new Error('TikTok did not return a QR URL and polling token.');
    const sessionId = randomId();
    const clientTicket = randomId(24);
    const scanUrl = new URL(qr.scan_qrcode_url);
    scanUrl.searchParams.set('client_ticket', clientTicket);
    sessions.set(sessionId, {
      token: qr.token, clientTicket, state, status: 'new',
      expiresAt: Date.now() + TTL_MS, displayName: null,
    });
    res.set('Cache-Control', 'no-store').json({
      session_id: sessionId, qr_url: scanUrl.toString(),
      expires_in: Math.floor(TTL_MS / 1000),
    });
  } catch (error) {
    res.status(502).json({ error: error.message });
  }
});

app.get('/api/tiktok/qr/:id', rateLimit({ windowMs: 60 * 1000, max: 45, keyPrefix: 'qr-poll' }), async (req, res) => {
  if (!requiredConfig(res)) return;
  cleanExpired();
  const session = sessions.get(req.params.id);
  if (!session) return res.status(404).json({ error: 'QR session not found or expired.' });
  if (session.status === 'confirmed') {
    return res.set('Cache-Control', 'no-store').json({ status: 'confirmed', display_name: session.displayName });
  }
  if (session.status === 'expired') return res.json({ status: 'expired' });

  try {
    const result = await postForm('https://open.tiktokapis.com/v2/oauth/check_qrcode/', {
      client_key: CLIENT_KEY,
      client_secret: CLIENT_SECRET,
      token: session.token,
    });
    if (result.client_ticket && result.client_ticket !== session.clientTicket) {
      session.status = 'rejected';
      return res.status(409).json({ error: 'QR integrity check failed.' });
    }
    session.status = result.status || 'new';
    if (result.status === 'expired') {
      return res.set('Cache-Control', 'no-store').json({ status: 'expired' });
    }
    if (result.status === 'confirmed') {
      if (result.client_ticket !== session.clientTicket) {
        session.status = 'rejected';
        return res.status(409).json({ error: 'TikTok confirmation ticket did not match.' });
      }
      const callback = result.redirect_uri || result.code;
      if (!callback) throw new Error('TikTok confirmation did not contain an authorization code.');
      const redirect = new URL(callback);
      const code = redirect.searchParams.get('code') || (result.code && !String(result.code).startsWith('http') ? result.code : null);
      if (!code) throw new Error('TikTok confirmation did not contain an authorization code.');
      if (result.state && result.state !== session.state) throw new Error('TikTok state validation failed.');
      const tokens = await postForm('https://open.tiktokapis.com/v2/oauth/token/', {
        client_key: CLIENT_KEY,
        client_secret: CLIENT_SECRET,
        code,
        grant_type: 'authorization_code',
        redirect_uri: REDIRECT_URI,
      });
      const profileResponse = await fetch('https://open.tiktokapis.com/v2/user/info/?fields=display_name,avatar_url', {
        headers: { Authorization: 'Bearer ' + tokens.access_token },
        signal: AbortSignal.timeout(15000),
      });
      const profile = await profileResponse.json();
      if (!profileResponse.ok || profile.error?.code !== 'ok') {
        throw new Error(profile.error?.message || 'Could not verify TikTok profile.');
      }
      const user = profile.data?.user || {};
      session.displayName = user.display_name || 'Akun TikTok';
      session.status = 'confirmed';
      // Temporary in-memory storage for development only. Production must use an encrypted database.
      accounts.set(tokens.open_id, {
        openId: tokens.open_id, accessToken: tokens.access_token,
        refreshToken: tokens.refresh_token,
        accessExpiresAt: Date.now() + Number(tokens.expires_in || 7200) * 1000,
        refreshExpiresAt: Date.now() + Number(tokens.refresh_expires_in || 15552000) * 1000,
        scope: tokens.scope, displayName: session.displayName,
      });
    }
    res.set('Cache-Control', 'no-store').json({
      status: session.status, ...(session.status === 'confirmed' ? { display_name: session.displayName } : {}),
    });
  } catch (error) {
    res.status(502).json({ error: error.message });
  }
});

app.use((err, _req, res, _next) => {
  res.status(403).json({ error: err.message || 'Request rejected.' });
});
const port = Number(process.env.PORT || 8080);
app.listen(port, '0.0.0.0', () => {
  console.log('NOVA TikTok auth service listening on port ' + port);
});
