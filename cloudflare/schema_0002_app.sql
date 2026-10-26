-- D1 gymfree-db — Gym Free 앱 본체(로그인·기록 동기화). Supabase 프로젝트 gym-free(fxblyawzjtchsdzujawp)
-- 의 supabase/migrations/20260911_*.sql 을 옮긴 것(2026-10-26). 0001(gymfree_review)은 talkverse-uk 쪽 파일.
-- jsonb → TEXT(JSON), timestamptz → TEXT(ISO 8601 UTC). RLS "own rows" 는 Worker(src/index.js)가 토큰의 user_id 로만 읽고 쓴다.
CREATE TABLE IF NOT EXISTS users (
  id         TEXT PRIMARY KEY,
  login      TEXT NOT NULL UNIQUE,
  pw_hash    TEXT NOT NULL,              -- pbkdf2$<iter>$<salt b64>$<hash b64>
  created_at TEXT NOT NULL DEFAULT (strftime('%Y-%m-%dT%H:%M:%fZ','now'))
);
CREATE TABLE IF NOT EXISTS tokens (
  hash       TEXT PRIMARY KEY,           -- SHA-256(토큰) hex — 토큰 자체는 저장하지 않음
  user_id    TEXT NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  created_at TEXT NOT NULL,
  last_used  TEXT
);
CREATE INDEX IF NOT EXISTS tokens_user_idx ON tokens (user_id);
CREATE TABLE IF NOT EXISTS login_fail (
  login TEXT NOT NULL, at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS login_fail_idx ON login_fail (login, at);
CREATE TABLE IF NOT EXISTS profiles       (user_id TEXT PRIMARY KEY, data TEXT NOT NULL, updated_at TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS schedules      (user_id TEXT PRIMARY KEY, data TEXT NOT NULL, updated_at TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS exercise_prefs (user_id TEXT PRIMARY KEY, data TEXT NOT NULL, updated_at TEXT NOT NULL);
CREATE TABLE IF NOT EXISTS schedule_changes (
  id INTEGER PRIMARY KEY AUTOINCREMENT, user_id TEXT NOT NULL, reason TEXT NOT NULL,
  data TEXT NOT NULL, changed_at TEXT NOT NULL
);
CREATE INDEX IF NOT EXISTS schedule_changes_user_idx ON schedule_changes (user_id, changed_at DESC);
CREATE TABLE IF NOT EXISTS performance_logs (
  user_id TEXT NOT NULL, date_key TEXT NOT NULL, data TEXT NOT NULL, updated_at TEXT NOT NULL,
  PRIMARY KEY (user_id, date_key)
);
CREATE TABLE IF NOT EXISTS workout_sessions (
  user_id TEXT NOT NULL, id TEXT NOT NULL, session_at TEXT NOT NULL, data TEXT NOT NULL,
  updated_at TEXT NOT NULL, PRIMARY KEY (user_id, id)
);
CREATE INDEX IF NOT EXISTS workout_sessions_user_idx ON workout_sessions (user_id, session_at DESC);
