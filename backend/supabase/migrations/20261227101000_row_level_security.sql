-- RLS satırı, sütun yetkileri (GRANT ... (kolon)) alanı korur. İkisi birlikte çalışır:
-- status, verification_status, average_rating, owner_id gibi alanlar için istemciye
-- hiçbir yazma yetkisi verilmez; bunlar yalnızca SECURITY DEFINER fonksiyonlarla değişir.

revoke all on all tables in schema public from anon, authenticated;
revoke execute on all functions in schema public from public, anon, authenticated;
revoke execute on all functions in schema private from public;

-- Politikalarda, üretilmiş sütunda ve invoker tetikleyicilerde kullanılan yardımcılar.
grant execute on function
  private.tr_normalize(text), private.try_uuid(text), private.is_staff(), private.is_admin(),
  private.can_write(), private.public_profile(uuid), private.is_business_member(uuid),
  private.can_edit_business(uuid), private.is_business_public(uuid),
  private.is_business_open(uuid, timestamptz), private.is_review_author(uuid),
  private.is_review_public(uuid)
to anon, authenticated, service_role;

alter table public.cities enable row level security;
alter table public.districts enable row level security;
alter table public.categories enable row level security;
alter table public.profiles enable row level security;
alter table public.businesses enable row level security;
alter table public.business_members enable row level security;
alter table public.business_images enable row level security;
alter table public.business_services enable row level security;
alter table public.business_working_hours enable row level security;
alter table public.reviews enable row level security;
alter table public.review_images enable row level security;
alter table public.review_replies enable row level security;
alter table public.favorites enable row level security;
alter table public.campaigns enable row level security;
alter table public.reports enable row level security;
alter table public.business_verification_requests enable row level security;
alter table private.user_roles enable row level security;
alter table private.account_status enable row level security;
alter table private.audit_logs enable row level security;
alter table private.business_daily_stats enable row level security;

-- Referans veriler ------------------------------------------------------------
grant select on public.cities, public.districts, public.categories to anon, authenticated;
create policy cities_read on public.cities for select to anon, authenticated using (is_active);
create policy districts_read on public.districts for select to anon, authenticated using (is_active);
create policy categories_read on public.categories for select to anon, authenticated using (is_active);

-- Profiller: kişi yalnızca kendi satırını görür; yorum yazarı bilgisi public_profile ile gelir.
grant select on public.profiles to authenticated;
grant update (display_name, avatar_path, hometown_city_id, hometown_district_id,
  residence_city_id, residence_district_id, bio, show_hometown) on public.profiles to authenticated;
create policy profiles_read_own on public.profiles for select to authenticated
  using (id = (select auth.uid()));
create policy profiles_update_own on public.profiles for update to authenticated
  using (id = (select auth.uid()) and deleted_at is null and (select private.can_write()))
  with check (id = (select auth.uid())
    and (avatar_path is null or split_part(avatar_path, '/', 1) = (select auth.uid())::text));

-- İşletmeler -------------------------------------------------------------------
grant select (id, name, slug, description, category_id, hometown_city_id, hometown_district_id,
  city_id, district_id, neighborhood, address, location, phone, whatsapp, website, instagram,
  logo_path, cover_image_path, status, verification_status, average_rating, review_count,
  is_synthetic, version, search_document, created_at, updated_at, deleted_at)
  on public.businesses to anon, authenticated;
grant insert (name, description, category_id, hometown_city_id, hometown_district_id, city_id,
  district_id, neighborhood, address, location, phone, whatsapp, website, instagram)
  on public.businesses to authenticated;
grant update (name, description, category_id, hometown_city_id, hometown_district_id, city_id,
  district_id, neighborhood, address, location, phone, whatsapp, website, instagram)
  on public.businesses to authenticated;
create policy businesses_read_public on public.businesses for select to anon, authenticated
  using (status = 'approved' and deleted_at is null);
create policy businesses_read_member on public.businesses for select to authenticated
  using (deleted_at is null
    and (owner_id = (select auth.uid()) or private.is_business_member(id) or (select private.is_staff())));
create policy businesses_insert_own on public.businesses for insert to authenticated
  with check ((select private.can_write()) and owner_id = (select auth.uid()) and status = 'draft');
create policy businesses_update_member on public.businesses for update to authenticated
  using (private.can_edit_business(id)) with check (private.is_business_member(id));

grant select on public.business_members to authenticated;
create policy members_read on public.business_members for select to authenticated
  using (user_id = (select auth.uid()) or private.is_business_member(business_id));

grant select on public.business_images to anon, authenticated;
grant insert (id, business_id, kind, storage_path, thumbnail_path, sort_order)
  on public.business_images to authenticated;
grant update (sort_order) on public.business_images to authenticated;
grant delete on public.business_images to authenticated;
create policy images_read_public on public.business_images for select to anon, authenticated
  using (moderation_status = 'approved' and private.is_business_public(business_id));
create policy images_read_member on public.business_images for select to authenticated
  using (private.is_business_member(business_id) or (select private.is_staff()));
create policy images_insert_member on public.business_images for insert to authenticated
  with check (private.can_edit_business(business_id));
create policy images_update_member on public.business_images for update to authenticated
  using (private.can_edit_business(business_id)) with check (private.can_edit_business(business_id));
create policy images_delete_member on public.business_images for delete to authenticated
  using (private.can_edit_business(business_id));

grant select on public.business_services, public.business_working_hours, public.campaigns
  to anon, authenticated;
grant insert (business_id, name, description, price_from, price_to, currency, is_active),
  update (name, description, price_from, price_to, currency, is_active), delete
  on public.business_services to authenticated;
create policy services_read_public on public.business_services for select to anon, authenticated
  using (is_active and private.is_business_public(business_id));
create policy services_read_member on public.business_services for select to authenticated
  using (private.is_business_member(business_id));
create policy services_insert on public.business_services for insert to authenticated
  with check (private.can_edit_business(business_id));
create policy services_update on public.business_services for update to authenticated
  using (private.can_edit_business(business_id)) with check (private.can_edit_business(business_id));
create policy services_delete on public.business_services for delete to authenticated
  using (private.can_edit_business(business_id));

grant insert (business_id, day_of_week, open_time, close_time, is_closed, is_open_24_hours), delete
  on public.business_working_hours to authenticated;
create policy hours_read_public on public.business_working_hours for select to anon, authenticated
  using (private.is_business_public(business_id));
create policy hours_read_member on public.business_working_hours for select to authenticated
  using (private.is_business_member(business_id));
create policy hours_insert on public.business_working_hours for insert to authenticated
  with check (private.can_edit_business(business_id));
create policy hours_delete on public.business_working_hours for delete to authenticated
  using (private.can_edit_business(business_id));

grant insert (business_id, title, description, discount_percentage, starts_at, ends_at, status),
  update (title, description, discount_percentage, starts_at, ends_at, status), delete
  on public.campaigns to authenticated;
create policy campaigns_read_public on public.campaigns for select to anon, authenticated
  using (status = 'active' and now() >= starts_at and now() < ends_at
    and private.is_business_public(business_id));
create policy campaigns_read_member on public.campaigns for select to authenticated
  using (private.is_business_member(business_id));
create policy campaigns_insert on public.campaigns for insert to authenticated
  with check (private.can_edit_business(business_id));
create policy campaigns_update on public.campaigns for update to authenticated
  using (private.can_edit_business(business_id)) with check (private.can_edit_business(business_id));
create policy campaigns_delete on public.campaigns for delete to authenticated
  using (private.can_edit_business(business_id));

-- Yorumlar: user_id istemciye açılmaz. Silme, delete_my_review ile yumuşak silmedir.
grant select (id, business_id, rating, comment, status, created_at, updated_at, deleted_at)
  on public.reviews to anon, authenticated;
grant insert (business_id, rating, comment), update (rating, comment) on public.reviews to authenticated;
create policy reviews_read_public on public.reviews for select to anon, authenticated
  using (status = 'published' and deleted_at is null and private.is_business_public(business_id));
create policy reviews_read_own on public.reviews for select to authenticated
  using (user_id = (select auth.uid()) and deleted_at is null);
create policy reviews_insert_own on public.reviews for insert to authenticated
  with check ((select private.can_write()) and user_id = (select auth.uid())
    and private.is_business_public(business_id) and not private.is_business_member(business_id));
create policy reviews_update_own on public.reviews for update to authenticated
  using (user_id = (select auth.uid()) and deleted_at is null and (select private.can_write()))
  with check (user_id = (select auth.uid()));

grant select on public.review_images to anon, authenticated;
grant insert (id, review_id, storage_path), delete on public.review_images to authenticated;
create policy review_images_read_public on public.review_images for select to anon, authenticated
  using (moderation_status = 'approved' and private.is_review_public(review_id));
create policy review_images_read_own on public.review_images for select to authenticated
  using (private.is_review_author(review_id) or (select private.is_staff()));
create policy review_images_insert_own on public.review_images for insert to authenticated
  with check ((select private.can_write()) and private.is_review_author(review_id));
create policy review_images_delete_own on public.review_images for delete to authenticated
  using (private.is_review_author(review_id));

grant select (id, review_id, business_id, content, created_at, updated_at)
  on public.review_replies to anon, authenticated;
grant insert (review_id, business_id, content), update (content), delete
  on public.review_replies to authenticated;
create policy replies_read on public.review_replies for select to anon, authenticated
  using (private.is_review_public(review_id));
create policy replies_read_member on public.review_replies for select to authenticated
  using (private.is_business_member(business_id));
create policy replies_insert on public.review_replies for insert to authenticated
  with check (private.can_edit_business(business_id) and private.is_review_public(review_id));
create policy replies_update on public.review_replies for update to authenticated
  using (private.can_edit_business(business_id)) with check (private.can_edit_business(business_id));
create policy replies_delete on public.review_replies for delete to authenticated
  using (private.can_edit_business(business_id));

-- Favoriler, şikâyetler, doğrulama talepleri -----------------------------------
grant select, delete on public.favorites to authenticated;
grant insert (business_id) on public.favorites to authenticated;
create policy favorites_read_own on public.favorites for select to authenticated
  using (user_id = (select auth.uid()));
create policy favorites_insert_own on public.favorites for insert to authenticated
  with check (user_id = (select auth.uid()) and private.is_business_public(business_id));
create policy favorites_delete_own on public.favorites for delete to authenticated
  using (user_id = (select auth.uid()));

grant select (id, business_id, review_id, reason, description, status, created_at) on public.reports to authenticated;
grant insert (business_id, review_id, reason, description) on public.reports to authenticated;
create policy reports_read_own on public.reports for select to authenticated
  using (reporter_id = (select auth.uid()));
create policy reports_insert_own on public.reports for insert to authenticated
  with check ((select private.can_write()) and reporter_id = (select auth.uid())
    and (business_id is null or private.is_business_public(business_id))
    and (review_id is null or private.is_review_public(review_id)));

grant select (id, business_id, status, review_note, reviewed_at, created_at)
  on public.business_verification_requests to authenticated;
create policy verification_read_member on public.business_verification_requests for select to authenticated
  using (private.is_business_member(business_id));
