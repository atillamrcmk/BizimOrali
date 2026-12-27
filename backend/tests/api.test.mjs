// Çalışan YEREL Supabase'e HTTP üzerinden bağlanan uçtan uca testler.
// Çalıştırma: node --test backend/tests/   (önce scripts/start-backend.ps1)
import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { after, before, test } from 'node:test';

const base = process.env.SUPABASE_URL ?? 'http://127.0.0.1:54321';
// Canlı projeye karşı yanlışlıkla çalıştırılmasını engeller.
assert.match(base, /^http:\/\/(127\.0\.0\.1|localhost):/, 'Bu testler yalnızca yerel Supabase içindir.');
const key = process.env.SUPABASE_PUBLISHABLE_KEY;
assert.ok(key, 'SUPABASE_PUBLISHABLE_KEY gerekli (scripts/run-tests.ps1 bunu ayarlar).');

async function call(path, { token, method = 'POST', body, headers = {}, raw } = {}) {
  const res = await fetch(base + path, {
    method,
    headers: { apikey: key, ...(token ? { Authorization: `Bearer ${token}` } : {}), ...(raw ? {} : { 'Content-Type': 'application/json' }), ...headers },
    body: raw ?? (body === undefined ? undefined : JSON.stringify(body)),
  });
  const text = await res.text();
  let data = text;
  try { data = JSON.parse(text); } catch { /* ikili içerik */ }
  return { status: res.status, data };
}
const rpc = (name, body, token) => call(`/rest/v1/rpc/${name}`, { body, token });
const login = async (email, password = 'Test1234!') => {
  const r = await call('/auth/v1/token?grant_type=password', { body: { email, password } });
  assert.equal(r.status, 200, JSON.stringify(r.data));
  return r.data.access_token;
};
const signUp = async () => {
  const email = `gecici-${randomUUID()}@bizimorali.test`;
  const r = await call('/auth/v1/signup', { body: { email, password: 'Gecici1234', data: { display_name: 'Geçici Kişi', role: 'admin' } } });
  assert.equal(r.status, 200, JSON.stringify(r.data));
  return { token: r.data.access_token, id: r.data.user.id, email };
};

// 64x48 boyutlu, geçerli başlığa sahip en küçük PNG gövdesi.
function png({ exif = false } = {}) {
  const chunk = (type, data) => {
    const b = Buffer.alloc(12 + data.length);
    b.writeUInt32BE(data.length, 0); b.write(type, 4, 'latin1'); data.copy(b, 8);
    return b;
  };
  const ihdr = Buffer.alloc(13); ihdr.writeUInt32BE(64, 0); ihdr.writeUInt32BE(48, 4); ihdr[8] = 8;
  return Buffer.concat([Buffer.from('89504e470d0a1a0a', 'hex'), chunk('IHDR', ihdr), ...(exif ? [chunk('eXIf', Buffer.from('MM'))] : []), chunk('IDAT', Buffer.alloc(8)), chunk('IEND', Buffer.alloc(0))]);
}
const upload = (bucket, path, bytes, token, type = 'image/png') =>
  call(`/storage/v1/object/${bucket}/${path}`, { token, raw: bytes, headers: { 'Content-Type': type } });

let moderator, categories, user, business;
before(async () => {
  moderator = await login('moderator@bizimorali.test');
  categories = (await call('/rest/v1/categories?select=id,slug', { method: 'GET' })).data;
  user = await signUp();
});
after(async () => { if (user) await call('/functions/v1/delete-account', { token: user.token, body: { confirm: true } }); });

test('misafir arama ve detay okuyabilir', async () => {
  const list = await rpc('search_businesses', { p_hometown_city_id: 69, p_city_id: 34, p_latitude: 41.0343, p_longitude: 28.6801, p_sort_by: 'nearest' });
  assert.equal(list.status, 200);
  assert.ok(list.data.length > 5);
  const detail = await rpc('get_business_details', { p_business_id: list.data[0].id });
  assert.equal(detail.data.id, list.data[0].id);
  assert.ok(Array.isArray(detail.data.services));
  assert.equal(detail.data.owner_id, undefined);
});

test('harita sınırları ve geçersiz sınırlar', async () => {
  const ok = await rpc('get_businesses_in_bounds', { p_min_latitude: 41.0, p_min_longitude: 28.6, p_max_latitude: 41.06, p_max_longitude: 28.7 });
  assert.ok(ok.data.length > 0 && ok.data.every((b) => b.latitude >= 41.0 && b.latitude <= 41.06));
  assert.equal((await rpc('get_businesses_in_bounds', { p_min_latitude: 42, p_min_longitude: 28, p_max_latitude: 41, p_max_longitude: 29 })).status, 400);
});

test('user_metadata ile yönetici olunamaz', async () => {
  assert.equal((await rpc('admin_list_reports', {}, user.token)).status, 403);
});

test('geçersiz parola ve oturumsuz yazma reddedilir', async () => {
  assert.equal((await call('/auth/v1/token?grant_type=password', { body: { email: user.email, password: 'yanlis1234' } })).status, 400);
  assert.equal((await call('/rest/v1/favorites', { body: { business_id: randomUUID() } })).status, 401);
});

test('favori ekleme tekrar edilemez, çıkarılabilir', async () => {
  const [b] = (await rpc('search_businesses', { p_limit: 1 })).data;
  const add = () => call('/rest/v1/favorites', { token: user.token, body: { business_id: b.id } });
  assert.equal((await add()).status, 201);
  assert.equal((await add()).status, 409);
  assert.deepEqual((await rpc('get_my_favorites', {}, user.token)).data.map((x) => x.id), [b.id]);
  await call(`/rest/v1/favorites?business_id=eq.${b.id}`, { method: 'DELETE', token: user.token });
  assert.equal((await rpc('get_my_favorites', {}, user.token)).data.length, 0);
});

test('işletme başvurusu, görsel doğrulama ve moderasyon', async (t) => {
  const districts = (await call('/rest/v1/districts?city_id=eq.34&name=eq.Esenyurt&select=id', { method: 'GET' })).data;
  const created = await call('/rest/v1/businesses?select=id,version', {
    token: user.token, headers: { Prefer: 'return=representation' },
    body: { name: 'API Test Oto', category_id: categories.find((c) => c.slug === 'oto-servis').id, city_id: 34, district_id: districts[0].id, address: 'Test Sokak 1', location: 'SRID=4326;POINT(28.68 41.03)', phone: '+900000001234' },
  });
  assert.equal(created.status, 201, JSON.stringify(created.data));
  business = created.data[0];

  await t.test('sürüm uyuşmazlığı güncellemeyi engeller', async () => {
    const patch = (version) => call(`/rest/v1/businesses?id=eq.${business.id}&version=eq.${version}&select=version`, { method: 'PATCH', token: user.token, headers: { Prefer: 'return=representation' }, body: { description: `v${version}` } });
    assert.equal((await patch(1)).data[0].version, 2);
    assert.equal((await patch(1)).data.length, 0);
  });

  await t.test('eşzamanlı 8 yüklemeden en fazla 5 galeri kaydı oluşur', async () => {
    const results = await Promise.all(Array.from({ length: 8 }, (_, i) => call('/rest/v1/business_images', { token: user.token, body: { business_id: business.id, storage_path: `${business.id}/paralel${i}`, thumbnail_path: `${business.id}/paralel${i}t` } })));
    assert.equal(results.filter((r) => r.status === 201).length, 5);
    await call(`/rest/v1/business_images?business_id=eq.${business.id}`, { method: 'DELETE', token: user.token });
  });

  const addCover = async (bytes) => {
    const name = randomUUID();
    const paths = [`${business.id}/${name}.png`, `${business.id}/${name}_thumb.png`];
    for (const p of paths) assert.equal((await upload('business-images', p, bytes, user.token)).status, 200);
    const id = randomUUID();
    const row = await call('/rest/v1/business_images', { token: user.token, body: { id, business_id: business.id, kind: 'cover', storage_path: paths[0], thumbnail_path: paths[1] } });
    assert.equal(row.status, 201, JSON.stringify(row.data));
    return { id, path: paths[0] };
  };

  await t.test('sahte görsel ve EXIF taşıyan görsel reddedilip silinir', async () => {
    for (const [bytes, code] of [[Buffer.from('<script>alert(1)</script> bu bir gorsel degil'), 'unsupported_image'], [png({ exif: true }), 'metadata_not_removed']]) {
      const { id, path } = await addCover(bytes);
      const r = await call('/functions/v1/validate-image', { token: user.token, body: { source: 'business', image_id: id } });
      assert.equal(r.status, 422, JSON.stringify(r.data));
      assert.equal(r.data.code, code);
      assert.notEqual((await call(`/storage/v1/object/authenticated/business-images/${path}`, { method: 'GET', token: user.token })).status, 200);
    }
  });

  await t.test('storage erişim politikaları', async () => {
    const other = await login('kullanici@bizimorali.test');
    assert.notEqual((await upload('business-images', `${business.id}/${randomUUID()}.png`, png(), other)).status, 200, 'yabancı klasöre yükleme');
    assert.notEqual((await upload('business-images', `${business.id}/${randomUUID()}.png`, png())).status, 200, 'misafir yükleme');
    assert.notEqual((await upload('business-images', `${business.id}/${randomUUID()}.svg`, png(), user.token)).status, 200, 'izinsiz uzantı');
    assert.notEqual((await upload('business-images', `${business.id}/${randomUUID()}.png`, png(), user.token, 'text/html')).status, 200, 'izinsiz MIME');
    assert.notEqual((await upload('business-images', `${business.id}/${randomUUID()}.png`, Buffer.alloc(3 * 1024 * 1024), user.token)).status, 200, '2 MB üstü');
  });

  await t.test('onaya kadar görsel gizli, sonra herkese açık', async () => {
    const { id, path } = await addCover(png());
    const read = (token) => call(`/storage/v1/object/authenticated/business-images/${path}`, { method: 'GET', token }).then((r) => r.status);
    assert.notEqual((await rpc('admin_moderate_image', { p_source: 'business', p_image_id: id, p_approve: true }, moderator)).status, 204, 'doğrulanmadan onaylanamaz');
    assert.equal((await call('/functions/v1/validate-image', { token: user.token, body: { source: 'business', image_id: id } })).status, 200);
    assert.equal(await read(user.token), 200);
    assert.notEqual(await read(), 200);
    assert.notEqual((await call(`/storage/v1/object/public/business-images/${path}`, { method: 'GET' })).status, 200);
    assert.equal((await rpc('submit_business', { p_business_id: business.id }, user.token)).status, 200);
    assert.equal((await rpc('admin_moderate_image', { p_source: 'business', p_image_id: id, p_approve: true }, moderator)).status, 204);
    assert.notEqual(await read(), 200, 'işletme onaylanmadan görsel açılmaz');
    assert.equal((await rpc('admin_set_business_status', { p_business_id: business.id, p_status: 'approved' }, moderator)).status, 204);
    assert.equal(await read(), 200);
    assert.equal((await rpc('get_business_details', { p_business_id: business.id })).data.cover_image_path, path);
  });
});

test('eşzamanlı yorumlarda ortalama tutarlı kalır', async () => {
  const people = await Promise.all(Array.from({ length: 6 }, signUp));
  const results = await Promise.all(people.map((p, i) => call('/rest/v1/reviews', { token: p.token, body: { business_id: business.id, rating: (i % 5) + 1 } })));
  assert.deepEqual(results.map((r) => r.status), Array(6).fill(201), JSON.stringify(results.map((r) => r.data)));
  const { data } = await rpc('get_business_details', { p_business_id: business.id });
  assert.equal(data.review_count, 6);
  assert.equal(data.average_rating, 2.67); // (1+2+3+4+5+1)/6
  // Hesap silinince yorumları ve puana etkisi de gider.
  for (const p of people) assert.equal((await call('/functions/v1/delete-account', { token: p.token, body: { confirm: true } })).status, 200);
  assert.equal((await rpc('get_business_details', { p_business_id: business.id })).data.review_count, 0);
});

test('hesap silme: onaysız reddedilir, sonra kullanıcı ve işletmesi kalkar', async () => {
  assert.equal((await call('/functions/v1/delete-account', { token: user.token, body: {} })).status, 400);
  const r = await call('/functions/v1/delete-account', { token: user.token, body: { confirm: true } });
  assert.equal(r.status, 200, JSON.stringify(r.data));
  assert.equal((await call('/auth/v1/token?grant_type=password', { body: { email: user.email, password: 'Gecici1234' } })).status, 400);
  assert.equal((await rpc('get_business_details', { p_business_id: business.id })).data, null);
  user = null;
});

test('temizlik fonksiyonu gizli başlık olmadan çalışmaz', async () => {
  assert.equal((await call('/functions/v1/cleanup-orphans', { body: {} })).status, 401);
});
