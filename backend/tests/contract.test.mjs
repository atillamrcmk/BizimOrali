// Çalışan yerel API'nin cevabını contracts/schemas ile karşılaştırır.
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { test } from 'node:test';

const base = process.env.SUPABASE_URL ?? 'http://127.0.0.1:54321';
assert.match(base, /^http:\/\/(127\.0\.0\.1|localhost):/, 'Bu testler yalnızca yerel Supabase içindir.');
const schema = (name) => JSON.parse(readFileSync(new URL(`../../contracts/schemas/${name}.schema.json`, import.meta.url), 'utf8'));
const typeOf = (v) => (v === null ? 'null' : Array.isArray(v) ? 'array' : typeof v);

function check(s, value, path) {
  const allowed = [s.type].flat();
  const actual = typeOf(value);
  const ok = allowed.includes(actual) || (allowed.includes('integer') && Number.isInteger(value));
  assert.ok(ok, `${path}: ${allowed.join('|')} beklendi, ${actual} geldi`);
  if (actual === 'object') {
    for (const key of s.required ?? []) {
      assert.ok(key in value, `${path}.${key} eksik`);
      check(s.properties[key], value[key], `${path}.${key}`);
    }
  }
  if (actual === 'array' && s.items) value.forEach((v, i) => check(s.items, v, `${path}[${i}]`));
}

async function rpc(name, body) {
  const res = await fetch(`${base}/rest/v1/rpc/${name}`, {
    method: 'POST',
    headers: { apikey: process.env.SUPABASE_PUBLISHABLE_KEY, 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  assert.equal(res.status, 200);
  return res.json();
}

test('kart ve detay cevapları sözleşmeye uyar', async () => {
  const cards = await rpc('search_businesses', { p_latitude: 41.03, p_longitude: 28.9, p_limit: 50 });
  assert.ok(cards.length > 0);
  for (const c of cards) check(schema('business-card'), c, `kart ${c.name}`);
  for (const c of cards.slice(0, 10)) {
    const d = await rpc('get_business_details', { p_business_id: c.id, p_latitude: 41.03, p_longitude: 28.9 });
    check(schema('business-details'), d, `detay ${c.name}`);
  }
});
