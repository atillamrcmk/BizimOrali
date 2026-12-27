# Supabase'i canlıya alma

Bu adımlar hesap açmayı, parola belirlemeyi ve uzak veritabanını değiştirmeyi içerir; **sen yapmalısın**. Komutlar `backend` klasöründe `wsl -d BizimOrali -u root` içinde çalışır.

1. [supabase.com](https://supabase.com) hesabı aç, iki aşamalı doğrulamayı etkinleştir.
2. Yeni proje oluştur. Bölge olarak Frankfurt'u (`eu-central-1`) düşün; yurt dışına aktarım için [SECURITY](SECURITY.md) belgesine bak.
3. Veritabanı parolasını parola yöneticisine kaydet.
4. Deneme için ayrı bir proje kullan; canlıya doğrudan deneme yapma.
5. `supabase login` ve `supabase link --project-ref <ref>`.
6. Neyin uygulanacağına bak: `supabase db push --dry-run`.
7. Uygula: `supabase db push`. **`--include-seed` kullanma**; seed sentetik veridir. İl, ilçe ve kategoriler migration ile gelir.
8. Dashboard → Settings → API: açık şemalar yalnızca `public` olmalı, `private` olmamalı.
9. `supabase functions deploy validate-image delete-account cleanup-orphans`.
10. `supabase secrets set CLEANUP_SECRET=<uzun rastgele değer>`. Dashboard → Integrations → Cron ile `cleanup-orphans` fonksiyonunu günde bir kez, `x-cleanup-secret` başlığıyla çağır.
11. Auth → URL Configuration: Site URL ve Redirect URL olarak `com.bizimorali.app://auth-callback`. Auth → Email: **e-posta onayını aç** (yerelde kapalıdır), en az 8 karakter, harf ve rakam. `supabase/templates/` içindeki Türkçe şablonları ve konu satırlarını yapıştır.
12. **Kendi SMTP sunucunu bağla.** Yerleşik gönderici saatte 2 ileti ve yalnızca proje ekibinin adresleriyle sınırlıdır ([kaynak](https://supabase.com/docs/guides/auth/auth-smtp)); bu yapılmadan gerçek kullanıcı kayıt olamaz.
13. İsteğe bağlı Google girişi: Google Cloud'da OAuth istemcisi (Web) oluştur, yönlendirme adresi `https://<ref>.supabase.co/auth/v1/callback`. Kimlik ve secret'ı Auth → Providers → Google'a gir, `config/production.json` içinde `GOOGLE_AUTH_ENABLED` değerini `true` yap.
14. İlk yöneticiyi SQL Editor'den ata:
    ```sql
    insert into private.user_roles (user_id, role)
    select id, 'admin' from auth.users where email = '<kendi-adresin>';
    ```
    Yönetim arayüzü olmadığı için onaylar da buradan yapılır. İşlemin denetim kaydına senin adınla geçmesi için kimliği belirt:
    ```sql
    begin;
    select set_config('request.jwt.claims', json_build_object('sub',
      (select id from auth.users where email = '<kendi-adresin>'), 'role', 'authenticated')::text, true);
    select id, name, status, pending_images from public.admin_list_businesses();
    select public.admin_set_business_status('<isletme-id>', 'approved', null);
    commit;
    ```
15. `config/production.example.json` dosyasını `production.json` olarak kopyala; URL ve **publishable** anahtarı yaz. Yayın derlemesini al.
16. Kontrol: iki farklı hesapla birbirinin taslağını görmeyi dene (görememeli), kayıt ve şifre e-postasını dene, hesap sil, Dashboard → Advisors uyarılarını incele, yedek planını belirle.

Free planda otomatik yedek yoktur ve proje bir hafta kullanılmazsa durdurulur ([kaynak](https://supabase.com/pricing)).

**Geri dönüş:** Migration'lar ileri yönlüdür. Uygulamadan önce `supabase db dump` al; hatalı değişikliği yeni bir migration ile düzelt. Uzak projede `db reset` çalıştırma, tüm veriyi siler.
