create type public.report_reason as enum
  ('fake_business', 'wrong_location', 'wrong_contact', 'inappropriate', 'fake_review', 'spam', 'other');
create type public.report_status as enum ('open', 'resolved', 'dismissed');

create table public.reports (
  id uuid primary key default gen_random_uuid(),
  reporter_id uuid default auth.uid() references auth.users (id) on delete set null,
  business_id uuid references public.businesses (id) on delete cascade,
  review_id uuid references public.reviews (id) on delete cascade,
  reason public.report_reason not null,
  description text check (char_length(description) <= 500),
  status public.report_status not null default 'open',
  reviewed_by uuid references auth.users (id) on delete set null,
  reviewed_at timestamptz,
  created_at timestamptz not null default now(),
  constraint reports_single_target check (num_nonnulls(business_id, review_id) = 1)
);
create unique index reports_open_business on public.reports (reporter_id, business_id, reason)
  where status = 'open' and business_id is not null;
create unique index reports_open_review on public.reports (reporter_id, review_id)
  where status = 'open' and review_id is not null;
create index reports_queue_idx on public.reports (created_at) where status = 'open';

create function private.reports_rate_limit()
returns trigger language plpgsql security definer set search_path = ''
as $$
begin
  if (select count(*) from public.reports r
      where r.reporter_id = new.reporter_id and r.created_at > now() - interval '1 day') >= 20 then
    raise exception 'rate_limited' using errcode = 'P0001';
  end if;
  return new;
end;
$$;
create trigger reports_rate_limit before insert on public.reports
  for each row execute function private.reports_rate_limit();

create table public.business_verification_requests (
  id uuid primary key default gen_random_uuid(),
  business_id uuid not null references public.businesses (id) on delete cascade,
  requested_by uuid default auth.uid() references auth.users (id) on delete set null,
  status public.moderation_status not null default 'pending',
  review_note text check (char_length(review_note) <= 500),
  reviewed_by uuid references auth.users (id) on delete set null,
  reviewed_at timestamptz,
  created_at timestamptz not null default now()
);
create unique index verification_single_pending on public.business_verification_requests (business_id)
  where status = 'pending';

-- Denetim kaydı: `private` şemasında, yalnızca eklenir.
create table private.audit_logs (
  id uuid primary key default gen_random_uuid(),
  actor_id uuid,
  action text not null,
  entity_type text not null,
  entity_id text not null,
  metadata jsonb not null default '{}',
  created_at timestamptz not null default now()
);
create index audit_logs_entity_idx on private.audit_logs (entity_type, entity_id, created_at desc);

create function private.audit_logs_immutable()
returns trigger language plpgsql set search_path = ''
as $$
begin
  raise exception 'audit_log_immutable' using errcode = 'P0001';
end;
$$;
create trigger audit_logs_immutable before update or delete or truncate on private.audit_logs
  for each statement execute function private.audit_logs_immutable();

create function private.write_audit(p_action text, p_entity_type text, p_entity_id text, p_metadata jsonb default '{}')
returns void language sql security definer set search_path = ''
as $$
  insert into private.audit_logs (actor_id, action, entity_type, entity_id, metadata)
  values ((select auth.uid()), p_action, p_entity_type, p_entity_id, coalesce(p_metadata, '{}'));
$$;

-- Etkileşim istatistikleri: kişi kaydı tutulmaz, yalnızca günlük toplam artar.
create type public.business_event as enum ('profile_view', 'phone_tap', 'whatsapp_tap', 'directions_tap');
create table private.business_daily_stats (
  business_id uuid not null references public.businesses (id) on delete cascade,
  day date not null,
  event public.business_event not null,
  total integer not null default 0,
  primary key (business_id, day, event)
);
