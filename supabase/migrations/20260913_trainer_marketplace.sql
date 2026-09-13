-- Gym Free paid tier: trainer marketplace. Design: docs/paid-trainer-marketplace.md
-- Not yet applied to the project — run in the SQL editor when phase 1 starts.
--
-- Rules baked in here:
--   * trainers set their own prices (trainer_plans)
--   * ratings are four thumbs; two-thumbs-down never counts toward the score
--     but 5+ of them hide the trainer from the list
--   * trainers cannot read reviews (RLS: reviews are customer-only)
--   * a trainer can read a contracted customer's schedule/logs/videos while
--     the contract is active, and can only PROPOSE schedule changes — the
--     customer confirms

-- ----------------------------------------------------------------- trainers
create type public.trainer_status as enum ('pending', 'active', 'hidden');
create type public.trainer_tier   as enum ('basic', 'reputable', 'master');

create table public.trainers (
  user_id      uuid primary key references auth.users(id) on delete cascade,
  display_name text not null,
  bio          text not null default '',
  specialties  text[] not null default '{}',   -- 'bodyweight','machine','rehab','diet',...
  certs        jsonb not null default '[]',     -- [{name, issuer, verified}]
  status       public.trainer_status not null default 'pending',
  tier         public.trainer_tier not null default 'basic',
  commission_pct numeric(4,2) not null default 15.00,
  hidden_reason text,
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);

create table public.trainer_photos (
  id          bigint generated always as identity primary key,
  trainer_id  uuid not null references public.trainers(user_id) on delete cascade,
  storage_path text not null,                  -- trainer-photos/<trainer_id>/<file>
  position    int not null default 0,
  created_at  timestamptz not null default now()
);
create index trainer_photos_trainer_idx on public.trainer_photos (trainer_id, position);

-- Prices are the trainer's own.
create table public.trainer_plans (
  id          bigint generated always as identity primary key,
  trainer_id  uuid not null references public.trainers(user_id) on delete cascade,
  title       text not null,                   -- "4주 코칭"
  description text not null default '',
  price_krw   integer not null check (price_krw >= 0),
  weeks       int not null default 4,
  sessions    int,                             -- null = unlimited within weeks
  active      boolean not null default true,
  created_at  timestamptz not null default now()
);
create index trainer_plans_trainer_idx on public.trainer_plans (trainer_id, active);

-- ---------------------------------------------------------------- contracts
create type public.contract_status as enum ('pending_payment', 'active', 'ended', 'refunded', 'cancelled');

create table public.contracts (
  id           bigint generated always as identity primary key,
  customer_id  uuid not null references auth.users(id) on delete cascade,
  trainer_id   uuid not null references public.trainers(user_id) on delete cascade,
  plan_id      bigint references public.trainer_plans(id),
  price_krw    integer not null,
  commission_pct numeric(4,2) not null,
  status       public.contract_status not null default 'pending_payment',
  starts_at    timestamptz,
  ends_at      timestamptz,
  payment_ref  text,                           -- PG transaction id
  created_at   timestamptz not null default now(),
  updated_at   timestamptz not null default now()
);
create index contracts_customer_idx on public.contracts (customer_id, status);
create index contracts_trainer_idx  on public.contracts (trainer_id, status);

-- true while `trainer` may look at `customer`'s data
create or replace function public.is_contracted(trainer uuid, customer uuid)
returns boolean language sql stable security definer set search_path = public as $$
  select exists (
    select 1 from public.contracts c
    where c.trainer_id = trainer and c.customer_id = customer
      and c.status = 'active'
      and (c.ends_at is null or c.ends_at > now())
  );
$$;

-- ------------------------------------------------------------------ reviews
-- two_up=10, one_up=7.5, one_down=2.5 count toward the score;
-- two_down is excluded from the score and only counted.
create type public.thumb as enum ('two_down', 'one_down', 'one_up', 'two_up');

create table public.reviews (
  id          bigint generated always as identity primary key,
  contract_id bigint not null references public.contracts(id) on delete cascade,
  customer_id uuid not null references auth.users(id) on delete cascade,
  trainer_id  uuid not null references public.trainers(user_id) on delete cascade,
  thumb       public.thumb not null,
  body        text not null default '',
  created_at  timestamptz not null default now(),
  unique (contract_id)                         -- one review per contract
);
create index reviews_trainer_idx on public.reviews (trainer_id, created_at desc);

-- Score with a 3-vote neutral prior so one review cannot swing it to 10 or 2.5.
create or replace view public.trainer_scores as
select
  t.user_id as trainer_id,
  count(r.id) filter (where r.thumb <> 'two_down')                          as counted_reviews,
  count(r.id) filter (where r.thumb = 'two_down')                           as two_down_count,
  count(r.id) filter (where r.thumb = 'two_down'
                        and r.created_at > now() - interval '12 months')     as two_down_12m,
  round((
      coalesce(sum(case r.thumb when 'two_up' then 10 when 'one_up' then 7.5
                                when 'one_down' then 2.5 else null end), 0)
      + 7.5 * 3
    ) / (count(r.id) filter (where r.thumb <> 'two_down') + 3), 1)          as score
from public.trainers t
left join public.reviews r on r.trainer_id = t.user_id
group by t.user_id;

-- 5+ two-thumbs-down → off the list. Runs on every review insert.
create or replace function public.hide_after_two_down()
returns trigger language plpgsql security definer set search_path = public as $$
begin
  if new.thumb = 'two_down' then
    update public.trainers t
       set status = 'hidden', hidden_reason = 'two_down_5', updated_at = now()
     where t.user_id = new.trainer_id and t.status = 'active'
       and (select count(*) from public.reviews r
             where r.trainer_id = new.trainer_id and r.thumb = 'two_down') >= 5;
  end if;
  return new;
end $$;
create trigger reviews_hide_after_two_down
  after insert on public.reviews
  for each row execute function public.hide_after_two_down();

-- Tier recalculation — call nightly (pg_cron) so tiers do not flap.
create or replace function public.recompute_trainer_tiers()
returns void language plpgsql security definer set search_path = public as $$
begin
  update public.trainers t set tier = case
      when s.counted_reviews >= 50 and s.score >= 9.0 and s.two_down_12m = 0 then 'master'::public.trainer_tier
      when s.counted_reviews >= 10 and s.score >= 8.0 then 'reputable'::public.trainer_tier
      else 'basic'::public.trainer_tier end,
    commission_pct = case
      when s.counted_reviews >= 50 and s.score >= 9.0 and s.two_down_12m = 0 then 12.00 else 15.00 end,
    updated_at = now()
  from public.trainer_scores s where s.trainer_id = t.user_id;
end $$;

-- ------------------------------------------------------ schedule proposals
create type public.proposal_status as enum ('proposed', 'confirmed', 'rejected', 'withdrawn');

create table public.schedule_proposals (
  id          bigint generated always as identity primary key,
  contract_id bigint not null references public.contracts(id) on delete cascade,
  trainer_id  uuid not null references public.trainers(user_id) on delete cascade,
  customer_id uuid not null references auth.users(id) on delete cascade,
  note        text not null default '',
  schedule    jsonb not null,                  -- full TrainingSchedule JSON the trainer proposes
  status      public.proposal_status not null default 'proposed',
  decided_at  timestamptz,
  created_at  timestamptz not null default now()
);
create index schedule_proposals_customer_idx on public.schedule_proposals (customer_id, status, created_at desc);

-- ----------------------------------------------------------- session videos
-- Full video is a paid-tier thing; the free app keeps storing joints only.
create table public.session_videos (
  user_id       uuid not null references auth.users(id) on delete cascade,
  session_id    text not null,                 -- workout_sessions.id
  storage_path  text not null,                 -- session-videos/<user_id>/<session_id>.mp4 (R2 or Supabase)
  duration_sec  int not null default 0,
  bytes         bigint not null default 0,
  -- per exercise: {exerciseId, ai_reps: [..per set], user_reps: [..per set]}
  counts        jsonb not null default '[]',
  expires_at    timestamptz,                   -- contract end + 30 days
  created_at    timestamptz not null default now(),
  primary key (user_id, session_id)
);

-- ------------------------------------------------------------- shop (later)
create table public.products (
  id          bigint generated always as identity primary key,
  kind        text not null check (kind in ('gear', 'supplement')),
  name        text not null,
  description text not null default '',
  price_krw   integer,
  affiliate_url text,                          -- phase 1: affiliate link, no stock
  image_path  text,
  active      boolean not null default true,
  created_at  timestamptz not null default now()
);

-- ---------------------------------------------------------------------- RLS
alter table public.trainers            enable row level security;
alter table public.trainer_photos      enable row level security;
alter table public.trainer_plans       enable row level security;
alter table public.contracts           enable row level security;
alter table public.reviews             enable row level security;
alter table public.schedule_proposals  enable row level security;
alter table public.session_videos      enable row level security;
alter table public.products            enable row level security;

-- trainers: anyone signed in sees active ones; only the owner edits
create policy "active trainers visible" on public.trainers
  for select to authenticated using (status = 'active' or user_id = (select auth.uid()));
create policy "own trainer row" on public.trainers
  for insert to authenticated with check (user_id = (select auth.uid()));
create policy "own trainer row update" on public.trainers
  for update to authenticated using (user_id = (select auth.uid()))
  with check (user_id = (select auth.uid()) and status <> 'active' or user_id = (select auth.uid()));
  -- (activation from 'pending' is done by an admin/service role, not the app)

create policy "photos visible" on public.trainer_photos
  for select to authenticated using (true);
create policy "own photos" on public.trainer_photos
  for all to authenticated using (trainer_id = (select auth.uid())) with check (trainer_id = (select auth.uid()));

create policy "plans visible" on public.trainer_plans
  for select to authenticated using (true);
create policy "own plans" on public.trainer_plans
  for all to authenticated using (trainer_id = (select auth.uid())) with check (trainer_id = (select auth.uid()));

-- contracts: both parties read; the customer creates; status moves server-side
create policy "contract parties read" on public.contracts
  for select to authenticated
  using (customer_id = (select auth.uid()) or trainer_id = (select auth.uid()));
create policy "customer starts contract" on public.contracts
  for insert to authenticated with check (customer_id = (select auth.uid()) and status = 'pending_payment');

-- reviews: the customer only. A trainer never sees them (score view is enough).
create policy "own reviews" on public.reviews
  for all to authenticated using (customer_id = (select auth.uid())) with check (customer_id = (select auth.uid()));

-- proposals: trainer writes while contracted; customer reads and decides
create policy "proposal parties read" on public.schedule_proposals
  for select to authenticated
  using (customer_id = (select auth.uid()) or trainer_id = (select auth.uid()));
create policy "trainer proposes" on public.schedule_proposals
  for insert to authenticated
  with check (trainer_id = (select auth.uid()) and public.is_contracted(trainer_id, customer_id));
create policy "customer decides" on public.schedule_proposals
  for update to authenticated
  using (customer_id = (select auth.uid()) or trainer_id = (select auth.uid()))
  with check (customer_id = (select auth.uid()) or (trainer_id = (select auth.uid()) and status = 'withdrawn'));

-- videos: owner, plus a contracted trainer
create policy "own videos" on public.session_videos
  for all to authenticated using (user_id = (select auth.uid())) with check (user_id = (select auth.uid()));
create policy "trainer views contracted videos" on public.session_videos
  for select to authenticated using (public.is_contracted((select auth.uid()), user_id));

create policy "products visible" on public.products
  for select to authenticated using (active);

-- a contracted trainer may READ the customer's schedule and logs (never write)
create policy "trainer reads contracted schedule" on public.schedules
  for select to authenticated using (public.is_contracted((select auth.uid()), user_id));
create policy "trainer reads contracted logs" on public.performance_logs
  for select to authenticated using (public.is_contracted((select auth.uid()), user_id));
create policy "trainer reads contracted sessions" on public.workout_sessions
  for select to authenticated using (public.is_contracted((select auth.uid()), user_id));

grant select on public.trainer_scores to authenticated;
