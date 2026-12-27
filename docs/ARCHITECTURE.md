# Mimari

```mermaid
flowchart LR
  subgraph Telefon
    P[presentation<br/>ekran + controller] --> D[domain<br/>model + arayüz]
    S[data<br/>Supabase uygulaması] --> D
    M[data<br/>demo uygulaması] --> D
  end
  S -->|HTTPS + JWT| K[API geçidi]
  K --> A[Auth]
  K --> R[PostgREST]
  K --> F[Edge Functions]
  K --> O[Storage]
  R --> DB[(PostgreSQL + PostGIS<br/>RLS · constraint · RPC)]
  F --> DB
  F --> O
  P -.harita karoları.-> T[OpenFreeMap]
```

## Bir istek nasıl ilerler?

"Oto Servis" dokunuşu: `SearchPage` → `BusinessSearchController` → `BusinessRepository.search()` (arayüz) → `SupabaseBusinessRepository` → `search_businesses` RPC → DTO → `BusinessSummary` → ekran. Hata olursa `guard`, onu Türkçe mesajı olan bir `Failure` tipine çevirir.

## Kararlar ve nedenleri

**İş kuralları neden veritabanında?** APK açılıp değiştirilebilir, API'ye uygulama dışından istek atılabilir. "Kendi işletmene yorum yazamazsın" kuralı yalnızca Flutter'da olsaydı bir `curl` komutuyla aşılırdı. İstemcideki denetim hızlı geri bildirim içindir, güvenlik sağlamaz.

**RLS (Row Level Security)** her satır için "bu kullanıcı bunu görebilir mi, değiştirebilir mi?" sorusunu veritabanında yanıtlar. Sorgu yazarken filtre unutulsa bile veri sızmaz. Sütun izinleri ikinci kattır: işletme sahibi kaydını günceller ama `status` veya `average_rating` sütununa yazamaz.

**PostGIS** konumu `geography` tipinde ve GiST indeksiyle tutar. "5 km içindekiler" sorgusu tüm tabloyu taramaz: 20.000 sentetik kayıtla yaklaşık 5 ms ölçüldü.

**Repository pattern:** Ekranlar `BusinessRepository` arayüzünü bilir, Supabase'i bilmez. Demo modu, testler ve olası bir .NET API aynı arayüzü uygular.

**Riverpod:** Bağımlılıkları verir ve ekran durumunu tutar. Hesap değişince `currentUserProvider`'ı izleyen veriler kendiliğinden yenilenir. Kod üretimli biçimi kullanılmadı; öğrenmesi ve hata ayıklaması daha kolay.

**Use case sınıfı yok.** Tek satırda repository çağıran ara sınıflar eklenmedi. Birden çok repository'yi birleştiren bir iş çıkarsa eklenir.

**Sayfalama imleçledir.** `OFFSET` derinleştikçe yavaşlar ve araya kayıt girince tekrar üretir. Yorumlarda liste kısa olduğu için `offset` yeterlidir.

**Harita `MapService` arkasındadır.** MapLibre + OpenFreeMap anahtar ve kart istemez. Sağlayıcı değişirse `maplibre_map_service.dart` değişir.

**Demo ve bağlı mod derlemede seçilir.** Bağlı modda sunucuya ulaşılamazsa hata gösterilir; sahte veriye düşülmez.

## Yeni özellik eklemek

Örnek: işletmeye "soru sor".

1. `supabase migration new questions` ile tablo, constraint, RLS ve grant yaz.
2. pgTAP testine "başkası silemez" gibi yetki durumlarını ekle.
3. `contracts/` güncelle.
4. `features/questions/domain` altına model ve arayüz koy.
5. `data` altına Supabase uygulamasını, `core/demo` altına demo uygulamasını yaz.
6. `providers.dart` içinde bağla; controller, ekran ve testleri yaz.
7. `scripts\run-tests.ps1` çalıştır.

## Supabase'den ASP.NET Core'a geçiş

Veri standart PostgreSQL'dedir; `pg_dump` ile taşınır.

| Bugün | Sonra |
|---|---|
| `Supabase*Repository` | `Api*Repository` (aynı arayüz) |
| PostgREST + RPC | ASP.NET Core uçları; RPC'ler Npgsql ile çağrılabilir |
| RLS | İlk aşamada kalır. API, isteğin kullanıcısını `request.jwt.claims` ile verir |
| Supabase Auth | ASP.NET Identity veya OpenID Connect. Parola özetleri bcrypt'tir |
| Storage | S3 uyumlu depo |
| Edge Functions | API uçları ve arka plan işleri |

Sıra: API'yi aynı veritabanının önüne koy → okuma uçlarını taşı → yazmaları taşı → en son Auth. Mobilde değişen yer `data/` ve `providers.dart` olur; ekranlar aynı kalır.
