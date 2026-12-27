create table public.categories (
  id uuid primary key default gen_random_uuid(),
  parent_id uuid references public.categories (id),
  name text not null check (char_length(name) between 2 and 60),
  slug text not null unique,
  icon_key text not null default 'other',
  color_key text not null default 'green',
  sort_order smallint not null default 0,
  is_active boolean not null default true,
  -- Reklam/tanıtım kısıtı olan meslekler için: kampanya oluşturulamaz.
  campaigns_allowed boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now(),
  check (parent_id is distinct from id)
);
create index categories_parent_idx on public.categories (parent_id);
create trigger categories_touch before update on public.categories
  for each row execute function private.touch_updated_at();
