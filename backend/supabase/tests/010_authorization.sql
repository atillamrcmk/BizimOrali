-- RLS ve sütun yetkileri gerçek rollerle (anon / authenticated + JWT) sınanır, service_role ile değil.
begin;
create extension if not exists pgtap with schema extensions;
select plan(47);

create function pg_temp.login(p_user text) returns void language plpgsql as $$
begin
  execute 'reset role';
  perform set_config('request.jwt.claims', case when p_user is null then '{"role":"anon"}'
    else json_build_object('sub', p_user, 'role', 'authenticated')::text end, true);
  execute 'set local role ' || case when p_user is null then 'anon' else 'authenticated' end;
end $$;
create function pg_temp.affected(p_sql text) returns integer language plpgsql as $$
declare n integer; begin execute p_sql; get diagnostics n = row_count; return n; end $$;
grant execute on all functions in schema pg_temp to public;

select is((select count(*)::int from pg_class c join pg_namespace n on n.oid = c.relnamespace
  where n.nspname in ('public', 'private') and c.relkind = 'r' and not c.relrowsecurity), 0, 'tüm tablolarda RLS açık');
select is((select count(*)::int from pg_proc p join pg_namespace n on n.oid = p.pronamespace
  where n.nspname in ('public', 'private') and p.prosecdef and not coalesce(array_to_string(p.proconfig, ','), '') like '%search_path=%'),
  0, 'tüm SECURITY DEFINER fonksiyonlarında search_path sabit');

-- Misafir
select pg_temp.login(null);
select ok((select count(*) from public.businesses) > 50, 'misafir onaylı işletmeleri görür');
select is((select count(*)::int from public.businesses where status <> 'approved'), 0, 'misafir onaysız işletme görmez');
select is((select count(*)::int from public.businesses where id = '9a8450e3-0cc3-52a1-a128-e865ceeb9f11'), 0, 'askıdaki işletme gizli');
select throws_ok('select owner_id from public.businesses', '42501', null, 'owner_id okunamaz');
select throws_ok('select user_id from public.reviews', '42501', null, 'yorum user_id okunamaz');
select throws_ok('select * from public.profiles', '42501', null, 'misafir profil okuyamaz');
select throws_ok('select * from public.favorites', '42501', null, 'misafir favori okuyamaz');
select throws_ok($$insert into public.reviews (business_id, rating) values ('72198bfe-a61a-5619-a72b-1361eda594eb', 5)$$, '42501', null, 'misafir yorum yazamaz');
select throws_ok('select public.admin_list_businesses()', '42501', null, 'misafir yönetici RPC çağıramaz');
select throws_ok('select * from private.user_roles', '42501', null, 'rol tablosu kapalı');
select throws_ok('select * from private.audit_logs', '42501', null, 'denetim kaydı kapalı');

-- Normal kullanıcı
select pg_temp.login('0c8841d8-0fa9-5f6d-a89d-6307526d717b');
select is((select count(*)::int from public.profiles), 1, 'kullanıcı yalnız kendi profilini görür');
select lives_ok($$update public.profiles set bio = 'merhaba' where id = '0c8841d8-0fa9-5f6d-a89d-6307526d717b'$$, 'kendi profilini günceller');
select is(pg_temp.affected($$update public.profiles set bio = 'x' where id = '33398555-132e-52a5-a131-a7e9510f4f1a'$$), 0, 'başkasının profilini güncelleyemez');
select throws_ok($$insert into private.user_roles values ('0c8841d8-0fa9-5f6d-a89d-6307526d717b', 'admin')$$, '42501', null, 'kendine rol veremez');
select throws_ok($$select public.admin_set_user_role('0c8841d8-0fa9-5f6d-a89d-6307526d717b', 'admin', true)$$, '42501', null, 'rol RPC reddedilir');
select throws_ok($$select public.admin_set_business_status('d1bc87b6-6d8e-5b84-a3d4-05bbd9e092c3', 'approved')$$, '42501', null, 'kullanıcı işletme onaylayamaz');
select throws_ok($$select public.service_prepare_account_deletion('33398555-132e-52a5-a131-a7e9510f4f1a')$$, '42501', null, 'servis RPC kapalı');
select is(pg_temp.affected($$update public.businesses set name = 'Ele geçirildi' where id = 'e617d306-71ef-5f44-a850-8333b1d5201a'$$), 0, 'başkasının işletmesini düzenleyemez');
select throws_ok($$insert into public.business_services (business_id, name) values ('e617d306-71ef-5f44-a850-8333b1d5201a', 'Sahte')$$, '42501', null, 'başka işletmeye hizmet ekleyemez');
select throws_ok($$insert into public.businesses (name, category_id, status) values ('X Oto', 'd8544cfd-2207-5afb-a1fb-0a75b779b56e', 'approved')$$, '42501', null, 'status ile ekleme yapamaz');
select throws_ok($$insert into public.businesses (name, category_id, owner_id) values ('X Oto', 'd8544cfd-2207-5afb-a1fb-0a75b779b56e', '33398555-132e-52a5-a131-a7e9510f4f1a')$$, '42501', null, 'owner_id atayamaz');
select is((select count(*)::int from public.reports), 0, 'başkasının şikâyetini görmez');
select lives_ok($$insert into public.reports (business_id, reason) values ('72198bfe-a61a-5619-a72b-1361eda594eb', 'spam')$$, 'şikâyet oluşturur');
select throws_ok($$insert into public.reports (reason) values ('spam')$$, '23514', null, 'hedefsiz şikâyet reddedilir');
select is((select count(*)::int from public.favorites where user_id <> '0c8841d8-0fa9-5f6d-a89d-6307526d717b'), 0, 'başkasının favorisi görünmez');
select throws_ok($$insert into public.review_replies (review_id, business_id, content)
  select id, business_id, 'sahte cevap' from public.reviews where business_id = '72198bfe-a61a-5619-a72b-1361eda594eb' limit 1$$, '42501', null, 'üye olmayan cevap yazamaz');

-- İşletme sahibi
select pg_temp.login('a773e66b-c4d6-549a-a9b7-db2c6ac9f6ac');
select throws_ok($$update public.businesses set status = 'approved' where id = 'd1bc87b6-6d8e-5b84-a3d4-05bbd9e092c3'$$, '42501', null, 'sahip kendini onaylayamaz');
select throws_ok($$update public.businesses set verification_status = 'verified' where id = 'e617d306-71ef-5f44-a850-8333b1d5201a'$$, '42501', null, 'sahip rozet veremez');
select throws_ok($$update public.businesses set average_rating = 5 where id = 'e617d306-71ef-5f44-a850-8333b1d5201a'$$, '42501', null, 'sahip puanı değiştiremez');
select throws_ok($$update public.businesses set cover_image_path = 'x' where id = 'e617d306-71ef-5f44-a850-8333b1d5201a'$$, '42501', null, 'moderasyonsuz kapak atanamaz');
select throws_ok($$insert into public.reviews (business_id, rating) values ('e617d306-71ef-5f44-a850-8333b1d5201a', 5)$$, 'P0001', 'own_business_review', 'kendi işletmesini puanlayamaz');
select is(pg_temp.affected($$delete from public.business_services where business_id = '72198bfe-a61a-5619-a72b-1361eda594eb'$$), 0, 'başka işletmenin hizmetini silemez');
select throws_ok($$select public.delete_my_review((select id from public.reviews where business_id = 'e617d306-71ef-5f44-a850-8333b1d5201a' limit 1))$$, 'P0001', 'not_found', 'olumsuz yorumu silemez');
select throws_ok($$insert into public.business_images (business_id, storage_path, thumbnail_path, moderation_status)
  values ('e617d306-71ef-5f44-a850-8333b1d5201a', 'e617d306-71ef-5f44-a850-8333b1d5201a/a.webp', 'e617d306-71ef-5f44-a850-8333b1d5201a/b.webp', 'approved')$$, '42501', null, 'görseli kendisi onaylayamaz');
select lives_ok($$update public.businesses set website = 'https://ornek.test' where id = 'e617d306-71ef-5f44-a850-8333b1d5201a'$$, 'kritik olmayan alanı günceller');
select is((select status::text from public.businesses where id = 'e617d306-71ef-5f44-a850-8333b1d5201a'), 'approved', 'kritik olmayan değişiklik yayını etkilemez');
select lives_ok($$update public.businesses set name = 'Yılmaz Oto Yeni' where id = 'e617d306-71ef-5f44-a850-8333b1d5201a'$$, 'adını günceller');
select is((select status::text || '/' || verification_status::text from public.businesses where id = 'e617d306-71ef-5f44-a850-8333b1d5201a'), 'pending_review/unverified', 'kritik değişiklik yeniden moderasyona alır ve rozeti düşürür');

-- Moderatör ve yönetici
select pg_temp.login('74d09ab3-9cd1-5de0-ac11-8cc59d5bd8dd');
select ok((select count(*) from public.admin_list_businesses()) >= 3, 'moderatör başvuruları listeler');
select throws_ok($$select public.admin_set_user_role('0c8841d8-0fa9-5f6d-a89d-6307526d717b', 'admin', true)$$, '42501', null, 'moderatör rol dağıtamaz');
select throws_ok($$select public.admin_set_account_status('e119dd66-ed99-5099-a8de-e391e7360cf4', 'suspended')$$, '42501', null, 'moderatör yöneticiyi kısıtlayamaz');
select lives_ok($$select public.admin_set_account_status('0c8841d8-0fa9-5f6d-a89d-6307526d717b', 'restricted', 'test')$$, 'moderatör kullanıcıyı kısıtlar');
select pg_temp.login('0c8841d8-0fa9-5f6d-a89d-6307526d717b');
select throws_ok($$insert into public.reviews (business_id, rating) values ('72198bfe-a61a-5619-a72b-1361eda594eb', 5)$$, '42501', null, 'kısıtlı hesap yazamaz');
select pg_temp.login('e119dd66-ed99-5099-a8de-e391e7360cf4');
select is((select count(*)::int from public.admin_list_audit_logs() where action = 'account.status_changed'), 1, 'işlem denetim kaydına düştü');

select * from finish();
rollback;
