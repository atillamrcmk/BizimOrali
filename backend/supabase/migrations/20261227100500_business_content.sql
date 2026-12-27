create type public.moderation_status as enum ('pending', 'approved', 'rejected');
create type public.business_image_kind as enum ('logo', 'cover', 'gallery');

-- Logo ve kapak da bu tablodan geçer; `is_cover` yerine `kind` kullanıldı. Böylece
-- moderasyondan geçmemiş bir görsel businesses.cover_image_path alanına hiç yazılamaz.
create table public.business_images (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  kind public.business_image_kind not null default 'gallery',
  storage_path text not null unique,
  thumbnail_path text not null unique,
  sort_order smallint not null default 0,
  moderation_status public.moderation_status not null default 'pending',
  -- Edge Function dosyanın gerçek içeriğini (sihirli bayt, boyut, EXIF) doğrulayınca dolar.
  validated_at timestamptz,
  created_at timestamptz not null default now(),
  check (split_part(storage_path, '/', 1) = business_id::text),
  check (split_part(thumbnail_path, '/', 1) = business_id::text)
);
create index business_images_business_idx on public.business_images (business_id, kind, sort_order);
create index business_images_pending_idx on public.business_images (created_at)
  where moderation_status = 'pending';

-- Üst satır kilitlendiği için eşzamanlı yüklemeler sınırı aşamaz.
create function private.enforce_business_image_limit()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare
  v_count integer;
begin
  perform 1 from public.businesses b where b.id = new.business_id for no key update;
  select count(*) into v_count from public.business_images i
  where i.business_id = new.business_id and i.kind = new.kind
    and (new.kind = 'gallery' or i.moderation_status = 'pending');
  if v_count >= (case when new.kind = 'gallery' then 5 else 1 end) then
    raise exception 'image_limit_exceeded' using errcode = 'P0001';
  end if;
  return new;
end;
$$;
create trigger business_images_limit before insert on public.business_images
  for each row execute function private.enforce_business_image_limit();

create function private.business_image_deleted()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  update public.businesses b set
    logo_path = case when b.logo_path = old.thumbnail_path then null else b.logo_path end,
    cover_image_path = case when b.cover_image_path = old.storage_path then null else b.cover_image_path end
  where b.id = old.business_id and (b.logo_path = old.thumbnail_path or b.cover_image_path = old.storage_path);
  return null;
end;
$$;
create trigger business_images_deleted after delete on public.business_images
  for each row execute function private.business_image_deleted();

create table public.business_services (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  name text not null check (char_length(btrim(name)) between 2 and 80),
  description text check (char_length(description) <= 300),
  price_from numeric(12, 2) check (price_from >= 0),
  price_to numeric(12, 2) check (price_to >= 0),
  currency char(3) not null default 'TRY' check (currency ~ '^[A-Z]{3}$'),
  is_active boolean not null default true,
  created_at timestamptz not null default now(),
  check (price_to is null or (price_from is not null and price_to >= price_from))
);
create index business_services_business_idx on public.business_services (business_id);

create function private.enforce_service_limit()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  perform 1 from public.businesses b where b.id = new.business_id for no key update;
  if (select count(*) from public.business_services s where s.business_id = new.business_id) >= 30 then
    raise exception 'service_limit_exceeded' using errcode = 'P0001';
  end if;
  return new;
end;
$$;
create trigger business_services_limit before insert on public.business_services
  for each row execute function private.enforce_service_limit();

-- day_of_week ISO: 1 = Pazartesi … 7 = Pazar. close_time < open_time ise ertesi güne taşar.
create table public.business_working_hours (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  day_of_week smallint not null check (day_of_week between 1 and 7),
  open_time time,
  close_time time,
  is_closed boolean not null default false,
  is_open_24_hours boolean not null default false,
  unique (business_id, day_of_week),
  check (not (is_closed and is_open_24_hours)),
  check (
    case when is_closed or is_open_24_hours then open_time is null and close_time is null
         else open_time is not null and close_time is not null and open_time <> close_time end
  )
);

-- true = açık, false = kapalı, null = çalışma saati belirtilmemiş.
create function private.is_business_open(p_business_id uuid, p_at timestamptz default now())
returns boolean language sql stable set search_path = ''
as $$
  with local_time as (
    select (p_at at time zone 'Europe/Istanbul') as ts
  ), clock as (
    select ts::time as t, extract(isodow from ts)::int as today,
           extract(isodow from ts - interval '1 day')::int as yesterday
    from local_time
  )
  select case when count(h.*) = 0 then null else coalesce(bool_or(
      (h.day_of_week = c.today and (
        h.is_open_24_hours
        or (h.open_time < h.close_time and c.t >= h.open_time and c.t < h.close_time)
        or (h.open_time > h.close_time and c.t >= h.open_time)))
      or (h.day_of_week = c.yesterday and h.open_time > h.close_time and c.t < h.close_time)
    ), false) end
  from clock c
  left join public.business_working_hours h on h.business_id = p_business_id;
$$;
