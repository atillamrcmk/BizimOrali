# API sözleşmesi

Adres: `POST {SUPABASE_URL}/rest/v1/rpc/{ad}`. Başlıklar: `apikey` ve oturum varsa `Authorization: Bearer`.

## Herkese açık
| İşlem | Girdi | Çıktı |
|---|---|---|
| `search_businesses` | konum, yarıçap (en çok 200 km), memleket, şehir, ilçe, kategori, metin, puan, `p_verified_only`, `p_open_now`, `p_has_campaign`, `p_sort_by`, `p_limit`, `p_cursor` | `business_card[]` |
| `get_businesses_in_bounds` | harita köşeleri, kategori, memleket, merkez + yarıçap | `business_card[]`, en çok 200 |
| `get_business_details` | `p_business_id`, isteğe bağlı konum | `business_details` veya `null` |
| `get_business_rating_summary` | `p_business_id` | ortalama ve yıldız dağılımı |
| `get_business_reviews` | sıralama, `p_with_photos`, limit, offset | yorum listesi |
| `get_city_business_statistics` | `p_city_id` | memlekete göre işletme sayısı |
| `track_business_event` | işletme, olay | yok; kişisel veri tutulmaz |

`p_sort_by`: `recommended`, `nearest` (konum ister), `highest_rated`, `most_reviewed`, `newest`.
`p_cursor`: önceki sayfanın son kartındaki `cursor` değeri. İstemci içeriğini yorumlamaz.

## Oturum gerektiren
`get_my_favorites`, `get_my_reviews`, `delete_my_review`, `get_my_businesses`, `get_business_for_edit`, `submit_business`, `replace_working_hours`, `archive_business`, `transfer_business_ownership`, `request_business_verification`, `get_business_statistics`.

Favori, yorum, yanıt, hizmet, görsel, kampanya, bildirim ve işletme taslağı tablo uçlarıyla yazılır; RLS ve sütun izinleri uygulanır. `businesses` güncellemesi `version=eq.<n>` filtresiyle yapılır; boş cevap, kaydın başka yerde değiştiği anlamına gelir.

## Moderatör ve yönetici
`admin_*` fonksiyonları. Rol, fonksiyonun içinde denetlenir. `admin_set_user_role`, `admin_add_business_manager`, `admin_upsert_category` ve `admin_list_audit_logs` yalnızca yöneticiye açıktır.

## Edge Functions
| Adres | Gövde | Sonuç |
|---|---|---|
| `/functions/v1/validate-image` | `{source: "business"\|"review", image_id}` | 200, 404, 422 |
| `/functions/v1/delete-account` | `{confirm: true}` | 200; geri alınamaz |
| `/functions/v1/cleanup-orphans` | başlık `x-cleanup-secret` | 200, 401 |

## Hata kodları
Kural hataları HTTP 400 ve `{"code":"P0001","message":"<kod>"}` biçimindedir.

`own_business_review`, `rate_limited`, `business_incomplete`, `invalid_status_transition`, `image_limit_exceeded`, `image_not_validated`, `service_limit_exceeded`, `campaigns_not_allowed`, `not_found`, `invalid_cursor`, `invalid_sort`, `invalid_location`, `invalid_radius`, `invalid_bounds`, `invalid_hours`, `search_text_too_long`, `note_required`, `new_owner_not_member`, `own_business_moderation`, `own_role_change`.

Yetki hatası `42501` koduyla gelir.
