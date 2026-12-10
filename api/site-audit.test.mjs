import assert from 'node:assert/strict';
import { existsSync, readFileSync } from 'node:fs';
import { dirname, resolve } from 'node:path';
import test from 'node:test';
import { fileURLToPath } from 'node:url';

const root = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const read = (path) => readFileSync(resolve(root, path), 'utf8');

test('public SEO, consent and legal files are present', () => {
  const index = read('web/index.html');
  for (const value of ['rel="canonical"', 'property="og:title"', 'name="twitter:card"', 'id="cookie-consent"']) {
    assert.ok(index.includes(value), `missing ${value}`);
  }
  for (const path of ['web/privacy.html', 'web/terms.html', 'web/404.html', 'web/robots.txt', 'web/sitemap.xml', 'web/og-dalal.jpg']) {
    assert.ok(existsSync(resolve(root, path)), `missing ${path}`);
  }
});

test('local links and assets referenced by public HTML exist', () => {
  for (const file of ['web/index.html', 'web/privacy.html', 'web/terms.html', 'web/404.html']) {
    const html = read(file);
    const refs = [...html.matchAll(/(?:href|src)="(\/[^"]+)"/g)].map((match) => match[1]);
    for (const ref of refs) {
      if (ref === '/' || ref.startsWith('/api/')) continue;
      const local = resolve(root, 'web', ref.slice(1).split(/[?#]/)[0]);
      assert.ok(existsSync(local), `${file} has broken local reference ${ref}`);
    }
  }
});

test('secret-bearing mobile config is not committed and security headers are configured', () => {
  assert.equal(existsSync(resolve(root, 'android/app/google-services.json')), false);
  const vercel = read('vercel.json');
  for (const header of ['Strict-Transport-Security', 'Content-Security-Policy', 'X-Frame-Options']) {
    assert.ok(vercel.includes(header), `missing ${header}`);
  }
});

test('registration requires legal consent and anti-spam controls', () => {
  const register = read('lib/screens/auth/register_screen.dart');
  assert.ok(register.includes('_acceptedTerms'));
  assert.ok(register.includes('_website.text.isNotEmpty'));
  assert.ok(register.includes('Duration(seconds: 2)'));
});
