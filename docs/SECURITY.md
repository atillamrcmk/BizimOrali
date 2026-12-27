# Güvenlik ve kişisel veriler

## Rol matrisi

| İşlem | Misafir | Kullanıcı | İşletme yetkilisi | Moderatör | Yönetici |
|---|:-:|:-:|:-:|:-:|:-:|
| Yayındaki işletme ve yorumları görme | ✓ | ✓ | ✓ | ✓ | ✓ |
| Favori, yorum, bildirim | – | ✓ | ✓ (kendi işletmesine yorum hariç) | ✓ | ✓ |
| İşletme başvurusu | – | ✓ | ✓ | ✓ | ✓ |
| İşletme bilgisi, görsel, kampanya, yanıt | – | – | kendi işletmesi | – | – |
| Yayına alma, doğrulama, görsel ve yorum moderasyonu | – | – | – | ✓ (kendi işletmesi hariç) | ✓ (kendi işletmesi hariç) |
| Hesap kısıtlama | – | – | – | ✓ (yetkililer hariç) | ✓ |
| Rol verme, kategori, denetim kaydı | – | – | – | – | ✓ |

Roller `private.user_roles` tablosundan okunur; kullanıcının değiştirebildiği `user_metadata`'ya güvenilmez.

## Önlemler

- Tüm açık tablolarda RLS ve sütun düzeyinde izin; `private` şeması API'ye kapalı.
- `security definer` fonksiyonlarda boş `search_path` ve açık yetki denetimi.
- Oturum belirteci Android Keystore destekli depoda tutulur. OAuth ve e-posta bağlantılarında PKCE kullanılır.
- Görsellerin içeriği sunucuda doğrulanır, konum bilgisi taşıyan EXIF atılır, moderasyondan önce yayımlanmaz.
- Dış bağlantılarda yalnızca izinli şemalar açılır.
- Yayın derlemesinde şifresiz HTTP kapalıdır; yalnızca debug derlemesi yerel sunucu için açar.
- Günlüğe yalnızca hata kodu yazılır.
- `run-tests.ps1` Git'e girecek dosyalarda bilinen anahtar biçimlerini tarar.

## Anahtarlar

| Değer | Mobil | Git | Yeri |
|---|:-:|:-:|---|
| Supabase URL, publishable key | ✓ | – | `config/*.json` |
| Secret / service_role key | **asla** | **asla** | Edge Functions ortamı (Supabase verir) |
| Veritabanı parolası, `CLEANUP_SECRET`, Google secret | **asla** | **asla** | parola yöneticisi, Supabase Secrets |
| İmza anahtarı | – | **asla** | güvenli yedek |

## Bilinen açık noktalar

- Kayıt ve girişte CAPTCHA yok. Canlıda Supabase'in hCaptcha veya Turnstile desteği açılmalı.
- Hız sınırı kullanıcı başınadır; misafir aramaları için IP sınırı yoktur.
- Yönetici hesaplarında iki aşamalı doğrulama zorunlu değil.
- Yorumlar yayın sonrası denetlenir. Otomatik küfür veya spam süzgeci yok.
- Sahiplik kanıtı akışı yok; doğrulama rozeti moderatörün elle araştırmasına dayanır.
- Edge Functions bağımsız bir sızma testinden geçmedi.

## Kişisel veriler (KVKK)

> Teknik önlemler tek başına KVKK uyumu sağlamaz. Canlıdan önce bir hukukçudan görüş alınmalıdır.

| Veri | Amaç | Saklama |
|---|---|---|
| E-posta, parola özeti | hesap | hesap silinene kadar |
| Görünen ad, fotoğraf | yorum yazarı | hesap silinene kadar |
| Memleket, yaşanan yer | kişiselleştirme; isteğe bağlı | hesap silinene kadar |
| Anlık konum | mesafe hesabı | **saklanmaz**; sorgu parametresi olarak gider, sunucu erişim günlüğü ayrıca değerlendirilmeli |
| İşletme telefonu, adresi | ilan | işletme kaldırılana kadar |

T.C. kimlik numarası, kimlik fotoğrafı, rehber, arka plan konumu ve konum geçmişi **istenmez**. Memleket, kullanıcı açmadıkça yorumlarda görünmez.

Hesap silme uygulama içindedir: profil, favori, yorum ve dosyalar silinir; sahibi olunan işletme yayından kalkar, iletişim bilgisi temizlenir.

Hukuki inceleme konuları:

1. Memleket bilgisinin "etnik köken" çağrışımı nedeniyle özel nitelikli veri sayılıp sayılmayacağı
2. Aydınlatma metni ile açık rızanın ayrılması
3. Supabase bölgesi nedeniyle yurt dışına aktarım ve sözleşme şartları
4. VERBİS kayıt yükümlülüğü
5. Saklama ve imha politikası, yedeklerdeki silinmiş veriler
6. Yorumlarda yer sağlayıcı sorumluluğu, kaldırma talebi süreci
7. İşletmecinin "Bayburtlu" beyanı ve hemşehri vurgusunun ayrımcılık açısından değerlendirilmesi
8. Kullanım koşulları, yaş sınırı, ticari elektronik ileti kuralları

Uygulamadaki metinler taslaktır; bağlantılar `PRIVACY_POLICY_URL` ve `TERMS_URL` ile verilir.
