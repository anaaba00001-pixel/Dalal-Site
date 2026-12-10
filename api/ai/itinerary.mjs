import { authenticate, clientKey, cors, readJson, send, takeRateLimit } from '../_shared.mjs';

export default async function handler(request, response) {
  if (!cors(request, response)) return send(response, 403, { error: 'origin_denied' });
  if (request.method === 'OPTIONS') return response.writeHead(204).end();
  if (request.method !== 'POST') return send(response, 405, { error: 'method_not_allowed' });

  const user = await authenticate(request);
  if (!user) return send(response, 401, { error: 'sign_in_required' });
  if (!takeRateLimit(`ai:${clientKey(request, user.uid)}`, 6)) {
    return send(response, 429, { error: 'limit' });
  }
  const geminiKey = process.env.GEMINI_API_KEY;
  if (!geminiKey) return send(response, 503, { error: 'not_configured' });

  try {
    const body = await readJson(request, 80_000);
    const prompt = typeof body?.prompt === 'string' ? body.prompt.trim() : '';
    if (prompt.length < 20 || prompt.length > 60_000) {
      return send(response, 400, { error: 'invalid_prompt' });
    }
    const url = new URL('https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash:generateContent');
    url.searchParams.set('key', geminiKey);
    const upstream = await fetch(url, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        contents: [{ parts: [{ text: prompt }] }],
        generationConfig: { temperature: 0.4, responseMimeType: 'application/json' },
      }),
      signal: AbortSignal.timeout(25_000),
    });
    if (upstream.status === 429) return send(response, 429, { error: 'limit' });
    if (!upstream.ok) return send(response, 502, { error: 'ai_unavailable' });
    const data = await upstream.json();
    const text = data.candidates?.[0]?.content?.parts?.[0]?.text;
    if (typeof text !== 'string' || !text.trim()) {
      return send(response, 502, { error: 'invalid_ai_response' });
    }
    return send(response, 200, { text });
  } catch {
    return send(response, 502, { error: 'ai_unavailable' });
  }
}
