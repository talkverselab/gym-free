# 운동 애니메이션 — 로컬 영상 모델(LTX) 파이프라인 (2026-11-22~)

Kling 대신 PC 3090 의 **ComfyUI + LTX-2.5 22B distilled int8**(문법 영상 세션이 설치·운영)로 운동 루프를 만든다.
사용자 판정(2026-11-22): 프레임 화질은 Kling 보다 낫고, **인클라인 푸시업 D 클립 수준이 합격선**
("D_bottom_mid_top 인정해 이정도 퀄리티가 나올 수 있도록").

## 구조 — 종목마다 같은 6단계
| 단계 | 명령 / 담당 | 산출물 |
|---|---|---|
| 0a. 원화 다시 그리기(Grok, **M4 에서만** — 사용자 지시 2026-11-22) | M4 `~/gym-free-grok/batch/run_batch.sh`(작업 목록 `jobs.json`, 종목마다 기준 원화 1장 → 나머지 자세를 Grok Imagine 이미지 편집으로, 후보 2장씩). 크롬 하나(포트 9243)를 켜고 끝나면 끔, 답 3분 제한, 한도 문구가 뜨면 멈춤(`out/status.txt`), 다시 실행하면 이어서 | M4 `~/gym-free-grok/batch/out/<id>/f<N>-<k>.jpg` |
| 0b. 좌표 맞추기 | `python3 tools/art/keyframes_pull.py [id…]` — M4 결과를 `build/grok-plates/` 로 받아 후보마다 `align_keyframe.py`(두 자세 사이에 안 움직이는 부분 = 발·바닥·벤치·기구만으로 SIFT 매칭 → RANSAC 이동·크기·회전), 균형 수직선은 기준 원화의 것을 그대로 옮겨 심음, 가장 잘 맞는 후보를 고름 | `build/grok-plates/<id>/f<N>-best.jpg`, `keyframes.jpg`(새 세트 / 옛 원화), `summary.json` |
| 0c. 원화 점검 | 리뷰 에이전트(새 컨텍스트)가 원화 2~3장을 봄: 인물 크기·위치 동일, 빨간 근육이 `motions.py` `muscles` 와 일치하고 장마다 같음, 몸 일직선, 손·발 위치 동일 | 불합격이면 Grok 으로 원화부터 다시 |
| 1. 생성 | `python3 tools/art/ltx_animate.py render <id> --seeds 11,23` | `build/ltx-anim/<id>/s11.mp4`·`s23.mp4`, `prompt.txt` |
| 2. 시트 | (생성이 같이 만듦) 12프레임, 인물만 잘라 확대, 번호·초 표시 | `build/ltx-anim/<id>/X_s11.jpg` … |
| 3. 리뷰 | 리뷰 에이전트(새 컨텍스트) — 아래 8기준, PASS / ACCEPTABLE / FAIL | `build/ltx-anim/<id>/review.md` |
| 4. 굽기 | `python3 tools/art/bake_ltx_loop.py <id> build/ltx-anim/<id>/<변형>.mp4 --keys <시작>,<먼 자세> --install` | `art/anim/<id>/anim.webp`(360px, 12fps, 끝 정지 구간 잘라냄, 원화 번호 배지) + `ai.json` |
| 5. 배포 | `python3 tools/art/publish_anims.py` | 릴리스 `anim-<id>.webp`, manifest rev +1 |
| 6. 비우기 | `python3 tools/art/ltx_animate.py free` 후 문법 세션·uk 에 「3090 끝」 | |

ACCEPTABLE 이상만 굽는다. FAIL 이면 리뷰가 적은 고칠 점을 `RECIPES`(시작 원화·먼 자세)·시드·지시문에 반영해 1단계부터 다시,
원화 문제면 0단계로.

## 생성 방식 (`ltx_animate.py`)
- **시작 = 끝 = 같은 원화** → 끊김 없이 반복. 기본은 원화 1(준비 자세), `RECIPES` 로 종목별 변경(인클라인 푸시업 = 원화 3에서 시작).
- **먼 자세를 가운데(2초)에 강도 0.8 로 고정.** 고정하지 않으면 모델이 엉뚱한 경로를 지어냄(엉덩이 들림, 벤치 위로 쏠림).
- 원화가 3장이면 가운데 원화를 1초·3초에 강도 0.5 로 추가 고정(경로 붙잡기 — 2026-11-22 첫 적용, 효과 확인 중).
- 원화 주변에 종이 여백(위·왼쪽 21%)을 붙여 머리가 화면 밖으로 나가지 않게.
- 480×736, 4초(97프레임, 24fps), 시드 2개. 한 클립 4~6분.
- 지시문 = 공통 틀(그림체 고정, 빨간 근육 고정, 바른 자세, 손발 고정, 물체 관통 금지, 고정 카메라, 무음) + `motions.py` 문장.

## 리뷰 8기준 (시트 프레임 번호로 지적)
1. 몸 일직선(엉덩이 들림·처짐, 허리 꺾임, 목 빠짐) 2. 가동 범위 3. 손·발·기구 고정 4. 몸과 기구·책상 겹침·관통, 화면 밖 잘림
5. 신체 비율 일정(위·아래에서 몸 크기 변화) 6. 그림체·배경 유지 7. 빨간 근육이 지정 부위에만, 처음부터 끝까지 같음 8. 반복 이음새·속도

## 3090 사용 규칙
- ComfyUI 는 문법 영상 세션 것(`PC D:\comfy\ComfyUI`, `127.0.0.1:8188`). M6 에서는 터널 `ssh -fN -L 8188:127.0.0.1:8188 Administrator@100.127.143.37`.
- 순서(사용자 2026-11-22): **짐프리 → 문법 → 음성.** 시작 전 문법 세션·uk 에 한 줄, 끝나면 `free` 후 「3090 끝」.
- 한 번에 한 건. 남이 렌더 중이면(`/queue` 비어 있지 않으면) 생성 명령이 멈춘다. 끄지 말 것(ComfyUI 프로세스).
- `tools/art/ltx/ltx_flf.py`·`wan_flf.py` 는 문법 세션 `~/talkverse/grammar-anim/tools/` 의 복사본(Pillow 만 필요).

## 기록
- 2026-11-22 인클라인 푸시업: 시험 8클립(A~H). 리뷰 1차 전부 FAIL, D 가 최선(아래 시작·위 고정). 위 원화의 복부 빨강을 회색으로 지운 뒤 G = ACCEPTABLE →
  굽기·배포(rev 25). 남은 문제는 원화에서 옴: 위·아래 원화의 몸 크기 차이(약 17%), 위 원화의 허리 꺾임, 앞어깨가 빨갛지 않음 → Grok 재작화 대상.
- 2026-11-22~23 Kling 16종목 재작업(보정 원화 + 704×1088): 480×736 은 Kling 보다 약 40% 흐려(사용자 지적) 원화 크기로 올리고, 굽기에서 추가 여백을 잘라내고 약하게 선명화 → Kling 보다 선명.
  지금 앱 것과 나란히 비교한 리뷰로 **반영 11종목**: band_press, bicycle_hold, db_front_raise, db_goblet_squat, db_press, db_rdl, kb_clean, kb_deadlift,
  inverted_row, kb_press, towel_row (+ 앞서 incline_pushup). **유지·재시도 5종목**(다른 시드 필요): db_thruster(빨간 조각), dead_bug, l_sit, m_assisted_dip, superman(뒤집힘).
- 원화는 새로 그리지 않는다(사용자 2026-11-22 "굳이?" → 그래그래): 옛 원화를 `align_old_plates.py` 로 좌표만 맞춤. Grok 은 원화가 틀린 종목의 끝 자세 한 장만.
- 2026-11-23 재시도 5종목(지시문에 실패 원인 + 원화 고정 강화, 시드 2개씩): **반영 0**. 리뷰 + 자동 측정(`tools/art/clip_check.py`) 결과
  superman(엎드린 원화 1이 팔꿈치 짚은 자세 → 동작이 무너짐), m_assisted_dip(원화보다 깊게 숙이는 버릇 그대로), dead_bug(팔다리가 다 바닥으로),
  db_thruster(원화 2·3에 빨간 점이 원래 있음 → 원화부터 지워야), l_sit(시드 37 은 ACCEPTABLE 이지만 지금 것보다 낫지 않음) — 모두 지금 앱 것 유지.
  교훈: 시드·지시문만 바꿔서는 안 고쳐지는 실패는 원화(자세·빨간 점)를 먼저 고친다. clip_check 의 떠다니는 빨강 검사는 몸에 붙은 작은 점을 놓친다.
- 2026-11-23 원화 수정 후 재시도(슈퍼맨 원화 1 = Grok M4 재작화, 스러스터 빨간 점 제거, 데드버그 1→2 반복, 딥스 고정 강화): **반영 0**.
  슈퍼맨(엎드린 상태 팔 동작이 무너지고 끝이 끊김), 데드버그(팔다리 모두 바닥 자세가 다시 나옴, 발 잘림), 딥스(원화보다 깊게 숙이는 버릇),
  스러스터(덤벨이 얼굴에 번짐, 정강이 빨간 선 = 원화의 근육 결 표시가 따라 나옴). → 이 4종목 + L-싯은 **지금 앱의 Kling 애니메이션을 유지**하고 더 돌리지 않는다.
  이 모델이 약한 것: 엎드린/누운 자세의 팔다리 교차 동작, 깊이 제어(원화보다 더 가는 버릇), 머리 가까이 오는 소도구.
- 2026-11-24 **인형 틀(rig puppet) 시험 — 인클라인 푸시업 반영(rev 32).** 사람이 커졌다 작아졌다 한 원인 = 아래 자세 원화의 몸이 위 자세 원화보다 약 20% 작음(그걸 가운데에 고정).
  해결: 위 자세 원화 1장을 몸통·윗팔·아랫팔로 잘라 뼈 길이가 고정된 뼈대로 다시 세운 중간 자세 5장(`tools/art/rig_puppet.py`, 발끝 축 회전 14°, 손 고정, 팔꿈치 IK)을
  프레임 16·32·48·64·80 에 강도 0.35 로 고정(`rig_render.py`), 시작·끝은 원화 1(옆구리 빨강 회색 처리). 0.5 는 인형의 잘라 붙인 흔적(바닥 그림자 줄)이 따라 나옴 → 0.35.
  사용자 「3 좋아 최고화질로」 → `bake_ltx_loop.py --width 576 --quality 85 --fps 24`(1.2MB, 기본은 360/45/12). 다른 종목은 관절 좌표·조각 설정을 종목마다 넣어야 함.

## 2026-11-24 — rig guides for the other local-model loops (`rig_auto.py`)

The incline push-up method was made general. `tools/art/rig_auto.py` reads the joints off plate 1 with a
pose detector (MediaPipe pose landmarker, in `build/pose-venv`), cuts plate 1 into rigid parts by nearest
bone and re-poses them with fixed bone lengths. `rig_render.py --ex <id>` pins the five poses at 0.35.

- The detector reads front views and clean side views. It failed on the far plates of db_goblet_squat,
  db_rdl, kb_deadlift, kb_clean and db_front_raise, and on plate 1 of db_rdl and kb_clean. For those the
  far pose is given as bone turns in degrees (`deltas`) and plate-1 joints by hand (`A`) in `CFG`.
- Accepted and published (pack rev 33, 576 px / 24 fps): band_press, db_press, kb_press, inverted_row,
  db_goblet_squat, db_rdl, kb_deadlift, kb_clean, db_front_raise, bicycle_hold. Body size and foot position
  stay the same over all 12 review frames in each.
- db_press needed a second render: stray strokes left in the guide background showed up as smudges beside
  the arms. The background is now cleared of thin strokes near the figure.
- towel_row failed at 0.35 (three pulls instead of one, hands slide down the towel, face touches the post).
- towel_row retries: 0.5 gave one clean pull but carried stray marks behind the head (r2); with the cleaned
  background the marks went but torn white patches appeared on the calves and post (r3). Not installed —
  the app keeps the 2026-11-22 loop. Next try: paint the wall texture back under the figure instead of flat paper.
