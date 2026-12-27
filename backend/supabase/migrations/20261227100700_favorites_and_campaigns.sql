create table public.favorites (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  business_id uuid not null references public.businesses (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, business_id)
);
create index favorites_business_idx on public.favorites (business_id);

create type public.campaign_status as enum ('draft', 'active', 'paused');

create table public.campaigns (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  title text not null check (char_length(btrim(title)) between 3 and 80),
  description text check (char_length(description) <= 500),
  discount_percentage numeric(5, 2) check (discount_percentage between 0 and 100),
  starts_at timestamptz not null default now(),
  ends_at timestamptz not null,
  status public.campaign_status not null default 'active',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (ends_at > starts_at)
);
create index campaigns_active_idx on public.campaigns (business_id, ends_at) where status = 'active';
create trigger campaigns_touch before update on public.campaigns
  for each row execute function private.touch_updated_at();

create function private.enforce_campaign_rules()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if not (select c.campaigns_allowed from public.businesses b
          join public.categories c on c.id = b.category_id where b.id = new.business_id) then
    raise exception 'campaigns_not_allowed' using errcode = 'P0001';
  end if;
  return new;
end;
$$;
create trigger campaigns_rules before insert or update on public.campaigns
  for each row execute function private.enforce_campaign_rules();
