const windows = new Map();

export function send(response, status, body, headers = {}) {
  response.statusCode = status;
  response.setHeader('Content-Type', 'application/json; charset=utf-8');
  response.setHeader('Cache-Control', 'no-store');
  if (status === 429) response.setHeader('Retry-After', '60');
  for (const [key, value] of Object.entries(headers)) response.setHeader(key, value);
  response.end(JSON.stringify(body));
}

export function cors(request, response) {
  const origin = request.headers.origin;
  if (!origin) return true;
  const allowed = new Set((process.env.DALAL_WEB_ORIGINS ?? '')
    .split(',').map((value) => value.trim()).filter(Boolean));
  const ownOrigin = `https://${request.headers.host}`;
  if (origin !== ownOrigin && !allowed.has(origin)) return false;
  response.setHeader('Vary', 'Origin');
  response.setHeader('Access-Control-Allow-Origin', origin);
  response.setHeader('Access-Control-Allow-Methods', 'POST, OPTIONS');
  response.setHeader('Access-Control-Allow-Headers', 'Authorization, Content-Type');
  return true;
}

export function takeRateLimit(key, limit, durationMs = 60_000) {
  const now = Date.now();
  const value = windows.get(key);
  if (!value || value.until <= now) {
    windows.set(key, { count: 1, until: now + durationMs });
    return true;
  }
  if (value.count >= limit) return false;
  value.count += 1;
  return true;
}

export async function readJson(request, maxBytes = 64_000) {
  if (request.body && typeof request.body === 'object') return request.body;
  let size = 0;
  const chunks = [];
  for await (const chunk of request) {
    size += chunk.length;
    if (size > maxBytes) throw new Error('payload_too_large');
    chunks.push(chunk);
  }
  return JSON.parse(Buffer.concat(chunks).toString('utf8'));
}

export async function authenticate(request, fetcher = fetch) {
  const token = /^Bearer ([\w.-]{1,4096})$/.exec(request.headers.authorization ?? '')?.[1];
  const firebaseKey = process.env.FIREBASE_API_KEY;
  const firebaseProject = process.env.FIREBASE_PROJECT_ID;
  if (!token || !firebaseKey || !firebaseProject) return null;
  try {
    const claims = JSON.parse(Buffer.from(token.split('.')[1], 'base64url').toString());
    if (claims.aud !== firebaseProject ||
        claims.iss !== `https://securetoken.google.com/${firebaseProject}`) return null;
    const url = new URL('https://identitytoolkit.googleapis.com/v1/accounts:lookup');
    url.searchParams.set('key', firebaseKey);
    const result = await fetcher(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ idToken: token }),
      signal: AbortSignal.timeout(6_000),
    });
    if (!result.ok) return null;
    const user = (await result.json()).users?.[0];
    return user?.localId && !user.disabled ? { uid: user.localId, token } : null;
  } catch {
    return null;
  }
}

export function clientKey(request, uid) {
  const forwarded = request.headers['x-forwarded-for'];
  const ip = typeof forwarded === 'string' ? forwarded.split(',')[0].trim() : 'unknown';
  return `${uid}:${ip}`;
}
