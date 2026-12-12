# Gym Free 리뷰 안내 (2026-12-12)

맨몸·소도구·헬스기구 운동을 가르치고 계획을 짜 주는 Flutter 앱(Android·iOS). 카메라로 관절만 읽어 횟수를 세거나, 폰을 주머니에 넣고 가속도계로 센다. 다크 + 네온 라임(#C6FF4A), 한국어/영어.

## 주소
| 무엇 | 주소 |
|---|---|
| 앱 소스 | https://github.com/talkverselab/gym-free |
| 화면 그림(390×844, 전 화면) | https://github.com/talkverselab/gym-free/tree/main/docs/review/screens |
| 앱 서버(API, Cloudflare Worker + D1) | https://gymfree-api.talkverse-lab.workers.dev — 소스 `cloudflare/src/` |
| 운동 그림 목록 | https://github.com/talkverselab/gym-free-releases/releases/download/latest/anim-manifest.json |
| 운동 애니메이션 | `https://github.com/talkverselab/gym-free-releases/releases/download/latest/anim-<id>.webp` (예: `anim-squat.webp`) |
| 운동 썸네일(앱에 들어가는 그림) | https://github.com/talkverselab/gym-free/tree/main/assets/exercises |
| 설계 문서 | `CLAUDE.md`(전체 구조) · `docs/uxui/03-base-ux.md`(화면 뼈대) · `docs/paid-trainer-marketplace.md` |

## 화면 그림 읽는 법
- 파일 이름 앞 숫자가 흐름 순서: 00~09 오늘·운동·나·온보딩·브리핑 / 10~12 세션 편집·종목 교체·직접 기록 / 20~29 계획(스케줄·설정 위저드·수행 기록·무게 선택) / 30~37 운동 목록·검색·상세 / 40~47 운동 세션·검토·다시 보기 / 50~52 기록 / 60~68 프로필·로그인·업데이트·주머니 세기 시험 / 70~78 트레이너.
- `_2`, `_3` 은 같은 화면을 아래로 내린 그림. `_en` 은 영어.
- 테스트 환경에서 찍은 그림이다: 글꼴은 AppleGothic 대체(실기기와 다름), 카메라 화면은 미리보기가 없고, 서버 화면(트레이너·로그인)은 가짜 응답이다. 만드는 법: `flutter test test/screens_review_test.dart --update-goldens` → `test/goldens/`(gitignore) 를 `docs/review/screens/` 로 복사.
- 운동 종목(204개)은 화면으로 다 찍지 않았다 — 위 운동 그림 주소로 본다.

## 봐 주었으면 하는 것
1. **첫 사용 흐름**: 온보딩 → 오늘 → 브리핑 → 세션. 처음 쓰는 사람이 막히는 곳, 한 화면에 할 일이 둘 이상인 곳.
2. **정보 구조**: 탭 3개(오늘·운동·나)와 눌러 들어가는 화면(계획·기록·프로필·트레이너)의 배치가 맞는지, 찾기 어려운 기능.
3. **글·용어**: 어색하거나 뜻이 흐린 한국어/영어 문구, 화면마다 다른 용어.
4. **시각**: 글자 잘림·넘침, 대비, 간격, 다크 테마에서 안 보이는 요소. 갤럭시·아이폰 공용 UI 규칙(`lib/core/adaptive.dart`).
5. **운동 그림**: 자세가 종목과 맞는지, 빨간색이 자극 부위(`tools/art/motions.py` 의 `muscles`)와 맞는지, 인물 크기·기구 모양이 프레임 사이에 흔들리는지.
6. **서버·개인정보**: `cloudflare/src/` 의 인증·권한, 트레이너 후기 본문을 트레이너 본인에게 내려주지 않는 규칙, 영상은 저장하지 않고 관절 좌표만 저장한다는 약속과 코드가 맞는지.

## 알고 있는 것(다시 적지 않아도 됨)
- 결제·회원가입·트레이너 등급·스케줄 제안은 아직 없다(계정은 개발용 자동 로그인).
- 실제 폰에서의 주머니 세기 정확도는 미측정.
- `21_schedule_BROKEN_layout.png`: 계획이 있을 때 계획 화면 본문이 비어 찍혔다 — `lib/screens/schedule_screen.dart:312` 의 `Row(stretch)` 가 ListView 안에서 높이 무한대 오류. 실기기 확인·수정 예정. 이 때문에 「오늘 바꾸기」·「휴식·대체운동」 시트는 못 찍었다.
- 못 찍은 것: 세션에서 실제로 세는 중·휴식 타이머·완료 화면(관절·센서 입력 없음), 세션 종료 확인 창.
- 일부 종목 애니메이션은 광학 흐름 보간이라 겹쳐 보인다 — 원화를 새로 받는 중.

## 답 형식
화면 파일 이름(또는 파일 경로:줄) + 문제 + 심각도(높음/중간/낮음) + 고칠 방향 한 줄.
