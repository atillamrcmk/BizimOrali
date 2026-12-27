# API

İşlem listesi ve hata kodları: [contracts/api/rpc.md](../contracts/api/rpc.md). Cevap biçimleri: [contracts/schemas](../contracts/schemas).

Yerel adres `http://127.0.0.1:54321`; emülatörden `http://10.0.2.2:54321`.

```powershell
$key = '<config/local.json içindeki publishable anahtar>'
Invoke-RestMethod 'http://127.0.0.1:54321/rest/v1/rpc/search_businesses' -Method Post -Headers @{ apikey = $key } -ContentType 'application/json' -Body '{"p_hometown_city_id":69,"p_city_id":34,"p_latitude":41.039,"p_longitude":28.859,"p_sort_by":"nearest","p_limit":5}'
```

## Görsel yükleme sırası

1. İstemci küçültür, WebP'ye çevirir, EXIF'i atar.
2. Dosya özel bucket'a yüklenir: `<işletme-id>/<uuid>.webp`.
3. `business_images` satırı `pending` durumunda eklenir.
4. `validate-image` dosyanın gerçek biçimini, boyutunu ve meta verisini denetler; geçmezse dosya da satır da silinir.
5. Moderatör onaylayınca görsel herkese açılır.

Yarıda kalan yüklemeleri `cleanup-orphans` 24 saat sonra siler.

## Moderasyon

Yönetim arayüzü yoktur. Moderatör işlemleri `admin_*` RPC'leriyle veya Supabase SQL editöründen yapılır; bkz. [SUPABASE_SETUP](SUPABASE_SETUP.md), adım 14.
