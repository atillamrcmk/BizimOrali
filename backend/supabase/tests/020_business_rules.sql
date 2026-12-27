begin;
create extension if not exists pgtap with schema extensions;
select plan(43);

create function pg_temp.login(p_user text) returns void language plpgsql as $$
begin
  execute 'reset role';
  perform set_config('request.jwt.claims', json_build_object('sub', p_user, 'role', 'authenticated')::text, true);
  execute 'set local role authenticated';
end $$;
grant execute on all functions in schema pg_temp to public;

-- Referans veri
select is((select count(*)::int from public.cities), 81, '81 il');
select is((select count(*)::int from public.districts), 973, '973 ilçe');
select is((select name from public.cities where plate_code = 69), 'Bayburt', '69 = Bayburt');
select is((select count(*)::int from public.categories where parent_id is null), 20, '20 ana kategori');
select throws_ok($$update public.profiles set residence_city_id = 34,
  residence_district_id = (select id from public.districts where city_id = 69 limit 1) where id = '0c8841d8-0fa9-5f6d-a89d-6307526d717b'$$, '23503', null, 'ilçe başka ile aitse reddedilir');
select throws_ok($$update public.profiles set residence_city_id = null,
  residence_district_id = (select id from public.districts where city_id = 69 limit 1) where id = '0c8841d8-0fa9-5f6d-a89d-6307526d717b'$$, '23514', null, 'ilsiz ilçe reddedilir');

-- Yorum ve puan
create temp table t_before as select review_count, average_rating from public.businesses where id = '72198bfe-a61a-5619-a72b-1361eda594eb';
delete from public.reviews where user_id = '0c8841d8-0fa9-5f6d-a89d-6307526d717b';
grant select on t_before to public;
select pg_temp.login('0c8841d8-0fa9-5f6d-a89d-6307526d717b');
select throws_ok($$insert into public.reviews (business_id, rating) values ('72198bfe-a61a-5619-a72b-1361eda594eb', 6)$$, '23514', null, 'puan 5 üstü olamaz');
select throws_ok($$insert into public.reviews (business_id, rating) values ('72198bfe-a61a-5619-a72b-1361eda594eb', 0)$$, '23514', null, 'puan 1 altı olamaz');
select lives_ok($$insert into public.reviews (business_id, rating, comment) values ('72198bfe-a61a-5619-a72b-1361eda594eb', 1, 'test yorumu')$$, 'yorum eklenir');
select throws_ok($$insert into public.reviews (business_id, rating) values ('72198bfe-a61a-5619-a72b-1361eda594eb', 5)$$, '23505', null, 'ikinci aktif yorum engellenir');
select is((select review_count from public.businesses where id = '72198bfe-a61a-5619-a72b-1361eda594eb'), (select review_count + 1 from t_before), 'yorum sayısı sunucuda arttı');
select is((select average_rating from public.businesses where id = '72198bfe-a61a-5619-a72b-1361eda594eb'),
  (select round(avg(rating), 2) from public.reviews where business_id = '72198bfe-a61a-5619-a72b-1361eda594eb' and status = 'published' and deleted_at is null), 'ortalama doğru');
select lives_ok($$update public.reviews set rating = 5 where business_id = '72198bfe-a61a-5619-a72b-1361eda594eb' and id in (select id from public.get_my_reviews())$$, 'yorum düzenlenir');
select is((select average_rating from public.businesses where id = '72198bfe-a61a-5619-a72b-1361eda594eb'),
  (select round(avg(rating), 2) from public.reviews where business_id = '72198bfe-a61a-5619-a72b-1361eda594eb' and status = 'published'), 'düzenleme ortalamayı günceller');
select is((select count(*)::int from public.get_business_reviews('72198bfe-a61a-5619-a72b-1361eda594eb') where is_mine), 1, 'kendi yorumum işaretli');
select lives_ok($$select public.delete_my_review((select id from public.get_my_reviews() where business_id = '72198bfe-a61a-5619-a72b-1361eda594eb'))$$, 'yorum silinir');
select is((select review_count from public.businesses where id = '72198bfe-a61a-5619-a72b-1361eda594eb'), (select review_count from t_before), 'silinen yorum puandan çıkar');
select lives_ok($$insert into public.reviews (business_id, rating) values ('72198bfe-a61a-5619-a72b-1361eda594eb', 4)$$, 'silindikten sonra yeniden yorum yazılabilir');
select pg_temp.login('74d09ab3-9cd1-5de0-ac11-8cc59d5bd8dd');
select lives_ok($$select public.admin_set_review_status((select id from public.reviews where business_id = '72198bfe-a61a-5619-a72b-1361eda594eb' order by created_at desc limit 1), 'hidden')$$, 'moderatör yorumu gizler');
select is((select review_count from public.businesses where id = '72198bfe-a61a-5619-a72b-1361eda594eb'), (select review_count from t_before), 'gizli yorum puana girmez');

-- Başvuru akışı
select pg_temp.login('0c8841d8-0fa9-5f6d-a89d-6307526d717b');
select lives_ok($$insert into public.businesses (name, category_id, hometown_city_id) values ('Akış Test Oto', 'c9e99eee-00d5-5717-a1ee-b328ef8c7bb6', 69)$$, 'taslak oluşur');
select throws_ok($$select public.submit_business((select id from public.get_my_businesses() where name = 'Akış Test Oto'))$$, 'P0001', 'business_incomplete', 'eksik başvuru reddedilir');
select lives_ok($$update public.businesses set city_id = 34, district_id = (select id from public.districts where city_id = 34 and name = 'Esenyurt'),
  address = 'Örnek Sokak 1', location = 'SRID=4326;POINT(28.68 41.03)', phone = '+900000009999' where name = 'Akış Test Oto'$$, 'taslak tamamlanır');
select is(public.submit_business((select id from public.get_my_businesses() where name = 'Akış Test Oto'))::text, 'pending_review', 'başvuru incelemeye düşer');
select is((select count(*)::int from public.search_businesses(p_search_text => 'akış test')), 0, 'onaysız işletme aramada çıkmaz');
select throws_ok($$select public.submit_business((select id from public.get_my_businesses() where name = 'Akış Test Oto'))$$, 'P0001', 'invalid_status_transition', 'iki kez gönderilemez');
select pg_temp.login('e119dd66-ed99-5099-a8de-e391e7360cf4');
select lives_ok($$select public.admin_set_business_status((select id from public.admin_list_businesses() where name = 'Akış Test Oto'), 'approved')$$, 'yönetici onaylar');
select is((select count(*)::int from public.search_businesses(p_search_text => 'AKIŞ TEST')), 1, 'onaylanan işletme aramada çıkar');
select throws_ok($$select public.admin_set_business_status('72198bfe-a61a-5619-a72b-1361eda594eb', 'suspended')$$, 'P0001', 'note_required', 'askıya alma gerekçe ister');

-- Limitler ve kampanyalar
select pg_temp.login('0c8841d8-0fa9-5f6d-a89d-6307526d717b');
select lives_ok($$insert into public.business_images (business_id, storage_path, thumbnail_path)
  select b.id, b.id || '/g' || i, b.id || '/t' || i from public.get_my_businesses() b, generate_series(1, 5) i where b.name = 'Akış Test Oto'$$, '5 galeri görseli eklenir');
select throws_ok($$insert into public.business_images (business_id, storage_path, thumbnail_path)
  select b.id, b.id || '/g6', b.id || '/t6' from public.get_my_businesses() b where b.name = 'Akış Test Oto'$$, 'P0001', 'image_limit_exceeded', '6. görsel reddedilir');
select throws_ok($$insert into public.campaigns (business_id, title, starts_at, ends_at)
  select id, 'Ters tarih', now(), now() - interval '1 day' from public.get_my_businesses() where name = 'Akış Test Oto'$$, '23514', null, 'bitiş başlangıçtan önce olamaz');
select throws_ok($$insert into public.campaigns (business_id, title, discount_percentage, ends_at)
  select id, 'Fazla indirim', 101, now() + interval '1 day' from public.get_my_businesses() where name = 'Akış Test Oto'$$, '23514', null, 'indirim 100 üstü olamaz');
reset role;
select throws_ok('delete from private.audit_logs', 'P0001', 'audit_log_immutable', 'denetim kaydı silinemez');
insert into public.campaigns (business_id, title, starts_at, ends_at) values ('72198bfe-a61a-5619-a72b-1361eda594eb', 'Süresi dolmuş', now() - interval '9 day', now() - interval '1 day');
set local role anon;
select is((select count(*)::int from public.campaigns where business_id = '72198bfe-a61a-5619-a72b-1361eda594eb' and title = 'Süresi dolmuş'), 0, 'süresi dolan kampanya görünmez');
reset role;

-- Çalışma saatleri (İstanbul saatiyle; 2027-01-04 Pazartesi)
delete from public.business_working_hours where business_id = '72198bfe-a61a-5619-a72b-1361eda594eb';
select is(private.is_business_open('72198bfe-a61a-5619-a72b-1361eda594eb', now()), null, 'saat yoksa bilinmiyor (null)');
insert into public.business_working_hours (business_id, day_of_week, open_time, close_time) values ('72198bfe-a61a-5619-a72b-1361eda594eb', 1, '20:00', '02:00');
select is(private.is_business_open('72198bfe-a61a-5619-a72b-1361eda594eb', '2027-01-04 23:00+03'), true, 'gece vardiyası: Pazartesi 23:00 açık');
select is(private.is_business_open('72198bfe-a61a-5619-a72b-1361eda594eb', '2027-01-05 01:59+03'), true, 'gece yarısından sonra 01:59 açık');
select is(private.is_business_open('72198bfe-a61a-5619-a72b-1361eda594eb', '2027-01-05 02:00+03'), false, '02:00 kapalı');
select is(private.is_business_open('72198bfe-a61a-5619-a72b-1361eda594eb', '2027-01-04 01:00+03'), false, 'Pazartesi 01:00 kapalı (Pazar kaydı yok)');

-- Hesap silme hazırlığı
select lives_ok($$select * from public.service_prepare_account_deletion('a773e66b-c4d6-549a-a9b7-db2c6ac9f6ac')$$, 'hesap silme hazırlığı çalışır');
select is((select status::text || coalesce(phone, '-') from public.businesses where id = 'e617d306-71ef-5f44-a850-8333b1d5201a'), 'archived-', 'işletme arşivlenir, telefon silinir');
delete from auth.users where id = 'a773e66b-c4d6-549a-a9b7-db2c6ac9f6ac';
select is((select count(*)::int from public.profiles where id = 'a773e66b-c4d6-549a-a9b7-db2c6ac9f6ac'), 0, 'profil cascade ile silinir');

select * from finish();
rollback;
