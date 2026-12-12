# 2026-12-12 세션 닫음 — Grok 원화 모으기 중단점 (재개 메모)
- **결정(사용자 12-11)**: 영상 = **LoRA 없는 LTX(3090)** 에 Grok 원화(시작·중간·끝)를 넣어 생성. Kling·Grok 영상 안 씀. LTX LoRA 는 지웠고 재학습 안 함. Klein(FLUX.2 klein) LoRA 는 자세 0/9·빨간 근육 오류로 짐프리 그림에 안 씀(LoRA 는 `gx10:~/gymfree-klein/out_r32/` 에 남김).
- **Grok 은 12월 안에 최대한 많이**(사용자). M6 Chrome `--remote-debugging-port=9238 --user-data-dir=~/chrome-grok-gymfree`, world 계정. 12-11 12:50 이미지 크레딧 소진 → **12-15(화) 13:37 초기화**. 다른 아이디로 로그인해도 됨(사용자).
- 도구 `build/grok-batch/`(gitignore): `run_batch.py`(env `GROK_CDP_PORT=9238 JOBS=… OUT_DIR=…`, 받은 종목은 건너뜀, 크레딧 소진 문구에서 멈춤), 실행 `~/.venvs/gymart/bin/python run_batch.py`. 화면 흐름: imagine 업로드 → `/c/…` 채팅 주소, 요청당 1152×1728 한 장, ~70초.
- **받은 것(심사 전)**: `out_r38/` 65종목 끝(f3)·중간(f2) 130건 전부 · `out_mid26/` 2장짜리 35종목 중간(f15) 18종목 · `out_far5/` 먼 끝 그림 7종목(불가리안·페이스 풀 미수).
- **남은 대기열(순서대로)**: `jobs_mid26.json`→out_mid26(17 남음) · `jobs_far5.json`→out_far5(2) · `jobs_new_start.json`→out_new(**새 종목 233 시작 그림**, 목록 `new_candidates.json` — 조사 에이전트가 만든 것, 바탕 그림은 열어 보지 않고 골랐음) · `jobs_r38_t3/t2.json`→out_r38b(두 번째 후보 130) · `jobs_ai103_t3/t2.json`→out_ai103(기존 3장 종목 103 새로 받기 206). 묶어 돌리는 스크립트 `chain4_1211.sh`(out_new 를 먼저).
- 그 뒤: 받은 그림 리뷰 에이전트 심사(자세·크기·빨강 vs `motions.py`·기준선) → 원화 반영 → 3090 순서 오면(GPU 관리 세션에 먼저 알림, 문법 먼저) LTX → 클립 검토 → `publish_anims.py`. 새 종목은 시작 그림 통과 뒤 끝·중간 그림 요청.
- 닫을 때 지움: 스크래치패드, `.dart_tool/`, Grok Chrome 캐시(로그인은 유지). 다음 빌드 전 `flutter pub get`.

# 2026-12-09 짐프리 그림풍 LoRA 학습·시험 끝
- GX10 12-09 10:14 전처리, 10:27~18:10 학습 1500스텝(오류 없음, 재시도 없음). 결과 `gx10:~/ltx/out/gymfree/` — 최종 `checkpoints/step_01500/weights.safetensors`(327MB), 250스텝마다 저장 6개, 시험 영상 `samples/step_00NNNN_{1=스쿼트,2=푸시업}.mp4`.
- 시험(둘 다 학습 영상에 없던 동작, 첫 프레임 고정): LoRA 없을 때는 스쿼트의 빨간 기준선이 옆으로 밀리고 몸 위치가 흔들림 → 1500스텝은 기준선·발 위치가 고정되고 빨강 부위가 일정. 배경 밝기 깜빡임은 오히려 늘었다(프레임 간 배경 평균 차 1.5→4.3, 3.9→8.8) — 앱에 넣을 때 `flatten_paper()` 로 지워지는 부분. 750스텝은 깜빡임이 가장 커서 1500 을 쓴다.
- GX10 은 챗리쉬 차례로 넘김. 챗리쉬·TaxQA 세션이 ListAgents 에 없어 메시지를 못 보냄 → `gx10:~/ltx/GX10_QUEUE.txt` 에 메모, 사용자에게 전달 부탁.
- 다음(사용자 결정): PC 3090 ComfyUI 에 LoRA 를 올려 지금 방식(첫·끝 프레임 + 인형 틀)과 같은 종목으로 비교 → 낫다면 `ltx_animate.py` 에 연결. 3090·ComfyUI 는 문법 세션 것이라 그 세션과 순서 맞출 것.

# 2026-12-08 짐프리 그림풍 LTX LoRA — GX10 대기열에 넣음 (사용자 지시, 한자 세션 전달)
- 목적: LoRA 를 붙이면 지금 LTX 결과보다 그림풍이 일정한지 확인.
- 자료 `gx10:~/ltx/data/gymfree/`: 통과된 LTX 루프 19종목(576×864, 65프레임, 각 5벌) + 원화 1번 201장(정지 그림). 트리거 `gymfreeart style.`
- 설정 `gx10:~/ltx/gymfree.yaml`(한자 `kids.yaml` 과 같은 값, rank 32, 1500 스텝, 250 스텝마다 스쿼트·푸시업 시험 영상 — 0 스텝 영상이 LoRA 없는 기준).
- 대기 `gx10:~/ltx/run_gymfree.sh`(로그 `run_gymfree.log`): 한자 `run_lora.sh` 가 끝나고 다른 학습이 없고 가용 60GB↑ 일 때 전처리 → 학습. TaxQA 가 12-09 17시쯤 끝난 뒤 한자 2건 다음.
- GX10 순서(사용자 12-08 직접): 한자 → 짐프리 → 챗리쉬 → TaxQA. **각 세션은 LoRA 학습과 시험까지 완전히 끝낸 뒤 다음 세션에 알린다. 시각 마감 없음**(TaxQA 시작 시각도 없앰 — 모두 끝났다는 전달 뒤 시작). 짐프리 마감 장치는 내림(`gymfree_deadline.sh.off`). `run_gymfree.sh` 는 `run_lora.sh` 종료 + `~/ltx/HOLD_gymfree` 없음 + 다른 학습 없음 + 가용 60GB↑ 를 기다린다. **짐프리 학습·시험 영상 비교가 끝나면 챗리쉬 세션에 알릴 것.**
- 끝나면: `~/ltx/out/gymfree/` 의 시험 영상(0 스텝 vs 1500 스텝)을 비교해 사용자에게 보고. 좋으면 PC ComfyUI 에 LoRA 를 올려 `ltx_animate.py` 에 연결.
- 아직 한 번도 돌려 보지 않았다(전처리·학습 오류 가능) — 시작되면 `gymfree_pre.log`·`gymfree_train.log` 확인.

# 2026-12-03 세션 닫음 — 다음 할 일
1. 사용자가 「주머니 세기 시험」으로 실제 폰 측정 → R2 `poses/<uid>/` 의 `_motion_` 기록으로 `motion_rep_counter.dart` 임계값 조정.
2. 출시 방향 결정 대기(로그인 없는 첫 버전 여부, Play 개발자 계정). 도메인 구매 보류.
3. 보류: Grok(로그인 필요) 먼 원화 9종목, 3090 LTX 18종목(스크립트 재작성부터), Kling 교체.
4. 닫을 때 `.dart_tool/` 지움 → 다음 빌드 전 `flutter pub get`.

# 2026-11-30 빌드 94 — 주머니 세기 확대 + 숫자 읽어 주기 (사용자: "좀 발전시켜봐")

- **배경**: 비슷한 앱 조사 결과 카메라 세기+맞춤 계획은 Zing·Luvu·Form Coach 가 이미 한다. 워치 없이 **폰을 주머니에 넣고 세는 것**이 드문 지점이라 그쪽을 키우기로 함(도메인 구매·스토어 출시는 보류, 사용자 결정 대기).
- **카운터**(`logic/motion_rep_counter.dart`): 위아래(가속도) 외에 옆 방향 가속도·자이로 회전을 추가. `MotionFit.limb` 종목에서만 켠다. 가장 큰 신호 하나만 센다.
- **종목 분류**(`data/motion_fit.dart`): body(몸이 위아래) / limb(다리만: 레그 익스텐션·컬·프레스·레그레이즈 등 22종목) / still(팔만 — 주머니로 못 셈, 세트 끝에 탭). **동작 원리로 나눈 추정이지 실측이 아니다.**
- **숫자 읽어 주기**(`services/count_voice.dart`, flutter_tts): 끔/전부/마지막 3개/마지막만. 운동 시작 전 화면에서 고른다. iOS 는 다른 소리와 섞고 말할 때만 음악 볼륨을 낮춤, Android 는 오디오 포커스를 잡지 않음.
- **주머니 세기 시험**(프로필·설정 → 정보): 종목을 골라 해 보고 실제 횟수를 입력. 결과 목록 + 센서 기록(`<ms>_motion_<id>.gfpose`)이 관절 기록 폴더에 저장돼 「관절 기록 보내기」로 R2 `poses/<uid>/` 에 올라온다 → 이걸로 임계값을 조정할 것.
- **확인 안 된 것**: 실제 폰에서의 정확도 전부(시험은 합성 신호뿐), 걷기를 횟수로 세는 문제, 음악과 겹칠 때 음성 크기.
- **⚠ `build/` 안 그림 작업 폴더가 없어졌다(11-30 17:49 확인)**: `build/ltx-anim`(렌더 mp4·`fill_batch*.sh`·`rest3.txt`·`reseed.txt`), `build/new-ex`(`ingest.py`·jobs·accepted.json), `build/ai-anim`(Kling 클립 캐시)이 11-26~11-30 사이 이 세션 밖에서 지워졌다(누가 지웠는지 기록 못 찾음). 설치된 `art/anim`·`art/plates`·`tools/art` 는 git 에 있어 무사. 아래 11-25 절의 `build/…` 명령은 스크립트부터 다시 만들어야 한다(목록은 그 절에 적혀 있음, Grok jobs·결과는 M4 `~/gym-free-grok/batch/` 에 남음). Kling 클립은 다시 구우려면 재결제.
- **출시 전 필수**(조사 때 확인): `AuthService.devAutoLogin` 끄기 + 비밀번호 교체(공개 저장소 APK 에 들어 있음), 스토어 빌드에서 자체 업데이트(REQUEST_INSTALL_PACKAGES) 빼기, 개인정보처리방침.

# Grok 사용 규칙 (2026-11-09~10 허브 공지 `~/logs/rc/RELAY_grok_20261109.md` 요약 — 아래 옛 Grok 서술보다 우선)

- 계정: M4 uk 크롬(:9231)에 옛 계정 재로그인. 우리 크롬(:9223)에서 쓰려면 먼저 쿠키 동기화 —
  `ssh macmini4 /usr/bin/python3 ~/talkverse-uk/tools/grok_cookie_sync.py 9231 <포트>`(M4 도구, 값은 출력 안 됨. M6 크롬 포트를 M4 에서 닿게 하는 방법은 쓰기 전에 확인).
  uk 의 방은 건드리지 말 것. 한자 세션은 대행 안 함 — 직접 처리.
- 모델은 '전문가'(`~/talkverse-uk/tools/grok_mode.py <포트>`, M4, 또는 화면 모델 단추).
- 답은 **보낸 뒤 3분까지만** 기다리고 넘으면 생성 중지(참고 vi `tools/grok_stop.py`). 보내기 단추 aria-label 이 '보내기'로 바뀜, 끝 판단은 답 길이가 20~30초 그대로일 때.
- 프롬프트 최소화: 규칙은 첫 메시지(또는 문서)에 한 번, 이후 채팅은 한 줄. `docs/grok-prompt-uxui.md` 는 첫 메시지용(길지만 한 번만 보냄).

# 릴리스 규칙 (2026-11-07, 한국어앱 세션이 전달한 사용자 지시 — 모든 앱 공통)

- 앱을 고치면 안드로이드(Zealot)와 iOS(TestFlight)를 **항상 한 번에** 개발·빌드·업로드한다("IOS 안드 항상 한번에 개발 testflight푸쉬까지 항상"). 안드로이드만 올리고 iOS 를 미루지 말 것. 보고에는 Zealot 주소와 TestFlight 빌드 번호를 함께 적는다.

# 그림 갤러리 + 원화 리뷰 = 한 페이지 (2026-11-02)

- **https://talkverse.uk/gym-free-gallery/** — 172종목 원화·애니메이션(앱과 같은 릴리스 팩) 보기 + 종목을 눌러 리뷰완료/재작업+사유 저장(D1 `gymfree_review`, Kling 종목은 kind `clip`, 나머지 `plates`).
  옛 `/gym-free-review/` 는 이 주소로 넘어가는 껍데기만 남김. 데이터 재생성 = `~/.venvs/gymart/bin/python tools/art/build_gallery_page.py` → `cd ~/talkverse-uk && npx wrangler deploy`.
  `build_review_page.py` 는 삭제(GATE·GROK 목록은 낡아서 버림 — 아래 옛 서술의 그 이름은 이 스크립트로 읽을 것).

# Grok 애니메이션 시험 → 반영 (2026-10-27) — 아래 옛 서술보다 우선

- **방식**: Grok Imagine 영상(720p·6초·2:3)에 **원화 ①만** 넣고 "한 동작 하고 ①로 돌아와 끝" 프롬프트 → 루프 하나를 `anim.webp` 로 굽는다.
  도구 `tools/art/grok/`: `batch.sh [ids]`(클립+굽기+시트 `build/grok-sheets/`) → 리뷰 에이전트 검토 → `install.py <ids>`(`ai.json` backend grok) → `publish_anims.py`.
  종목별 동작 문장 `tools/art/grok/reps.json`. 크롬은 **Gym Free 전용 :9223**(프로필 `~/chrome-grok-gymfree`) — 한자 세션의 :9222 는 건드리지 말 것.
  두 장(시작+끝)을 넣는 모드는 끝 프레임을 안 지켜서 안 씀.
- **결과**: 게이트 대기 41종목 중 Grok 통과 19(handstand_hold·reverse_crunch·reverse_lunge·sumo_squat·hindu_pushup·kb_halo·kb_snatch·squat_hold·
  band_chest_press·band_deadlift·band_face_pull·band_upright_row·db_floor_press·db_goblet_lunge·db_renegade_row·db_snatch·db_sumo_deadlift·
  band_pull_through·db_arnold_press) + Kling 3(kb_turkish_getup·db_front_raise·db_fly_floor — 게이트 통과, 동작 문장 수정). **팩 rev 22**, AI 애니 95종목(Kling 76·Grok 19).
- **Grok 이 못 하는 것**: 옆으로 벌리기·슈러그처럼 "흔한 동작과 헷갈리는" 동작(다른 운동으로 바꿔 버림), 기구 모양 유지(일립티컬·스테퍼가 녹음),
  위로 큰 동작의 화면 밖 이탈, 빨강 번짐. 프롬프트를 세게 고친 2차도 14 중 1만 통과.
- **남은 19종목 = 원화부터 다시**(Kling 게이트 탈락, 사유 `build/kling-gate8/`·`kling-gate9/` 의 에이전트 판정 — 요지):
  broad_jump(선 위치·공중 자세) · skater_jump(옆 점프가 아님) · crab_walk(손이 안 움직임·코어 빨강 ①만 없음) · crunch(①높이 어긋남·②③ 같음) ·
  fire_hydrant(①②같음·③ 뒤차기) · nordic_curl(각도 작음·엉덩이 접힘) · side_lunge(발 미끄러짐·빨강 바뀜) · bird_dog_crunch(③ 다른 자세) ·
  side_plank_hip_dip(엉덩이 높이 같음) · l_sit(엉덩이가 안 뜸) · band_glute_bridge(빨강 번짐·②③ 같음) · db_shrug(자세 같음·빨강 바뀜) ·
  db_step_up(③ 상자 바뀜) · db_thruster(선·빨강·크기) · m_elliptical(빨강) · m_stepper(세 장 같음) · kb_windmill(배경·빨강) ·
  band_lat_pulldown(고정점 바뀜) · band_woodchop(기둥 바뀜·자세). → Grok 이미지로 원화 재요청 → 게이트 → Kling(또는 Grok 영상).
- **Kling 유닛**: 10-27 실측 talkverse.lab 847.6(이번에 약 11 사용), **10-30 만료**. jhaha84 0. 키는 Doppler `keys/prd` `KLING_TALKVERSE_LAB_API_KEY`
  (`KLING_API_KEY=$(doppler secrets get … --plain) APIS_DIR=/nonexistent python tools/art/ai_animate.py --backend kling --install <ids>`).
- 리뷰 페이지 `build_review_page.py` 의 `GATE` 목록은 안 고침 — 완료 판정은 `ai.json` 으로 자동(다시 돌릴 때 GATE 에서 22종목 빼기).
- **원화 재요청 35~37차 결과(10-27~28)**: Grok 이미지 편집(`tools/art/grok/plates_batch.py plates_r3N.json` → `gate_notes.py` → 리뷰 에이전트 → `install_plates.py`)으로
  19종목 중 **7종목 반영** — l_sit·band_lat_pulldown·crunch·band_glute_bridge·db_thruster·m_elliptical(Kling 루프) + m_stepper(Kling 이 기구를 두 번 녹여서 새 원화로 광학 흐름).
  **팩 rev 24**, 커밋 da03778·e6fcc4d.
- **남은 12종목은 보류(옛 애니메이션 그대로)**: db_shrug·fire_hydrant·nordic_curl·side_lunge·bird_dog_crunch·side_plank_hip_dip·db_step_up·kb_windmill·
  band_woodchop·broad_jump·skater_jump·crab_walk. 3회 연속 게이트 0~부분 통과 — Grok 편집은 입력을 그대로 돌려주거나(슈러그·힙딥·크랩워크 ③), 다른 운동으로 바꾸거나
  (노르딕 → 선 자세, 버드독 팔다리 3개), 상자·고정점·발 위치를 옮긴다. 37차 판정 요지와 부분 통과(woodchop ②, broad_jump ②, skater_jump ②, kb_windmill 자세)는
  `build/grok-plates/<id>/f*-0.jpg`(37차)·`f*-r36.jpg`. woodchop 문장은 좌우가 반대(기둥은 그녀 왼쪽 뒤, 오른쪽 아래로 찍음) — 다시 할 때 고칠 것.
- **Kling 한 장 방식 시험(실패)**: `tools/art/kling_rep.py`(처음=끝=원화 ①, `reps.json` 동작) — db_shrug 는 사이드 레터럴 레이즈로 바뀌고
  side_plank_hip_dip 은 엉덩이가 거의 안 움직이고 크기가 변함. Grok 영상과 같은 한계라 더 쓰지 않음. 이번에 Kling 약 30유닛 사용.
- **Grok 페이지 바뀜(10-27)**: 입력창 Enter·마우스 클릭으로 제출이 안 된다 → `img_edit.py`·`full_clip.py` 는 JS `button[type=submit].click()` 으로 제출.

---

# Supabase → Cloudflare 이관 끝 (2026-10-26) — 아래 옛 서술보다 우선

- **Gym Free 는 Supabase 를 더 쓰지 않는다.** 서버 = Worker `gymfree-api`(`cloudflare/`, https://gymfree-api.talkverse-lab.workers.dev) + D1 `gymfree-db`. 자세한 것은 `docs/CLOUDFLARE_MIGRATION.md`.
- 원화 리뷰 기록도 같은 D1 의 `gymfree_review` — 읽기 `curl https://talkverse.uk/api/gymfree-review`(talkverse-uk Worker, 종목별 최신 행이 유효). 페이지는 talkverse.uk 세션이 배포함.
- `supabase/` 폴더는 지웠다. 트레이너 마켓플레이스 스키마 원본이 필요하면 `git show 3f29d2e:supabase/migrations/20260913_trainer_marketplace.sql`.
- **빌드 79 배포(10-26, M6 빌드)**: Zealot `https://apps.talkverse.uk/VB8OX/130`, `gym-free-releases` latest(app-latest.apk·latest.json), PC `D:\OneDrive\app project\gym-free\`. CI 79·80 은 analyze·test·APK 빌드 통과, 업로드 단계만 `RELEASE_TOKEN` 없음으로 실패(예전과 같음).
- **M6 빌드 멈춤 해결(10-26)**: Flutter 캐시의 `impellerc` 가 실행 시작(`_dyld_start`)에서 멈췄다 — 같은 바이트의 새 파일로 바꿔 끼우니(`cp -p` 후 `mv`) 풀림. `flutter test` 멈춤도 같은 증상이면 그 바이너리(예: `dartaotruntime`)에 같은 처방.
- Supabase 프로젝트 `gym-free`(fxblyawzjtchsdzujawp)는 **2026-10-26 사용자가 삭제함**(옛 서버 기록·스케줄 변경 이력은 버림, 폰 기록은 새 서버로 다시 올라감). 공용 `jqtwqz…` 의 Gym Free 몫도 없음.

---

# Zealot 설정 — 확인 필요 (2026-10-11)

- 설정만 끝남(`tools/zealot_push.sh`, 앱이름 "Gym Free", `CLAUDE.md` 릴리스 루틴에 기록). 빌드·업로드는 아직 안 했다.
- **빌드 번호 정하기**: `pubspec.yaml` 은 `1.0.0+1` 고정이고 번호는 CI 실행 번호를 써 왔다(배포본 54, 최근 CI 실행 78). 맥에서 빌드해 Zealot 에 올릴 때 쓸 번호 규칙을 정해야 한다 — 제안: 그때의 최근 CI 실행 번호 + 1(지금이면 79). 폰에 깔린 54 보다 크기만 하면 덮어 설치된다.
- **맥 Flutter 는 3.47.6, CI 는 3.41.7**: 맥 빌드본을 그대로 Zealot 에 올릴지, CI 가 만든 APK 를 받아 올릴지. 맥에서는 `flutter test` 가 멈추는 문제가 있어 시험은 CI 에 맡기고 있다.
- 서명 키는 확인 끝 — 맥의 키와 배포된 빌드 54 가 같은 인증서라 덮어 설치에 문제 없음.

---

# 다음에 할 내용 (2026-10-11)

## 2026-11-26 Grok 작업 중지 (사용자 지시, uk 가 전 세션에 전달: "모든세션전달 그록 작업 중지")
- **Grok 은 사용자가 다시 하라고 할 때까지 보내지 않는다**(그림·영상 프롬프트 전부, 짐프리 포함). 지시를 받은 시점에 짐프리 Grok 배치·M4 크롬(9243)은 돌고 있지 않았다.
- 멈춘 지점: 끝 그림 재작업 4차(`build/new-ex/jobs_far4.json`, 7종목)까지 끝. 반영 2종목(m_barbell_row, band_straight_arm_pulldown). **남은 것(미전송)**: 끝 그림 5종목 cossack_squat·db_side_bend·db_bulgarian_split_squat·m_face_pull·db_overhead_triceps_ext, 두 장 모두 4종목 m_overhead_press·m_straight_arm_pulldown·db_reverse_fly·toes_to_bar, 옛 기구 원화.
- Grok 이 필요 없는 일(3090 LTX 렌더 18종목)은 이 지시와 무관 — 아래 11-25 목록대로.
- 11-25 밤 로컬 FLUX.2 klein 4B 시험(사용자 지시): 참고 그림을 주면 화풍은 지키지만 자세를 바꾸지 못함(28장 중 사용 가능 0). 결과 PC `E:\models\flux_gymfree\`. 끝 그림 대체 수단으로는 부적합.

## 2026-11-25 중단 지점 (사용자: "내일까지 쉽세")

- 배포: 빌드 93(Android Zealot + iOS TestFlight), 애니메이션 팩 rev 37. 신규 32종목 반영.
- LTX(3090) 결과: 선별분 37종목 중 2, 신규 28종목 중 6 통과 → AI 영상 8종목
  (m_incline_press, m_lateral_raise, prone_y_raise, db_skull_crusher, db_hip_thrust, db_deadlift, m_barbell_squat, kb_high_pull).
  옛 기구 원화는 시작·끝 그림이 서로 달라 대부분 탈락 — 원화 재작업이 먼저.
- 내일 3090(문법 세션에 「3090 요청」 → 「시작하세요」 뒤):
  1. `build/ltx-anim/fill_batch.sh 9999 $(cat build/ltx-anim/rest3.txt) >> build/ltx-anim/fill3.log` (신규 4 + 새 끝 그림 2)
  2. `SEED=31 build/ltx-anim/fill_batch_seed.sh 9999 $(cat build/ltx-anim/reseed.txt) >> build/ltx-anim/fill4.log` (재시도 12, 문장은 `tools/art/ltx_screen.json`)
  3. X_s*.jpg 를 검토 에이전트(전체 크기, 8개씩)로 심사 → 통과분 `bake_ltx_loop.py … --install` → `publish_anims.py` → 커밋. 끝나면 free + 「3090 끝」.
  ComfyUI 는 PC 램이 1~2GB 로 떨어지면 멈추거나 "aimdo memory compile error" 로 죽는다(문법 세션이 재시작).
- 끝 그림 재작업(M4 Grok, `build/new-ex/jobs_far4.json` 방식): 탈락 5 — cossack_squat, db_side_bend(발만 밀림), db_bulgarian_split_squat,
  m_face_pull, db_overhead_triceps_ext. 양쪽 다 새로 필요: m_overhead_press, m_straight_arm_pulldown, db_reverse_fly, toes_to_bar(중간 그림).
- 바뀐 썸네일 2장(m_barbell_row, band_straight_arm_pulldown thumb-2)은 다음 앱 빌드에 들어감.
- 미확인: 실제 폰에서 신규 종목 재생·횟수 세기. 그 뒤: Kling 교체, 옛 원화 재작업.

## 현재 상태
- **원화**: 172종목 전부 있음. Grok 29~33차까지 반영 — 29~32차 35종목·68프레임(`ff42c08`), 33차 7종목·16프레임(`3bdd52b`).
  판정 근거는 `docs/grok-prompt-round33.md`·`round34.md` 머리말, 비교 시트 `build/grok29_32_sheets/`·`build/grok33_sheets/`(git 밖).
- **애니메이션**: Kling(AI) 73종목, 나머지 99종목 광학 흐름. **팩 rev 20 게시됨**(Kling 7차 5종목 + 이번 42종목 광학 흐름 재생성).
- **git**: gym-free `main` = origin 과 같음(마지막 커밋 = `build_review_page.py` + `gymfree_review` 마이그레이션). 커밋 안 한 것:
  `analysis_options.yaml`·`ios/Flutter/Debug.xcconfig`·`Release.xcconfig`(이 세션 작업 아님 — 그대로 둠), `.claude/`·`RELAY_from_mac_control.md`(맥제어 세션이 둔 것).
- **APK**: 마지막 릴리스는 **빌드 54 그대로**. 그 뒤 썸네일 84장이 바뀌었는데 새 APK 는 안 나감(아래 "대기 중" 1번). CI run 76 에서 analyze·test·APK 빌드는 통과.
- **CI 테스트 수정**(`8b837c9`): 원화/애니 수정 시각 비교에 30초 여유(checkout 순서 때문에 무작위 실패하던 것).
- **리뷰 페이지**(신규, 한자 리뷰와 같은 방식): `~/talkverse-uk/public/gym-free-review/`(index.html·data.json·img/, talkverse-uk 로컬 커밋 `71aee47`) —
  **아직 배포 안 됨**. 구역 4개: Kling 전 게이트 39 / Grok 대기 12 / 광학 흐름 48 / Kling 완료 73. 리뷰완료·재작업+사유 → D1 `gymfree_review`(10-26 이관, 위 맨 위 절).
  데이터 재생성 = `~/.venvs/gymart/bin/python tools/art/build_review_page.py`(원화·Grok 라운드가 바뀌면 스크립트 안 `GATE`·`GROK`·`NOTES`·`GROK_ROUND` 갱신 후 실행).
- **Grok 34차 프롬프트**: `docs/grok-prompt-round34.md`(12종목, "남는 프레임을 복사해 한 부위만 바꿔" 방식). 노트북 바탕화면·`C:\Users\Johnjeon\gym-free\docs\` 에도 복사해 둠. **전송 여부 미확인.**
- **Kling 유닛**: 10-02 기준 talkverse.lab 키 975.6(1,000유닛 팩, **10-30 만료**, 한자와 공용 — gym-free 몫 450~530). 그 뒤 실측 안 함.

## 남은 일 (순서대로)
1. 사용자가 리뷰 페이지 배포(아래 대기 2번) → 게이트 39종목 리뷰 → `gymfree_review` 에서 `status=ok` 인 종목 읽기
   (`curl https://talkverse.uk/api/gymfree-review` — 종목별 최신 행이 유효).
2. 리뷰완료 종목만 Kling: 배치 전 유닛 실측 → `motions.py` 의 `pairs` 가 새 원화와 맞는지 확인(원화가 바뀐 종목은 문장 수정 필요할 수 있음) →
   `APIS_DIR=~/apis-tools ~/.venvs/gymart/bin/python tools/art/ai_animate.py --backend kling --install <ids>`(2종목씩) → `review_sheet.py` 로 클립 검토 → `publish_anims.py` → 커밋·푸시.
   사용자 리뷰가 없으면 CLAUDE.md 의 기존 방식(Opus 리뷰 에이전트 2개 게이트)으로 대신할 수 있음.
3. 재작업으로 표시된 종목 + Grok 34차 결과(커밋 해시를 사용자가 알려 줌) → 지금까지와 같은 순서:
   `build/grok29_32_src`(Grok 저장소 sparse clone)에서 `git pull` → 비교 시트 → 나은 프레임만 `art/plates/` → `thumbs.py`·`interpolate.py --force` → 커밋·푸시 → `publish_anims.py` → `build_review_page.py` 재실행.
4. 헬스기구 ~40종목(리뷰 페이지 3구역)도 같은 게이트 → Kling. 팩 만료(10-30) 전에 쓸 수 있는 만큼.
5. APK: `RELEASE_TOKEN` 이 생기면 푸시만으로 CI 가 올림. 없으면 대기 1번의 다른 방법.

## 주의할 점
- (10-26 이후 Supabase 를 안 쓴다 — `.claude/settings.local.json` 의 Supabase MCP 차단은 남아 있어도 무해.)
- **`npx wrangler deploy`(talkverse-uk)는 자동 모드가 막는다**(Production Deploy) — 사용자가 실행. talkverse-uk 는 origin 보다 46커밋 앞서 있고 대부분 다른 세션 것이라 **푸시하지 않았다**.
- **gh 계정**: 맥에 talkverselab·gpyungbusan 둘 다 로그인, 활성 계정이 gpyungbusan 일 때가 있다 → 전역 전환 말고 명령마다
  `GH_TOKEN=$(gh auth token --user talkverselab) git push …`(`publish_anims.py`·`gh release`·Grok 저장소 pull 도 같은 방식). 이 토큰에는 **`workflow` 권한이 없어** `.github/workflows/` 변경은 푸시가 거부된다.
- **맥 Flutter 3.47.6**(프로젝트 고정은 3.41.7): `flutter analyze` 는 되고(기존 코드에 `onReorder` deprecated info 1건), `flutter test` 는 objective_c 훅 컴파일에서 멈춘다(샌드박스 밖에서도) → 테스트는 CI 로 확인.
  `flutter` 를 돌리면 `ios/Flutter/*.xcconfig` 가 바뀌니 커밋에 섞지 말 것.
- zsh 에서 `$IDS` 같은 공백 문자열 변수는 한 덩어리로 넘어간다 → 배열(`IDS=(${(f)"$(…)"})`)로. macOS 에는 `timeout` 명령이 없다.
- 원화를 바꿀 때는 그 종목에 `art/anim/<id>/ai.json` 이 있는지 먼저 확인(있으면 Kling 클립과 원화가 어긋남). 이번 42종목은 모두 없었음.
- 게이트에서 다시 볼 것으로 적어 둔 종목(리뷰 페이지 사유 칸에 미리 넣음): broad_jump·band_pull_through(빨간 선 위치), db_shrug ③(삼각근 빨강),
  kb_turkish_getup ③(왼다리 굽음), fire_hydrant ①②·sumo_squat ③·side_plank_hip_dip·db_renegade_row(차이 작음), db_snatch ②(컬 자세), band_woodchop ③.

## 대기 중인 사용자 확인 사항
1. **APK 릴리스 방법**(둘 중 하나): ① gym-free 저장소 시크릿 `RELEASE_TOKEN` 등록(`gym-free-releases` Contents 읽기·쓰기만 가진 fine-grained PAT)
   ② 맥에서 `gh auth refresh -h github.com -u talkverselab -s workflow` → 워크플로에 APK 산출물 보관 단계를 넣고 받아서 수동 업로드.
2. ~~리뷰 페이지 배포~~ — 11-02 `/gym-free-gallery/` 로 합쳐 배포함.
3. ~~시험 행 삭제~~ — 10-26 D1 이관으로 필요 없어짐.
4. **Grok 34차 전송** 후 커밋 해시 알려 주기.
5. 게이트 39종목 리뷰(리뷰완료/재작업) — 끝나면 Kling 시작.

---

# HANDOFF — Gym Free 그림·애니메이션 파이프라인 (2026-10-02, 10-10 갱신)

## 0. 2026-10-10 갱신 (아래 1~3절보다 우선)
- **Grok 29~32차 반영 완료**(Grok 커밋 dab1849·4c344f8·af72056·b91ce91, 51종목): 35종목·68프레임 채택, 16종목 기존 유지.
  판정·채택 목록은 `docs/grok-prompt-round33.md` 머리말과 `build/grok29_32_accept.txt`. 커밋 `ff42c08`.
- **푸시 완료**(9924ac2·d6af720·ff42c08·8b837c9), **애니메이션 팩 rev 19 게시**(Kling 7차 5종목 + 이번 35종목).
- **CI 테스트 수정**(`8b837c9`): `exercise_illustration_test`의 원화/애니 수정 시각 비교가 checkout 순서 때문에 무작위로 실패했다(run 74). 30초 여유를 둠.
- **다음 할 일**: ① Grok 33차 전송(`docs/grok-prompt-round33.md`, 19종목) ② 반영한 35종목으로 리뷰 게이트 → Kling(팩 10-30 만료)
  ③ 헬스기구 ~40종목 게이트.
- **맥 gh 계정**: talkverselab·gpyungbusan 둘 다 로그인돼 있고 다른 세션이 활성 계정을 gpyungbusan 으로 바꿔 둘 때가 있다.
  전역 전환 대신 명령마다 `GH_TOKEN=$(gh auth token --user talkverselab) git push …`(publish_anims.py·gh release 도 같은 방식).
- **맥 Flutter 3.47.6**(Homebrew, 프로젝트 고정 3.41.7 아님): `flutter analyze` 는 되지만 `flutter test` 는 objective_c 훅 컴파일
  (`dartaotruntime`)이 시작하자마자 멈춘다(샌드박스 밖에서도). 테스트·APK 는 CI(또는 노트북)로 확인. 디스크 여유 ≈48GB.

이 문서는 세션(노트북 ↔ 맥미니)을 옮겨 다니며 이어서 작업하기 위한 인수인계 메모다.
배경 지식은 `CLAUDE.md`(「부드러운 재생 2 — AI 영상」 절)와 `docs/grok-prompt-round29.md` 머리말에 있다.

## 1. 지금 상태

| 항목 | 값 |
|---|---|
| 카탈로그 | 172종목, **전부 원화 있음**(일립티컬·스텝 머신은 25차에서 들어옴) |
| AI(Kling) 애니메이션 | **73종목**(`art/anim/<id>/ai.json`), 나머지 99종목은 광학 흐름 |
| 애니메이션 팩 | 게시된 rev **18**. 로컬 커밋 `9924ac2`(밴드 스쿼트·밴드 컬·해머 컬·바이시클 홀드·밴드 레터럴 레이즈 5종목)는 **아직 게시·푸시 안 됨** → rev 19 예정 |
| APK | 빌드 **54** 릴리스 업로드 완료(폰 미연결이라 adb 설치는 안 함). 다음 빌드 번호 55 |
| 테스트 | `flutter analyze` 클린, 테스트 94건 통과(빌드 54 기준) |
| Kling 유닛 | talkverse.lab 키 **975.6**(1,000유닛 팩, 2026-09-30 구매, **10-30 만료**, 한자 프로젝트와 공용 — gym-free 몫 450~530) + jhaha84 키 2.8 |
| Grok | 29~32차 프롬프트(`docs/grok-prompt-round29~32.md`, 49종목) 전송 대기. **커밋 `b91ce91` 미확인** |

## 2. 막혀 있는 것 (맥미니 세션 기준)

- 맥의 `gh`가 **`gpyungbusan` 계정**으로 로그인돼 있어 private 저장소(`talkverselab/gym-free`, Grok 저장소 `talkverselab/yonder-pilot-lagoon-lark`)를 못 읽고, `git push`도 "Repository not found". **`talkverselab` 계정으로 바꿔야 한다**:
  - 노트북 PowerShell(직접 연 창)에서 `gh auth token | ssh talkverse@100.73.137.80 "gh auth login --with-token; gh auth setup-git; gh auth status"`
  - 또는 맥에서 `gh auth login -h github.com -p https -w` 후 `gh auth switch -u talkverselab`.
- 노트북·PC에 SSH로 들어가서 `gh`/`git`을 쓰는 건 **안 된다**(Windows 자격 증명 저장소가 SSH 세션에서 안 열림 → "token invalid").
- 맥 디스크 여유 ≈5GB → Flutter·Android SDK 설치 불가. **APK 빌드는 노트북에서만**(또는 `RELEASE_TOKEN` 시크릿을 넣어 CI가 올리게).

## 3. 다음 할 일 (순서대로)

1. **푸시 + 팩 게시**: `git push origin main` → `python tools/art/publish_anims.py`(rev 19). 썸네일은 안 바뀌었으니 APK 재빌드 불필요.
2. **Grok 커밋 `b91ce91` 확인**: `CLAUDE.md`·메모리의 재개 절차대로 — 프레임 내려받기(`build/grok<N>/`) → 정리된 프레임으로 큰 시트(3종목/장) → 기존 원화와 프레임 단위 비교 → 나은 프레임만 `art/plates/`에 복사 → `thumbs.py`·`interpolate.py --force` → 테스트 → 팩 게시 → 커밋·푸시 → **썸네일이 바뀌면 노트북에서 APK 빌드·업로드**.
3. **리뷰 게이트**: 반영한 종목으로 `build/kling-review<N>/{a,b}/`에 시트·`motions.txt`·`ids.txt`를 만들고 Opus 에이전트 2개에 검토시킴(5개 체크, `PASS/FAIL/SUMMARY` 형식). 통과율 25~30%.
4. **Kling**: 통과 종목만 `APIS_DIR=~/apis-tools ~/.venvs/gymart/bin/python tools/art/ai_animate.py --backend kling --install <ids>`(맥) / 노트북은 `python tools/art/ai_animate.py …`(키는 `OneDrive\APIs\_KEYS_paid.env`). 배치 전 잔여 유닛 실측, 2종목씩 백그라운드. `review_sheet.py <ids>`로 클립 검토, 이상한 쌍은 `rejected/`로 옮기고 재실행(두 번 실패 → `ai.json` 삭제 + `interpolate.py --force`). 게시 → 커밋.
5. 탈락분은 다음 Grok 라운드 문서(33차~)로.
6. 헬스기구 ~40종목(아직 게이트 안 돌림)도 같은 순서로. 팩 만료(10-30) 전에 쓸 수 있는 만큼.

## 4. 기계별 준비 상태

| | 노트북(Windows) | 맥미니 |
|---|---|---|
| repo | `C:\Users\Johnjeon\gym-free` | `~/gym-free` |
| Python(cv2·numpy·PIL·requests) | 시스템 `python` | `~/.venvs/gymart/bin/python` |
| Kling 키 | `OneDrive\APIs\_KEYS_paid.env` | `~/apis-tools/_KEYS_paid.env` → `APIS_DIR=~/apis-tools` |
| gh(talkverselab) | 대화형 창에서만 OK | **계정 교체 필요**(위 2절) |
| Flutter/APK | OK | 불가(디스크) |
| adb | `C:\Users\Johnjeon\AppData\Local\Android\Sdk\platform-tools\adb.exe` | — |

## 5. 결정 사항 (바꾸지 말 것)
- 머슬업은 원화 2장으로 확정, 매달리기(dead_hang)는 정지 종목이라 광학 흐름 유지.
- 출시 후 업그레이드(유료 유닛 아까움): 옛 빨간 선이 남은 초기 17종목 재생성, 한다리 브릿지 ③, 이동 작은 기구 종목의 광학 흐름 유지 여부.
- Kling 전에는 반드시 리뷰 에이전트 게이트. 시크릿 값은 어디에도 적지 않는다.
