-- =============================================================
-- CiniFind migration v3 — adds real video upload support
-- Run this in the SQL Editor, after migration_v2.sql has already
-- run successfully.
-- =============================================================

alter table public.profiles add column if not exists video_url text;

insert into storage.buckets (id, name, public)
values ('portfolio-videos', 'portfolio-videos', true)
on conflict (id) do nothing;

drop policy if exists "Portfolio videos are publicly viewable" on storage.objects;
drop policy if exists "Users can upload to their own video folder" on storage.objects;
drop policy if exists "Users can update their own portfolio video" on storage.objects;
drop policy if exists "Users can delete their own portfolio video" on storage.objects;

create policy "Portfolio videos are publicly viewable"
  on storage.objects for select
  to public
  using (bucket_id = 'portfolio-videos');

create policy "Users can upload to their own video folder"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'portfolio-videos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "Users can update their own portfolio video"
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'portfolio-videos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "Users can delete their own portfolio video"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'portfolio-videos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

-- Note: Supabase's default per-file upload limit on the free tier is
-- 50MB. That's plenty for a short reel/self-tape clip, but worth
-- knowing if someone tries to upload a long, high-resolution video.
