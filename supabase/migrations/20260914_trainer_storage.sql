-- Gym Free paid tier, phase 1: the bucket behind trainer profile photos.
-- Run this AFTER 20260913_trainer_marketplace.sql in the SQL editor.
--
-- One folder per trainer: trainer-photos/<user_id>/<random>.jpg
--   * read is public — a listing card has to load its picture for anyone
--     browsing, and the pictures are marketing material, not private data
--   * write is the folder owner only, enforced on the first path segment
--
-- The app writes `trainer-photos/<user_id>/<file>` into
-- `trainer_photos.storage_path` and strips the bucket name before talking to
-- the storage API (see lib/services/trainer_service.dart).

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'trainer-photos',
  'trainer-photos',
  true,
  8388608,                                    -- 8 MB is plenty for a profile shot
  array['image/jpeg', 'image/png', 'image/webp']
)
on conflict (id) do update
  set public             = excluded.public,
      file_size_limit    = excluded.file_size_limit,
      allowed_mime_types = excluded.allowed_mime_types;

-- Anyone (signed in or not) may read: the bucket is public.
create policy "trainer photos are readable"
  on storage.objects for select
  using (bucket_id = 'trainer-photos');

-- ...but only the owner of the folder may put anything in it, change it, or
-- take it out. `(storage.foldername(name))[1]` is the <user_id> segment.
create policy "trainer writes own photo folder"
  on storage.objects for insert to authenticated
  with check (
    bucket_id = 'trainer-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "trainer updates own photo folder"
  on storage.objects for update to authenticated
  using (
    bucket_id = 'trainer-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  )
  with check (
    bucket_id = 'trainer-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );

create policy "trainer deletes own photo folder"
  on storage.objects for delete to authenticated
  using (
    bucket_id = 'trainer-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
  );
