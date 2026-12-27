-- Moderasyon işlemleri. Her fonksiyon önce rolü doğrular, sonunda denetim kaydı yazar.
-- Rol, JWT/user_metadata'dan değil private.user_roles tablosundan okunur.

create function private.require_staff()
returns void language plpgsql stable set search_path = ''
as $$
begin
  if not private.is_staff() then
    raise exception 'forbidden' using errcode = '42501';
  end if;
end;
$$;

create function private.require_admin()
returns void language plpgsql stable set search_path = ''
as $$
begin
  if not private.is_admin() then
    raise exception 'forbidden' using errcode = '42501';
  end if;
end;
$$;

create function public.admin_list_businesses(
  p_status public.business_status default 'pending_review', p_limit integer default 50, p_offset integer default 0
) returns table (id uuid, name text, category_name text, city_name text, district_name text, address text,
  phone text, description text, status public.business_status,
  verification_status public.verification_status, submitted_at timestamptz, pending_images bigint)
language plpgsql stable security definer set search_path = ''
as $$
begin
  perform private.require_staff();
  return query
  select b.id, b.name, c.name, ct.name, d.name, b.address, b.phone, b.description, b.status,
    b.verification_status, b.submitted_at,
    (select count(*) from public.business_images i where i.business_id = b.id and i.moderation_status = 'pending')
  from public.businesses b join public.categories c on c.id = b.category_id
  left join public.cities ct on ct.id = b.city_id left join public.districts d on d.id = b.district_id
  where b.status = p_status and b.deleted_at is null
  order by b.submitted_at nulls last, b.id
  limit least(greatest(p_limit, 1), 100) offset greatest(p_offset, 0);
end;
$$;

create function public.admin_set_business_status(
  p_business_id uuid, p_status public.business_status, p_note text default null
) returns void language plpgsql security definer set search_path = ''
as $$
declare
  v_old public.business_status;
begin
  perform private.require_staff();
  select b.status into v_old from public.businesses b
    where b.id = p_business_id and b.deleted_at is null for update;
  if v_old is null then
    raise exception 'not_found' using errcode = 'P0001';
  end if;
  if private.is_business_member(p_business_id) then
    raise exception 'own_business_moderation' using errcode = 'P0001';
  end if;
  if (v_old::text, p_status::text) not in (
    ('pending_review', 'approved'), ('pending_review', 'rejected'),
    ('approved', 'suspended'), ('pending_review', 'suspended'), ('suspended', 'approved')) then
    raise exception 'invalid_status_transition' using errcode = 'P0001';
  end if;
  if p_status in ('rejected', 'suspended') and char_length(btrim(coalesce(p_note, ''))) < 3 then
    raise exception 'note_required' using errcode = 'P0001';
  end if;
  update public.businesses set status = p_status, moderation_note = p_note where id = p_business_id;
  perform private.write_audit('business.status_changed', 'business', p_business_id::text,
    jsonb_build_object('from', v_old, 'to', p_status, 'note', p_note));
end;
$$;

create function public.admin_set_business_verification(
  p_business_id uuid, p_verified boolean, p_note text default null
) returns void language plpgsql security definer set search_path = ''
as $$
begin
  perform private.require_staff();
  if private.is_business_member(p_business_id) then
    raise exception 'own_business_moderation' using errcode = 'P0001';
  end if;
  update public.businesses set
    verification_status = case when p_verified then 'verified' else 'rejected' end::public.verification_status,
    verified_at = case when p_verified then now() end
  where id = p_business_id and deleted_at is null and (not p_verified or status = 'approved');
  if not found then
    raise exception 'invalid_status_transition' using errcode = 'P0001';
  end if;
  update public.business_verification_requests set
    status = case when p_verified then 'approved' else 'rejected' end::public.moderation_status,
    review_note = p_note, reviewed_by = (select auth.uid()), reviewed_at = now()
  where business_id = p_business_id and status = 'pending';
  perform private.write_audit('business.verification_changed', 'business', p_business_id::text,
    jsonb_build_object('verified', p_verified, 'note', p_note));
end;
$$;

create function public.admin_list_pending_images(p_limit integer default 50)
returns table (id uuid, source text, parent_id uuid, storage_path text, is_validated boolean, created_at timestamptz)
language plpgsql stable security definer set search_path = ''
as $$
begin
  perform private.require_staff();
  return query
  select * from (
    select i.id, 'business'::text, i.business_id, i.storage_path, i.validated_at is not null, i.created_at
      from public.business_images i where i.moderation_status = 'pending'
    union all
    select i.id, 'review'::text, i.review_id, i.storage_path, i.validated_at is not null, i.created_at
      from public.review_images i where i.moderation_status = 'pending') q
  order by 6 limit least(greatest(p_limit, 1), 100);
end;
$$;

-- Onaylanan logo/kapak işletmeye burada bağlanır; önceki aynı türden görsel kaldırılır.
create function public.admin_moderate_image(p_source text, p_image_id uuid, p_approve boolean)
returns void language plpgsql security definer set search_path = ''
as $$
declare
  v_status public.moderation_status := case when p_approve then 'approved' else 'rejected' end;
  v_image public.business_images;
begin
  perform private.require_staff();
  if p_source = 'business' then
    update public.business_images i set moderation_status = v_status
    where i.id = p_image_id and (not p_approve or i.validated_at is not null) returning * into v_image;
    if v_image.id is null then
      raise exception 'image_not_validated' using errcode = 'P0001';
    end if;
    if p_approve and v_image.kind <> 'gallery' then
      delete from public.business_images i where i.business_id = v_image.business_id
        and i.kind = v_image.kind and i.id <> v_image.id and i.moderation_status <> 'pending';
      if v_image.kind = 'logo' then
        update public.businesses set logo_path = v_image.thumbnail_path where id = v_image.business_id;
      else
        update public.businesses set cover_image_path = v_image.storage_path where id = v_image.business_id;
      end if;
    end if;
  elsif p_source = 'review' then
    update public.review_images i set moderation_status = v_status
    where i.id = p_image_id and (not p_approve or i.validated_at is not null);
    if not found then
      raise exception 'image_not_validated' using errcode = 'P0001';
    end if;
  else
    raise exception 'invalid_source' using errcode = '22023';
  end if;
  perform private.write_audit('image.moderated', p_source || '_image', p_image_id::text,
    jsonb_build_object('approved', p_approve));
end;
$$;

create function public.admin_list_reports(p_status public.report_status default 'open', p_limit integer default 50)
returns table (id uuid, business_id uuid, review_id uuid, target_text text, reason public.report_reason,
  description text, status public.report_status, created_at timestamptz)
language plpgsql stable security definer set search_path = ''
as $$
begin
  perform private.require_staff();
  return query
  select r.id, r.business_id, r.review_id, coalesce(b.name, v.comment), r.reason, r.description, r.status, r.created_at
  from public.reports r left join public.businesses b on b.id = r.business_id
  left join public.reviews v on v.id = r.review_id
  where r.status = p_status order by r.created_at, r.id limit least(greatest(p_limit, 1), 100);
end;
$$;

create function public.admin_resolve_report(p_report_id uuid, p_status public.report_status)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  perform private.require_staff();
  update public.reports set status = p_status, reviewed_by = (select auth.uid()), reviewed_at = now()
  where id = p_report_id and status = 'open' and p_status <> 'open';
  if not found then
    raise exception 'invalid_status_transition' using errcode = 'P0001';
  end if;
  perform private.write_audit('report.resolved', 'report', p_report_id::text, jsonb_build_object('status', p_status));
end;
$$;

create function public.admin_set_review_status(p_review_id uuid, p_status public.review_status, p_note text default null)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  perform private.require_staff();
  if exists (select 1 from public.reviews r where r.id = p_review_id and private.is_business_member(r.business_id)) then
    raise exception 'own_business_moderation' using errcode = 'P0001';
  end if;
  update public.reviews set status = p_status where id = p_review_id and deleted_at is null;
  if not found then
    raise exception 'not_found' using errcode = 'P0001';
  end if;
  perform private.write_audit('review.status_changed', 'review', p_review_id::text,
    jsonb_build_object('status', p_status, 'note', p_note));
end;
$$;

create function public.admin_set_account_status(
  p_user_id uuid, p_status text, p_reason text default null, p_expires_at timestamptz default null
) returns void language plpgsql security definer set search_path = ''
as $$
begin
  perform private.require_staff();
  if exists (select 1 from private.user_roles r where r.user_id = p_user_id) and not private.is_admin() then
    raise exception 'forbidden' using errcode = '42501';
  end if;
  insert into private.account_status as s (user_id, status, reason, expires_at, updated_at)
  values (p_user_id, p_status::private.account_state, p_reason, p_expires_at, now())
  on conflict (user_id) do update set status = excluded.status, reason = excluded.reason,
    expires_at = excluded.expires_at, updated_at = now();
  perform private.write_audit('account.status_changed', 'user', p_user_id::text,
    jsonb_build_object('status', p_status, 'reason', p_reason, 'expires_at', p_expires_at));
end;
$$;

create function public.admin_set_user_role(p_user_id uuid, p_role text, p_granted boolean)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  perform private.require_admin();
  if p_user_id = (select auth.uid()) then
    raise exception 'own_role_change' using errcode = 'P0001';
  end if;
  if p_granted then
    insert into private.user_roles (user_id, role) values (p_user_id, p_role::private.app_role) on conflict do nothing;
  else
    delete from private.user_roles where user_id = p_user_id and role = p_role::private.app_role;
  end if;
  perform private.write_audit('user.role_changed', 'user', p_user_id::text,
    jsonb_build_object('role', p_role, 'granted', p_granted));
end;
$$;

create function public.admin_add_business_manager(p_business_id uuid, p_user_id uuid)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  perform private.require_admin();
  insert into public.business_members (business_id, user_id, role) values (p_business_id, p_user_id, 'manager')
  on conflict do nothing;
  perform private.write_audit('business.manager_added', 'business', p_business_id::text,
    jsonb_build_object('user_id', p_user_id));
end;
$$;

create function public.admin_upsert_category(
  p_slug text, p_name text, p_parent_slug text default null, p_icon_key text default 'other',
  p_color_key text default 'green', p_sort_order integer default 0, p_is_active boolean default true,
  p_campaigns_allowed boolean default true
) returns uuid language plpgsql security definer set search_path = ''
as $$
declare
  v_id uuid;
begin
  perform private.require_admin();
  insert into public.categories as c (slug, name, parent_id, icon_key, color_key, sort_order, is_active, campaigns_allowed)
  values (p_slug, p_name, (select p.id from public.categories p where p.slug = p_parent_slug),
    p_icon_key, p_color_key, p_sort_order::smallint, p_is_active, p_campaigns_allowed)
  on conflict (slug) do update set name = excluded.name, parent_id = excluded.parent_id,
    icon_key = excluded.icon_key, color_key = excluded.color_key, sort_order = excluded.sort_order,
    is_active = excluded.is_active, campaigns_allowed = excluded.campaigns_allowed
  returning c.id into v_id;
  perform private.write_audit('category.upserted', 'category', v_id::text, jsonb_build_object('slug', p_slug));
  return v_id;
end;
$$;

create function public.admin_list_audit_logs(p_limit integer default 100)
returns table (id uuid, actor_id uuid, action text, entity_type text, entity_id text, metadata jsonb, created_at timestamptz)
language plpgsql stable security definer set search_path = ''
as $$
begin
  perform private.require_admin();
  return query select a.id, a.actor_id, a.action, a.entity_type, a.entity_id, a.metadata, a.created_at
  from private.audit_logs a order by a.created_at desc limit least(greatest(p_limit, 1), 500);
end;
$$;

-- Yalnızca Edge Function'ların (service_role) çağırabildiği işlemler ------------

create function public.service_mark_image_validated(p_source text, p_image_id uuid)
returns void language plpgsql security definer set search_path = ''
as $$
begin
  if p_source = 'business' then
    update public.business_images set validated_at = now() where id = p_image_id;
  else
    update public.review_images set validated_at = now() where id = p_image_id;
  end if;
end;
$$;

/* Hesap silmenin veritabanı adımı. Tek sahipli işletmeler arşivlenip iletişim bilgisi silinir;
   yorum, favori, rol ve profil auth.users silinince cascade ile gider. Şikâyetler ve denetim
   kayıtları kişiyle bağı koparılarak (null) saklanır. Dönen yollar Storage'dan silinir. */
create function public.service_prepare_account_deletion(p_user_id uuid)
returns table (bucket_id text, path text) language plpgsql security definer set search_path = ''
as $$
declare
  v_businesses uuid[];
begin
  select coalesce(array_agg(m.business_id), '{}') into v_businesses
  from public.business_members m where m.user_id = p_user_id and m.role = 'owner';

  return query
    select 'business-images'::text, x.p from public.business_images i
      cross join lateral (values (i.storage_path), (i.thumbnail_path)) x(p)
      where i.business_id = any (v_businesses)
    union all
    select 'review-images'::text, i.storage_path from public.review_images i
      join public.reviews r on r.id = i.review_id where r.user_id = p_user_id
    union all
    select 'avatars'::text, o.name from storage.objects o
      where o.bucket_id = 'avatars' and split_part(o.name, '/', 1) = p_user_id::text;

  delete from public.business_images i where i.business_id = any (v_businesses);
  update public.businesses b set status = 'archived', deleted_at = coalesce(b.deleted_at, now()), owner_id = null,
    phone = null, whatsapp = null, website = null, instagram = null, address = null
  where b.id = any (v_businesses);
  insert into private.audit_logs (action, entity_type, entity_id, metadata)
  values ('account.deleted', 'user', p_user_id::text,
    jsonb_build_object('archived_businesses', cardinality(v_businesses)));
end;
$$;

-- Veritabanında karşılığı kalmamış (yarım yükleme, silinmiş satır) dosyalar.
create function public.service_list_orphan_objects(p_older_than interval default '24 hours', p_limit integer default 500)
returns table (bucket_id text, path text) language sql stable security definer set search_path = ''
as $$
  select o.bucket_id, o.name from storage.objects o
  where o.created_at < now() - p_older_than and (
    (o.bucket_id = 'business-images' and not exists (select 1 from public.business_images i
      where i.storage_path = o.name or i.thumbnail_path = o.name))
    or (o.bucket_id = 'review-images' and not exists (select 1 from public.review_images i where i.storage_path = o.name))
    or (o.bucket_id = 'avatars' and not exists (select 1 from public.profiles p where p.avatar_path = o.name)))
  order by o.created_at limit least(greatest(p_limit, 1), 1000);
$$;

revoke execute on all functions in schema public from public;
grant execute on function public.admin_list_businesses, public.admin_set_business_status,
  public.admin_set_business_verification, public.admin_list_pending_images, public.admin_moderate_image,
  public.admin_list_reports, public.admin_resolve_report, public.admin_set_review_status,
  public.admin_set_account_status, public.admin_set_user_role, public.admin_add_business_manager,
  public.admin_upsert_category, public.admin_list_audit_logs to authenticated;
grant execute on function public.service_mark_image_validated, public.service_prepare_account_deletion,
  public.service_list_orphan_objects to service_role;
revoke execute on function public.service_mark_image_validated, public.service_prepare_account_deletion,
  public.service_list_orphan_objects from anon, authenticated;
-- validate-image, geçersiz dosyanın satırını silebilmek için en az yetkiyi alır.
grant select, delete on public.business_images, public.review_images to service_role;
