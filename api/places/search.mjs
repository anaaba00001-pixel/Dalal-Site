import { authenticate, clientKey, cors, readJson, send, takeRateLimit } from '../_shared.mjs';

const fields = 'places.id,places.displayName,places.formattedAddress,places.attributions';

export default async function handler(request, response) {
  if (!cors(request, response)) return send(response, 403, { error: 'origin_denied' });
  if (request.method === 'OPTIONS') return response.writeHead(204).end();
  if (request.method !== 'POST') return send(response, 405, { error: 'method_not_allowed' });

  const user = await authenticate(request);
  if (!user) return send(response, 401, { error: 'sign_in_required' });
  if (!takeRateLimit(`places:${clientKey(request, user.uid)}`, 12)) {
    return send(response, 429, { error: 'limit' });
  }
  const googleKey = process.env.GOOGLE_PLACES_API_KEY;
  if (!googleKey) return send(response, 503, { error: 'not_configured' });

  try {
    const body = await readJson(request, 2_048);
    const query = typeof body?.query === 'string' ? body.query.trim() : '';
    if (query.length < 2 || query.length > 150) {
      return send(response, 400, { error: 'invalid_query' });
    }
    const upstream = await fetch('https://places.googleapis.com/v1/places:searchText', {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': googleKey,
        'X-Goog-FieldMask': fields,
      },
      body: JSON.stringify({ textQuery: query, languageCode: 'ar', regionCode: 'SA', pageSize: 12 }),
      signal: AbortSignal.timeout(10_000),
    });
    if (upstream.status === 429) return send(response, 429, { error: 'limit' });
    if (!upstream.ok) return send(response, 502, { error: 'places_unavailable' });
    const data = await upstream.json();
    const places = (data.places ?? []).filter((place) => place.id && place.displayName?.text)
      .map((place) => ({
        id: place.id,
        name: place.displayName.text,
        address: place.formattedAddress ?? '',
        attributions: (place.attributions ?? []).filter((item) => item.provider)
          .map((item) => ({ name: item.provider, url: item.providerUri ?? '' })),
      }));
    return send(response, 200, { places });
  } catch {
    return send(response, 502, { error: 'search_unavailable' });
  }
}
