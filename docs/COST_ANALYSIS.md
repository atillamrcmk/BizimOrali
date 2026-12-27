# Maliyet

Kotalar 27.12.2026'da resmî sayfalardan okundu: [fiyatlar](https://supabase.com/pricing), [faturalama](https://supabase.com/docs/guides/platform/billing-on-supabase), [SMTP](https://supabase.com/docs/guides/auth/auth-smtp), [OpenFreeMap koşulları](https://openfreemap.org/tos/). Karar öncesi yeniden bak.

| Kota | Free | Pro ($25/ay) | Pro aşım |
|---|---|---|---|
| Aylık aktif kullanıcı | 50.000 | 100.000 | $0,00325 |
| Veritabanı | 500 MB | 8 GB | $0,125/GB |
| Dosya | 1 GB | 100 GB | ≈ $0,021/GB |
| Trafik | 5 GB | 250 GB | $0,09/GB |
| Önbellekli trafik | 5 GB | 250 GB | $0,03/GB |
| Edge Function | 500.000 | 2 milyon | $2/milyon |
| Yedek | yok | günlük, 7 gün | – |
| Bir hafta kullanılmazsa | durur | durmaz | – |

## Senaryolar

**Varsayımlar (ölçüm değil, tahmin):** aktif kullanıcı başına ayda 10 MB trafik; işletme başına 6 görsel, toplam 1,7 MB; veritabanında işletme başına yorumlarla 40 KB. Test verisinde 63 işletme ve 190 yorum tüm tablolarda yaklaşık 2 MB tuttu.

| Kullanıcı / işletme | Dosya | Trafik | Veritabanı* | Free kotasına sığar mı? | Tahmini Supabase |
|---|---|---|---|---|---|
| 100 / 20 | 0,03 GB | 1 GB | < 50 MB | Evet | $0 |
| 500 / 100 | 0,2 GB | 5 GB | < 50 MB | Sınırda (trafik) | $0–25 |
| 1.000 / 250 | 0,4 GB | 10 GB | < 50 MB | Hayır (trafik) | $25 |
| 5.000 / 1.000 | 1,7 GB | 50 GB | < 100 MB | Hayır | $25 |
| 10.000 / 2.500 | 4,3 GB | 100 GB | < 200 MB | Hayır | $25; işlemci yetmezse ek ücret |

\* Boş veritabanının 20 MB dolayındaki kendi boyutu dahil.

**Sonuç:** İlk sınır kullanıcı sayısı değil trafiktir. Kota uygun olsa bile gerçek kullanıcı geldiğinde Pro önerilir, çünkü Free planda yedek yoktur ve kullanılmayan proje durur. Pro'da harcama sınırı varsayılan olarak açıktır; açık bırak.

## Diğer kalemler

- **Harita:** OpenFreeMap ücretsizdir; hizmet garantisi yoktur ve haber vermeden kapanabilir. Kullanıcı sayısı artınca ücretli sağlayıcı veya kendi karo sunucusu planlanmalı.
- **Yol tarifi:** Google Maps uygulamasını bağlantıyla açar, API ücreti yoktur.
- **SMTP:** Canlıda gereklidir; ücretsiz kotası olan sağlayıcılar vardır.
- **Mağaza:** Google Play ve App Store geliştirici hesapları ücretlidir. Güncel tutarlar bu çalışmada doğrulanmadı.
- **Alan adı ve hukuki danışmanlık** ayrıca hesaplanmalıdır.

## Trafiği düşürenler (uygulandı)

Listelerde küçük görsel, cihazda WebP dönüşümü ve küçültme, cihaz önbelleği, imleçli sayfalama, harita hareketinde otomatik sorgu yapmama.
