# Veritabanı

Şemanın kaynağı `backend/supabase/migrations/` klasörüdür. Bu belge özetidir.

```mermaid
erDiagram
  cities ||--o{ districts : ""
  profiles }o--o| cities : "memleket / yaşadığı yer"
  categories ||--o{ categories : "üst"
  categories ||--o{ businesses : ""
  cities ||--o{ businesses : "bulunduğu yer / memleket"
  businesses ||--|{ business_members : "owner, manager"
  profiles ||--o{ business_members : ""
  businesses ||--o{ business_services : ""
  businesses ||--o{ business_working_hours : ""
  businesses ||--o{ business_images : ""
  businesses ||--o{ campaigns : ""
  businesses ||--o{ reviews : ""
  profiles ||--o{ reviews : ""
  reviews ||--o{ review_images : ""
  reviews ||--o| review_replies : ""
  profiles ||--o{ favorites : ""
  businesses ||--o{ favorites : ""
  businesses ||--o{ reports : ""
  reviews ||--o{ reports : ""
  businesses ||--o{ business_verification_requests : ""
```

API'ye kapalı `private` şeması: `user_roles`, `account_status`, `audit_logs`, `business_daily_stats` ve yardımcı fonksiyonlar.

## Kurallar

| Kural | Nerede |
|---|---|
| İlçe, seçilen ile ait olmalı | bileşik foreign key |
| Kullanıcı başına işletmeye tek yorum, puan 1–5 | constraint |
| Ortalama ve yorum sayısı istemciden yazılamaz | trigger + sütun izni |
| Kapalı veya 24 saat açık günde saat bulunmaz | check |
| Yayındaki işletmede ad, kategori, konum gibi kritik alan değişirse yeniden incelemeye düşer, doğrulama rozeti kalkar | trigger |
| Eşzamanlı düzenlemede son yazan ezmez | `version` sütunu |
| Saatte 10 yorum, günde 20 bildirim | trigger |
| Denetim kaydı değiştirilemez | trigger |

İşletme durumu: `draft → pending_review → approved | rejected`; `approved → suspended`; sahibi `archived` yapabilir.

## Seçimler

- `cities.id` plaka kodudur (Bayburt 69). `districts.id` veri kaynağının kararlı kimliğidir.
- Memleket ile adres ayrı sütunlardır. Memleket sahibinin beyanıdır, zorunlu değildir.
- `is_cover` yerine `business_images.kind` vardır. Logo ve kapak da moderasyondan geçer, onaylanınca `businesses` tablosuna bağlanır.
- `is_synthetic` test kaydını işaretler. Uygulama uyarı gösterir, arama ve WhatsApp düğmesini kapatır.
- Türkçe arama `private.normalize_tr` ile yapılır: "ÇAĞRI" ve "cagri" eşleşir. Trigram indeksi yazım hatasına kısmen dayanır.
- `get_nearby_businesses` ayrıca yazılmadı; `search_businesses` aynı işi `nearest` sıralamasıyla yapar.

## Ölçümler

Yerel ortam, 20.000 sentetik işletme: 5 km yarıçap ≈ 5 ms, 50 km ≈ 20 ms, metin araması ≈ 97 ms, harita alanı ≈ 4 ms. Canlı sunucuda farklı olur.

## Veri kaynağı

81 il ve 973 ilçe, MIT lisanslı TürkiyeAPI'den alındı ([ayrıntı](../backend/scripts/data/README.md)). Resmî listeyle satır satır karşılaştırılmadı; canlıdan önce yapılmalı.
