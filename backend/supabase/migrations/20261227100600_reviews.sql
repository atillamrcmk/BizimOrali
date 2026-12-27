create type public.review_status as enum ('pending', 'published', 'hidden', 'rejected');

create table public.reviews (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  rating smallint not null check (rating between 1 and 5),
  comment text check (char_length(comment) <= 1000),
  status public.review_status not null default 'published',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  unique (id, business_id)
);
create unique index reviews_one_active_per_user on public.reviews (business_id, user_id)
  where deleted_at is null;
create index reviews_public_idx on public.reviews (business_id, created_at desc, id)
  where status = 'published' and deleted_at is null;
create index reviews_user_idx on public.reviews (user_id, created_at desc);

create trigger reviews_touch before update of rating, comment on public.reviews
  for each row execute function private.touch_updated_at();

create function private.reviews_before_insert()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if exists (select 1 from public.business_members m
             where m.business_id = new.business_id and m.user_id = new.user_id) then
    raise exception 'own_business_review' using errcode = 'P0001';
  end if;
  if (select count(*) from public.reviews r
      where r.user_id = new.user_id and r.created_at > now() - interval '1 hour') >= 10 then
    raise exception 'rate_limited' using errcode = 'P0001';
  end if;
  return new;
end;
$$;
create trigger reviews_before_insert before insert on public.reviews
  for each row execute function private.reviews_before_insert();

-- Puan özeti yalnızca burada hesaplanır. İşletme satırı önce kilitlenir: ikinci işlem
-- bekler ve READ COMMITTED sayesinde ilkinin yorumunu görerek hesaplar.
-- FOR UPDATE yerine NO KEY UPDATE: yorumun yabancı anahtar kilidiyle (KEY SHARE) deadlock oluşmaz.
create function private.refresh_business_rating()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare
  v_business_id uuid := coalesce(new.business_id, old.business_id);
begin
  perform 1 from public.businesses b where b.id = v_business_id for no key update;
  update public.businesses b set (average_rating, review_count) = (
    select coalesce(round(avg(r.rating), 2), 0), count(*)
    from public.reviews r
    where r.business_id = v_business_id and r.status = 'published' and r.deleted_at is null
  ) where b.id = v_business_id;
  return null;
end;
$$;
create trigger reviews_refresh_rating
  after insert or delete or update of rating, status, deleted_at on public.reviews
  for each row execute function private.refresh_business_rating();

-- Sonradan yetkili olan kişinin eski yorumu geçersiz sayılır.
create function private.retire_member_review()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  update public.reviews r set deleted_at = now()
  where r.business_id = new.business_id and r.user_id = new.user_id and r.deleted_at is null;
  return null;
end;
$$;
create trigger business_members_retire_review after insert on public.business_members
  for each row execute function private.retire_member_review();

create table public.review_images (
  id uuid primary key default gen_random_uuid(),
  review_id uuid not null references public.reviews (id) on delete cascade,
  storage_path text not null unique,
  moderation_status public.moderation_status not null default 'pending',
  validated_at timestamptz,
  created_at timestamptz not null default now(),
  check (split_part(storage_path, '/', 1) = review_id::text)
);
create index review_images_review_idx on public.review_images (review_id);

create function private.enforce_review_image_limit()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  perform 1 from public.reviews r where r.id = new.review_id for no key update;
  if (select count(*) from public.review_images i where i.review_id = new.review_id) >= 3 then
    raise exception 'image_limit_exceeded' using errcode = 'P0001';
  end if;
  return new;
end;
$$;
create trigger review_images_limit before insert on public.review_images
  for each row execute function private.enforce_review_image_limit();

create table public.review_replies (
  id uuid primary key default gen_random_uuid(),
  review_id uuid not null unique,
  business_id uuid not null,
  author_id uuid default auth.uid() references auth.users (id) on delete set null,
  content text not null check (char_length(btrim(content)) between 2 and 1000),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  -- Cevap, yalnızca yorumun ait olduğu işletme adına yazılabilir.
  foreign key (review_id, business_id) references public.reviews (id, business_id) on delete cascade
);
create index review_replies_business_idx on public.review_replies (business_id);
create trigger review_replies_touch before update on public.review_replies
  for each row execute function private.touch_updated_at();

create function private.is_review_author(p_review_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (select 1 from public.reviews r
    where r.id = p_review_id and r.user_id = (select auth.uid()) and r.deleted_at is null);
$$;

create function private.is_review_public(p_review_id uuid)
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (select 1 from public.reviews r
    where r.id = p_review_id and r.status = 'published' and r.deleted_at is null
      and private.is_business_public(r.business_id));
$$;
