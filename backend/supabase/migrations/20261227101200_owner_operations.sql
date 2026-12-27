-- İşletme sahibi ve kullanıcı iş akışları.

create function public.delete_my_review(p_review_id uuid)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  update public.reviews r set deleted_at = now()
  where r.id = p_review_id and r.user_id = (select auth.uid()) and r.deleted_at is null;
  if not found then
    raise exception 'not_found' using errcode = 'P0001';
  end if;
  delete from public.review_images i where i.review_id = p_review_id;
end;
$$;

-- Haftalık saatler tek işlemde değişir: yarım kalan güncelleme oluşmaz.
create function public.replace_working_hours(p_business_id uuid, p_hours jsonb)
returns void language plpgsql security invoker set search_path = ''
as $$
begin
  if not private.can_edit_business(p_business_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if jsonb_typeof(p_hours) <> 'array' or jsonb_array_length(p_hours) > 7 then
    raise exception 'invalid_hours' using errcode = '22023';
  end if;
  delete from public.business_working_hours h where h.business_id = p_business_id;
  insert into public.business_working_hours
    (business_id, day_of_week, open_time, close_time, is_closed, is_open_24_hours)
  select p_business_id, x.day_of_week, x.open_time, x.close_time,
    coalesce(x.is_closed, false), coalesce(x.is_open_24_hours, false)
  from jsonb_to_recordset(p_hours) as x(day_of_week smallint, open_time time, close_time time,
    is_closed boolean, is_open_24_hours boolean);
end;
$$;

create function public.submit_business(p_business_id uuid)
returns public.business_status language plpgsql security definer set search_path = ''
as $$
declare
  b public.businesses;
begin
  if not private.can_edit_business(p_business_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  select * into b from public.businesses where id = p_business_id for update;
  if b.status not in ('draft', 'rejected') then
    raise exception 'invalid_status_transition' using errcode = 'P0001';
  end if;
  if b.city_id is null or b.district_id is null or b.address is null or b.location is null or b.phone is null then
    raise exception 'business_incomplete' using errcode = 'P0001';
  end if;
  update public.businesses set status = 'pending_review', submitted_at = now(), moderation_note = null
  where id = p_business_id;
  return 'pending_review';
end;
$$;

create function public.archive_business(p_business_id uuid)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  if not exists (select 1 from public.business_members m where m.business_id = p_business_id
                 and m.user_id = (select auth.uid()) and m.role = 'owner') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  update public.businesses set status = 'archived' where id = p_business_id and deleted_at is null;
  perform private.write_audit('business.archived', 'business', p_business_id::text);
end;
$$;

-- Sahiplik yalnızca hâlihazırda yönetici üye olan birine devredilebilir.
create function public.transfer_business_ownership(p_business_id uuid, p_new_owner uuid)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  perform 1 from public.businesses b where b.id = p_business_id for update;
  if not private.can_write() or not exists (select 1 from public.business_members m
      where m.business_id = p_business_id and m.user_id = (select auth.uid()) and m.role = 'owner') then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  if not exists (select 1 from public.business_members m
      where m.business_id = p_business_id and m.user_id = p_new_owner and m.role = 'manager') then
    raise exception 'new_owner_not_member' using errcode = 'P0001';
  end if;
  update public.business_members set role = 'manager'
    where business_id = p_business_id and user_id = (select auth.uid());
  update public.business_members set role = 'owner'
    where business_id = p_business_id and user_id = p_new_owner;
  update public.businesses set owner_id = p_new_owner where id = p_business_id;
  perform private.write_audit('business.ownership_transferred', 'business', p_business_id::text,
    jsonb_build_object('new_owner', p_new_owner));
end;
$$;

create function public.request_business_verification(p_business_id uuid)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  if not private.can_edit_business(p_business_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  update public.businesses set verification_status = 'pending'
  where id = p_business_id and status = 'approved' and verification_status in ('unverified', 'rejected');
  if not found then
    raise exception 'invalid_status_transition' using errcode = 'P0001';
  end if;
  insert into public.business_verification_requests (business_id) values (p_business_id)
  on conflict do nothing;
end;
$$;

create function public.get_my_businesses()
returns table (id uuid, name text, category_name text, category_icon text, category_color text,
  city_name text, district_name text, status public.business_status,
  verification_status public.verification_status, moderation_note text, average_rating numeric,
  review_count integer, role public.business_member_role, updated_at timestamptz)
language sql stable security definer set search_path = ''
as $$
  select b.id, b.name, c.name, c.icon_key, c.color_key, ct.name, d.name, b.status, b.verification_status,
    b.moderation_note, b.average_rating, b.review_count, m.role, b.updated_at
  from public.business_members m
  join public.businesses b on b.id = m.business_id and b.deleted_at is null
  join public.categories c on c.id = b.category_id
  left join public.cities ct on ct.id = b.city_id
  left join public.districts d on d.id = b.district_id
  where m.user_id = (select auth.uid())
  order by b.updated_at desc limit 100;
$$;

create function public.get_business_for_edit(p_business_id uuid)
returns jsonb language plpgsql stable security definer set search_path = ''
as $$
begin
  if not private.is_business_member(p_business_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  return (select jsonb_build_object(
    'id', b.id, 'name', b.name, 'description', b.description, 'category_id', b.category_id,
    'hometown_city_id', b.hometown_city_id, 'hometown_district_id', b.hometown_district_id,
    'city_id', b.city_id, 'district_id', b.district_id, 'neighborhood', b.neighborhood,
    'address', b.address, 'latitude', extensions.st_y(b.location::extensions.geometry),
    'longitude', extensions.st_x(b.location::extensions.geometry), 'phone', b.phone,
    'whatsapp', b.whatsapp, 'website', b.website, 'instagram', b.instagram, 'status', b.status,
    'verification_status', b.verification_status, 'moderation_note', b.moderation_note,
    'version', b.version, 'working_hours', private.hours_json(b.id),
    'services', (select coalesce(jsonb_agg(to_jsonb(s) - 'business_id' order by s.created_at, s.id), '[]')
      from public.business_services s where s.business_id = b.id),
    'images', (select coalesce(jsonb_agg(to_jsonb(i) - 'business_id' order by i.kind, i.sort_order, i.created_at), '[]')
      from public.business_images i where i.business_id = b.id),
    'campaigns', (select coalesce(jsonb_agg(to_jsonb(k) - 'business_id' order by k.created_at desc), '[]')
      from public.campaigns k where k.business_id = b.id))
  from public.businesses b where b.id = p_business_id and b.deleted_at is null);
end;
$$;

-- Kişisel veri içermeyen günlük sayaç. Üyelerin kendi ziyaretleri sayılmaz.
create function public.track_business_event(p_business_id uuid, p_event public.business_event)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  if not private.is_business_public(p_business_id) or private.is_business_member(p_business_id) then
    return;
  end if;
  insert into private.business_daily_stats as s (business_id, day, event, total)
  values (p_business_id, (now() at time zone 'Europe/Istanbul')::date, p_event, 1)
  on conflict (business_id, day, event) do update set total = s.total + 1;
end;
$$;

create function public.get_business_statistics(p_business_id uuid, p_days integer default 30)
returns jsonb language plpgsql stable security definer set search_path = ''
as $$
begin
  if not private.is_business_member(p_business_id) then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  return jsonb_build_object(
    'favorites', (select count(*) from public.favorites f where f.business_id = p_business_id),
    'events', (select coalesce(jsonb_object_agg(e.event, e.total), '{}') from (
      select s.event, sum(s.total) as total from private.business_daily_stats s
      where s.business_id = p_business_id
        and s.day > (now() at time zone 'Europe/Istanbul')::date - least(greatest(p_days, 1), 365)
      group by s.event) e));
end;
$$;

revoke execute on all functions in schema public from public;
grant execute on function public.track_business_event to anon, authenticated;
grant execute on function public.delete_my_review, public.replace_working_hours, public.submit_business,
  public.archive_business, public.transfer_business_ownership, public.request_business_verification,
  public.get_my_businesses, public.get_business_for_edit, public.get_business_statistics to authenticated;
