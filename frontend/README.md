# Frontend

Flutter uygulaması `mobile/` altındadır. Kurulum: [docs/SETUP_WINDOWS.md](../docs/SETUP_WINDOWS.md).

| Dosya | Mod |
|---|---|
| `config/demo.json` | Bellekte sentetik veri; sunucu gerekmez, kapanınca sıfırlanır |
| `config/local.json` | Yerel Supabase |
| `config/production.json` | Canlı proje (`production.example.json` dosyasından kopyalanır) |

Bu dosyalar Git'e girmez. İçlerindeki değerler APK'dan okunabilir, bu yüzden **yalnızca publishable key** konur.

```
lib/app/         açılış, router, tema, providers.dart (bağımlılıkların birleştiği yer)
lib/core/        hata, ağ, konum, depolama, demo verisi
lib/shared/      ortak widget'lar
lib/features/X/  domain (model + arayüz) · data (Supabase) · presentation (ekran + controller)
```
