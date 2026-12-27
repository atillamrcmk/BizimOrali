create type public.business_status as enum
  ('draft', 'pending_review', 'approved', 'rejected', 'suspended', 'archived');
create type public.verification_status as enum ('unverified', 'pending', 'verified', 'rejected');
create type public.business_member_role as enum ('owner', 'manager');

create table public.businesses (
  id uuid primary key default gen_random_uuid(),
  owner_id uuid default auth.uid() references auth.users (id) on delete set null,
  name text not null check (char_length(btrim(name)) between 2 and 80),
  slug text not null unique,
  description text check (char_length(description) <= 1500),
  category_id uuid not null references public.categories (id),
  -- İşletme sahibinin gönüllü beyanıdır; doğrulama rozetiyle ilgisi yoktur.
  hometown_city_id smallint references public.cities (id),
  hometown_district_id integer,
  city_id smallint references public.cities (id),
  district_id integer,
  neighborhood text check (char_length(neighborhood) <= 80),
  address text check (char_length(address) <= 300),
  location extensions.geography (Point, 4326),
  phone text check (phone ~ '^\+[1-9][0-9]{7,14}$'),
  whatsapp text check (whatsapp ~ '^\+[1-9][0-9]{7,14}$'),
  website text check (website ~* '^https?://[^\s]+$' and char_length(website) <= 200),
  instagram text check (instagram ~ '^[A-Za-z0-9._]{1,30}$'),
  logo_path text,
  cover_image_path text,
  status public.business_status not null default 'draft',
  verification_status public.verification_status not null default 'unverified',
  verified_at timestamptz,
  moderation_note text,
  submitted_at timestamptz,
  average_rating numeric(3, 2) not null default 0 check (average_rating between 0 and 5),
  review_count integer not null default 0 check (review_count >= 0),
  -- Sentetik kayıtlar istemcide "Test kaydı" olarak işaretlenir, arama düğmeleri kapatılır.
  is_synthetic boolean not null default false,
  version integer not null default 1,
  search_document text not null generated always as
    (private.tr_normalize(name || ' ' || coalesce(description, ''))) stored,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  foreign key (hometown_district_id, hometown_city_id) references public.districts (id, city_id),
  foreign key (district_id, city_id) references public.districts (id, city_id),
  check (hometown_district_id is null or hometown_city_id is not null),
  check (district_id is null or city_id is not null),
  check ((verification_status = 'verified') = (verified_at is not null)),
  -- Yayına giden yolda zorunlu alanlar; taslak eksik olabilir.
  constraint businesses_complete_when_public check (
    status not in ('pending_review', 'approved')
    or (city_id is not null and district_id is not null and address is not null
        and location is not null and phone is not null)
  )
);

create table public.business_members (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  user_id uuid not null references auth.users (id) on delete cascade,
  role public.business_member_role not null default 'manager',
  created_at timestamptz not null default now(),
  unique (business_id, user_id)
);
create unique index business_members_single_owner on public.business_members (business_id)
  where role = 'owner';
create index business_members_user_idx on public.business_members (user_id);

create function private.is_business_member(p_business_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.business_members m
    where m.business_id = p_business_id and m.user_id = (select auth.uid())
  );
$$;

-- Üye olduğu ve hâlâ düzenlenebilir (arşivlenmemiş) işletme.
create function private.can_edit_business(p_business_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
  select private.can_write() and private.is_business_member(p_business_id) and exists (
    select 1 from public.businesses b
    where b.id = p_business_id and b.deleted_at is null and b.status <> 'archived'
  );
$$;

create function private.is_business_public(p_business_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from public.businesses b
    where b.id = p_business_id and b.status = 'approved' and b.deleted_at is null
  );
$$;

create function private.businesses_before_insert()
returns trigger language plpgsql set search_path = ''
as $$
begin
  new.slug := left(btrim(regexp_replace(private.tr_normalize(new.name), '[^a-z0-9]+', '-', 'g'), '-'), 60)
              || '-' || left(replace(new.id::text, '-', ''), 8);
  return new;
end;
$$;
create trigger businesses_before_insert before insert on public.businesses
  for each row execute function private.businesses_before_insert();

create function private.businesses_after_insert()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if new.owner_id is not null then
    insert into public.business_members (business_id, user_id, role)
    values (new.id, new.owner_id, 'owner');
  end if;
  return null;
end;
$$;
create trigger businesses_after_insert after insert on public.businesses
  for each row execute function private.businesses_after_insert();

-- İçerik değişikliği: sürüm artar (iyimser kilit). Yayındaki işletmenin kritik alanı
-- değişirse kayıt yeniden moderasyona düşer; kimlik/konum değişirse rozet de sıfırlanır.
create function private.businesses_before_update()
returns trigger language plpgsql set search_path = ''
as $$
declare
  v_identity_changed boolean :=
    (new.name, new.category_id, new.city_id, new.district_id, new.address)
      is distinct from (old.name, old.category_id, old.city_id, old.district_id, old.address)
    or new.location::text is distinct from old.location::text;
begin
  new.version := old.version + 1;
  new.updated_at := now();
  if private.is_staff() then
    return new;
  end if;
  if v_identity_changed and old.verification_status in ('verified', 'pending') then
    new.verification_status := 'unverified';
    new.verified_at := null;
  end if;
  if old.status = 'approved' and new.status = 'approved'
     and (v_identity_changed or new.phone is distinct from old.phone
          or new.description is distinct from old.description) then
    new.status := 'pending_review';
    new.submitted_at := now();
  end if;
  return new;
end;
$$;
create trigger businesses_before_update
  before update of name, description, category_id, hometown_city_id, hometown_district_id,
    city_id, district_id, neighborhood, address, location, phone, whatsapp, website, instagram
  on public.businesses
  for each row execute function private.businesses_before_update();
