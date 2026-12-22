-- =============================================================
-- CiniFind migration v2
-- Run this in the SAME Supabase project as before (SQL Editor ->
-- New query -> paste this -> Run). This is additive on top of the
-- original schema.sql — don't re-run schema.sql, just run this.
-- =============================================================

-- ---------- New columns ----------
alter table public.profiles add column if not exists gender text default '';
alter table public.profiles add column if not exists photo_urls text[] default '{}';

-- ---------- Role list no longer includes 'other' ----------
-- Safe to run even if no profile currently has role = 'other'.
alter table public.profiles drop constraint if exists profiles_role_check;
alter table public.profiles add constraint profiles_role_check
  check (role in ('actor','cameraman','editor','director','musician'));

-- ---------- Storage bucket for portfolio photos ----------
insert into storage.buckets (id, name, public)
values ('portfolio-photos', 'portfolio-photos', true)
on conflict (id) do nothing;

-- Anyone can view portfolio photos (they're meant to be public,
-- shown in the directory) — but people can only upload into their
-- own folder, named after their own user id, matching the path
-- structure the app uploads to ('{user_id}/filename.jpg').
create policy "Portfolio photos are publicly viewable"
  on storage.objects for select
  to public
  using (bucket_id = 'portfolio-photos');

create policy "Users can upload to their own portfolio folder"
  on storage.objects for insert
  to authenticated
  with check (
    bucket_id = 'portfolio-photos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "Users can update their own portfolio photos"
  on storage.objects for update
  to authenticated
  using (
    bucket_id = 'portfolio-photos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );

create policy "Users can delete their own portfolio photos"
  on storage.objects for delete
  to authenticated
  using (
    bucket_id = 'portfolio-photos'
    and (storage.foldername(name))[1] = auth.uid()::text
  );
