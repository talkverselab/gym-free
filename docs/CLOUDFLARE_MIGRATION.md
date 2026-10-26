# Gym Free — Supabase → Cloudflare 이관 (2026-10-26)

## 0. 결과 (2026-10-26 이관 끝)
- **사용자 결정**: 앱 본체의 Supabase 프로젝트 `gym-free`(`fxblyawzjtchsdzujawp`, 일시 중지·조직 제한으로 재개 불가)는 되살리지 않고 새로 시작. 서버 쪽 옛 기록(특히 `schedule_changes` 이력)은 버림.
- **D1 `gymfree-db`**(`c0e4fb51-7873-4e5c-ad26-cc810a7c2021`): 리뷰 표 `gymfree_review`(talkverse-uk 세션) + 앱 표 `cloudflare/schema_0002_app.sql`(users·tokens·login_fail·profiles·schedules·exercise_prefs·schedule_changes·performance_logs·workout_sessions). 개발 계정 1명(비밀번호는 PBKDF2 해시만 저장).
- **Worker `gymfree-api`** `https://gymfree-api.talkverse-lab.workers.dev` — `cloudflare/src/index.js`, 배포 `cd cloudflare && npx wrangler deploy`. 경로: `POST /auth/login`, `POST /me/logout`, `GET /me/all`, `PUT /me/profile|prefs|schedule`, `DELETE /me/schedule`, `PUT|DELETE /me/logs/:dateKey`, `PUT /me/sessions/:id`. 실서버에서 로그인·틀린 비밀번호 401·토큰 없음 401·쓰기·읽기·삭제·로그아웃 확인.
- **앱**: `supabase_flutter` 제거, `services/api_client.dart`(dart:io), `auth_service.dart`(토큰을 shared_preferences 에 보관), `sync_service.dart`(같은 push/pull, 401 이면 토큰 버림), `trainer_service.dart` 는 "준비 중" 스텁(마켓플레이스는 원래 미적용 — 옛 Supabase 코드는 `3f29d2e`). 새 서버가 비어 있으면 앱이 첫 실행 때 폰의 기록을 올린다(`Storage._seedRemoteFromLocal`, 기존 로직) → 폰 기록은 그대로 이어짐.
- `supabase/` 폴더는 지움(`16d93cd`, 원본은 git `3f29d2e`). Supabase 프로젝트 `gym-free` 는 **2026-10-26 사용자가 삭제**.

## (이하 이관 전 조사·설계 기록)

지침: `~/cloudflare-migration/GUIDE.md`. 이 문서는 조사·설계까지다. D1 생성·적재·Worker 배포·앱 코드 교체는 아직 안 했다.

## 1. 조사 — Gym Free 가 쓰는 Supabase

Supabase 프로젝트가 **두 개**다. 앱 본체는 공용 프로젝트가 아니다.

| 쓰는 곳 | 프로젝트 | 현재 상태(10-26 확인) |
|---|---|---|
| 앱 본체(로그인·기록 동기화·트레이너) | `fxblyawzjtchsdzujawp`(이름 `gym-free`, 서울) — `lib/services/auth_service.dart` | **도메인이 DNS 에서 안 풀린다**(curl 응답 없음, `dig` 빈 값) — 일시 중지 또는 삭제로 보임. 대시보드 확인 필요 |
| 원화 리뷰 페이지(`talkverse.uk/gym-free-review`, 배포 전) | 공용 `jqtwqzxozfryjlzulxzl` — `gymfree_review` 표 | REST 402(공용 프로젝트 용량 제한) |

### 1-1. 앱 본체(`fxbly…`) 표 — `supabase/migrations/20260911_*.sql`
모두 `user_id uuid → auth.users`, RLS "own rows"(본인 행만), `data jsonb` 에 앱의 로컬 JSON 모델을 그대로 담는다. 행 수는 조회 불가(프로젝트 접속 안 됨) — 실제 사용자는 개발용 자동 로그인 계정 하나뿐이라 많아야 수백 행으로 추정.

| 표 | 키 | 앱 사용(`lib/services/sync_service.dart`) |
|---|---|---|
| `profiles` | user_id | upsert · select |
| `schedules` | user_id | upsert · delete · select |
| `schedule_changes` | id(identity) | insert(스케줄 바뀔 때마다 이력) |
| `exercise_prefs` | user_id | upsert · select |
| `performance_logs` | (user_id, date_key) | upsert · delete · select |
| `workout_sessions` | (user_id, id), session_at | upsert · select |

### 1-2. 트레이너 마켓플레이스(유료판 1단계) — `20260913_trainer_marketplace.sql`, `20260914_trainer_storage.sql`
**한 번도 적용 안 됨**(CLAUDE.md·`trainer_service.dart` 주석) — 화면은 「준비 중」. 옮길 데이터 없음, 설계만 옮긴다.
- 표 8: `trainers`·`trainer_photos`·`trainer_plans`·`contracts`·`reviews`·`schedule_proposals`·`session_videos`·`products`, 뷰 `trainer_scores`
- 함수·트리거: `is_contracted()`(RLS 보조), `hide_after_two_down()` 트리거(투썸다운 2회면 숨김), `recompute_trainer_tiers()`(등급 재계산)
- 저장소 버킷 `trainer-photos`(공개 읽기, 본인 폴더만 쓰기, 8MB, jpeg/png/webp)

### 1-3. Auth
- Supabase Auth **이메일+비밀번호만**(소셜·매직링크·딥링크 없음). 사용자가 `admin` 같은 ID 를 치면 `admin@gymfree.invalid` 로 바꿔 쓴다.
- **개발용 자동 로그인**(`devAutoLogin = true`): 앱이 켜질 때 고정 계정 하나로 스스로 로그인 → 실제 회원은 사실상 이 계정 1명(정확한 수는 대시보드 Authentication 에서 확인 필요).
- 비밀번호 재설정·메일 발송 없음.

### 1-4. 리뷰 페이지(공용 프로젝트) — `supabase/migrations/20261010_gymfree_review.sql`
- `gymfree_review`: 추가·읽기만(anon), 행 = 시험 1건(`zz_test`) + 사용자 리뷰(있다면). 페이지는 `~/talkverse-uk/public/gym-free-review/index.html` 의 `SB`·`ANON` 상수로 직접 REST 호출.
- 페이지가 아직 배포 전이라 실제 리뷰는 거의 없을 것.

### 1-5. Supabase 를 안 쓰는 것(이관 대상 아님)
원화·애니메이션 파일은 GitHub 릴리스(`gym-free-releases` `latest`)와 저장소 `art/` — Supabase 와 무관.

## 2. 설계

### 2-1. 이름
- DB **`gymfree-db`**(D1), 파일 **`gymfree-files`**(R2, 트레이너 사진 — 마켓플레이스를 켤 때 만든다), API **Worker `gymfree-api`**(주소 `gymfree-api.<계정>.workers.dev`, 나중에 `api.gym-free…` 커스텀 도메인은 사용자가 붙임).
- 리뷰 표는 같은 `gymfree-db` 에 넣는다(한 앱 한 DB).

### 2-2. D1 스키마(`supabase/` 옆에 `cloudflare/schema.sql` 로 둘 예정)
Postgres → SQLite: `uuid`→TEXT, `jsonb`→TEXT(JSON 문자열), `timestamptz`→TEXT(ISO 8601, UTC), identity→`INTEGER PRIMARY KEY AUTOINCREMENT`.
```sql
create table users (
  id text primary key,                 -- 기존 Supabase auth uid 를 그대로 옮겨 기록 연결 유지
  login text not null unique,          -- 'admin' 또는 이메일
  pw_hash text not null,               -- PBKDF2-SHA256(WebCrypto) + salt, 'pbkdf2$iter$salt$hash'
  created_at text not null default (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);
create table tokens (                  -- 로그인 토큰(무작위 32바이트의 SHA-256 만 저장)
  hash text primary key, user_id text not null references users(id) on delete cascade,
  created_at text not null, last_used text
);
create table profiles       (user_id text primary key, data text not null, updated_at text not null);
create table schedules      (user_id text primary key, data text not null, updated_at text not null);
create table exercise_prefs (user_id text primary key, data text not null, updated_at text not null);
create table schedule_changes (
  id integer primary key autoincrement, user_id text not null, reason text not null,
  data text not null, changed_at text not null);
create index schedule_changes_user_idx on schedule_changes(user_id, changed_at desc);
create table performance_logs (
  user_id text not null, date_key text not null, data text not null, updated_at text not null,
  primary key (user_id, date_key));
create table workout_sessions (
  user_id text not null, id text not null, session_at text not null, data text not null,
  updated_at text not null, primary key (user_id, id));
create index workout_sessions_user_idx on workout_sessions(user_id, session_at desc);
create table gymfree_review (
  id integer primary key autoincrement, exercise text not null,
  kind text not null default 'plates' check (kind in ('plates','clip')),
  status text not null check (status in ('ok','fix')),
  note text, reviewer text, payload text, created_at text not null);
create index gymfree_review_ex_idx on gymfree_review(exercise, created_at desc);
```
트레이너 표 8개는 마켓플레이스를 켤 때 같은 규칙으로 옮긴다(지금은 만들지 않음). 트리거 `hide_after_two_down` → 리뷰 쓰기 API 안에서 같은 배치로 처리, `recompute_trainer_tiers` → Worker cron(Triggers), `trainer_scores` 뷰 → 조회 SQL, RLS·`is_contracted` → Worker 권한 검사.

### 2-3. Worker API(앱 `sync_service`·`auth_service` 호출과 1:1)
| 경로 | 대신하는 것 | 권한 |
|---|---|---|
| `POST /auth/login` {login, password} → {token, user_id} | `signInWithPassword` | 없음(실패 횟수 제한 — IP별 KV 또는 D1 카운터) |
| `POST /auth/logout` | `signOut` | 토큰 |
| `GET /me/all` → {profile, schedule, prefs, logs[], sessions[]} | `fetchAll()`(pull 5회) 를 한 번에 | 토큰 |
| `PUT /me/profile` · `PUT /me/schedule`(+이력 1행, 한 `batch`) · `DELETE /me/schedule` · `PUT /me/prefs` | upsert/delete | 토큰 |
| `PUT /me/logs/:dateKey` · `DELETE /me/logs/:dateKey` · `PUT /me/sessions/:id` | upsert/delete | 토큰 |
| `GET /review` · `POST /review` | 리뷰 페이지 REST | 공개(길이 제한은 SQL 과 같게: exercise ≤60, note ≤2000, reviewer ≤60), CORS 는 `talkverse.uk` 만 |
- 모든 `/me/*` 는 `Authorization: Bearer <token>` → `tokens` 에서 user_id 를 얻어 그 user_id 로만 읽고 쓴다(= RLS "own rows").
- `updated_at` 은 Worker 가 넣는다. 응답 실패 시 앱은 지금처럼 큐에 남긴다(`Storage` 의 대기열 그대로).

### 2-4. 앱 코드 변경 범위
- `pubspec.yaml` 에서 `supabase_flutter` 제거 → `http` 로 `services/api_client.dart` 하나(기본 주소·토큰 저장은 `shared_preferences`).
- `auth_service.dart`(로그인·로그아웃·`signedIn`·`devAutoLogin`), `sync_service.dart`(push/pull 을 위 경로로), `trainer_service.dart`(마켓플레이스 켜기 전까지는 "준비 중" 고정 스텁으로 두고 Supabase 의존만 제거).
- 테스트: `sync_service`·`auth_service` 를 가짜 HTTP 클라이언트로 시험. 리뷰 페이지는 `SB`·`ANON` 을 Worker 주소로 바꾸는 한 곳.

### 2-5. 순서(지침 5번: 로그인 쓰는 앱은 맨 마지막)
1. **리뷰 표 먼저**(로그인 무관) — **talkverse-uk 세션이 맡음(10-26 합의)**: 그쪽이 `gymfree-db` 를 만들고 `gymfree_review` 만 넣은 뒤, talkverse-uk Worker 의 같은 도메인 경로 `/api/gymfree-review`(GET 읽기·POST 저장, 본문·응답 필드는 지금과 같음)로 페이지를 바꾼다. 위 2-3 의 `/review` 경로 대신 이것을 쓴다. 생성기 `build_review_page.py` 는 data.json·img/ 만 쓰므로 바꿀 것 없음. 나머지 앱 표는 나중에 이쪽이 같은 DB 에 추가.
   - ✅ **완료(10-26, talkverse-uk 세션 보고)**: D1 `gymfree-db` database_id `c0e4fb51-7873-4e5c-ad26-cc810a7c2021`(APAC), 표 `gymfree_review` + `gymfree_review_ex_idx`(스키마 M4 `~/talkverse-uk/migrations/gymfree-db_0001_gymfree_review.sql`), talkverse.uk Worker 바인딩 `GYMFREE_DB`, 페이지 `/gym-free-review/` → `/api/gymfree-review` 배포·실동작 확인. 앱 표를 추가할 때는 이 DB 에 `wrangler d1 execute gymfree-db --remote --file …`.
2. **앱 본체는 로그인 방식이 정해진 뒤**: 위 설계는 "ID+비밀번호를 Worker 가 직접 검사"안. 데이터 이관은 `fxbly…` 에 다시 접속돼야 가능.
3. 트레이너 마켓플레이스는 유료판을 켤 때(데이터 없음).

## 3. 확인 필요(사용자·한자 세션)
1. **`fxblyawzjtchsdzujawp` 프로젝트 상태** — DNS 가 안 풀린다. 일시 중지면 대시보드에서 재개해야 기록을 내보낼 수 있다. 삭제됐다면 서버 쪽 기록은 없고 폰 안의 로컬 기록만 남는다(앱은 로컬 우선이라 동작엔 지장 없음 — 단 켜질 때 `Storage.syncDown()` 이 실패해 조용히 넘어감).
2. **로그인 방식**: 회원은 사실상 개발 계정 1명, 이메일+비밀번호(가짜 도메인 ID)만, 소셜·딥링크 없음. 제안 = 위 2-3 의 Worker 자체 로그인(PBKDF2+토큰). 다른 공용 로그인을 쓸지 결정.
3. 요금제 결정 전이라 D1·Worker 는 아직 만들지 않았다(무료 한도로 충분한 규모 — 사용자 1명, 행 수백).
4. 공용 Supabase 의 `gymfree_review` 시험 행 삭제는 지금은 402 라 보류 — 이관 확인 뒤 사용자가 표째 삭제.
