create table public.profiles (
  id uuid primary key references auth.users (id) on delete cascade,
  display_name text not null check (char_length(btrim(display_name)) between 2 and 50),
  avatar_path text,
  hometown_city_id smallint references public.cities (id),
  hometown_district_id integer,
  residence_city_id smallint references public.cities (id),
  residence_district_id integer,
  bio text check (char_length(bio) <= 300),
  show_hometown boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  deleted_at timestamptz,
  foreign key (hometown_district_id, hometown_city_id) references public.districts (id, city_id),
  foreign key (residence_district_id, residence_city_id) references public.districts (id, city_id),
  -- MATCH SIMPLE bileşik FK, il boşken ilçeyi denetlemez; bu kontroller boşluğu kapatır.
  check (hometown_district_id is null or hometown_city_id is not null),
  check (residence_district_id is null or residence_city_id is not null)
);
create index profiles_hometown_idx on public.profiles (hometown_city_id);
create trigger profiles_touch before update on public.profiles
  for each row execute function private.touch_updated_at();

create type private.app_role as enum ('moderator', 'admin');
create type private.account_state as enum ('active', 'restricted', 'suspended');

create table private.user_roles (
  user_id uuid not null references auth.users (id) on delete cascade,
  role private.app_role not null,
  granted_at timestamptz not null default now(),
  primary key (user_id, role)
);

create table private.account_status (
  user_id uuid primary key references auth.users (id) on delete cascade,
  status private.account_state not null default 'active',
  reason text,
  expires_at timestamptz,
  updated_at timestamptz not null default now()
);

create function private.is_staff()
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (select 1 from private.user_roles r where r.user_id = (select auth.uid()));
$$;

create function private.is_admin()
returns boolean language sql stable security definer set search_path = ''
as $$
  select exists (
    select 1 from private.user_roles r
    where r.user_id = (select auth.uid()) and r.role = 'admin'
  );
$$;

-- Oturum açık ve hesap kısıtlı değil mi? Tüm yazma politikalarında kullanılır.
create function private.can_write()
returns boolean language sql stable security definer set search_path = ''
as $$
  select (select auth.uid()) is not null and not exists (
    select 1 from private.account_status s
    where s.user_id = (select auth.uid())
      and s.status <> 'active'
      and (s.expires_at is null or s.expires_at > now())
  );
$$;

-- Yorum yazarının herkese açık yüzü: memleket yalnızca kullanıcı izin verdiyse döner.
create function private.public_profile(p_user_id uuid)
returns table (display_name text, avatar_path text, hometown_name text)
language sql stable security definer set search_path = ''
as $$
  select p.display_name, p.avatar_path, case when p.show_hometown then c.name end
  from public.profiles p
  left join public.cities c on c.id = p.hometown_city_id
  where p.id = p_user_id and p.deleted_at is null;
$$;

create function private.handle_new_user()
returns trigger language plpgsql security definer set search_path = ''
as $$
declare
  v_name text := btrim(coalesce(new.raw_user_meta_data ->> 'display_name',
                                new.raw_user_meta_data ->> 'full_name', ''));
begin
  if char_length(v_name) < 2 then
    v_name := 'Kullanıcı';
  end if;
  insert into public.profiles (id, display_name) values (new.id, left(v_name, 50));
  return new;
end;
$$;
create trigger on_auth_user_created after insert on auth.users
  for each row execute function private.handle_new_user();
