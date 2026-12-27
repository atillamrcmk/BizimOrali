<p align="center">
  <img src="docs/images/cover.png" alt="BizimOralı: arama, ana sayfa ve harita ekranları" width="100%">
</p>

# BizimOralı

İstanbul'da yaşayan bir Bayburtlu, güvendiği bir oto servisi nasıl bulur? BizimOralı, yaşadığın şehirde kendi memleketinden insanların işletmelerini bulmanı sağlayan mobil uygulamadır.

> **Durum:** MVP. Uygulama yerel backend ile çalışır, henüz yayında değildir. Depodaki tüm işletmeler, kişiler ve yorumlar test amaçlı üretilmiş **sentetik** verilerdir.

## Ekranlar

| Ana sayfa | En yakın sonuçlar | İşletme detayı | Harita |
|:-:|:-:|:-:|:-:|
| <img src="docs/images/home.png" alt="Memleket kartı ve kategorilerle ana sayfa" width="200"> | <img src="docs/images/search.png" alt="Mesafeye göre sıralı Bayburtlu oto servisler" width="200"> | <img src="docs/images/detail.png" alt="Kampanya, hizmet ve fiyatlarla işletme detayı" width="200"> | <img src="docs/images/map.png" alt="Puan işaretçileri ve seçili işletme kartıyla harita" width="200"> |

| Tanıtım | Yorumlar | İşletme paneli | Koyu tema |
|:-:|:-:|:-:|:-:|
| <img src="docs/images/onboarding.png" alt="Tanıtım ekranı" width="200"> | <img src="docs/images/reviews.png" alt="Puan dağılımı, yorumlar ve işletme yanıtı" width="200"> | <img src="docs/images/dashboard.png" alt="Yayın durumu ve istatistiklerle işletme paneli" width="200"> | <img src="docs/images/dark.png" alt="Koyu temada ana sayfa" width="200"> |

<sub>Harita: OpenFreeMap, © OpenMapTiles, © OpenStreetMap katkıcıları</sub>

## Neler yapabilir?

- **Keşfet:** Memleket, şehir, kategori, puan ve "şu an açık" filtreleri; mesafeye göre sıralama
- **Haritada gör:** Puan işaretçileri, kümeleme, "Bu bölgede ara", yol tarifi
- **Değerlendir:** Yıldız, yorum ve fotoğraf; işletmeden yanıt
- **İşletmeni ekle:** 8 adımlı başvuru, taslak kaydı, hizmet, fiyat, çalışma saati ve kampanya yönetimi
- **Gizliliğini koru:** Konum kaydedilmez, memleket sen açmadıkça yorumlarında görünmez, hesap uygulama içinden silinir

## Nasıl çalışır?

```mermaid
flowchart LR
  A[Flutter uygulaması<br/>Riverpod · GoRouter] -->|HTTPS + JWT| B[Supabase API]
  B --> C[(PostgreSQL + PostGIS<br/>RLS · iş kuralları)]
  B --> D[Storage]
  B --> E[Edge Functions<br/>görsel doğrulama · hesap silme]
  A -.-> F[OpenFreeMap]
```

Yetki ve iş kuralları veritabanındadır; değiştirilmiş bir uygulama bile bunları aşamaz. Ekranlar Supabase'i değil repository arayüzlerini tanır. Ayrıntı: [mimari](docs/ARCHITECTURE.md).

**Testler:** 56 mobil, 114 veritabanı, 19 HTTP ve 1 uçtan uca test. Kapsam ve sınırlar: [test](docs/TESTING.md).

## Hızlı başlangıç (Windows)

Backend gerektirmeyen demo modu:

```powershell
.\scripts\setup-frontend.ps1
.\scripts\run-android.ps1 -Demo
```

Yerel backend ile (tek seferlik WSL kurulumu: [docs/SETUP_WINDOWS.md](docs/SETUP_WINDOWS.md)):

```powershell
.\scripts\start-backend.ps1
.\scripts\setup-frontend.ps1
.\scripts\run-android.ps1
```

| Betik | Görevi |
|---|---|
| `check-environment.ps1` | Gerekli araçları denetler |
| `setup-frontend.ps1` | Yapılandırma dosyalarını oluşturur, paketleri kurar, kodu üretir |
| `start-backend.ps1` / `stop-backend.ps1` | Yerel Supabase; veriler korunur. `-Reset` onay alıp sıfırlar |
| `run-android.ps1` | Telefonda veya emülatörde çalıştırır (`-Demo`) |
| `run-tests.ps1` | Sır taraması, analiz, tüm testler (`-SkipBackend`, `-Integration`) |
| `build-debug-apk.ps1` / `build-release-apk.ps1` | APK üretir |

Betik engellenirse: `powershell -ExecutionPolicy Bypass -File .\scripts\check-environment.ps1`

## Klasörler

```
frontend/mobile/     Flutter uygulaması (SQL içermez)
backend/supabase/    migration, RLS, Edge Functions, seed, pgTAP testleri
backend/tests/       çalışan yerel API'ye karşı HTTP testleri
contracts/           istemci ile sunucu arasındaki anlaşma
docs/                mimari, güvenlik, kurulum, durum
scripts/             PowerShell komutları
```

## Belgeler

[Durum](docs/PROJECT_STATUS.md) · [Mimari](docs/ARCHITECTURE.md) · [Veritabanı](docs/DATABASE.md) · [Güvenlik ve KVKK](docs/SECURITY.md) · [API](docs/API.md) · [Tasarım](docs/DESIGN_SYSTEM.md) · [Windows kurulumu](docs/SETUP_WINDOWS.md) · [Supabase'i canlıya alma](docs/SUPABASE_SETUP.md) · [Test](docs/TESTING.md) · [Maliyet](docs/COST_ANALYSIS.md) · [Yol haritası](docs/ROADMAP.md)

## Yerel test hesapları

Yalnızca yerel seed ile oluşur. Şifre: `Test1234!`

`kullanici@bizimorali.test` · `isletme@bizimorali.test` · `moderator@bizimorali.test` · `admin@bizimorali.test`
