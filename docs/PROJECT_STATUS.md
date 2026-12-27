# Proje durumu

Son güncelleme: 27.12.2026. FAZ 0–8 tamamlandı; canlı ortam kurulumu ve cihaz denemeleri açık.

## Son doğrulama

| Kontrol | Sonuç |
|---|---|
| `flutter analyze` | sorun yok |
| Mobil birim ve ekran testleri | 56/56 |
| pgTAP | 114/114 |
| HTTP ve sözleşme testleri | 19/19 |
| Uçtan uca akış (emülatör + yerel Supabase) | 1/1 |
| Sır taraması | 257 dosya, bulgu yok |
| Demo debug APK | üretildi |
| Release APK | derleniyor; anahtar olmadığı için imzasız. Küçültülmüş sürüm emülatörde açıldı (geçici test imzasıyla) |

## Kabul ölçütleri

**Tamamlandı ve doğrulandı**
- Öncelikli akış: memleket → şehir → ana sayfa → kategori → en yakın → detay → favori → yorum → yol tarifi
- Harita: puan işaretçisi, kümeleme, seçili kart, "Bu bölgede ara", konuma dönme
- E-posta ile kayıt, giriş, şifre sıfırlama bağlantısı, hesap silme
- İşletme başvurusu: taslak, konum seçme, görsel yükleme, saatler, hizmet, gönderme
- İşletme paneli, kampanya kaydı ve yorum yanıtlama yetkileri
- RLS, moderasyon kuralları, görsel doğrulama, denetim kaydı (backend testleriyle)
- Koyu tema, küçük ekran, büyük yazı, demo modu, bağlantı hatası ekranları
- PowerShell betikleri (`run-android` ve `-Reset` dışında)

**Kodlandı ancak doğrulanamadı**
- iOS (macOS gerekir)
- Gerçek Android telefon ve `run-android.ps1`
- `start-backend.ps1 -Reset` (aynı işi yapan `supabase db reset` denendi)
- Yoruma fotoğraf ekleme, yorum düzenleme ve bildirim formu: sunucu tarafı test edildi, ekranları elle denenmedi

**Kısmen tamamlandı**
- Moderasyon: sunucu işlemleri hazır, yönetim arayüzü yok; onay SQL ile yapılır
- Gizlilik ve kullanım metinleri: taslak

**Harici yapılandırma bekliyor**
- Canlı Supabase projesi, SMTP, Google girişi, imza anahtarı, `cleanup-orphans` zamanlaması

**Henüz yapılmadı**
- Hukuki inceleme, yük testi, bağımsız güvenlik testi, CI, hata izleme, mağaza kaydı

## Canlıya hazırlık listesi

- [ ] Canlı Supabase kuruldu, seed aktarılmadı
- [ ] E-posta onayı, SMTP ve CAPTCHA açık
- [ ] İki hesapla RLS denemesi yapıldı
- [ ] Yönetici atandı, başvuru onay süreci belirlendi
- [ ] Yedek planı (Pro) ve geri yükleme denemesi
- [ ] KVKK metinleri hukukçu onayından geçti, bağlantıları eklendi
- [ ] İl ve ilçe listesi resmî kaynakla karşılaştırıldı
- [ ] İmza anahtarı üretildi ve yedeklendi
- [ ] Gerçek telefonlarda denendi
- [ ] Hata izleme kuruldu
- [ ] Mağaza metinleri, ekran görüntüleri, veri güvenliği formu
