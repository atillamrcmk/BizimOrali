// Tek kaynaktan üç çıktı üretir (rastgelelik sabit tohumludur, çıktı tekrarlanabilir):
//   1. migrations/..._reference_data.sql  -> iller, ilçeler, kategoriler (her ortam)
//   2. supabase/seed.sql                  -> SENTETİK test verisi (yalnızca yerel)
//   3. frontend/mobile/assets/demo/*.json -> demo modu verisi
import { createHash } from 'node:crypto';
import { mkdirSync, readFileSync, writeFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

const here = dirname(fileURLToPath(import.meta.url));
const root = join(here, '..', '..');
const locations = JSON.parse(readFileSync(join(here, 'data', 'tr_locations.json'), 'utf8'));

const uuid = (key) => {
  const h = createHash('sha1').update(`bizimorali:${key}`).digest('hex');
  return `${h.slice(0, 8)}-${h.slice(8, 12)}-5${h.slice(13, 16)}-a${h.slice(17, 20)}-${h.slice(20, 32)}`;
};
const slugify = (s) => s.toLocaleLowerCase('tr').replace(/[ıişğüöçâîû]/g, (c) => ({ ı: 'i', i: 'i', ş: 's', ğ: 'g', ü: 'u', ö: 'o', ç: 'c', â: 'a', î: 'i', û: 'u' })[c])
  .replace(/[^a-z0-9]+/g, '-').replace(/^-|-$/g, '');
const q = (v) => (v === null || v === undefined ? 'null' : typeof v === 'number' || typeof v === 'boolean' ? String(v) : `'${String(v).replace(/'/g, "''")}'`);
let state = 20261227;
const rnd = () => { state = (Math.imul(state, 1664525) + 1013904223) >>> 0; return state / 2 ** 32; };
const pick = (a) => a[Math.floor(rnd() * a.length)];
const int = (a, b) => a + Math.floor(rnd() * (b - a + 1));

// ---------------------------------------------------------------- kategoriler
const categories = [
  ['otomotiv', 'Otomotiv', 'car', 'blue', [['oto-servis', 'Oto Servis'], ['oto-lastik', 'Lastik ve Jant'], ['oto-yikama', 'Oto Yıkama']]],
  ['yeme-icme', 'Yeme İçme', 'food', 'orange', [['restoran', 'Restoran'], ['firin-pastane', 'Fırın ve Pastane'], ['ev-yemekleri', 'Ev Yemekleri']]],
  ['elektrik', 'Elektrik', 'electric', 'amber', []],
  ['su-tesisati', 'Su Tesisatı', 'plumbing', 'blue', []],
  ['insaat-tadilat', 'İnşaat ve Tadilat', 'construction', 'orange', [['boya-badana', 'Boya Badana'], ['cati-izolasyon', 'Çatı ve İzolasyon']]],
  ['berber-kuafor', 'Berber ve Kuaför', 'barber', 'purple', []],
  ['nakliyat', 'Nakliyat', 'moving', 'green', []],
  ['emlak', 'Emlak', 'realestate', 'blue', []],
  ['market-gida', 'Market ve Gıda', 'market', 'green', [['yoresel-urunler', 'Yöresel Ürünler']]],
  ['mobilya', 'Mobilya', 'furniture', 'orange', []],
  ['teknoloji', 'Teknoloji', 'technology', 'purple', []],
  ['bilgisayar-teknik-servis', 'Bilgisayar Teknik Servis', 'computer', 'blue', []],
  ['ev-temizligi', 'Ev Temizliği', 'cleaning', 'green', []],
  ['giyim', 'Giyim', 'clothing', 'purple', []],
  ['kuyumculuk', 'Kuyumculuk', 'jewelry', 'amber', []],
  ['egitim', 'Eğitim', 'education', 'blue', []],
  ['turizm', 'Turizm', 'tourism', 'green', []],
  ['tarim-hayvancilik', 'Tarım ve Hayvancılık', 'agriculture', 'green', []],
  ['beyaz-esya-servisi', 'Beyaz Eşya Servisi', 'appliance', 'blue', []],
  ['diger', 'Diğer', 'other', 'green', []],
];
const cats = [];
categories.forEach(([slug, name, icon, color, subs], i) => {
  cats.push({ id: uuid(`cat:${slug}`), parent_id: null, name, slug, icon_key: icon, color_key: color, sort_order: i + 1 });
  subs.forEach(([s, n], j) => cats.push({ id: uuid(`cat:${s}`), parent_id: uuid(`cat:${slug}`), name: n, slug: s, icon_key: icon, color_key: color, sort_order: j + 1 }));
});
const cities = locations.map((c) => ({ id: c.id, name: c.name, plate_code: c.id, slug: slugify(c.name), latitude: c.lat, longitude: c.lng }));
const districts = locations.flatMap((c) => c.districts.map(([id, name]) => ({ id, city_id: c.id, name, slug: slugify(name) })));
const values = (rows) => rows.map((r) => `  (${r.map(q).join(', ')})`).join(',\n');

writeFileSync(join(root, 'backend/supabase/migrations/20261227101500_reference_data.sql'),
  `-- OTOMATİK ÜRETİLDİ: backend/scripts/generate_data.mjs (kaynak: scripts/data/README.md)
insert into public.cities (id, name, plate_code, slug, latitude, longitude) values
${values(cities.map((c) => [c.id, c.name, c.plate_code, c.slug, c.latitude, c.longitude]))};

insert into public.districts (id, city_id, name, slug) values
${values(districts.map((d) => [d.id, d.city_id, d.name, d.slug]))};

insert into public.categories (id, parent_id, name, slug, icon_key, color_key, sort_order) values
${values(cats.map((c) => [c.id, c.parent_id, c.name, c.slug, c.icon_key, c.color_key, c.sort_order]))};
`);

// ---------------------------------------------------------- sentetik işletmeler
const cityId = (name) => cities.find((c) => c.name === name).id;
const districtId = (city, name) => {
  const d = districts.find((x) => x.city_id === cityId(city) && x.name === name);
  if (!d) throw new Error(`İlçe bulunamadı: ${city}/${name}`);
  return d.id;
};
const areas = {
  Esenyurt: [41.0343, 28.6801, 'Namık Kemal'], 'Beylikdüzü': [41.0011, 28.6413, 'Barış'], 'Avcılar': [40.9905, 28.7214, 'Cihangir'],
  'Başakşehir': [41.097, 28.8063, 'Başak'], 'Küçükçekmece': [41.0063, 28.7853, 'Atakent'], 'Bağcılar': [41.0344, 28.8566, 'Güneşli'],
  'Ümraniye': [41.0256, 29.0993, 'Atatürk'], Pendik: [40.887, 29.2358, 'Yenişehir'], 'Kadıköy': [40.9903, 29.0391, 'Hasanpaşa'],
};
const homes = {
  Bayburt: ['Merkez', 'Demirözü', 'Aydıntepe'], Erzurum: ['Oltu', 'Aziziye'], 'Gümüşhane': ['Kelkit', 'Şiran'], Trabzon: ['Of', 'Akçaabat'],
  Sivas: ['Zara', 'Suşehri'], Erzincan: ['Kemah', 'Tercan'], Rize: ['Çayeli', 'Pazar'], Kars: ['Sarıkamış', 'Kağızman'],
};
const S = { // hizmetler: [ad, en düşük, en yüksek]
  'oto-servis': [['Periyodik bakım', 2500, 6000], ['Fren balata değişimi', 1500, 3500], ['Motor arıza tespiti', 750, null], ['Triger seti değişimi', null, null]],
  'oto-lastik': [['Lastik değişimi', 400, 900], ['Rot balans', 600, 1000], ['Lastik oteli', null, null]],
  'oto-yikama': [['İç dış yıkama', 350, 600], ['Detaylı temizlik', 2500, 5000]],
  restoran: [['Tava', 380, null], ['Lor dolması', 260, null], ['Süt böreği', 180, null], ['Toplu yemek siparişi', null, null]],
  'ev-yemekleri': [['Günün menüsü', 220, 320], ['Tel helva', 150, null], ['Haftalık abonelik', null, null]],
  'firin-pastane': [['Ketе', 45, null], ['Odun ekmeği', 60, null], ['Özel gün pastası', 900, 2500]],
  elektrik: [['Arıza tespiti', 500, null], ['Pano yenileme', 3500, 9000], ['Aydınlatma montajı', 400, 1500]],
  'su-tesisati': [['Su kaçağı tespiti', 1200, 2500], ['Tıkanıklık açma', 800, 2000], ['Batarya değişimi', 450, null]],
  'insaat-tadilat': [['Banyo yenileme', null, null], ['Anahtar teslim tadilat', null, null], ['Fayans döşeme', 450, 800]],
  'boya-badana': [['Daire boyama', 15000, 40000], ['Dekoratif boya', null, null]],
  'berber-kuafor': [['Saç kesimi', 350, 500], ['Sakal tıraşı', 200, 300], ['Çocuk saç kesimi', 250, null]],
  nakliyat: [['Evden eve nakliyat', null, null], ['Parça eşya taşıma', 1500, 6000], ['Asansörlü taşıma', null, null]],
  emlak: [['Satılık ve kiralık danışmanlık', null, null], ['Değerleme', null, null]],
  'yoresel-urunler': [['Civil peynir', 420, null], ['Süzme bal', 650, 900], ['Kavurma', 950, null]],
  mobilya: [['Koltuk döşeme', 6000, 18000], ['Mutfak dolabı', null, null], ['Özel ölçü dolap', null, null]],
  teknoloji: [['Web sitesi kurulumu', null, null], ['Kamera sistemi', 7500, 25000]],
  'bilgisayar-teknik-servis': [['Format ve kurulum', 700, 1200], ['Veri kurtarma', null, null], ['Laptop bakımı', 900, 1500]],
  'ev-temizligi': [['Günlük ev temizliği', 2200, 3500], ['İnşaat sonrası temizlik', null, null]],
  giyim: [['Terzi ve tadilat', 200, 900], ['Takım elbise', null, null]],
  kuyumculuk: [['Takı tamiri', 300, null], ['Yüzük ölçü ayarı', 400, null]],
  egitim: [['Birebir matematik dersi', 900, 1400], ['Grup kursu', null, null]],
  turizm: [['Karadeniz turu', null, null], ['Otobüs kiralama', null, null]],
  'tarim-hayvancilik': [['Yem ve gübre satışı', null, null], ['Fide', 15, 60]],
  'beyaz-esya-servisi': [['Buzdolabı onarımı', 900, 4000], ['Çamaşır makinesi onarımı', 800, 3500]],
  diger: [['Anahtar kopyalama', 80, 250], ['Kapı açma', 700, 1500]],
};
S['firin-pastane'][0][0] = 'Kete';
// [ad, kategori, memleket, ilçe]
const B = [
  ['Yılmaz Otomotiv', 'oto-servis', 'Bayburt', 'Esenyurt'], ['Çoruh Oto Servis', 'oto-servis', 'Bayburt', 'Beylikdüzü'],
  ['Kaleardı Oto Bakım', 'oto-servis', 'Bayburt', 'Avcılar'], ['Zahit Lastik', 'oto-lastik', 'Bayburt', 'Esenyurt'],
  ['Dede Korkut Oto Yıkama', 'oto-yikama', 'Bayburt', 'Küçükçekmece'], ['Soğanlı Oto Elektrik', 'oto-servis', 'Bayburt', 'Bağcılar'],
  ['Bayburt Sofrası', 'restoran', 'Bayburt', 'Esenyurt'], ['Harman Ev Yemekleri', 'ev-yemekleri', 'Bayburt', 'Beylikdüzü'],
  ['Tel Helva Pastanesi', 'firin-pastane', 'Bayburt', 'Esenyurt'], ['Çoruh Elektrik', 'elektrik', 'Bayburt', 'Esenyurt'],
  ['Demirözü Teknik Servis', 'beyaz-esya-servisi', 'Bayburt', 'Avcılar'], ['Kop Dağı Mobilya', 'mobilya', 'Bayburt', 'Başakşehir'],
  ['Aydıntepe Yapı', 'insaat-tadilat', 'Bayburt', 'Esenyurt'], ['Bayburt Yöresel Pazarı', 'yoresel-urunler', 'Bayburt', 'Bağcılar'],
  ['Kale Berber Salonu', 'berber-kuafor', 'Bayburt', 'Esenyurt'], ['Çoruh Boyu Nakliyat', 'nakliyat', 'Bayburt', 'Beylikdüzü'],
  ['Aslan Dağı Tesisat', 'su-tesisati', 'Bayburt', 'Esenyurt'], ['Yakutiye Köşesi Emlak', 'emlak', 'Bayburt', 'Beylikdüzü'],
  ['Kenan Yavuz Sokağı Terzisi', 'giyim', 'Bayburt', 'Küçükçekmece'], ['Bayburt Taşı Dekorasyon', 'boya-badana', 'Bayburt', 'Ümraniye'],
  ['Sırakayalar Turizm', 'turizm', 'Bayburt', 'Kadıköy'], ['Helva Köyü Bilişim', 'bilgisayar-teknik-servis', 'Bayburt', 'Pendik'],
  ['Dadaş Nakliyat', 'nakliyat', 'Erzurum', 'Bağcılar'], ['Palandöken Cağ Kebap', 'restoran', 'Erzurum', 'Ümraniye'],
  ['Oltu Taşı Atölyesi', 'kuyumculuk', 'Erzurum', 'Kadıköy'], ['Aziziye Oto', 'oto-servis', 'Erzurum', 'Pendik'],
  ['Tortum Tesisat', 'su-tesisati', 'Erzurum', 'Başakşehir'], ['Erzurum Berber Evi', 'berber-kuafor', 'Erzurum', 'Esenyurt'],
  ['Kelkit Un Fırını', 'firin-pastane', 'Gümüşhane', 'Bağcılar'], ['Kuşburnu Market', 'yoresel-urunler', 'Gümüşhane', 'Pendik'],
  ['Zigana Yapı', 'insaat-tadilat', 'Gümüşhane', 'Küçükçekmece'], ['Şiran Elektrik', 'elektrik', 'Gümüşhane', 'Ümraniye'],
  ['Karaca Oto Lastik', 'oto-lastik', 'Gümüşhane', 'Avcılar'], ['Uzungöl Balık', 'restoran', 'Trabzon', 'Kadıköy'],
  ['Of Fırını', 'firin-pastane', 'Trabzon', 'Esenyurt'], ['Akçaabat Köfte Durağı', 'restoran', 'Trabzon', 'Beylikdüzü'],
  ['Boztepe Emlak', 'emlak', 'Trabzon', 'Başakşehir'], ['Kemençe Müzik Kursu', 'egitim', 'Trabzon', 'Ümraniye'],
  ['Sümela Turizm', 'turizm', 'Trabzon', 'Pendik'], ['Kangal Mobilya', 'mobilya', 'Sivas', 'Ümraniye'],
  ['Gök Medrese Eğitim', 'egitim', 'Sivas', 'Bağcılar'], ['Zara Bal Evi', 'yoresel-urunler', 'Sivas', 'Kadıköy'],
  ['Divriği Taş Ustası', 'insaat-tadilat', 'Sivas', 'Pendik'], ['Kızılırmak Oto Servis', 'oto-servis', 'Sivas', 'Başakşehir'],
  ['Kemah Tesisat', 'su-tesisati', 'Erzincan', 'Pendik'], ['Tulum Peynircisi', 'yoresel-urunler', 'Erzincan', 'Avcılar'],
  ['Girlevik Temizlik', 'ev-temizligi', 'Erzincan', 'Beylikdüzü'], ['Bakırcı Refahiye', 'diger', 'Erzincan', 'Bağcılar'],
  ['Çayeli Kuru Fasulye', 'restoran', 'Rize', 'Başakşehir'], ['Kaçkar Bilgisayar', 'bilgisayar-teknik-servis', 'Rize', 'Kadıköy'],
  ['Ayder Temizlik', 'ev-temizligi', 'Rize', 'Ümraniye'], ['Fırtına Teknoloji', 'teknoloji', 'Rize', 'Küçükçekmece'],
  ['Sarıkamış Oto Yıkama', 'oto-yikama', 'Kars', 'Pendik'], ['Kars Gravyer Evi', 'yoresel-urunler', 'Kars', 'Esenyurt'],
  ['Ani Giyim', 'giyim', 'Kars', 'Bağcılar'], ['Çıldır Tarım Market', 'tarim-hayvancilik', 'Kars', 'Avcılar'],
  ['Kaz Evi Mutfağı', 'ev-yemekleri', 'Kars', 'Kadıköy'],
  // Yayında olmayanlar
  ['Kop Şehitliği Yolu Oto', 'oto-servis', 'Bayburt', 'Esenyurt', 'pending_review'], ['Yeşilyurt Kahvaltı Evi', 'restoran', 'Bayburt', 'Avcılar', 'pending_review'],
  ['Palandöken Elektrik', 'elektrik', 'Erzurum', 'Pendik', 'pending_review'], ['Maçka Emlak Ofisi', 'emlak', 'Trabzon', 'Kadıköy', 'rejected'],
  ['Askıda Örnek Nakliyat', 'nakliyat', 'Bayburt', 'Bağcılar', 'suspended'], ['Askıda Örnek Tesisat', 'su-tesisati', 'Sivas', 'Ümraniye', 'suspended'],
];
const day = (d, o, c) => ({ day_of_week: d, open_time: o, close_time: c, is_closed: false, is_open_24_hours: false });
const closed = (d) => ({ day_of_week: d, open_time: null, close_time: null, is_closed: true, is_open_24_hours: false });
const week = [1, 2, 3, 4, 5, 6, 7];
const hoursFor = (slug, i) => {
  if (i % 13 === 12) return []; // çalışma saati belirtilmemiş
  if (slug === 'nakliyat') return week.map((d) => ({ day_of_week: d, open_time: null, close_time: null, is_closed: false, is_open_24_hours: true }));
  if (slug === 'restoran') return week.map((d) => day(d, '11:00', d >= 5 ? '02:00' : '23:30'));
  if (slug === 'firin-pastane') return week.map((d) => day(d, '06:00', '21:00'));
  if (slug === 'berber-kuafor') return week.map((d) => (d === 7 ? closed(d) : day(d, '09:00', '21:00')));
  return week.map((d) => (d === 7 ? closed(d) : day(d, '08:30', d === 6 ? '17:00' : '19:00')));
};
const reviewers = ['Ahmet K.', 'Ayşe D.', 'Mehmet Y.', 'Zeynep A.', 'Mustafa Ö.', 'Elif S.', 'Hüseyin T.', 'Merve B.', 'İbrahim Ç.', 'Fatma G.', 'Osman E.', 'Büşra K.',
  'Yusuf A.', 'Hatice N.', 'Emre U.', 'Selin P.', 'Kadir M.', 'Gülşen R.', 'Burak H.', 'Esra Ş.', 'Ramazan I.', 'Derya F.', 'Serkan V.', 'Nur Z.'];
const homeNames = Object.keys(homes);
const reviewerRows = reviewers.map((name, i) => ({ id: uuid(`user:reviewer${i}`), email: `yorumcu${i + 1}@bizimorali.test`, name, home: homeNames[i % homeNames.length], show: i % 3 !== 0 }));
const text = {
  5: ['İşini özenle yapıyorlar, gönül rahatlığıyla tavsiye ederim.', 'Randevu saatine sadık kaldılar, fiyat da baştan konuşulduğu gibiydi.', 'Çok ilgilendiler. Memleketten birini bulmak ayrıca güzel oldu.', 'Hem hızlı hem temiz çalıştılar, teşekkürler.'],
  4: ['Genel olarak memnun kaldım, sadece biraz bekledik.', 'İyi hizmet, fiyatlar makul.', 'Güler yüzlü bir ekip. Tekrar tercih ederim.'],
  3: ['Fena değil ama iletişim daha iyi olabilirdi.', 'Ortalama bir deneyimdi, beklediğimden uzun sürdü.'],
  2: ['Söylenen saatte gelmediler, işçilik idare eder.'],
  1: ['Beklentimi karşılamadı, geri dönüş de yapılmadı.'],
};
const replies = ['Güzel yorumunuz için teşekkür ederiz, her zaman bekleriz.', 'Geri bildiriminiz için teşekkürler, daha iyisi için çalışıyoruz.'];
const deals = [['Hemşehrilerine %10 indirim', 10], ['İlk siparişe özel %15 indirim', 15], ['Kış bakımında %20 indirim', 20], ['Hafta içi %5 indirim', 5]];
const catBySlug = Object.fromEntries(cats.map((c) => [c.slug, c]));

const ownerId = uuid('user:owner');
const testUserId = uuid('user:kullanici');
const businesses = B.map(([name, cat, home, dist, status = 'approved'], i) => {
  const [lat, lng, hood] = areas[dist];
  const id = uuid(`biz:${name}`);
  const live = status === 'approved' || status === 'suspended';
  const count = !live ? 0 : i % 11 === 10 ? 0 : int(1, i < 22 ? 9 : 5);
  const pool = [...reviewerRows].sort(() => rnd() - 0.5).slice(0, count);
  const mood = rnd();
  return {
    id, name, category: catBySlug[cat], home, home_district: pick(homes[home]), district: dist, neighborhood: hood,
    latitude: +(lat + (rnd() - 0.5) * 0.014).toFixed(6), longitude: +(lng + (rnd() - 0.5) * 0.016).toFixed(6),
    address: `${hood} Mah. Örnek ${int(1, 90)}. Sokak No: ${int(1, 120)}`,
    phone: `+90000000${String(i + 1).padStart(4, '0')}`,
    description: `${dist} ve çevresinde ${catBySlug[cat].name.toLocaleLowerCase('tr')} alanında hizmet veren, ${home} kökenli bir işletme. Bu kayıt test amaçlı oluşturulmuştur; gerçek bir işletmeyi temsil etmez.`,
    status, verified: status === 'approved' && i % 3 === 0, created_days_ago: 5 + ((i * 7) % 180), hours: hoursFor(cat, i),
    services: S[cat].map(([n, a, b], j) => ({ id: uuid(`svc:${name}:${j}`), name: n, price_from: a, price_to: b })),
    campaigns: status === 'approved' && i % 5 === 0 ? [{ id: uuid(`cmp:${name}`), title: deals[(i / 5) % deals.length][0], discount: deals[(i / 5) % deals.length][1], from: -5, to: i === 20 ? -1 : 30 + i }] : [],
    owner: i < 2 || i === 57 ? ownerId : null,
    reviews: pool.map((r, j) => {
      const x = rnd();
      const rating = mood > 0.85 ? (x < 0.4 ? 3 : x < 0.7 ? 2 : x < 0.85 ? 4 : 1) : x < 0.58 ? 5 : x < 0.88 ? 4 : 3;
      return { id: uuid(`rev:${name}:${j}`), user: r, rating, comment: pick(text[rating]), days_ago: int(1, 150), reply: j % 4 === 0 ? pick(replies) : null };
    }),
  };
});

// ------------------------------------------------------------------ seed.sql
const users = [
  { id: uuid('user:admin'), email: 'admin@bizimorali.test', name: 'Test Yönetici', home: 'Bayburt' },
  { id: uuid('user:moderator'), email: 'moderator@bizimorali.test', name: 'Test Moderatör', home: 'Sivas' },
  { id: ownerId, email: 'isletme@bizimorali.test', name: 'Test İşletmeci', home: 'Bayburt' },
  { id: testUserId, email: 'kullanici@bizimorali.test', name: 'Atilla', home: 'Bayburt' },
  ...reviewerRows,
];
const flat = (key) => businesses.flatMap((b) => b[key].map((x) => [b, x]));
const seed = `-- OTOMATİK ÜRETİLDİ: backend/scripts/generate_data.mjs
-- Tüm kayıtlar SENTETİKTİR. Telefonlar geçersiz alan kodu (000) kullanır, e-postalar .test uzantılıdır.
-- Yalnızca yerel geliştirme içindir.
do $$
begin
  if exists (select 1 from auth.users where email not like '%@bizimorali.test') then
    raise exception 'Seed durduruldu: veritabanında gerçek kullanıcı kaydı var.';
  end if;
end $$;

-- Yerel test parolası (tüm kullanıcılar): Test1234!
insert into auth.users (instance_id, id, aud, role, email, encrypted_password, email_confirmed_at,
  raw_app_meta_data, raw_user_meta_data, created_at, updated_at,
  confirmation_token, recovery_token, email_change, email_change_token_new)
select '00000000-0000-0000-0000-000000000000', u.id::uuid, 'authenticated', 'authenticated', u.email,
  extensions.crypt('Test1234!', extensions.gen_salt('bf', 6)), now(),
  '{"provider":"email","providers":["email"]}', jsonb_build_object('display_name', u.name), now(), now(), '', '', '', ''
from (values
${values(users.map((u) => [u.id, u.email, u.name]))}
) as u(id, email, name);

insert into auth.identities (id, provider_id, user_id, identity_data, provider, last_sign_in_at, created_at, updated_at)
select gen_random_uuid(), u.id::text, u.id, jsonb_build_object('sub', u.id::text, 'email', u.email, 'email_verified', true),
  'email', now(), now(), now() from auth.users u;

update public.profiles p set hometown_city_id = v.home, show_hometown = v.show, residence_city_id = 34
from (values
${values(users.map((u) => [u.id, cityId(u.home), u.show ?? true]))}
) as v(id, home, show) where p.id = v.id::uuid;

insert into private.user_roles (user_id, role) values
  ('${uuid('user:admin')}', 'admin'), ('${uuid('user:moderator')}', 'moderator');

insert into public.businesses (id, owner_id, name, description, category_id, hometown_city_id, hometown_district_id,
  city_id, district_id, neighborhood, address, location, phone, whatsapp, status, verification_status, verified_at,
  moderation_note, submitted_at, is_synthetic, created_at)
select id::uuid, owner_id::uuid, name, description, category_id::uuid, hc, hd, 34, d, hood, address,
  extensions.st_setsrid(extensions.st_makepoint(lng, lat), 4326)::extensions.geography, phone, phone,
  status::public.business_status, case when verified then 'verified' else 'unverified' end::public.verification_status,
  case when verified then now() end, note, now() - make_interval(days => days), true, now() - make_interval(days => days)
from (values
${values(businesses.map((b) => [b.id, b.owner, b.name, b.description, b.category.id, cityId(b.home), districtId(b.home, b.home_district), districtId('İstanbul', b.district), b.neighborhood, b.address, b.longitude, b.latitude, b.phone, b.status, b.verified, b.status === 'suspended' ? 'Test: askıya alma örneği' : b.status === 'rejected' ? 'Test: adres bilgisi doğrulanamadı' : null, b.created_days_ago]))}
) as v(id, owner_id, name, description, category_id, hc, hd, d, hood, address, lng, lat, phone, status, verified, note, days);

insert into public.business_working_hours (business_id, day_of_week, open_time, close_time, is_closed, is_open_24_hours)
select b::uuid, d, o::time, c::time, x, h from (values
${values(flat('hours').map(([b, h]) => [b.id, h.day_of_week, h.open_time, h.close_time, h.is_closed, h.is_open_24_hours]))}
) as v(b, d, o, c, x, h);

insert into public.business_services (id, business_id, name, price_from, price_to) values
${values(flat('services').map(([b, s]) => [s.id, b.id, s.name, s.price_from, s.price_to]))};

insert into public.campaigns (id, business_id, title, description, discount_percentage, starts_at, ends_at)
select id::uuid, b::uuid, t, 'Test kampanyasıdır.', d, now() + make_interval(days => f), now() + make_interval(days => e) from (values
${values(flat('campaigns').map(([b, c]) => [c.id, b.id, c.title, c.discount, c.from, c.to]))}
) as v(id, b, t, d, f, e);

-- created_at geçmişe yazıldığı için saatlik yorum sınırına takılmaz.
insert into public.reviews (id, business_id, user_id, rating, comment, created_at, updated_at)
select id::uuid, b::uuid, u::uuid, r, c, now() - make_interval(days => d), now() - make_interval(days => d) from (values
${values(flat('reviews').map(([b, r]) => [r.id, b.id, r.user.id, r.rating, r.comment, r.days_ago]))}
) as v(id, b, u, r, c, d);

insert into public.review_replies (review_id, business_id, author_id, content) values
${values(flat('reviews').filter(([, r]) => r.reply).map(([b, r]) => [r.id, b.id, ownerId, r.reply]))};

insert into public.favorites (user_id, business_id) values
${values([testUserId, ...reviewerRows.slice(0, 8).map((r) => r.id)].flatMap((u, i) => [1, 2, 3].map((k) => [u, businesses[(i * 5 + k * 3) % 57].id])))};

update public.businesses set verification_status = 'pending' where id = '${businesses[1].id}';
insert into public.business_verification_requests (business_id, requested_by) values ('${businesses[1].id}', '${ownerId}');

insert into public.reports (reporter_id, business_id, reason, description) values
  ('${reviewerRows[0].id}', '${businesses[5].id}', 'wrong_location', 'Test şikâyeti: konum bir sokak yanda.'),
  ('${reviewerRows[1].id}', '${businesses[8].id}', 'wrong_contact', 'Test şikâyeti.');
`;
writeFileSync(join(root, 'backend/supabase/seed.sql'), seed);

// ------------------------------------------------------------------ demo modu
const demoDir = join(root, 'frontend/mobile/assets/demo');
mkdirSync(demoDir, { recursive: true });
writeFileSync(join(demoDir, 'reference.json'), JSON.stringify({ cities, districts, categories: cats }));
writeFileSync(join(demoDir, 'businesses.json'), JSON.stringify(businesses.filter((b) => b.status === 'approved').map((b) => ({
  id: b.id, name: b.name, slug: slugify(b.name), category_id: b.category.id, hometown_city_id: cityId(b.home),
  hometown_district_id: districtId(b.home, b.home_district), city_id: 34, district_id: districtId('İstanbul', b.district), neighborhood: b.neighborhood,
  latitude: b.latitude, longitude: b.longitude, address: b.address, phone: b.phone, description: b.description,
  is_verified: b.verified, created_days_ago: b.created_days_ago, working_hours: b.hours, services: b.services,
  campaigns: b.campaigns, reviews: b.reviews.map((r) => ({ id: r.id, rating: r.rating, comment: r.comment, days_ago: r.days_ago, reply: r.reply, author: r.user.name, hometown: r.user.show ? r.user.home : null })),
}))));
console.log({ cities: cities.length, districts: districts.length, categories: cats.length, businesses: businesses.length,
  reviews: flat('reviews').length, services: flat('services').length, campaigns: flat('campaigns').length, users: users.length });
