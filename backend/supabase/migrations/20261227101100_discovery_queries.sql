-- Keşif sorguları. Hepsi SECURITY INVOKER: çağıranın RLS'i geçerlidir.

create view private.business_cards with (security_invoker = true) as
select
  b.id, b.name, b.slug, b.category_id, c.parent_id as category_parent_id, c.name as category_name,
  c.icon_key as category_icon, c.color_key as category_color,
  b.hometown_city_id, hc.name as hometown_city_name,
  b.hometown_district_id, hd.name as hometown_district_name,
  b.city_id, ct.name as city_name, b.district_id, d.name as district_name, b.neighborhood,
  b.location, extensions.st_y(b.location::extensions.geometry) as latitude,
  extensions.st_x(b.location::extensions.geometry) as longitude,
  b.average_rating, b.review_count, b.verification_status = 'verified' as is_verified,
  b.is_synthetic, b.cover_image_path, b.logo_path,
  private.is_business_open(b.id, now()) as is_open,
  (select k.title from public.campaigns k
    where k.business_id = b.id and k.status = 'active' and now() >= k.starts_at and now() < k.ends_at
    order by k.ends_at limit 1) as campaign_title,
  b.search_document, b.created_at
from public.businesses b
join public.categories c on c.id = b.category_id
join public.cities ct on ct.id = b.city_id
join public.districts d on d.id = b.district_id
left join public.cities hc on hc.id = b.hometown_city_id
left join public.districts hd on hd.id = b.hometown_district_id
where b.status = 'approved' and b.deleted_at is null;
grant select on private.business_cards to anon, authenticated, service_role;

create type public.business_card as (
  id uuid, name text, slug text, category_id uuid, category_name text, category_icon text,
  category_color text, hometown_city_name text, hometown_district_name text, city_name text,
  district_name text, neighborhood text, latitude double precision, longitude double precision,
  average_rating numeric, review_count integer, is_verified boolean, is_synthetic boolean,
  cover_image_path text, logo_path text, is_open boolean, campaign_title text,
  distance_meters double precision, cursor text
);

/* Sayfalama "keyset": her satır (sort_key, id) çiftini cursor olarak taşır. sort_key her
   sıralamada küçükten büyüğe olacak şekilde üretilir; eşitlikte id belirleyicidir. */
create function public.search_businesses(
  p_latitude double precision default null, p_longitude double precision default null,
  p_radius_meters double precision default null,
  p_hometown_city_id integer default null, p_hometown_district_id integer default null,
  p_city_id integer default null, p_district_id integer default null,
  p_category_id uuid default null, p_search_text text default null,
  p_minimum_rating numeric default null, p_verified_only boolean default false,
  p_open_now boolean default false, p_has_campaign boolean default false,
  p_preferred_hometown_city_id integer default null,
  p_sort_by text default 'recommended', p_limit integer default 20, p_cursor text default null
) returns setof public.business_card
language plpgsql stable security invoker set search_path = '' set plan_cache_mode = force_custom_plan
-- Sunucu varsayılanı 0'dır; imleçteki sayı kısaltılırsa aynı satır sonraki sayfada tekrarlanır.
set extra_float_digits = 1
as $$
declare
  v_origin extensions.geography;
  v_sort text := coalesce(p_sort_by, 'recommended');
  v_radius double precision := p_radius_meters;
  v_limit integer := least(greatest(coalesce(p_limit, 20), 1), 50);
  v_terms text[];
  v_cursor_key double precision;
  v_cursor_id uuid;
begin
  if (p_latitude is null) <> (p_longitude is null)
     or p_latitude not between -90 and 90 or p_longitude not between -180 and 180 then
    raise exception 'invalid_location' using errcode = '22023';
  end if;
  if v_sort not in ('nearest', 'highest_rated', 'most_reviewed', 'newest', 'recommended') then
    raise exception 'invalid_sort' using errcode = '22023';
  end if;
  if p_radius_meters <= 0 or p_radius_meters > 100000 then
    raise exception 'invalid_radius' using errcode = '22023';
  end if;
  if char_length(p_search_text) > 100 then
    raise exception 'search_text_too_long' using errcode = '22023';
  end if;

  if p_latitude is not null then
    v_origin := extensions.st_setsrid(extensions.st_makepoint(p_longitude, p_latitude), 4326)::extensions.geography;
    -- Bölge de yarıçap da verilmediyse tüm ülkeyi taramamak için 50 km sınırı uygulanır.
    if v_radius is null and p_city_id is null and p_district_id is null then
      v_radius := 50000;
    end if;
  elsif v_sort = 'nearest' then
    v_sort := 'recommended'; -- konum yoksa mesafe hesaplanamaz
  end if;

  if btrim(coalesce(p_search_text, '')) <> '' then
    select array_agg('%' || replace(replace(replace(t, '\', '\\'), '%', '\%'), '_', '\_') || '%')
    into v_terms
    from (select t from unnest(regexp_split_to_array(private.tr_normalize(btrim(p_search_text)), '\s+')) t limit 6) s;
  end if;

  if p_cursor is not null then
    begin
      v_cursor_key := split_part(p_cursor, '_', 1)::double precision;
      v_cursor_id := split_part(p_cursor, '_', 2)::uuid;
    exception when others then
      raise exception 'invalid_cursor' using errcode = '22023';
    end;
  end if;

  return query
  with matched as (
    select bc.*, case when v_origin is not null then extensions.st_distance(bc.location, v_origin) end as dist
    from private.business_cards bc
    where (v_origin is null or v_radius is null or extensions.st_dwithin(bc.location, v_origin, v_radius))
      and (p_hometown_city_id is null or bc.hometown_city_id = p_hometown_city_id)
      and (p_hometown_district_id is null or bc.hometown_district_id = p_hometown_district_id)
      and (p_city_id is null or bc.city_id = p_city_id)
      and (p_district_id is null or bc.district_id = p_district_id)
      and (p_category_id is null or bc.category_id = p_category_id or bc.category_parent_id = p_category_id)
      and (p_minimum_rating is null or bc.average_rating >= p_minimum_rating)
      and (not coalesce(p_verified_only, false) or bc.is_verified)
      and (not coalesce(p_open_now, false) or bc.is_open)
      and (not coalesce(p_has_campaign, false) or bc.campaign_title is not null)
      and (v_terms is null or not exists (
        select 1 from unnest(v_terms) term
        where not (
          bc.search_document like term
          or private.tr_normalize(bc.category_name) like term
          or exists (select 1 from public.business_services s
                     where s.business_id = bc.id and s.is_active and private.tr_normalize(s.name) like term))))
  ), ranked as (
    select m.*, (case v_sort
      when 'nearest' then m.dist
      when 'highest_rated' then -(m.average_rating * 1000000 + least(m.review_count, 999999))
      when 'most_reviewed' then -m.review_count
      when 'newest' then -extract(epoch from m.created_at)
      -- Önerilen: yakınlık 35, düzeltilmiş puan 30, memleket 15, yorum sayısı 10, doğrulama 10.
      else -(
        coalesce(35.0 / (1 + m.dist / 5000.0), 0)
        + 30.0 * ((m.average_rating * m.review_count + 3.5 * 5) / (m.review_count + 5) - 1) / 4
        + case when m.hometown_city_id = p_preferred_hometown_city_id then 15 else 0 end
        + 10.0 * least(ln(1 + m.review_count) / ln(101), 1)
        + case when m.is_verified then 10 else 0 end)
      end)::double precision as sort_key
    from matched m
  )
  select r.id, r.name, r.slug, r.category_id, r.category_name, r.category_icon, r.category_color,
    r.hometown_city_name, r.hometown_district_name, r.city_name, r.district_name, r.neighborhood,
    r.latitude, r.longitude, r.average_rating, r.review_count, r.is_verified, r.is_synthetic,
    r.cover_image_path, r.logo_path, r.is_open, r.campaign_title, r.dist,
    r.sort_key::text || '_' || r.id::text
  from ranked r
  where v_cursor_id is null or (r.sort_key, r.id) > (v_cursor_key, v_cursor_id)
  order by r.sort_key, r.id
  limit v_limit;
end;
$$;

-- Haritanın görünür dikdörtgeni için hafif işaretçi listesi.
create function public.get_businesses_in_bounds(
  p_min_latitude double precision, p_min_longitude double precision,
  p_max_latitude double precision, p_max_longitude double precision,
  p_category_id uuid default null, p_hometown_city_id integer default null,
  p_latitude double precision default null, p_longitude double precision default null,
  p_radius_meters double precision default null, p_limit integer default 200
) returns setof public.business_card
language plpgsql stable security invoker set search_path = '' set plan_cache_mode = force_custom_plan
as $$
declare
  v_box extensions.geography;
  v_origin extensions.geography;
begin
  if p_min_latitude is null or p_min_longitude is null or p_max_latitude is null or p_max_longitude is null
     or p_min_latitude >= p_max_latitude or p_min_longitude >= p_max_longitude
     or p_min_latitude < -90 or p_max_latitude > 90 or p_min_longitude < -180 or p_max_longitude > 180
     or p_max_latitude - p_min_latitude > 20 or p_max_longitude - p_min_longitude > 30 then
    raise exception 'invalid_bounds' using errcode = '22023';
  end if;
  v_box := extensions.st_makeenvelope(p_min_longitude, p_min_latitude, p_max_longitude, p_max_latitude, 4326)::extensions.geography;
  if p_latitude is not null and p_longitude is not null then
    v_origin := extensions.st_setsrid(extensions.st_makepoint(p_longitude, p_latitude), 4326)::extensions.geography;
  end if;
  return query
  select bc.id, bc.name, bc.slug, bc.category_id, bc.category_name, bc.category_icon, bc.category_color,
    bc.hometown_city_name, bc.hometown_district_name, bc.city_name, bc.district_name, bc.neighborhood,
    bc.latitude, bc.longitude, bc.average_rating, bc.review_count, bc.is_verified, bc.is_synthetic,
    bc.cover_image_path, bc.logo_path, bc.is_open, bc.campaign_title,
    case when v_origin is not null then extensions.st_distance(bc.location, v_origin) end, null::text
  from private.business_cards bc
  where bc.location operator(extensions.&&) v_box
    and bc.latitude between p_min_latitude and p_max_latitude
    and bc.longitude between p_min_longitude and p_max_longitude
    and (p_category_id is null or bc.category_id = p_category_id or bc.category_parent_id = p_category_id)
    and (p_hometown_city_id is null or bc.hometown_city_id = p_hometown_city_id)
    and (v_origin is null or p_radius_meters is null or extensions.st_dwithin(bc.location, v_origin, p_radius_meters))
  order by bc.review_count desc, bc.id
  limit least(greatest(coalesce(p_limit, 200), 1), 300);
end;
$$;

create function public.get_business_rating_summary(p_business_id uuid)
returns jsonb language sql stable security invoker set search_path = ''
as $$
  select jsonb_build_object(
    'average', coalesce(round(avg(r.rating), 2), 0), 'count', count(*),
    'distribution', jsonb_build_object(
      '1', count(*) filter (where r.rating = 1), '2', count(*) filter (where r.rating = 2),
      '3', count(*) filter (where r.rating = 3), '4', count(*) filter (where r.rating = 4),
      '5', count(*) filter (where r.rating = 5)))
  from public.reviews r
  where r.business_id = p_business_id and r.status = 'published' and r.deleted_at is null;
$$;

create function private.hours_json(p_business_id uuid)
returns jsonb language sql stable set search_path = ''
as $$
  select coalesce(jsonb_agg(jsonb_build_object(
    'day_of_week', h.day_of_week, 'open_time', to_char(h.open_time, 'HH24:MI'),
    'close_time', to_char(h.close_time, 'HH24:MI'), 'is_closed', h.is_closed,
    'is_open_24_hours', h.is_open_24_hours) order by h.day_of_week), '[]')
  from public.business_working_hours h where h.business_id = p_business_id;
$$;
grant execute on function private.hours_json(uuid) to anon, authenticated, service_role;

-- Detay ekranı tek çağrıyla dolar (N+1 yok). Kayıt yoksa/yayında değilse null döner.
create function public.get_business_details(
  p_business_id uuid, p_latitude double precision default null, p_longitude double precision default null
) returns jsonb language sql stable security invoker set search_path = ''
as $$
  select (to_jsonb(bc) - 'location' - 'search_document') || jsonb_build_object(
    'distance_meters', case when p_latitude is not null and p_longitude is not null then
      extensions.st_distance(bc.location, extensions.st_setsrid(
        extensions.st_makepoint(p_longitude, p_latitude), 4326)::extensions.geography) end,
    'description', b.description, 'address', b.address, 'phone', b.phone, 'whatsapp', b.whatsapp,
    'website', b.website, 'instagram', b.instagram,
    'working_hours', private.hours_json(b.id),
    'services', (select coalesce(jsonb_agg(jsonb_build_object('id', s.id, 'name', s.name,
        'description', s.description, 'price_from', s.price_from, 'price_to', s.price_to,
        'currency', s.currency) order by s.created_at, s.id), '[]')
      from public.business_services s where s.business_id = b.id and s.is_active),
    'images', (select coalesce(jsonb_agg(jsonb_build_object('id', i.id, 'storage_path', i.storage_path,
        'thumbnail_path', i.thumbnail_path) order by i.sort_order, i.created_at), '[]')
      from public.business_images i
      where i.business_id = b.id and i.kind = 'gallery' and i.moderation_status = 'approved'),
    'campaigns', (select coalesce(jsonb_agg(jsonb_build_object('id', k.id, 'title', k.title,
        'description', k.description, 'discount_percentage', k.discount_percentage,
        'starts_at', k.starts_at, 'ends_at', k.ends_at, 'status', k.status) order by k.ends_at), '[]')
      from public.campaigns k where k.business_id = b.id and k.status = 'active'
        and now() >= k.starts_at and now() < k.ends_at),
    'rating_summary', public.get_business_rating_summary(b.id),
    'is_member', private.is_business_member(b.id))
  from private.business_cards bc
  join public.businesses b on b.id = bc.id
  where bc.id = p_business_id;
$$;

create function public.get_business_reviews(
  p_business_id uuid, p_sort_by text default 'newest', p_with_photos boolean default false,
  p_limit integer default 20, p_offset integer default 0
) returns table (id uuid, rating smallint, comment text, created_at timestamptz, updated_at timestamptz,
  author_name text, author_avatar_path text, author_hometown text, images jsonb,
  reply_id uuid, reply_content text, reply_created_at timestamptz, is_mine boolean)
language plpgsql stable security invoker set search_path = ''
as $$
begin
  if p_sort_by not in ('newest', 'highest', 'lowest') then
    raise exception 'invalid_sort' using errcode = '22023';
  end if;
  return query
  select r.id, r.rating, r.comment, r.created_at, r.updated_at,
    coalesce(a.display_name, 'Eski kullanıcı'), a.avatar_path, a.hometown_name,
    (select coalesce(jsonb_agg(jsonb_build_object('id', i.id, 'storage_path', i.storage_path,
        'moderation_status', i.moderation_status) order by i.created_at), '[]')
      from public.review_images i where i.review_id = r.id),
    p.id, p.content, p.created_at, private.is_review_author(r.id)
  from public.reviews r
  left join lateral private.review_author(r.id) a on true
  left join public.review_replies p on p.review_id = r.id
  where r.business_id = p_business_id and r.status = 'published' and r.deleted_at is null
    and (not coalesce(p_with_photos, false) or exists (select 1 from public.review_images i
          where i.review_id = r.id and i.moderation_status = 'approved'))
  order by case p_sort_by when 'highest' then -r.rating when 'lowest' then r.rating else 0 end,
    r.created_at desc, r.id
  limit least(greatest(coalesce(p_limit, 20), 1), 50) offset least(greatest(coalesce(p_offset, 0), 0), 5000);
end;
$$;

create function private.review_author(p_review_id uuid)
returns table (display_name text, avatar_path text, hometown_name text)
language sql stable security definer set search_path = ''
as $$
  select p.display_name, p.avatar_path, p.hometown_name
  from public.reviews r cross join lateral private.public_profile(r.user_id) p
  where r.id = p_review_id;
$$;
grant execute on function private.review_author(uuid) to anon, authenticated, service_role;

create function public.get_my_favorites(p_limit integer default 50, p_offset integer default 0)
returns setof public.business_card language sql stable security invoker set search_path = ''
as $$
  select bc.id, bc.name, bc.slug, bc.category_id, bc.category_name, bc.category_icon, bc.category_color,
    bc.hometown_city_name, bc.hometown_district_name, bc.city_name, bc.district_name, bc.neighborhood,
    bc.latitude, bc.longitude, bc.average_rating, bc.review_count, bc.is_verified, bc.is_synthetic,
    bc.cover_image_path, bc.logo_path, bc.is_open, bc.campaign_title, null::double precision, null::text
  from public.favorites f join private.business_cards bc on bc.id = f.business_id
  order by f.created_at desc, bc.id
  limit least(greatest(coalesce(p_limit, 50), 1), 100) offset greatest(coalesce(p_offset, 0), 0);
$$;

create function public.get_my_reviews()
returns table (id uuid, business_id uuid, business_name text, rating smallint, comment text,
  status public.review_status, created_at timestamptz, updated_at timestamptz)
language sql stable security definer set search_path = ''
as $$
  select r.id, r.business_id, b.name, r.rating, r.comment, r.status, r.created_at, r.updated_at
  from public.reviews r join public.businesses b on b.id = r.business_id
  where r.user_id = (select auth.uid()) and r.deleted_at is null
  order by r.created_at desc limit 100;
$$;

-- Bir ildeki işletmelerin memlekete göre dağılımı.
create function public.get_city_business_statistics(p_city_id integer)
returns table (hometown_city_id smallint, hometown_city_name text, business_count bigint)
language sql stable security invoker set search_path = ''
as $$
  select b.hometown_city_id, c.name, count(*)
  from public.businesses b join public.cities c on c.id = b.hometown_city_id
  where b.city_id = p_city_id and b.status = 'approved' and b.deleted_at is null
  group by b.hometown_city_id, c.name order by count(*) desc, c.name;
$$;

revoke execute on all functions in schema public from public;
grant execute on function public.search_businesses, public.get_businesses_in_bounds,
  public.get_business_rating_summary, public.get_business_details, public.get_business_reviews,
  public.get_city_business_statistics to anon, authenticated;
grant execute on function public.get_my_favorites, public.get_my_reviews to authenticated;
