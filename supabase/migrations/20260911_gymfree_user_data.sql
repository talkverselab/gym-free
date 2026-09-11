-- Gym Free per-user data. Each row mirrors a local JSON model so the app can
-- round-trip it without a mapping layer. Everything is owned by auth.uid().
-- Applied to project fxblyawzjtchsdzujawp on 2026-09-11.

create table public.profiles (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

create table public.schedules (
  user_id    uuid primary key references auth.users(id) on delete cascade,
  data       jsonb not null,
  updated_at timestamptz not null default now()
);

create table public.schedule_changes (
  id         bigint generated always as identity primary key,
  user_id    uuid not null references auth.users(id) on delete cascade,
  reason     text not null,
  data       jsonb not null,
  changed_at timestamptz not null default now()
);
create index schedule_changes_user_idx on public.schedule_changes (user_id, changed_at desc);

create table public.performance_logs (
  user_id    uuid not null references auth.users(id) on delete cascade,
  date_key   text not null,
  data       jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, date_key)
);

create table public.workout_sessions (
  user_id    uuid not null references auth.users(id) on delete cascade,
  id         text not null,
  session_at timestamptz not null,
  data       jsonb not null,
  updated_at timestamptz not null default now(),
  primary key (user_id, id)
);
create index workout_sessions_user_idx on public.workout_sessions (user_id, session_at desc);

alter table public.profiles          enable row level security;
alter table public.schedules         enable row level security;
alter table public.schedule_changes  enable row level security;
alter table public.performance_logs  enable row level security;
alter table public.workout_sessions  enable row level security;

create policy "own rows" on public.profiles
  for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "own rows" on public.schedules
  for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "own rows" on public.schedule_changes
  for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "own rows" on public.performance_logs
  for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy "own rows" on public.workout_sessions
  for all to authenticated
  using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);

-- Cumulative totals. With security_invoker the base tables' RLS limits every
-- subquery to the caller's own rows, so no join on auth.users is needed (the
-- authenticated role may not read that table).
create view public.user_totals
with (security_invoker = true) as
select
  (select auth.uid()) as user_id,
  (select count(*) from public.workout_sessions) as sessions,
  (select count(*) from public.performance_logs
     where coalesce((data->>'skipped')::boolean, false) = false) as logged_days,
  (select count(*) from public.schedule_changes) as schedule_versions,
  (select min(session_at) from public.workout_sessions) as first_session_at;
