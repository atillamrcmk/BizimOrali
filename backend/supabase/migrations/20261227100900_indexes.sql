-- Coğrafi arama: ST_DWithin ve && bu GiST indeksini kullanır.
create index businesses_location_gix on public.businesses using gist (location)
  where status = 'approved' and deleted_at is null;
create index businesses_search_trgm on public.businesses
  using gin (search_document extensions.gin_trgm_ops);
create index businesses_city_idx on public.businesses (city_id, district_id, category_id)
  where status = 'approved' and deleted_at is null;
create index businesses_hometown_idx on public.businesses (hometown_city_id, hometown_district_id)
  where status = 'approved' and deleted_at is null;
create index businesses_category_idx on public.businesses (category_id);
create index businesses_review_queue_idx on public.businesses (submitted_at)
  where status = 'pending_review';
create index businesses_owner_idx on public.businesses (owner_id);
