# Tasarım sistemi

Kaynak: `lib/app/theme/tokens.dart` ve `app_theme.dart`. Ekranlarda sabit renk yazılmaz; `context.scheme`, `context.colors`, `context.text` kullanılır.

| Rol | Açık | Koyu |
|---|---|---|
| Birincil | `#006B54` | `#4FC3A1` |
| Vurgu (yıldız, kampanya) | `#FF8A00` | `#FFA23A` |
| Zemin | `#F8FAF9` | `#101715` |
| Yüzey | `#FFFFFF` | `#18211F` |
| Metin | `#151B1A` | `#EAF0EE` |
| İkincil metin | `#5B6764` | `#A3B0AC` |
| Hata | `#C92A39` | `#FF8A94` |

İkincil metin, istenen `#697572`'nin 4,5:1 kontrasta çekilmiş tonudur. Metin renkleri `theme_contrast_test.dart` ile denetlenir.

- **Yazı tipi:** Manrope (SIL OFL), pakete gömülüdür.
- **Boşluk:** 4, 8, 12, 16, 24, 32; sayfa kenarı 20. **Köşe:** 12, 16, 20.
- **Dokunma alanı:** en az 48 dp.
- **Durumlar:** her liste yükleniyor, boş, hata ve dolu durumlarını gösterir. Boş ve hata ekranı `StateMessage` kullanır, her zaman bir sonraki adımı sunar.
- **Renk tek başına anlam taşımaz:** "Açık" ve "Kapalı" yazıyla da belirtilir.
- **Görseli olmayan işletme:** kategori renginde çizim gösterilir; stok fotoğraf kullanılmaz.
- **Dil:** "sen" hitabı, kısa cümle. Hata mesajı ne olduğunu ve ne yapılacağını söyler.

Denetlenen ölçüler: 320×568, 360×640 (%160 yazı), 400×860, 800×1280. Tablet için ayrı yerleşim yoktur.
