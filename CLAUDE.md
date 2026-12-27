# BizimOralı: geliştirme kuralları

Hemşehri odaklı işletme keşfi. Flutter (`frontend/mobile`) + Supabase (`backend/supabase`).

## Komutlar
- Tüm denetimler: `scripts\run-tests.ps1` (uçtan uca için `-Integration`)
- Yalnızca mobil: `flutter analyze` ve `flutter test` (`frontend/mobile` içinde)
- Kod üretimi: `flutter pub run build_runner build`
- Supabase CLI WSL içindedir: `wsl -d BizimOrali -u root --cd <depo>\backend -- bash ../scripts/sb.sh <komut>`

## Dil
- Arayüz ve belgeler Türkçe, kullanıcıya "sen" diye hitap edilir. Kod, sınıf ve dosya adları İngilizce.
- Yorum satırı kodun yaptığını değil nedenini açıklar.

## Mimari
- Katmanlar: `presentation -> domain <- data`. Widget ve controller Supabase'i içe aktarmaz.
- Repository arayüzü `domain`'de, uygulaması `data`'da. Bağlama yalnızca `lib/app/providers.dart` içinde.
- Data katmanından yalnızca `Failure` çıkar (`guard`). Kullanıcıya exception metni gösterilmez.
- Material `package:material_ui/material_ui.dart` paketinden gelir (`flutter/material.dart` değil).
- İş kuralı ve yetki veritabanındadır (RLS, constraint, RPC). İstemcideki denetim yalnızca kullanıcı deneyimi içindir.

## Veritabanı
- Canlıya alınmış migration değiştirilmez, yenisi eklenir.
- Her yeni tabloda RLS, açık `grant` ve pgTAP testi olur.
- `security definer` fonksiyonda `set search_path = ''` ve açık yetki denetimi olur.
- RPC değişince `contracts/`, DTO ve demo repository birlikte güncellenir.
- Referans ve seed verisi elle düzenlenmez: `node backend/scripts/generate_data.mjs`.

## Yasaklar
- `service_role`, secret key veya parola mobil uygulamaya ya da Git'e girmez.
- Bağlı modda hata olunca demo veriye düşülmez.
- Testler uzak projeye bağlanmaz. Seed canlıya aktarılmaz.
- Gerçek işletme, kişi, telefon veya yorum eklenmez.
- Debug imzalı APK yayın sürümü diye sunulmaz.
