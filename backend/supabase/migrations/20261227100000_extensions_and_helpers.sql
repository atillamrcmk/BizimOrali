-- Uzantılar ve ortak yardımcılar.
-- `private` şeması PostgREST tarafından dışarı açılmaz; RLS yardımcıları ve
-- korumalı tablolar (roller, hesap durumu, denetim kaydı) burada tutulur.

create schema if not exists extensions;
create extension if not exists postgis with schema extensions;
create extension if not exists pg_trgm with schema extensions;

create schema if not exists private;
revoke all on schema private from public;
grant usage on schema private to anon, authenticated, service_role;

-- Default deny: yeni tablo ve fonksiyonlara otomatik yetki verilmez.
alter default privileges in schema public revoke all on tables from anon, authenticated;
alter default privileges in schema public revoke all on sequences from anon, authenticated;
alter default privileges in schema public revoke execute on functions from public, anon, authenticated;
alter default privileges revoke execute on functions from public;

-- Türkçe karakterlerden bağımsız arama için normalizasyon ("ÇORUH" = "coruh").
create function private.tr_normalize(p_text text)
returns text language sql immutable strict parallel safe set search_path = ''
as $$
  select lower(translate(p_text, 'İIıŞşĞğÜüÖöÇçÂâÎîÛû', 'iiissgguuooccaaiiuu'));
$$;

create function private.try_uuid(p_text text)
returns uuid language plpgsql immutable set search_path = ''
as $$
begin
  return p_text::uuid;
exception when others then
  return null;
end;
$$;

create function private.touch_updated_at()
returns trigger language plpgsql set search_path = ''
as $$
begin
  new.updated_at := now();
  return new;
end;
$$;
