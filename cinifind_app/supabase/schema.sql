-- =============================================================
-- CiniFind demo schema
-- Paste this entire file into your Supabase project's
-- SQL Editor (left sidebar -> SQL Editor -> New query) and run it.
-- Safe to run once on a fresh project.
-- =============================================================

-- ---------- PROFILES ----------
-- One row per user, keyed to auth.users.id. Represents an actor,
-- technician, or director/production-house — same table for all,
-- since the "role" column is what distinguishes them, matching the
-- CiniFind blueprint's single-directory design.
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  age int not null check (age >= 18), -- under-18 profiles are blocked
                                        -- at the app layer until the
                                        -- guardian-linked flow exists;
                                        -- enforced here too as a
                                        -- backstop, not just in the UI
  role text not null check (role in ('actor','cameraman','editor','director','musician','other')),
  experience_years int not null default 0,
  city text not null,
  locality text default '',
  skill_tags text[] default '{}',
  bio text default '',
  portfolio_url text,
  avg_rating numeric(3,2) not null default 0,
  completed_bookings int not null default 0,
  created_at timestamptz not null default now()
);

alter table public.profiles enable row level security;

-- Anyone logged in can browse the directory (this is the whole point
-- of the app), but only the owner can create/edit their own row.
create policy "Profiles are viewable by any authenticated user"
  on public.profiles for select
  to authenticated
  using (true);

create policy "Users can insert their own profile"
  on public.profiles for insert
  to authenticated
  with check (auth.uid() = id);

create policy "Users can update their own profile"
  on public.profiles for update
  to authenticated
  using (auth.uid() = id);

-- ---------- BOOKINGS ----------
create table if not exists public.bookings (
  id uuid primary key default gen_random_uuid(),
  requester_id uuid not null references public.profiles(id) on delete cascade,
  provider_id uuid not null references public.profiles(id) on delete cascade,
  project_title text not null,
  role_needed text not null,
  shoot_date timestamptz not null,
  location_text text not null,
  status text not null default 'requested'
    check (status in ('requested','confirmed','completed','cancelled','disputed')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

alter table public.bookings enable row level security;

-- Only the two people involved in a booking can see it.
create policy "Participants can view their own bookings"
  on public.bookings for select
  to authenticated
  using (auth.uid() = requester_id or auth.uid() = provider_id);

create policy "Users can create a booking request as the requester"
  on public.bookings for insert
  to authenticated
  with check (auth.uid() = requester_id);

-- Either participant can update status (confirm/decline/complete/cancel).
-- NOTE: the full product design restricts *which* status transitions
-- each side can make (e.g. only the provider confirms/declines). This
-- demo enforces that in the Flutter UI layer, not yet at the database
-- level — flagged deliberately as a V1 hardening item, not an oversight.
create policy "Participants can update their own bookings"
  on public.bookings for update
  to authenticated
  using (auth.uid() = requester_id or auth.uid() = provider_id);

-- ---------- RATINGS ----------
create table if not exists public.ratings (
  id uuid primary key default gen_random_uuid(),
  booking_id uuid not null references public.bookings(id) on delete cascade,
  rater_id uuid not null references public.profiles(id) on delete cascade,
  ratee_id uuid not null references public.profiles(id) on delete cascade,
  score int not null check (score between 1 and 5),
  comment text default '',
  created_at timestamptz not null default now(),
  unique (booking_id, rater_id) -- one rating per person per booking
);

alter table public.ratings enable row level security;

create policy "Participants can view ratings tied to their bookings"
  on public.ratings for select
  to authenticated
  using (
    exists (
      select 1 from public.bookings b
      where b.id = booking_id
        and (b.requester_id = auth.uid() or b.provider_id = auth.uid())
    )
  );

create policy "Participants can submit a rating for their own completed booking"
  on public.ratings for insert
  to authenticated
  with check (
    auth.uid() = rater_id
    and exists (
      select 1 from public.bookings b
      where b.id = booking_id
        and b.status = 'completed'
        and (b.requester_id = auth.uid() or b.provider_id = auth.uid())
    )
  );

-- ---------- TRIGGERS: keep profile aggregates fresh ----------
-- Recalculates avg_rating whenever a new rating comes in for someone.
create or replace function public.recalc_profile_rating()
returns trigger
language plpgsql
security definer
as $$
begin
  update public.profiles
  set avg_rating = (
    select coalesce(round(avg(score)::numeric, 2), 0)
    from public.ratings
    where ratee_id = new.ratee_id
  )
  where id = new.ratee_id;
  return new;
end;
$$;

drop trigger if exists on_rating_inserted on public.ratings;
create trigger on_rating_inserted
  after insert on public.ratings
  for each row execute function public.recalc_profile_rating();

-- Bumps completed_bookings for both sides when a booking flips to
-- 'completed'. Runs once per transition (checks old vs new status)
-- so re-saving an already-completed booking doesn't double-count.
create or replace function public.bump_completed_bookings()
returns trigger
language plpgsql
security definer
as $$
begin
  if new.status = 'completed' and old.status is distinct from 'completed' then
    update public.profiles set completed_bookings = completed_bookings + 1
      where id = new.requester_id;
    update public.profiles set completed_bookings = completed_bookings + 1
      where id = new.provider_id;
  end if;
  new.updated_at = now();
  return new;
end;
$$;

drop trigger if exists on_booking_status_change on public.bookings;
create trigger on_booking_status_change
  before update on public.bookings
  for each row execute function public.bump_completed_bookings();
