-- D1 gymfree-db — 트레이너 플랫폼(소개·가입·후기), 2026-11-10.
-- 설계 docs/paid-trainer-marketplace.md, 옛 Supabase 원본 git 3f29d2e:supabase/migrations/20260913_trainer_marketplace.sql.
-- RLS 가 하던 일(본인 행만 쓰기, active 만 공개, 트레이너는 후기 본문 못 봄)은 Worker(src/trainers.js)가 한다.
CREATE TABLE IF NOT EXISTS trainers (
  user_id        TEXT PRIMARY KEY REFERENCES users(id) ON DELETE CASCADE,
  display_name   TEXT NOT NULL,
  bio            TEXT NOT NULL DEFAULT '',
  specialties    TEXT NOT NULL DEFAULT '[]',   -- JSON 배열(태그 id)
  certs          TEXT NOT NULL DEFAULT '[]',   -- JSON [{name, issuer, verified}] — verified 는 관리자만
  status         TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending','active','hidden')),
  tier           TEXT NOT NULL DEFAULT 'basic'  CHECK (tier IN ('basic','reputable','master')),
  commission_pct REAL NOT NULL DEFAULT 15,
  created_at     TEXT NOT NULL,
  updated_at     TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS trainer_photos (
  id           INTEGER PRIMARY KEY AUTOINCREMENT,
  trainer_id   TEXT NOT NULL REFERENCES trainers(user_id) ON DELETE CASCADE,
  storage_path TEXT NOT NULL,                  -- R2 키: trainer-photos/<user_id>/<랜덤>.jpg
  position     INTEGER NOT NULL DEFAULT 0,
  created_at   TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS trainer_photos_idx ON trainer_photos (trainer_id, position, id);
CREATE TABLE IF NOT EXISTS trainer_plans (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  trainer_id  TEXT NOT NULL REFERENCES trainers(user_id) ON DELETE CASCADE,
  title       TEXT NOT NULL,
  description TEXT NOT NULL DEFAULT '',
  price_krw   INTEGER NOT NULL DEFAULT 0 CHECK (price_krw >= 0),
  weeks       INTEGER NOT NULL DEFAULT 4 CHECK (weeks > 0),
  sessions    INTEGER,
  active      INTEGER NOT NULL DEFAULT 1,
  created_at  TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS trainer_plans_idx ON trainer_plans (trainer_id, price_krw);
-- 결제 연동 전: 고객이 신청(requested) → 트레이너가 수락(active) → 끝(ended). 가격·수수료는 신청 시점 값을 복사해 둔다.
CREATE TABLE IF NOT EXISTS contracts (
  id             INTEGER PRIMARY KEY AUTOINCREMENT,
  customer_id    TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  trainer_id     TEXT NOT NULL REFERENCES trainers(user_id) ON DELETE CASCADE,
  plan_id        INTEGER,
  plan_title     TEXT NOT NULL DEFAULT '',
  price_krw      INTEGER NOT NULL DEFAULT 0,
  commission_pct REAL NOT NULL DEFAULT 15,
  status         TEXT NOT NULL DEFAULT 'requested'
                 CHECK (status IN ('requested','active','ended','declined','cancelled')),
  created_at     TEXT NOT NULL,
  updated_at     TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS contracts_trainer_idx  ON contracts (trainer_id, status, created_at DESC);
CREATE INDEX IF NOT EXISTS contracts_customer_idx ON contracts (customer_id, trainer_id, created_at DESC);
-- 엄지 4단계: 2 = 투썸 업(10점), 1 = 원썸 업(7.5), -1 = 원썸 다운(2.5), -2 = 투썸 다운(점수 제외, 5개↑ 목록 숨김).
-- 고객 한 명이 트레이너 한 명에게 한 건(고쳐 쓰기).
CREATE TABLE IF NOT EXISTS reviews (
  id          INTEGER PRIMARY KEY AUTOINCREMENT,
  trainer_id  TEXT NOT NULL REFERENCES trainers(user_id) ON DELETE CASCADE,
  customer_id TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  thumb       INTEGER NOT NULL CHECK (thumb IN (2, 1, -1, -2)),
  body        TEXT NOT NULL DEFAULT '',
  created_at  TEXT NOT NULL,
  updated_at  TEXT NOT NULL,
  UNIQUE (trainer_id, customer_id)
);
CREATE INDEX IF NOT EXISTS reviews_trainer_idx ON reviews (trainer_id, updated_at DESC);
