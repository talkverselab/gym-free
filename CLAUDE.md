# Gym Free — 프로젝트 컨텍스트

맨몸운동 코치 Flutter 앱. 이 방(세션)은 **gym-free 앱 개발 전용**입니다.
웹 랜딩/가이드(talkverse.uk/gym-free)는 별도 저장소(`talkverse-site`)에서 관리하므로 이 방에서 건드리지 않습니다.

## 무엇을 만드는 앱인가
- 맨몸·소도구(밴드·덤벨·매트·철봉) 운동을 가르치고, 몸에 맞는 계획을 짜주는 앱.
- 운동 수행을 **카메라로 촬영하되 영상은 저장하지 않음** — ML Kit BlazePose로 33개 관절 좌표만 추출해 초저용량(15fps 양자화+gzip, 약 2~4MB/시간)으로 기록. 색·얼굴 없음, 몸의 움직임만.
- 관절 각도로 **횟수 자동 카운팅**, 움직임 정지로 **휴식 자동 감지·타이머**.
- **주머니 모드**: 운동마다 카메라/주머니를 고른다. 주머니를 고르면 카메라를 끄고
  가속도계(`logic/motion_rep_counter.dart`, 중력축 투영 → 내려감→올라감 한 사이클 = 1회)로 세며
  진동으로 알린다(1회=짧게, 세트 완료=길게 2번, 운동 완료=3번). 화면은 잠기고 길게 눌러 해제.
- 기록 데이터로 **다음 운동계획을 자동 조정**(규칙 기반, 추후 AI/트레이너로 교체 가능한 구조).
- **유료 버전 = 트레이너 마켓플레이스**(`docs/paid-trainer-marketplace.md`, 스키마 원본은 git `3f29d2e:supabase/migrations/20260913_trainer_marketplace.sql` — 서버에 만든 적 없음):
  트레이너–고객 온라인 연결에 수수료, 가격은 트레이너가 정함, 엄지 4단계(투썸다운은 점수 제외·5개↑ 목록 숨김)→10점,
  등급 기본/좋은 평판/마스터, 트레이너는 리뷰 못 봄, 계약 중 고객 스케줄 읽기 + 제안만(컨펌은 고객),
  유료는 세션 풀 영상 촬영 + AI 횟수·고객 수정 횟수 병기. 쇼핑몰(기구·영양제)은 2차.
  - **1단계 앱 구현 완료(2026-09-14)**: 하단 5번째 탭 「트레이너」(`screens/trainers_screen.dart` ·
    `trainer_detail_screen.dart`)와 프로필·설정의 「트레이너로 활동하기」(`trainer_profile_screen.dart`),
    공용 조각 `trainer_common.dart`, 모델 `models/trainer.dart`, 질의 `services/trainer_service.dart`,
    테스트 `test/trainer_test.dart`. 사진은 `image_picker` → `trainer-photos/<user_id>/`(예정: R2).
    **2026-11-10 서버를 켰다(빌드 86)** — Worker `cloudflare/src/trainers.js`(`/trainers`, `/trainers/:id`, `/trainers/:id/contracts|review`,
    `/me/trainer`, `/me/trainer/photos|plans|score|contracts`, 공개 `GET /trainer-photos/<uid>/<파일>`), D1 표 `cloudflare/schema_0003_trainers.sql`
    (trainers·trainer_photos·trainer_plans·contracts·reviews), 사진 R2 `gymfree-files`. 진입점은 프로필·설정(탭 아님, 2026-11-10 기초 UX).
    **후기란**: 트레이너 상세 맨 아래. 쓰기는 「신청 → 트레이너 수락」된 고객만(결제 연동 전의 임시 관문), 고객당 1건, 엄지 4단계 + 본문.
    다른 고객에게는 아이디 앞 두 글자만, **트레이너 본인 계정에는 본문을 서버가 내려주지 않는다**. 투썸다운 5개↑면 목록에서 빠짐(조회 때 계산).
    **승인은 `tools/trainer_admin.sh list|approve|hide|pending <user_id>|requests`**(앱에 관리자 화면 없음, 신규 등록은 `pending`).
    아직 없는 것: 결제(PG), 회원가입(계정은 개발용 자동 로그인 1개뿐 → 실제 후기 흐름은 계정이 둘 이상 생겨야 돈다), 등급 배치, 스케줄 제안, 영상.
    자세한 구현 상태는 문서 11절.

## 기술 스택
- **Flutter** (Android 우선, 개발 PC가 Windows라 iOS 빌드 불가), 패키지명 `com.gymfree.gymfree`
- `google_mlkit_pose_detection`(온디바이스 BlazePose), `camera`, `shared_preferences`, `path_provider`, `intl`
- **로컬 우선** — SharedPreferences + JSON/gzip 파일. 로그인하면 서버에 동기화:
  **Worker `gymfree-api` + D1 `gymfree-db`**(`cloudflare/`, 2026-10-26 Supabase 에서 이관 — `docs/CLOUDFLARE_MIGRATION.md`). Supabase 는 더 쓰지 않는다.
  Worker 배포 `cd cloudflare && npx wrangler deploy`, 표 변경 `npx wrangler d1 execute gymfree-db --remote --file …`.
- 디자인: 다크 + 네온 라임(#C6FF4A). 한국어/영어 커스텀 i18n(`lib/core/strings.dart`의 `S` 클래스).

## 코드 구조 (`lib/`)
- **화면 뼈대(2026-11-22 전면 개편, 빌드 89)**: 탭 3개 오늘·운동·나 — `screens/shell.dart`(MainShell), `today_screen.dart`, `briefing_screen.dart`(운동 시작 전, 카메라/주머니 선택),
  `guide_screen.dart`(운동), `me_screen.dart`. 계획(`schedule_screen.dart`)·전체 기록·프로필은 눌러서 들어가는 화면. 자세한 것은 `docs/uxui/03-base-ux.md` 11절.
  화면 그림 확인: `flutter test test/ux_shell_test.dart --update-goldens` → `test/goldens/`.
- `core/` — theme.dart(디자인 토큰), strings.dart(ko/en)
- `models/` — models.dart(프로필·운동·계획·세션 기록)
- `data/` — exercise_catalog.dart(운동 카탈로그), storage.dart(로컬 저장)
- `logic/` — rep_counter.dart(관절각 상태머신), rest_detector.dart(움직임 에너지), pose_recorder.dart(양자화+gzip), plan_generator.dart(규칙 기반 계획), pose_math.dart
- `screens/` — onboarding, home, plan, session(카메라), session_review(기록 수정), replay(스틱피겨), guide, history,
  schedule(ACSM 스케줄 탭), schedule_setup(설정 위저드), schedule_log(수행 기록), schedule_common(공용 라벨),
  profile(프로필·설정 — 홈 상단 사람 아이콘), update(앱 업데이트)
- `services/` — update_service.dart(GitHub 릴리스 자체 업데이트)
- `widgets/exercise_illustration.dart` — 가이드 동작 일러스트. **전부 자체 제작(Grok 생성, A안:
  캡 모자 여성·흑백 근육 라인아트·밝은 회색 종이 배경·자극 부위 빨강·발끝 빨간 기준선)**.
  파일 배치(2026-09-14 개편, APK 용량 때문):
  - `art/plates/<id>/frame-N.jpg`(720×1080, 원본·진실의 원천) — **APK에 안 들어감**.
  - `assets/exercises/<id>/thumb-N.jpg`(높이 360) — **APK에 들어가는 유일한 그림**(전체 3.6MB). 목록 행·가이드 격자·
    큰 그림의 대기 화면에 쓴다.
  - `art/anim/<id>/anim.webp` — 구운 애니메이션. APK에 안 넣고 `tools/art/publish_anims.py`가
    `gym-free-releases`의 `latest` 릴리스에 `anim-<id>.webp` + `anim-manifest.json`(rev)으로 올린다.
    앱은 `services/anim_pack.dart`가 큰 그림을 처음 열 때 종목별로 내려받아 앱 지원 폴더 `anim/`에 캐시하고,
    가이드 탭 상단 배너 「전부 받기」로 한꺼번에 받을 수도 있다. manifest rev가 올라가면 캐시를 비운다.
    내려받기 전·오프라인이면 썸네일 정지 화면으로 대체된다.
  위젯의 `rasterFrames`에 `'id': 원화수`를 등록해야 그림이 붙고, 등록 안 된 종목은 플레이스홀더 아이콘.
  새 종목을 넣을 때: jpg를 `art/plates/<id>/`에 복사 → `thumb` 생성(PIL, 높이 360, `assets/exercises/<id>/`) →
  pubspec `assets:`에 폴더 추가 → `rasterFrames`에 한 줄 → 애니메이션 굽기(아래) → `publish_anims.py`.
  **빨간 수직선(2026-09-21 사용자 결정)**: 서서 균형·바 경로가 중요한 종목(`interpolate.KEEP_LINE`: 스쿼트·런지·굿모닝·
  카프레이즈·데드리프트·RDL·스미스 스쿼트/데드리프트/런지·케틀벨 등)에만 남기고, 나머지는 `strip_redline()`이
  썸네일·루프·Kling 입력에서 지운다(원화 파일은 그대로). 썸네일 재생성은 `python tools/art/thumbs.py`.
  **배경 단색화(2026-09-22 사용자 결정)**: `flatten_paper()`가 테두리와 이어진 밝은 영역(종이)을 #E8E7E4 한 색으로 채운다(바닥 그림자·인물 안 하이라이트는 유지,
  `NO_FLATTEN`의 월싯은 벽이라 제외). `clean_frame()` = 밝기 보정 → 단색화 → 선 제거, 원화·썸네일·Kling 입력·Kling 클립 프레임 모두에 적용.
  Grok 19차부터는 프롬프트에서 아예 단색 배경을 요구한다.
  타사 그림(Everkinetic CC BY-SA)은 2026-09-11에 전부 제거해 출처 표기 의무가 없다.
  생성 프롬프트와 라운드별 판정표는 `docs/grok-prompt-round2.md` ~ `round17.md`. 16·17차(2026-09-21)로 푸시업 손·풀업 철봉·버피 빨강·
  머신 ③ 구도 등 10종목 수정 완료. 2026-09-12 15차로 1차 마감:
  유산소 5종(아이콘)과 포기 3건(어시스트 풀업, 다이아몬드 푸시업 ③, 스미스 슈러그 ③ — 2프레임) 빼고
  전 종목(80종목) 완료. 이후 재작업은 실제로 쓰다가 이상한 것만 개별 요청.
  Grok 원본 저장소: `talkverselab/yonder-pilot-lagoon-lark`(private, gh 로그인으로 읽힘),
  참고 이미지는 공개 저장소 `gym-free-releases`의 `refs/`.

### 부드러운 재생 1 — 광학 흐름 보간 (`tools/art/interpolate.py`)
원화 2~5장을 크로스페이드로 넘기면 슬라이드쇼로 보여서, 2026-09-13에 **중간 프레임을 합성**해
하나의 애니메이션 WebP(`art/anim/<id>/anim.webp`)로 굽도록 바꿨다.
- **기법**: 원화 쌍 (A,B)마다 OpenCV DIS로 양방향 dense optical flow를 구해 **양방향 워프 모핑** —
  시각 t에서 A는 B→A 흐름의 t배로, B는 A→B 흐름의 (1−t)배로 각각 당겨 놓고 (1−t):t로 섞는다.
  쌍마다 **거친 설정부터 사다리**(`LADDER`: finestScale 3→2→1→0)를 올라가며 잔차비가
  `GOOD_RATIO`(0.85) 아래로 떨어지면 멈춘다. 끝까지 `DISSOLVE_RATIO`(0.95)를 못 넘기면 그 쌍만 디졸브.
- **출력**: 480 px 폭, 쌍당 중간 5장, 핑퐁, WebP q60, 원화 240 ms / 중간 70 ms. 전체 18.7 MB.
- **한계**: 버피처럼 원화 사이 자세 차이가 큰 종목은 반투명하게 겹쳐 보인다 → 아래 AI 영상으로 대체 중.

### 부드러운 재생 2 — AI 영상 (`tools/art/ai_animate.py`, 2026-09-14 파일럿)
원화 쌍의 **시작 프레임 + 끝 프레임**을 Kling 3.0 API(`/image-to-video/kling-3.0`, 720p, 무음, 3초)에 보내
받은 mp4에서 중간 프레임을 뽑아 같은 규격의 `anim.webp`로 굽는다. 원화는 그대로 키프레임.
- 백엔드 `--backend kling`(공식, `KLING_API_KEY` 환경변수 또는 `_KEYS_paid.env`의 `kling_<계정>_API_KEY` — 저장소에 절대 넣지 않음) · `fal-kling` · `fal-luma`.
  가격·예산은 `docs/ai-video-budget.md`. 공식 Kling은 kling.ai/dev/pricing 「비디오 API → 체험 플랜」
  $9.8/100유닛(30일)으로 충분(3초 720p = 1.8유닛 ≈ $0.25/클립, 160클립 ≈ $40 이하). `klingai.com/dev`는 중국 콘솔이니 주의.
- 출력 규격: **360 px 폭, q45, 쌍당 중간 16장×125 ms(한 동작 2초), 원화 400 ms 유지**. 3원화 종목 약 370 KB.
- 클립은 `build/ai-anim/<id>/pair-N.kling.mp4`에 캐시(재실행해도 재결제 없음), `--install`로 `art/anim/`에 복사.
- **Kling 전 리뷰 게이트(사용자 지시 2026-09-21)**: 새 원화 배치는 Kling에 보내기 전에 **별도 리뷰 에이전트(Opus, 새 컨텍스트)**에게
  원화 3장의 구도·인물 크기 일치, 빨간 근육이 `motions.py`의 `muscles`와 일치하는지, 기준선 규칙(`KEEP_LINE`), `pairs` 문장이
  두 원화 사이 동작과 맞는지 검토시키고 통과한 종목만 돌린다(유닛 낭비 방지). 순서: Grok → 원화 통합 → 리뷰 에이전트 → Kling →
  `review_sheet.py` 클립 검토 → `publish_anims.py`.
- 진행 상황(2026-09-29): **그림 172종목 전부 완료**(일립티컬·스텝 머신 포함), AI 애니메이션 68종목(`art/anim/<id>/ai.json`), 나머지는 광학 흐름.
  팩 rev 18, 빌드 54. Grok 25~28차(62종목) 중 48종목 반영, 다섯 번째 리뷰 게이트(39종목) 통과 9 —
  4종목(pistol_squat·v_up·kb_clean·kb_goblet_squat)은 Kling 완료, **게이트 통과했지만 유닛이 없어 대기 중인 5종목**:
  band_squat·band_curl·db_hammer_curl·bicycle_hold·band_lateral_raise. 탈락·유지분 49종목은 Grok 29~32차(`docs/grok-prompt-round29~32.md`) 대기.
  Kling 유닛 잔여 3.0(두 계정 합산) → 새 팩 필요. Kling 키는 2026-09-23부터 `OneDrive\APIs\_KEYS_paid.env`(도구가 이 파일을 먼저 읽음).
  (이전 2026-09-22 메모) 리뷰 게이트 4회 통과율 약 30%. (이전 2026-09-21 메모) AI 37종목. 클립이 두 번 실패한 종목(한다리 브릿지 2→3)은
  광학 흐름으로 되돌림. 구간별 동작 문장은 `tools/art/motions.py`(rasterFrames와 개수 대조). 두 번째 계정 트라이얼 팩 잔여 ≈24유닛.
  남은 Kling 대상(출시 전): 기구 ~40종목, 신규 80종목(Grok 19~22차 원화 후).
  **출시 후 업그레이드 목록**(사용자 결정 2026-09-21, 유료 유닛 아까움): ① 선 제거 전에 만든 17종목 재생성(플랭크·런지·윗몸일으키기·
  레그레이즈·마운틴 클라이머·바이시클 크런치·데드버그·버드독·슈퍼맨·사이드플랭크·월싯·카프레이즈·파이크 푸시업·다이아몬드 푸시업·
  불가리안·굿모닝·인버티드 로우 — 클립 중간 프레임에 옛 빨간 선이 남아 있음, 키프레임은 이미 지워짐) ② 한다리 브릿지 ③ 원화 재요청 후 재생성
  ③ 이동이 작은 기구 종목(펙덱·컬·카프 등)의 광학 흐름 유지 여부 재검토.
- `widgets/` — skeleton_painter.dart(네온 글로우 스켈레톤)

## 코치 시스템 (2026-12-23) — 매뉴얼·체크리스트·음성 코치·자세 분석
- **운동 카드**: 204종목 전부 `assets/coach/cards.json` + `sources.json`(근거 160건). 종목마다 주동근·협력근·안정근, 말로 읽는 요약,
  체크 4항목(자세·힘주는 곳·호흡·자극 근육), 짧은 큐, 카메라가 살필 흐트러짐(`faults`), 폰 위치, 속도. 규격 `docs/coach/SCHEMA.md`.
  원본은 묶음별 `docs/coach/research/cards_*.json`·`sources_*.json` — 고칠 때는 원본을 고치고
  `flutter test tools/coach/dump_catalog.dart` → `python tools/coach/build_cards.py`(검사·병합, `DROP` = 카메라가 공정하게 못 보는 항목 제외)
  → `python tools/coach/build_web.py` → `cd cloudflare && npx wrangler deploy`. 새 종목을 넣으면 카드도 넣어야 `test/coach_cards_test.dart` 가 통과한다.
- **웹 매뉴얼**: Worker `gymfree-api` 의 `/guide`, `/guide/<id>`, `/guide/data.json`(`?lang=en`) — `cloudflare/src/guide.js` + 생성 파일 `guide_data.js`.
- **앱**: 운동 화면(`session_screen.dart`) 준비 단계에 「시작 전 체크」 카드, 종목이 끝나면 4항목을 신경 썼다/많이 못 썼다/모르겠다로 돌아보는 화면
  (+「카메라가 본 것」). 답은 `ExerciseResult.selfCheck`(0·1·2), 카메라 집계는 `ExerciseResult.form` 에 저장되고, 다음에 같은 종목을 할 때
  놓친 항목부터 코치가 짚는다. 종목 상세 화면에 근육 구분·체크리스트·근거 자료.
- **음성 코치**: `logic/coach_script.dart`(무슨 말을 언제 — 교정은 7초 간격·세트당 2번까지) + `services/coach_voice.dart`(TTS, 설정 `voice.coach`, 횟수 음성 시트에 스위치).
- **자세 분석**: `logic/form_analyzer.dart` — 관절 좌표로 14가지(depth·lockout·tempo_fast·range_fade·asymmetry·knee_valgus·torso_lean·torso_swing·
  hip_sag·hip_pike·shrug·elbow_drift·head_drop·hold_drift)를 판정. 임계값은 파일 위쪽 상수, 테스트 `test/form_analyzer_test.dart`.
  실기기 튜닝은 아직 안 했다(합성 자세로만 검증). 주머니 모드는 카메라가 없어 큐만 말한다.

## 몸 확인 (2026-12-24) — 개인 치수·좌표, 직접 수정, 옷이 바뀌어도 유지
- 진입: 프로필·설정 → 「몸 확인」(`screens/body_check_screen.dart`). 안내(움직이는 시범 그림 + 음성) → 세 자세(정면·팔 벌려·옆)를
  2초 가만히 서면 자동 촬영 → 사진 위에 점을 얹어 보여 주고 회원이 끌어서 고침 → 저장. 사진은 저장할 때 지우고 숫자만 남긴다.
- **좌표 74개**: 관절 19개(ML Kit) + 파생 55개(`logic/body_map.dart` — 척추·몸통 21개, 근육 34개). 파생 점은 픽셀이 아니라
  "두 관절을 잇는 선의 몇 %, 옆으로 몇 %"로 정의해서 어떤 자세·거리에서도 몸의 같은 자리에 놓인다. 회원이 고친 값도 같은 틀(`BodyProfile.adjust`)에 저장.
  허리·골반·가슴 점은 남녀 기본값이 다르다(`tF`/`acrossF`). 점을 늘리려면 `_centre`·`_sided` 표에 한 줄.
- **개인 치수**: `models/body_profile.dart` — 어깨·고관절 너비, 몸통, 위팔·아래팔, 허벅지·종아리를 코~발목 높이에 대한 비율로 저장(`body.profile`).
  확인 전에는 성별 평균(`kDefaultSegs`, 교과서 표에서 어림한 값). 평균과 30% 넘게 다르면 주황색으로 표시해 점을 다시 보게 한다.
- **옷 보정**: `logic/pose_stabilizer.dart` — 뼈 길이는 옷과 무관하다는 점을 쓴다. 뼈가 자기 길이보다 20% 넘게 길어 보이면 관절을 당겨 놓고,
  어깨·골반이 잰 것보다 넓게 잡히면 좁히고, 잠깐 놓친 관절은 0.6초까지 제자리에 붙잡는다. 짧아 보이는 뼈(카메라 쪽을 향함)는 건드리지 않는다.
  운동 화면에서 자세 분석(`FormAnalyzer`)에 들어가는 프레임에만 적용 — 횟수 세기와 화면 스켈레톤은 그대로. 무릎 모임 판정은 선 자세의 본인 무릎 간격(`kneeRatio`)을 기준으로 완화.
- 테스트 `test/body_check_test.dart`·`body_check_screen_test.dart`. **실기기에서 촬영·사진 좌표 맞춤은 아직 확인 못 함**(카메라가 필요).
- 아직 없는 것: 실제 사람이 나오는 안내 영상(지금은 앱 안의 움직이는 시범 그림), 등 쪽 촬영, 근육 점을 자세 분석·기록 화면에 쓰는 것.

## ACSM 스케줄 (탭 2번)
`logic/acsm_scheduler.dart` — ACSM 2026 권고를 코드로 옮긴 분할 스케줄 생성기.
- **3파트 선택**: 맨몸 / 맨몸+소도구(밴드·덤벨·매트·철봉) / 헬스기구.
  헬스기구는 `data/gym_catalog.dart`의 `commonGym: true` 항목이 기본 선택으로 뜨고,
  해제하거나 추가 기구(`kExtraMachines`)를 더 고를 수 있음.
- **3/4/5분할** 선택 → 부위별 48시간 휴식이 지켜지는 요일 배치(월수금 / 월화목금 / 월~금).
- 다관절 → 단관절 순서, 목표별 세트·횟수·RIR. **세트 간 휴식 기본 3분**(`AcsmScheduler.defaultRestSec`) —
  ACSM 2026은 휴식 길이가 결과를 안 바꾼다고 종합했지만 휴식만 분리한 시험(Schoenfeld 2016 1분 vs 3분,
  McKendry 2016 1분 vs 5분, Singer 2024 메타분석)은 긴 휴식이 유리해서 3분을 기본으로 둠. 근거는
  `Source/ACSM-2026-전문-대조번역.html`의 "보충: 세트 간 휴식" 절과 스케줄 탭 상단 카드에 적어둠.
  65세 이상 10~15회, 워밍업 5~10분, 주 150분(감량 250분) 유산소.
- **2-for-2 규칙**: 목표를 2회 이상 초과해 2회 연속 성공하면 부하 증가를 제안(`shouldAddLoad`).
- **수행 기록**: 세트별 체크·실제 횟수·중량·유산소 시간·메모를 직접 입력(`schedule_log_screen.dart`).
  이행률이 계산되고 다음 스케줄 생성 시 `progressionFactor`로 반영됨. 파일 저장 위치는 앱 문서폴더 `schedule_logs/`.
- 분할 운동은 부위별 주 1회라 ACSM의 "주 2회 이상" 권고와 어긋나는데, 이 사실을 스케줄 화면에 명시(`freqNote`).
- 분류 필드: `ExerciseDef.pattern`(MovementPattern: 상/하체 × 밀기/당기기 + 코어/유산소), `ExerciseDef.part`(BodyPart).

### 「AI 일정」 = 규칙 엔진 (`logic/schedule_advisor.dart`, 2026-09-14)
모델이 아니라 **최근 4주 기록을 읽는 규칙 모음**이다. 실행하면 발동한 규칙을 전부 한 줄씩 보여주고(체크 = 적용,
전구 = 제안) 사용자가 「이대로 적용」을 눌러야 스케줄이 바뀐다. 테스트 `test/schedule_advisor_test.dart`(9건).
| 상황 | 판단 기준 | 조치 |
|---|---|---|
| 장기 공백 | 마지막 훈련 14일↑ | `returning=true` (세트 −1) / 3주 꾸준하면 해제 |
| 통증 메모 | 7일 내 메모에 아프·통증·부상… | 횟수 ×0.9, RIR +1 |
| 디로드 | 3주 연속 주 3회↑ & 2주 이행률 ≥80% & 마지막 디로드 28일↑ | 세트 −1, 횟수 ×0.85, 날짜 저장(`AdvisorState`) |
| 초과 달성 | `progressionFactor` ≥1.10 | 횟수 ×factor + 2-for-2 종목 이름 제안(무게 올리기) |
| 미달 | factor ≤0.9 또는 이행률 <50% | 세트 −1 |
| 시간 부족 | 최근 4회 모두 뒤쪽 세트 미완(횟수는 정상) | 종목 −1 |
| 유산소 부족/충족 | 7일 유산소 <목표 50% / 다른 활동이 목표 이상 | 운동일 +10분 / 운동일 유산소 0 |
| 방치 부위 | 10일↑ 안 한 부위(그 사이 4회 훈련) | 다음 세션을 그 부위 날로 |
| 건너뛴 종목 | 세션 중간에서 2회↑ 0세트 | 같은 부위 다른 종목으로 교체(없으면 제외) |
| 정체 | 4회 연속 목표 ±1회 | 그 종목 목표 +1 |
| 분할 불일치 | 3주 평균 ≤2.5회인데 4·5분할 / ≥5회인데 3분할 | 3분할로 변경 / 늘리라는 제안만 |
새 상황을 추가할 때는 `run()`에 규칙 하나 + `strings.dart`의 `adv…` 키 + 테스트 한 건.

### 기록 입력 (2026-09-14)
- 지난 날 기록 시트는 두 열(왼쪽 분할 세션, 오른쪽 다른 활동) + 「직접 고르기」(`exercise_picker_screen.dart`) —
  카탈로그에서 고른 종목으로 `dayIndex 0, titleKey dayCustom`인 하루를 만들어 기록(회전에는 영향 없음).
- 무게는 입력창 대신 선택 시트(`widgets/weight_picker.dart`, `data/weight_prefs.dart`): kg/lb, 증가 단위(전체 기본 + 운동별),
  시작값은 그 운동의 지난 무게. 로그는 항상 kg로 저장. 고른 무게는 같은 종목의 빈 세트에도 채워진다.
- 사이드 활동 클라이밍은 실내/야외로 분리(`climbing_indoor`/`climbing_outdoor`, 옛 id `climbing`은 실내로 읽음).

## 프로필 · 설정
홈 상단 사람 아이콘 → `profile_screen.dart`. 탭이 이미 5개라 6번째 탭 대신 앱바 진입점으로 뒀다.
- 프로필 카드(레벨·목표·주당 일수·신체), 설정(프로필 다시 설정 / 언어 / 앱 업데이트),
  정보(앱 버전·빌드, 기술 스택, 개인정보, 저장된 기록 개수).
- 홈 앱바에 있던 언어 토글과 업데이트 아이콘을 이 화면으로 옮겼다.

## 앱 자체 업데이트 (GitHub 릴리스)
프로필·설정 → 앱 업데이트.
**소스 저장소는 private이라 릴리스는 별도 public 저장소로 나간다:
`talkverselab/gym-free-releases` (APK만, 소스 없음).** 앱은 그쪽 주소를 본다. `main` 푸시 → Actions가 서명 APK와 `latest.json`을
`latest` 태그에 올림 → 앱이 자기 `buildNumber`와 비교해 내려받고 시스템 설치 화면을 띄움.
- 빌드 번호는 `github.run_number`(단조 증가). pubspec의 `+N`은 CI가 `--build-number`로 덮어씀.
- 채널 `gymfree/installer`, FileProvider authority `${applicationId}.updateprovider`
  (ML Kit의 `mlkitinitprovider`와 충돌 없음).
- 서명 secrets(`KEYSTORE_BASE64` / `KEYSTORE_PASSWORD` / `KEY_PASSWORD` / `KEY_ALIAS`)는 등록됨.
  키가 없으면 `android/app/build.gradle.kts`가 디버그 키로 폴백함(서명이 다르면 덮어쓰기 설치 실패).
- **남은 조건**: `RELEASE_TOKEN` secret — `gym-free-releases`의 Contents 읽기·쓰기만 가진
  fine-grained PAT. 없으면 CI 마지막 단계(릴리스 업로드)가 실패한다.
- CI Flutter 버전은 로컬(3.41.7)과 같게 고정. 안 그러면 로컬 통과가 CI에서 깨진다.

## iOS (공동 개발, TestFlight)
`docs/ios-build-and-testflight.md` — 태국어 앱 경로를 옮긴 것. 맥 없이 GitHub macOS 러너로 빌드·서명·TestFlight 업로드.
- `.github/workflows/ios-build.yml`(무서명, 수동/`ios/**` 변경 때만) · `ios-testflight.yml`(`IOS_TESTFLIGHT_ENABLED` 변수로 on/off).
- **저장소가 private이라 macOS 분은 10배 과금** — 평소 변수 off, 올릴 때만 on.
- 번들 ID `com.gymfree.gymfree`, iOS 최소 15.5(ML Kit), `ios/Podfile` platform 15.5, Info.plist 카메라·모션 문구.
- 서명 재료는 `tools/ios/make_ios_cert.py`로(태국어 앱 팀 공용 `.p12` 재사용). `ios_secrets/`·`*.p12`·`*.p8`는 gitignore.
- 앱 내 업데이트는 iOS에서 TestFlight 안내로 대체(`Platform.isIOS`).
- **듀얼폰 UI**(갤럭시·아이폰 공용): `core/adaptive.dart` — `isCupertino()`, `pickDate()`(iOS는 휠 피커).
  테마에 `pageTransitionsTheme`(iOS 스와이프 백) + `cupertinoOverrideTheme`, 다이얼로그는 `AlertDialog.adaptive`,
  스위치는 `SwitchListTile.adaptive`, `main.dart`에서 `SystemChrome` 상태바·내비바 색. 새 화면을 만들 때도 이 규칙을 따를 것.
- 사용자가 할 일: 무서명 빌드 확인 → 번들 ID 등록 → App Store Connect 앱 레코드 → 시크릿 6개 + 변수 → 내부 테스터.

## 운동 종목
- 맨몸 24종 — 기본 8종(스쿼트·푸시업·플랭크·런지·버피·윗몸일으키기·레그레이즈·풀업) +
  분할용 16종(인클라인/파이크/다이아몬드 푸시업, 체어 딥스, 인버티드·타월·언더그립 로우,
  불가리안 스플릿 스쿼트, 월싯, 카프레이즈, 한다리 힙브릿지, 굿모닝, 사이드플랭크,
  데드버그, 바이시클 크런치, 마운틴 클라이머, 할로우 홀드).
- 밴드 3종 · 덤벨 4종 · 매트 3종 · 케틀벨 5종(스윙·고블릿 스쿼트·데드리프트·프레스·로우, 2026-09-13 추가 — 그림은 아직 없음, Grok 16차 후보).
- 스케줄 설정의 운동 방식은 **다중 선택**(`ScheduleConfig.modes`, 2026-09-13): 맨몸·소도구·기구를 여러 개 고르면
  `AcsmScheduler.pool`이 합치고 `_pickForDay`가 부위별 후보를 트랙(기구/소도구/맨몸)별로 번갈아 섞는다.
  `mode`는 라벨·구버전 호환용 대표값, 실제 판단은 `tracks`/`has()`.
- 헬스기구 50종 (`data/gym_catalog.dart`) — 가슴/등/어깨/팔/하체/코어/유산소.
  2026-09-11 헬스장 기구 69종 정리 블로그(사용자 제공 PDF)와 대조해 18종 추가(스미스 머신 계열, 하이/로우 로우,
  글루트 킥백, 리버스 하이퍼, 시티드 카프, 어시스트 딥스, 트라이셉스 익스텐션, 일립티컬, 스텝 머신 등).
  한 팔·와이드·디클라인 같은 그립·각도 변형은 별도 항목으로 두지 않고 가이드 문장에 적는다.
- 각도 임계값은 `lib/data/exercise_catalog.dart`의 `RepSpec`에서 조정.

## 현재 상태 (2026-09)
- MVP + ACSM 스케줄 + 프로필·설정 + 자체 업데이트. `flutter analyze` 클린, 테스트 69건 통과.
- 저장소 public 전환, 서명 키(secrets 4개) 등록, CI 첫 릴리스 성공, 실기기 설치까지 확인.
- 릴리스 APK: 원화·애니메이션을 APK 밖으로 낸 뒤(빌드 45) 약 100MB. 로컬 빌드는 디버그 키 서명. 삼성 SM-S936N 실기기 설치 완료.
- 앱 GitHub 저장소: **https://github.com/talkverselab/gym-free** (private). 이 폴더(`C:\Users\Johnjeon\gym-free`)가 앱 루트. (웹 사이트 저장소 `talkverse-site`와 혼동 주의.)

## 자주 쓰는 명령
```bash
flutter pub get
flutter analyze
flutter test
flutter run -d <device-id>          # 실기기 실행
flutter install --release -d <id>   # 릴리즈 APK 설치
flutter build apk --release         # APK 빌드 (첫 빌드 5~10분)
```
- 연결 기기 확인: `flutter devices`
- adb는 PATH에 없다. 전체 경로로 쓴다:
  `C:\Users\Johnjeon\AppData\Local\Android\Sdk\platform-tools\adb.exe`
  (adb.exe에는 Windows 경로를 넘길 것 — MSYS의 `/tmp` 등은 다르게 해석된다)

## 릴리스 루틴 (변경할 때마다, 묻지 않고)
1. `flutter analyze` · `flutter test` 통과 → 커밋 → `main`에 푸시
2. `flutter build apk --release --build-number=<CI 실행 번호>`로 빌드 후
   `talkverselab/gym-free-releases`의 `latest`에 `app-latest.apk` + `latest.json` 업로드.
   애니메이션을 바꿨으면 `python tools/art/publish_anims.py`도(바뀐 종목만 올리고 manifest rev를 올림)
   (`RELEASE_TOKEN` secret이 생기기 전까지는 CI 업로드가 실패하므로 `gh release upload --clobber`로 직접)
3. 폰이 adb로 연결돼 있으면 `adb install -r`로 바로 설치 (같은 서명이라 기록 유지).
   삭제 후 재설치는 로컬 기록을 지우므로 하지 말 것.
- **Zealot 앱이름: Gym Free** — 맥미니에서 빌드한 뒤 `tools/zealot_push.sh ["변경 한 줄"]`(가장 최근 release APK 를
  `~/bin/zealot-upload` 로 올림, 변경 내용이 없으면 최근 커밋 제목). 설치 페이지 `https://apps.talkverse.uk`.
- 덮어 설치 조건(2026-10-11 확인): 맥 `android/key.properties` + `android/app/upload-keystore.jks`(별칭 `upload`)의 인증서가
  배포된 APK 와 같다(SHA-256 `72d0419d…a873`) → 맥 빌드로 덮어 설치 가능. `pubspec.yaml` 은 `1.0.0+1` 고정이라
  **빌드할 때 `--build-number` 를 반드시 줄 것** — 규칙: 그때의 최근 CI 실행 번호보다 큰 수(배포본 2026-11-30 = 94, M6 빌드).
- **iOS(2026-11-10)**: `BUILD_NUMBER=<안드로이드와 같은 수> bash tools/ios_release.sh` — 맥에서 아카이브 → 자동 서명 export → App Store Connect 업로드(인터벌 카메라 표준 스크립트 복사본). 안드로이드와 항상 같이 올린다.
- PC 백업 폴더 `D:\OneDrive\app project\gym_free\`(`gym_free-latest.apk` + 판별 파일, iOS 는 `ios\`).
- `latest.json`처럼 한글이 들어가는 파일은 셸 heredoc 말고 에디터로 쓸 것 — 셸이 cp949로 깨뜨린다.

## 다음 작업 후보
- **[일정] 2026-09-17(목) 오전 7:33 Grok 구독 초기화 — 그때 재개**: ① Grok 16차 프롬프트(`docs/grok-prompt-round16.md`) 전송,
  ② Kling $98/$140 팩(1,000유닛, 30일) 구매, ③ 재생성 4클립(슈퍼맨·체어딥스·힙브릿지·한다리 브릿지) → 나머지 47종목 94클립
  → 16차 원화 10종목 → 신규 종목(약 80종목 예정, 원화가 오는 대로). 첫 트라이얼 팩(1.0유닛 남음)은 2026-10-14 만료.
  AI 완료 19종목은 `art/anim/<id>/ai.json`으로 표시. 검토는 `python tools/art/review_sheet.py <id...>`.
- 저장소 public 전환 + 서명 키 secrets 등록 → 자체 업데이트 실제 동작 확인.
- 실기기에서 포즈 인식/카운팅 각도 임계값 튜닝(`RepSpec`).
- 스케줄 화면에서 바로 카메라 세션을 시작하도록 `SessionScreen`과 연결(현재는 수동 기록만).
- APK 용량 축소(`--split-per-abi` 또는 appbundle).
- 유료 버전(트레이너 매칭) 설계.

## 주의
- 웹 사이트(talkverse.uk) 작업은 이 방에서 하지 말 것 — `C:\Users\Johnjeon\talkverse-site` 저장소 소관.
- 커밋은 사용자가 요청할 때만. private 저장소 기준.
