import assert from 'node:assert/strict';
import test from 'node:test';
import aiHandler from './ai/itinerary.mjs';
import placesHandler from './places/search.mjs';

class ResponseMock {
  constructor() { this.headers = {}; this.statusCode = 200; this.body = ''; }
  setHeader(key, value) { this.headers[key] = value; }
  writeHead(status) { this.statusCode = status; return this; }
  end(body = '') { this.body = body; return this; }
  json() { return this.body ? JSON.parse(this.body) : null; }
}

function token() {
  const payload = Buffer.from(JSON.stringify({
    aud: 'dalal-project',
    iss: 'https://securetoken.google.com/dalal-project',
  })).toString('base64url');
  return `header.${payload}.signature`;
}

function request(body, authorized = true) {
  return {
    method: 'POST',
    body,
    headers: {
      host: 'dalal.vercel.app',
      ...(authorized ? { authorization: `Bearer ${token()}` } : {}),
    },
  };
}

test.beforeEach(() => {
  process.env.FIREBASE_API_KEY = 'firebase-key';
  process.env.FIREBASE_PROJECT_ID = 'dalal-project';
  process.env.GOOGLE_PLACES_API_KEY = 'places-key';
  process.env.GEMINI_API_KEY = 'gemini-key';
});

test('places rejects requests without Firebase authentication', async () => {
  const response = new ResponseMock();
  await placesHandler(request({ query: 'حائل' }, false), response);
  assert.equal(response.statusCode, 401);
  assert.equal(response.json().error, 'sign_in_required');
});

test('places validates input after authentication', async (context) => {
  context.mock.method(globalThis, 'fetch', async () => new Response(JSON.stringify({
    users: [{ localId: 'user-1' }],
  }), { status: 200 }));
  const response = new ResponseMock();
  await placesHandler(request({ query: 'x' }), response);
  assert.equal(response.statusCode, 400);
  assert.equal(response.json().error, 'invalid_query');
});

test('AI returns only the model text through the protected endpoint', async (context) => {
  context.mock.method(globalThis, 'fetch', async (url) => {
    if (String(url).includes('accounts:lookup')) {
      return new Response(JSON.stringify({ users: [{ localId: 'user-2' }] }), { status: 200 });
    }
    return new Response(JSON.stringify({
      candidates: [{ content: { parts: [{ text: '{"days":[]}' }] } }],
    }), { status: 200 });
  });
  const response = new ResponseMock();
  await aiHandler(request({ prompt: 'أنشئ خطة رحلة مفصلة وآمنة لزيارة حائل' }), response);
  assert.equal(response.statusCode, 200);
  assert.equal(response.json().text, '{"days":[]}');
});
