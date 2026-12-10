import { clientKey, cors, readJson, send, takeRateLimit } from '../_shared.mjs';

export default async function handler(request, response) {
  if (!cors(request, response)) return send(response, 403, { error: 'origin_denied' });
  if (request.method === 'OPTIONS') return response.writeHead(204).end();
  if (request.method !== 'POST') return send(response, 405, { error: 'method_not_allowed' });
  if (!takeRateLimit(`telemetry:${clientKey(request, 'guest')}`, 10, 60_000)) {
    return send(response, 429, { error: 'limit' });
  }
  try {
    const body = await readJson(request, 16_000);
    const clean = (value, max) => typeof value === 'string'
      ? value.replace(/[\r\u0000-\u001f]+/g, ' ').slice(0, max) : '';
    const event = {
      level: 'error',
      event: 'client_error',
      message: clean(body?.message, 1000),
      stack: clean(body?.stack, 6000),
      source: clean(body?.source, 100),
      path: clean(body?.path, 300),
      release: body?.release === true,
      timestamp: new Date().toISOString(),
    };
    if (!event.message) return send(response, 400, { error: 'invalid_event' });
    console.error(JSON.stringify(event));
    return send(response, 202, { accepted: true });
  } catch {
    return send(response, 400, { error: 'invalid_event' });
  }
}
