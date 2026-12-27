# Test

```powershell
.\scripts\run-tests.ps1
```
```powershell
.\scripts\run-tests.ps1 -Integration
```

| Katman | Yer | Kanıtladığı |
|---|---|---|
| pgTAP | `backend/supabase/tests` | RLS, sütun izinleri, iş kuralları, mesafe ve sayfalama |
| HTTP | `backend/tests` | Auth, RPC, Storage, Edge Functions; cevapların sözleşmeye uyması |
| Birim | `mobile/test/unit` | hata eşleme, biçimleme, çalışma saatleri, repository, controller, kontrast |
| Ekran | `mobile/test/widget` | ana akış, favori, yorum, başvuru, harita, çevrimdışı, konum reddi, küçük ekran, erişilebilirlik |
| Uçtan uca | `mobile/integration_test` | gerçek yerel backend ile öncelikli akış; sonuç veritabanından doğrulanır |

## Güvenlik kuralları

- HTTP ve uçtan uca testler yerel olmayan adreste çalışmayı reddeder.
- pgTAP testleri `rollback` ile biter. Uçtan uca test yalnızca test kullanıcısının kendi favori ve yorumlarını siler.
- Bozulan veriyi yenilemek için: `.\scripts\start-backend.ps1 -Reset` (onay ister).

## Kapsam dışı

- Harita çizimi ekran testinde sahtedir; gerçek harita emülatörde elle denendi.
- iOS derlemesi, gerçek telefon, Google girişi ve canlı Supabase projesi denenmedi.
- Yük testi yapılmadı; yalnızca sorgu planları 20.000 kayıtla ölçüldü.
