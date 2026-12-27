-- avatars herkese açık (rastgele adlı dosya); diğerleri özeldir. Özel dosyalar
-- /object/authenticated/ ucundan, aşağıdaki SELECT politikalarına göre servis edilir.
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
  ('avatars', 'avatars', true, 524288, array['image/webp', 'image/jpeg', 'image/png']),
  ('business-images', 'business-images', false, 2097152, array['image/webp', 'image/jpeg', 'image/png']),
  ('review-images', 'review-images', false, 2097152, array['image/webp', 'image/jpeg', 'image/png']),
  ('moderation-private', 'moderation-private', false, 2097152, array['image/webp', 'image/jpeg', 'image/png'])
on conflict (id) do update set public = excluded.public, file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

-- Yalnızca "<uuid>/<dosya>.<uzantı>" biçimi; yol gezinme ve özel karakter yok.
create function private.is_safe_object_name(p_name text)
returns boolean language sql immutable set search_path = ''
as $$
  select p_name ~ '^[0-9a-f-]{36}/[A-Za-z0-9_-]{8,80}\.(webp|jpg|jpeg|png)$';
$$;

-- Satır eklemeden sınırsız dosya yüklenmesini engeller.
create function private.has_object_quota(p_bucket text, p_name text, p_max integer)
returns boolean language sql stable security definer set search_path = ''
as $$
  select count(*) < p_max from storage.objects o
  where o.bucket_id = p_bucket and split_part(o.name, '/', 1) = split_part(p_name, '/', 1);
$$;

create function private.can_read_business_object(p_name text)
returns boolean language sql stable security definer set search_path = ''
as $$
  select private.is_staff() or private.is_business_member(private.try_uuid(split_part(p_name, '/', 1)))
    or exists (select 1 from public.business_images i
      where (i.storage_path = p_name or i.thumbnail_path = p_name)
        and i.moderation_status = 'approved' and private.is_business_public(i.business_id));
$$;

create function private.can_read_review_object(p_name text)
returns boolean language sql stable security definer set search_path = ''
as $$
  select private.is_staff() or private.is_review_author(private.try_uuid(split_part(p_name, '/', 1)))
    or exists (select 1 from public.review_images i
      where i.storage_path = p_name and i.moderation_status = 'approved' and private.is_review_public(i.review_id));
$$;

revoke execute on function private.is_safe_object_name, private.has_object_quota,
  private.can_read_business_object, private.can_read_review_object from public;
grant execute on function private.is_safe_object_name, private.has_object_quota,
  private.can_read_business_object, private.can_read_review_object to anon, authenticated, service_role;

create policy avatars_insert_own on storage.objects for insert to authenticated
  with check (bucket_id = 'avatars' and private.is_safe_object_name(name)
    and split_part(name, '/', 1) = (select auth.uid())::text and (select private.can_write())
    and private.has_object_quota('avatars', name, 5));
create policy avatars_read_own on storage.objects for select to authenticated
  using (bucket_id = 'avatars' and split_part(name, '/', 1) = (select auth.uid())::text);
create policy avatars_delete_own on storage.objects for delete to authenticated
  using (bucket_id = 'avatars' and split_part(name, '/', 1) = (select auth.uid())::text);

create policy business_images_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'business-images' and private.is_safe_object_name(name)
    and private.can_edit_business(private.try_uuid(split_part(name, '/', 1)))
    and private.has_object_quota('business-images', name, 30));
create policy business_images_read on storage.objects for select to anon, authenticated
  using (bucket_id = 'business-images' and private.can_read_business_object(name));
create policy business_images_delete on storage.objects for delete to authenticated
  using (bucket_id = 'business-images' and private.can_edit_business(private.try_uuid(split_part(name, '/', 1))));

create policy review_images_insert on storage.objects for insert to authenticated
  with check (bucket_id = 'review-images' and private.is_safe_object_name(name)
    and private.is_review_author(private.try_uuid(split_part(name, '/', 1)))
    and (select private.can_write()) and private.has_object_quota('review-images', name, 6));
create policy review_images_read on storage.objects for select to anon, authenticated
  using (bucket_id = 'review-images' and private.can_read_review_object(name));
create policy review_images_delete on storage.objects for delete to authenticated
  using (bucket_id = 'review-images' and private.is_review_author(private.try_uuid(split_part(name, '/', 1))));
