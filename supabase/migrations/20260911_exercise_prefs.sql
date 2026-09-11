-- Which exercises the user wants. One row per user holding a score map:
--   { "score": { "<exerciseId>": <int>, ... } }
-- Swapping an exercise out subtracts one, picking one adds one. The app ranks
-- every recommendation list by this first, so rejected exercises sink to the
-- bottom and chosen ones rise. Mirrors the local ExercisePrefs model 1:1.
--
-- Run in the Supabase SQL editor for project fxblyawzjtchsdzujawp.

create table public.exercise_prefs (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

alter table public.exercise_prefs enable row level security;

create policy "own rows" on public.exercise_prefs
  for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
