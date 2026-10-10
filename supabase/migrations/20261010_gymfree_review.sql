-- Gym Free 원화 리뷰(talkverse.uk/gym-free-review) — hanja_review 와 같은 방식: 추가·읽기만, 고치기·지우기 없음(이력은 행으로 쌓임)
-- 2026-10-10 Supabase 에 적용됨(MCP apply_migration). 페이지 데이터는 tools/art/build_review_page.py.
create table if not exists public.gymfree_review (
  id bigserial primary key,
  exercise text not null,
  kind text not null default 'plates' check (kind in ('plates','clip')),
  status text not null check (status in ('ok','fix')),
  note text,
  reviewer text,
  payload jsonb,
  created_at timestamptz not null default now()
);
create index if not exists gymfree_review_ex_idx on public.gymfree_review (exercise, created_at desc);
alter table public.gymfree_review enable row level security;
create policy gymfree_review_read on public.gymfree_review for select to anon, authenticated using (true);
create policy gymfree_review_insert on public.gymfree_review for insert to anon, authenticated
  with check (char_length(exercise) <= 60 and char_length(coalesce(note,'')) <= 2000 and char_length(coalesce(reviewer,'')) <= 60);
grant select, insert on public.gymfree_review to anon, authenticated;
grant usage on sequence public.gymfree_review_id_seq to anon, authenticated;
