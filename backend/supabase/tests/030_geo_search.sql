begin;
create extension if not exists pgtap with schema extensions;
select plan(24);
set local role anon;
-- Esenyurt merkezi
select ok((select count(*) from public.search_businesses(41.0343, 28.6801, 5000, p_limit => 50)) > 0, '5 km içinde sonuç var');
select is((select count(*)::int from public.search_businesses(41.0343, 28.6801, 5000, p_limit => 50) where distance_meters > 5000), 0, 'yarıçap aşılmaz');
select ok((select count(*) from public.search_businesses(41.0343, 28.6801, 1000, p_limit => 50))
  < (select count(*) from public.search_businesses(41.0343, 28.6801, 10000, p_limit => 50)), 'yarıçap büyüdükçe sonuç artar');
select is((select array_agg(distance_meters) from public.search_businesses(41.0343, 28.6801, 25000, p_sort_by => 'nearest', p_limit => 50)),
  (select array_agg(distance_meters order by distance_meters) from public.search_businesses(41.0343, 28.6801, 25000, p_sort_by => 'nearest', p_limit => 50)), 'en yakın sırası doğru');
-- Bilinen mesafe: 0.01 derece enlem yaklaşık 1111 m
reset role;
update public.businesses set location = 'SRID=4326;POINT(28.6801 41.0443)' where id = '72198bfe-a61a-5619-a72b-1361eda594eb';
update public.businesses set status = 'approved' where id = '72198bfe-a61a-5619-a72b-1361eda594eb'; -- konum değişince moderasyona düşer
set local role anon;
select ok((select abs(distance_meters - 1110.7) < 3 from public.search_businesses(41.0343, 28.6801, 5000, p_limit => 50) where id = '72198bfe-a61a-5619-a72b-1361eda594eb'), 'metre cinsinden mesafe doğru');
select is((select count(*)::int from public.search_businesses(p_hometown_city_id => 69, p_city_id => 34, p_limit => 50)
  where hometown_city_name <> 'Bayburt' or city_name <> 'İstanbul'), 0, 'memleket + şehir filtresi');
select ok((select count(*) from public.search_businesses(p_hometown_city_id => 69, p_city_id => 34, p_category_id => 'd8544cfd-2207-5afb-a1fb-0a75b779b56e')) >= 5, 'ana kategori alt kategorileri kapsar');
select is((select count(*)::int from public.search_businesses(p_minimum_rating => 4, p_limit => 50) where average_rating < 4), 0, 'puan filtresi');
select is((select count(*)::int from public.search_businesses(p_verified_only => true, p_limit => 50) where not is_verified), 0, 'doğrulanmış filtresi');
select is((select count(*)::int from public.search_businesses(p_open_now => true, p_limit => 50) where is_open is distinct from true), 0, 'şu anda açık filtresi');
select is((select count(*)::int from public.search_businesses(p_has_campaign => true, p_limit => 50) where campaign_title is null), 0, 'kampanya filtresi');
select is((select count(*)::int from public.search_businesses(p_search_text => 'ÇORUH')), (select count(*)::int from public.search_businesses(p_search_text => 'coruh')), 'Türkçe karakterden bağımsız arama');
select ok((select count(*) from public.search_businesses(p_search_text => 'çoruh')) >= 3, 'çoruh araması sonuç verir');
select ok((select count(*) from public.search_businesses(p_search_text => 'balata')) >= 1, 'hizmet adında arama');
select is((select count(*)::int from public.search_businesses(p_search_text => '%')), 0, 'joker karakter kaçışlanır');
select throws_ok($$select * from public.search_businesses(95, 28)$$, '22023', 'invalid_location', 'geçersiz enlem');
select throws_ok($$select * from public.search_businesses(p_sort_by => 'x; drop table')$$, '22023', 'invalid_sort', 'geçersiz sıralama');
select throws_ok($$select * from public.search_businesses(p_cursor => 'bozuk')$$, '22023', 'invalid_cursor', 'geçersiz cursor');
select is((select count(*)::int from public.search_businesses(p_limit => 5000)), 50, 'üst sınır 50');
-- Sayfalama: tüm sıralamalarda tekrar ve eksik olmadan tüm kayıtlar gezilir
reset role;
create function pg_temp.walk(p_sort text) returns text language plpgsql as $$
declare v_cursor text; v_ids uuid[] := '{}'; v_page uuid[]; v_next text;
begin
  loop
    select array_agg(id order by n), (array_agg(cursor order by n desc))[1] into v_page, v_next
    from (select id, cursor, row_number() over () n from public.search_businesses(41.03, 28.68, p_city_id => 34, p_sort_by => p_sort, p_limit => 7, p_cursor => v_cursor)) s;
    exit when v_page is null or cardinality(v_ids) > 200;
    v_ids := v_ids || v_page; v_cursor := v_next;
  end loop;
  return cardinality(v_ids) || '/' || (select count(distinct x) from unnest(v_ids) x) || '/' || (select count(*) from public.businesses where status = 'approved');
end $$;
select ok(split_part(w, '/', 1) = split_part(w, '/', 2) and split_part(w, '/', 1) = split_part(w, '/', 3), s || ' sayfalama eksiksiz: ' || w)
from (select s, pg_temp.walk(s) w from unnest(array['nearest', 'highest_rated', 'most_reviewed', 'newest', 'recommended']) s) x;
select * from finish();
rollback;
