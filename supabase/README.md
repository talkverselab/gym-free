# Supabase — gym-free

- Project: `gym-free` · ref `fxblyawzjtchsdzujawp` · region ap-northeast-2 (Seoul)
- Org: talkverselab (별도 프로젝트 — Talkverse DB와 로그인 풀을 공유하지 않도록 분리)
- URL: https://fxblyawzjtchsdzujawp.supabase.co
- 앱의 publishable key는 `lib/services/auth_service.dart`. 클라이언트 탑재용이며 데이터 보호는 RLS가 한다.

## 테이블 (전부 RLS: 본인 행만 읽기/쓰기)

| 테이블 | 내용 | 키 |
|---|---|---|
| profiles | 프로필(신체·목표·레벨 입력값) | user_id |
| schedules | 현재 적용 중인 스케줄 | user_id |
| schedule_changes | 스케줄 변경 이력 (reason: created / rebuilt / ...) | id |
| performance_logs | 날짜별 실제 수행 내역 | (user_id, date_key) |
| workout_sessions | 카메라 트래킹 세션 | (user_id, id) |
| exercise_prefs | 운동 선호도 점수 — 바꿔 뺀 운동 −1, 고른 운동 +1. 추천 순서에 반영 | user_id |
| user_totals (view) | 누적 집계 — 원본에서 계산하므로 어긋날 수 없음 | — |

## 동기화 규칙 (`lib/services/sync_service.dart`)

- 로컬 저장 시마다 Supabase에도 푸시. 실패해도 로컬 저장은 유지(오프라인 동작).
- 앱 시작·로그인 직후 풀. **개발 중에는 Supabase가 기준**이라 원격 데이터가 로컬을 덮는다.
  예외: 원격이 비어 있는 첫 로그인은 로컬 데이터를 위로 올린다(유실 방지).
- 추후 실사용자가 생기면 덮어쓰기 대신 병합으로 바꿀 것.

## 테스트 계정

- ID `admin` / PW `123456` → 내부 이메일 `admin@gymfree.invalid`
  (`.invalid`는 RFC 2606 예약 도메인이라 실제 메일이 발송될 수 없다)
- 일반 사용자 권한(`authenticated`)이며 관리자 권한은 없다. 약한 비밀번호이므로
  실데이터가 쌓이기 전에 바꿀 것.
