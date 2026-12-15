# 짐프리 운동 204개 — 그림 리뷰와 설명 보완 (2026-12-15)

리뷰 가이드(2026-12-13)에 따라 운동 204종목의 원화 579장과 애니메이션 204개를 종목마다 열어 보고, 설명을 한국어·영어로 새로 썼습니다. 기준 커밋은 main `261d348` 이고, 애니메이션은 릴리스 `anim-manifest.json` rev 37 과 같은 파일입니다.

## 집계

| 항목 | 수 |
|---|---|
| 통과 | 22 |
| 수정 | 182 |
| └ `art/fix/` 에 이미 있는 종목 | 21 (그중 19종목은 새 문제도 있음) |
| └ 새로 찾은 종목 | 161 |
| └ 원화는 괜찮고 애니메이션 잔상만 문제인 종목 | 10 |
| 수정 항목 수 | [신규] 546 · [기존] 28 · 그 밖에 (참고) 174 |
| 자극 부위·난이도 고칠 값 제안 | 13 |
| 설명과 그림이 어긋난 종목 | 59 |

- `art/fix/` 21종목은 모두 메모에 적힌 문제를 지금 그림에서 다시 확인했습니다. 메모와 조금 달라진 곳은 해당 종목의 그림 줄에 적었습니다.
- 12프레임·24프레임 애니메이션 93개는 원화 두세 장을 겹쳐 넘기는 방식이라, 팔다리나 기구가 움직이는 구간에서 반투명하게 둘로 겹쳐 보입니다. 이 93종목은 모두 수정으로 적었습니다. 프레임이 많은 애니메이션(48프레임 이상)은 대체로 이어지지만 색 튐·인물 튐이 있는 종목은 따로 적었습니다.
- 통과 22종목: `db_goblet_squat`, `good_morning_bw`, `bear_crawl_hold`, `crunch`, `reverse_crunch`, `v_up`, `reverse_lunge`, `jumping_jack`, `band_glute_bridge`, `db_lunge`, `db_rdl`, `db_floor_press`, `db_front_raise`, `tuck_jump`, `bicycle_hold`, `db_goblet_lunge`, `band_deadlift`, `kb_goblet_squat`, `db_deadlift`, `kb_high_pull`, `m_ab_crunch`, `m_barbell_squat`
- 애니메이션만 문제인 10종목(원화를 다시 그릴 필요 없이 다시 굽기만): `flutter_kick`, `cossack_squat`, `toe_touch_crunch`, `toes_to_bar`, `band_good_morning`, `band_front_raise`, `db_concentration_curl`, `db_overhead_triceps_ext`, `split_squat`, `kb_goblet_lunge`

## 먼저 볼 것 — 따라 하면 다칠 수 있거나 다른 운동으로 읽히는 그림

- `m_hip_thrust`, `db_hip_thrust`, `hip_thrust_bw`: 벤치를 날개뼈가 아니라 머리·목으로 받치는 자세
- `m_back_extension`: 인물이 기구에 거꾸로 올라가 있어 골반 받침이 몸 뒤에 있음
- `db_skull_crusher` F2: 덤벨 끝이 이마에 닿아 있음
- `db_bent_row` F3: 팔꿈치가 반대로 꺾여 덤벨이 머리 위에 있음
- `dead_bug` F2·F3: 팔이 세 개, 굽힌 무릎이 사라짐
- `band_face_pull`: 바닥에 앉아 발에 건 밴드를 이마 앞으로 당기는 다른 동작
- `m_incline_press`, `m_decline_press`, `m_chest_press`, `m_triceps_extension`, `m_tbar_row`: 기구가 없거나 다른 기구
- `m_deadlift` F2, `m_smith_deadlift` F2: 손이 바를 잡지 않음
- `m_leg_curl`, `single_leg_bridge`, `db_row`, `kb_row`: 빨강이 반대쪽 근육이나 쉬는 팔다리에 칠해짐
- `chair_dip`: F2와 F3 순서가 뒤바뀜 / `kb_windmill` F3: 좌우가 뒤집힘

## 파일

| 파일 | 종목 |
|---|---|
| `01_squat__bird_dog.md` | squat ~ bird_dog |
| `02_superman__mountain_climber.md` | superman ~ mountain_climber |
| `03_hollow_hold__sumo_squat.md` | hollow_hold ~ sumo_squat |
| `04_jump_squat__band_face_pull.md` | jump_squat ~ band_face_pull |
| `05_band_lat_pulldown__side_plank_hip_dip.md` | band_lat_pulldown ~ side_plank_hip_dip |
| `06_inchworm__db_arnold_press.md` | inchworm ~ db_arnold_press |
| `07_db_fly_floor__kb_goblet_squat.md` | db_fly_floor ~ kb_goblet_squat |
| `08_kb_deadlift__db_hip_thrust.md` | kb_deadlift ~ db_hip_thrust |
| `09_db_russian_twist__m_seated_row.md` | db_russian_twist ~ m_seated_row |
| `10_m_assisted_pullup__m_hack_squat.md` | m_assisted_pullup ~ m_hack_squat |
| `11_m_abductor__m_smith_overhead_press.md` | m_abductor ~ m_smith_overhead_press |
| `12_m_smith_shrug__m_front_squat.md` | m_smith_shrug ~ m_front_squat |

## 읽는 법

종목마다 가이드의 답 형식 네 줄입니다.

- **그림**: `통과` 또는 `수정`. 수정 항목은 `F번호(원화) 또는 애니 a번호: 문제 → 고칠 방향` 이고 ` ; ` 로 이었습니다. 항목 앞의 `[기존]` 은 `art/fix/<id>/note.md` 에 이미 적힌 문제, `[신규]` 는 이번에 찾은 문제입니다. `(참고)` 는 고치지 않아도 되는 사소한 점입니다. 설명과 그림이 어긋나면 같은 줄 끝에 `설명·그림 불일치:` 로 어느 쪽이 틀렸는지 적었습니다.
- **자극 부위·난이도 수정**: 고칠 값이 있을 때만 적었습니다.
- **설명(ko) / 설명(en)**: 본문 5~7문장(준비 자세 → 동작 → 호흡 → 흔한 실수와 고치는 법 → 주의) 뒤에 `쉽게:` `어렵게:` 를 한 문장씩 붙였습니다. 가이드의 여섯 가지를 "한 문장에 한 가지"로 담으려면 5~7문장에 다 들어가지 않아 쉽게/어렵게 두 문장은 따로 셌습니다. 영어는 같은 내용, 같은 순서입니다.
- 그림이 틀린 종목의 설명은 그림이 아니라 올바른 동작을 기준으로 썼습니다.
- `[추정]` 은 그림 한 각도로는 확실히 가리지 못한 것입니다(그립 방향, 좌우 구분, 각도 등).
- 애니메이션 프레임 번호(a번호)는 종목마다 6~12프레임을 뽑아 본 것이라 앞뒤 몇 프레임 오차가 있을 수 있습니다.

## 확인하지 못한 것

- 앱 화면 안에서 그림이 어떻게 보이는지는 보지 않았습니다. 원화 파일과 애니메이션 파일만 봤습니다.
- 새 설명은 운동 지도 전문가나 영어 원어민의 검수를 거치지 않았습니다.
- 목록의 기구 분류가 `machine` 인데 그림·이름은 바벨이나 덤벨인 종목이 있습니다(`m_bench_press`, `m_barbell_row`, `m_barbell_curl`, `m_barbell_squat`, `m_overhead_press`, `m_front_squat`, `m_rdl`, `m_lateral_raise` 등). 분류는 건드리지 않았고 설명은 그림 기준으로 썼습니다. `m_lateral_raise` 만 `art/fix` 메모를 따라 머신 기준으로 썼습니다.
- `m_treadmill` 의 지금 설명에 있던 "ACSM 주 150분" 문구는 새 설명에서 뺐습니다. 남기려면 한 문장을 더해야 합니다.

## 자극 부위·난이도 고칠 값 제안

| id | 이름 | 제안 |
|---|---|---|
| `underhand_row` | 언더그립 인버티드 로우 | 자극 부위: 이두, 광배근, 등 중앙(능형근) / 난이도: 2 |
| `chin_up` | 친업 | 자극 부위: 광배근, 이두, 등 위쪽 / Lats, Biceps, Upper back [추정: 당기는 주동근은 광배근이고 풀업보다 이두 비중이 큰 정도] / 난이도: 3 그대로(풀업 4와 견주어 맞음) |
| `db_pullover` | 덤벨 풀오버 | 자극 부위: 가슴, 광배근, 삼두 / 난이도: 2 유지 — 부위 분류가 chest 이고 팔꿈치를 살짝 굽힌 풀오버는 가슴이 크게 쓰인다는 보고가 있어 순서를 맞추는 편이 일관됨 [추정] |
| `cossack_squat` | 코사크 스쿼트 | 자극 부위: 허벅지 앞, 엉덩이, 허벅지 안쪽 / 난이도: 3 (그대로) — 깊이 앉았다 일어서는 힘은 굽힌 다리의 허벅지 앞과 엉덩이가 주로 내고 허벅지 안쪽은 늘어나며 돕는 쪽임 [추정] |
| `db_deadlift` | 덤벨 데드리프트 | 자극 부위: 엉덩이, 햄스트링, 허리(기립근), 허벅지 앞 / 난이도: 2 (그대로) — [추정] 그림처럼 무릎을 많이 굽혀 내려가는 방식이라 허벅지 앞 추가 |
| `kb_high_pull` | 케틀벨 하이 풀 | 자극 부위: 어깨, 승모근, 엉덩이, 햄스트링 / 난이도: 3 (그대로) — [추정] 일어서는 힘을 쓰는 종목이고 그림도 허벅지 뒤를 칠하고 있어 햄스트링 추가 |
| `m_incline_press` | 인클라인 프레스 머신 | 자극 부위: 그대로 / 난이도: 1 — [추정] 같은 기계 밀기인 체스트 프레스 머신(1)과 맞춤 |
| `m_preacher_curl` | 프리처 컬 머신 | 자극 부위: 이두(상완이두근), 상완근 / 난이도: 1 — "이두 아래쪽"은 따로 떨어진 부위가 아니라 표현이 부정확함 [추정] |
| `m_hack_squat` | 핵 스쿼트 | 자극 부위: 그대로 / 난이도: 2 — 궤도가 고정된 기구라 같은 묶음의 스미스 머신 스쿼트(2)와 비슷한 수준 [추정] |
| `m_high_row` | 하이 로우 머신 | 난이도: 1 [추정] (가슴 패드로 몸을 고정하는 같은 계열 m_seated_row_machine 이 1이라 맞춤) |
| `m_low_row` | 로우 로우 머신 | 난이도: 1 [추정] (가슴 패드로 몸을 고정하는 같은 계열 m_seated_row_machine 이 1이라 맞춤) |
| `m_barbell_row` | 바벨 로우 | 자극 부위: 광배근, 등 중앙(능형근·승모근 중부), 이두, 허리(기립근) / 난이도: 3 그대로 — 숙인 자세를 버티는 허리를 보조근으로 더하기를 제안 |
| `m_front_squat` | 프런트 스쿼트 | 난이도: 4 [추정] — 바를 어깨 앞에 얹는 자세에 손목·어깨 유연성과 상체 버팀이 더 필요해 바벨 스쿼트(3)보다 한 단계 위로 제안, 자극 부위는 그대로 |

## 설명과 그림이 어긋난 종목

- `plank` — 설명은 팔꿈치로 버티는 자세만 말하는데 그림은 자세를 잡는 과정을 그림, 그림 쪽이 틀림
- `burpee` — 설명은 마지막에 뛰어오르는데 그림은 서기 → 쪼그리기 → 플랭크 세 장뿐이라 점프가 없음, 그림 쪽에 점프 장이 빠짐
- `legraise` — 설명은 허리가 뜨지 않게 하라는데 F3는 허리와 엉덩이가 들려 있음, 그림 쪽이 틀림
- `band_press` — 설명은 손을 어깨 높이에서 시작하는데 그림 F1은 손이 머리 높이(팔꿈치가 어깨 높이), 그림 쪽 손을 어깨 옆으로 내리는 것이 맞음
- `db_row` — 설명은 의자를 짚는데 그림은 낮은 벤치를 짚음, 어느 쪽도 틀리지 않아 설명에 벤치와 의자를 함께 적음
- `db_press` — 설명은 덤벨을 어깨 높이에서 시작하는데 그림은 귀 높이(팔꿈치가 어깨 높이), 흔한 시작 자세라 설명을 그림에 맞춤
- `glute_bridge` — 설명은 어깨-골반-무릎이 일직선이 될 때까지 올리는데 그림은 거기까지 가지 않음, 그림 쪽이 틀림
- `superman` — 설명은 팔다리를 함께 들어 버티는 동작인데 그림은 팔 위치가 계속 바뀌는 다른 동작처럼 보임 — 그림 쪽이 틀림
- `diamond_pushup` — 설명은 손을 모은 다이아몬드인데 그림은 벌린 손 — 그림 쪽이 틀림
- `inverted_row` — 설명은 탁자 가장자리, 그림은 기둥에 달린 봉 — 자세는 그림 쪽이 틀렸고, 기구는 다시 그릴 때 한쪽으로 맞추기(새 설명은 낮은 봉과 탁자를 함께 적음)
- `underhand_row` — 설명에는 무엇을 잡는지 없고 그림은 봉 — 탁자 가장자리는 언더그립으로 잡기 어려우므로 설명에 낮은 봉을 적어야 함(설명 쪽 보완)
- `calf_raise_bw` — 설명은 계단 끝에서 뒤꿈치를 계단 아래로 내리는 방식, 그림은 평평한 바닥 — 기구 없음·난이도 1에는 바닥이 맞으므로 설명 쪽을 고침(계단은 '어렵게'로 옮김)
- `side_plank` — 설명은 팔꿈치 받침, 그림은 편 팔 — 그림 쪽이 틀림
- `bicycle_crunch` — 설명은 팔꿈치와 무릎을 번갈아 맞대기인데 그림은 손으로 무릎 잡기 — 그림 쪽이 틀림
- `knee_pushup` — 지금 설명은 발을 들어 올린다고 하지만 그림은 세 장 모두 발끝을 바닥에 둠 — 둘 다 쓰는 방식이라 틀린 쪽은 없고 새 설명을 그림(발끝 바닥)에 맞춤
- `archer_pushup` — 설명은 두 손을 바닥에 짚고 한쪽 팔을 굽혀 내려가는데 그림은 한 손을 들고 팔을 편 채 버팀 — 그림이 틀림
- `reverse_crunch` — 지금 설명은 무릎을 90도로 든 자세에서 시작하는데 F1과 애니메이션은 다리를 천장으로 곧게 세운 자세에서 시작하고 그 자세로 돌아감 — 둘 다 쓰는 방식이라 틀린 쪽은 없고, 새 설명은 무릎 90도(F2)를 기본으로 쓰고 곧게 편 다리는 어렵게 변형으로 적음
- `flutter_kick` — 설명은 다리를 한 뼘 띄워 작게 교차하는데 F2는 다리를 높이 듦 — 그림이 틀림
- `hip_thrust_bw` — 설명은 등 위쪽을 기대고 골반을 무릎 높이까지 올리는데 그림은 목만 걸치고 골반이 올라가지 않음 — 그림이 틀림
- `glute_kickback_bw` — 설명은 허리가 꺾이지 않는 높이까지만 올리는데 F3는 그보다 훨씬 높이 참 — 그림이 틀림
- `hanging_leg_raise` — 지금 설명은 다리를 '바닥과 평행할 때까지' 올리는데 F3는 평행을 넘겨 발을 봉 쪽으로 더 올림 → 난이도 4 기준으로는 설명이 맞고 그림이 범위를 넘김 [추정], F2를 약 45°, F3를 평행으로 고치거나 설명에 '힘이 남으면 더 높이'를 넣어 맞춤
- `band_face_pull` — 설명은 밴드를 얼굴 높이에 고정, 그림은 발에 걸고 앉은 자세 → 그림이 틀림
- `db_triceps_kickback` — 그림은 한 손으로 벤치를 짚고 한 팔만 하는데 지금 설명에는 벤치와 한 팔씩 한다는 말이 없음 → 그림은 맞고 설명이 모자라므로 설명을 그림에 맞춰 보완
- `pilates_hundred` — 설명은 팔을 "작게" 흔든다고 하는데 그림은 수직까지 크게 듦 — 그림이 틀림
- `bridge_march` — 설명은 무릎을 굽힌 채 가슴 쪽으로 드는데 F3는 다리를 곧게 폄 — 그림이 틀림
- `kb_turkish_getup` — 지금 설명은 무릎을 거쳐 일어서는 데까지인데 그림은 엉덩이 들기에서 끝남 — 그림이 모자람
- `band_pull_through` — 설명은 다리 사이로 잡는다고 하는데 그림은 몸 앞에서 잡음 — 그림이 틀림
- `band_upright_row` — 지금 설명은 양손을 모아 잡는다고 하는데 그림은 골반~어깨너비로 벌려 잡음 — 넓게 잡는 쪽이 어깨에 부담이 덜하므로 설명을 그림에 맞춰 고침
- `kb_deadlift` — 설명은 케틀벨을 "발 사이"에 두는데 그림은 발끝 앞 — 그림이 틀림
- `kb_row` — 지금 설명은 한 손과 무릎을 벤치에 올리는데 그림은 손만 짚고 두 발이 바닥에 있음 — 둘 다 쓰는 방식이므로 그림은 두고 설명을 그림에 맞춰 고침
- `db_skull_crusher` — 설명(en은 dumbbells)은 덤벨 두 개를 이마 옆으로 내리는데 그림은 덤벨 하나가 이마에 닿음 — 그림이 틀림
- `db_hip_thrust` — 설명은 등 위쪽을 벤치에 대는데 그림은 머리·목이 벤치에 얹힘 — 그림이 틀림
- `db_deadlift` — 지금 설명은 덤벨을 발 앞 바닥에 두고 잡는다고 하지만 그림은 덤벨을 든 채 정강이 중간까지만 내려감 — 그림 방식이 초보자에게 무난하므로 설명을 그림에 맞춤
- `kb_high_pull` — 지금 설명은 케틀벨을 발 사이 바닥에 두고 잡는다고 하지만 그림 F1은 정강이 높이에 든 채 시작함 — 큰 차이는 아니어서 설명을 그림에 맞춤
- `m_incline_press` — 설명은 30~45° 등받이의 머신 프레스인데 그림은 떠 있는 막대를 머리 위로 미는 동작 — 그림이 틀림
- `m_tbar_row` — 설명은 배 쪽으로 당기는데 그림은 턱 밑으로 당김 — 그림이 틀림
- `m_deadlift` — 설명은 바를 정강이에 붙여 끌어올리는데 F2는 바와 손이 떨어져 있음 — 그림이 틀림
- `m_lateral_raise` — 지금 설명은 기구 세팅이 없어 덤벨 그림과도 맞지만 목록의 기구 값은 머신 — 그림이 틀림(아래 설명은 기구 기준 [추정])
- `m_rear_delt` — 설명은 가슴을 패드에 대는데 그림은 패드가 옆에 있음 — 그림이 틀림
- `m_preacher_curl` — 이름·설명은 머신인데 그림은 벤치와 자유 무게 — 그림이 틀림 [추정]
- `m_leg_press` — 설명은 무릎 90도까지인데 그림은 더 깊음 — 그림이 틀림
- `m_leg_curl` — 설명의 "발목 위쪽"은 종아리 뒤쪽을 말하는데 그림은 정강이 앞쪽 — 그림이 틀림
- `m_hip_thrust` — 설명은 견갑골을 벤치에 걸치는데 그림은 머리를 얹음 — 그림이 틀림
- `m_calf_raise` — 설명은 앞꿈치만 올리고 뒤꿈치를 충분히 내리는데 그림은 발 전체를 올림 — 그림이 틀림
- `m_hack_squat` — 설명은 등을 패드에 붙이고 앉았다 일어서는데 그림은 발판을 밀어 냄 — 그림이 틀림
- `m_abductor` — 설명은 벌리기와 모으기 둘 다인데 그림은 벌리기만 있음(그림이 한 가지만 다루며 자극 부위의 내전근은 그림에 없음)
- `m_cable_woodchop` — 설명은 대각선으로 끝까지 당겨 몸통을 돌리는데 그림은 가슴 높이까지만 내렸다가 다시 올림(그림이 틀림)
- `m_rowing` — 설명은 다리→몸통→팔 순서인데 그림은 다리는 그대로 두고 팔만 당김(그림이 틀림)
- `m_smith_incline_press` — 설명은 벤치 30~45도에 바가 쇄골 위인데 그림은 더 세운 벤치에 바가 얼굴 높이에서 멈춤(그림이 틀림)
- `m_decline_press` — 설명은 시트와 손잡이 높이를 맞추는 기구인데 그림은 기구 없는 벤치(그림이 틀림)
- `m_high_row` — 설명은 가슴 패드와 위쪽 손잡이인데 그림은 랫 풀다운(그림이 틀림)
- `m_low_row` — 설명은 가슴을 패드에 붙이는 기구인데 그림은 발판에 다리를 뻗고 앉은 케이블 로우 모양에 패드만 떠 있음(그림이 틀림)
- `m_smith_shrug` — 설명은 팔을 편 채 어깨만 올리는데 그림 F2는 팔을 굽혀 바를 어깨까지 당김, 그림이 틀림
- `m_triceps_extension` — 설명은 머신 손잡이를 아래로 밀어 팔을 펴는데 그림은 컬 벤치에서 바·덤벨을 내리는 모습, 그림이 틀림
- `m_seated_calf` — 설명은 앞꿈치만 발판에 두고 뒤꿈치를 오르내리는데 그림은 발이 떠 있거나 발 전체를 올림, 그림이 틀림
- `m_glute_kickback` — 설명은 발로 발판을 뒤·위로 미는데 그림에는 미는 발판이 없음, 그림이 틀림
- `m_elliptical` — 설명은 손잡이를 밀고 당기며 상체를 세우는데 그림은 손이 멈춰 있고 상체를 숙임, 그림이 틀림
- `m_stepper` — 설명은 손잡이에 기대지 말고 상체를 세우라는데 그림은 숙여서 기댐, 그림이 틀림
- `m_front_squat` — 설명은 팔꿈치를 높이 드는데 그림은 팔꿈치가 낮음, 그림이 틀림

## 종목별 판정 표

| # | id | 이름 | 그림 | 구분 | 애니 프레임 |
|---|---|---|---|---|---|
| 1 | `squat` | 스쿼트 | 수정 | 신규 | 136 |
| 2 | `pushup` | 기본 푸시업 | 수정 | 신규 | 68 |
| 3 | `plank` | 플랭크 | 수정 | 기존+신규 | 68 |
| 4 | `lunge` | 런지 | 수정 | 신규 | 68 |
| 5 | `burpee` | 버피 | 수정 | 신규 | 68 |
| 6 | `situp` | 윗몸일으키기 | 수정 | 기존+신규 | 68 |
| 7 | `legraise` | 레그레이즈 | 수정 | 신규 | 68 |
| 8 | `pullup` | 풀업 | 수정 | 기존+신규 | 68 |
| 9 | `band_row` | 밴드 로우 | 수정 | 신규 | 68 |
| 10 | `band_pullapart` | 밴드 풀어파트 | 수정 | 기존+신규 | 68 |
| 11 | `band_press` | 밴드 오버헤드 프레스 | 수정 | 신규 | 82 |
| 12 | `db_goblet_squat` | 고블릿 스쿼트 | 통과 |  | 90 |
| 13 | `db_row` | 덤벨 로우 | 수정 | 신규 | 68 |
| 14 | `db_press` | 덤벨 숄더프레스 | 수정 | 신규 | 85 |
| 15 | `db_curl` | 덤벨 컬 | 수정 | 기존+신규 | 68 |
| 16 | `glute_bridge` | 힙 브릿지 | 수정 | 신규 | 68 |
| 17 | `bird_dog` | 버드독 | 수정 | 기존+신규 | 68 |
| 18 | `superman` | 슈퍼맨 | 수정 | 신규 | 68 |
| 19 | `incline_pushup` | 인클라인 푸시업 | 수정 | 신규 | 87 |
| 20 | `pike_pushup` | 파이크 푸시업 | 수정 | 신규 | 68 |
| 21 | `diamond_pushup` | 다이아몬드 푸시업 | 수정 | 신규 | 34 |
| 22 | `chair_dip` | 체어 딥스 | 수정 | 신규 | 68 |
| 23 | `inverted_row` | 인버티드 로우 | 수정 | 기존+신규 | 97 |
| 24 | `towel_row` | 타월 로우 | 수정 | 신규 | 40 |
| 25 | `underhand_row` | 언더그립 인버티드 로우 | 수정 | 기존+신규 | 24 |
| 26 | `bulgarian_split_squat` | 불가리안 스플릿 스쿼트 | 수정 | 신규 | 68 |
| 27 | `wall_sit` | 월 싯 | 수정 | 신규 | 66 |
| 28 | `calf_raise_bw` | 카프 레이즈 | 수정 | 신규 | 68 |
| 29 | `single_leg_bridge` | 한다리 힙 브릿지 | 수정 | 신규 | 24 |
| 30 | `good_morning_bw` | 굿모닝 | 통과 |  | 68 |
| 31 | `side_plank` | 사이드 플랭크 | 수정 | 기존+신규 | 68 |
| 32 | `dead_bug` | 데드버그 | 수정 | 신규 | 68 |
| 33 | `bicycle_crunch` | 바이시클 크런치 | 수정 | 신규 | 68 |
| 34 | `mountain_climber` | 마운틴 클라이머 | 수정 | 신규 | 68 |
| 35 | `hollow_hold` | 할로우 홀드 | 수정 | 신규 | 24 |
| 36 | `knee_pushup` | 무릎 푸시업 | 수정 | 신규 | 68 |
| 37 | `wide_pushup` | 와이드 푸시업 | 수정 | 신규 | 68 |
| 38 | `decline_pushup` | 디클라인 푸시업 | 수정 | 신규 | 68 |
| 39 | `archer_pushup` | 아처 푸시업 | 수정 | 신규 | 24 |
| 40 | `plank_shoulder_tap` | 플랭크 숄더탭 | 수정 | 신규 | 24 |
| 41 | `bear_crawl_hold` | 베어 크롤 홀드 | 통과 |  | 68 |
| 42 | `handstand_hold` | 벽 물구나무 홀드 | 수정 | 신규 | 48 |
| 43 | `crunch` | 크런치 | 통과 |  | 68 |
| 44 | `reverse_crunch` | 리버스 크런치 | 통과 |  | 48 |
| 45 | `v_up` | V업 | 통과 |  | 68 |
| 46 | `russian_twist` | 러시안 트위스트 | 수정 | 신규 | 68 |
| 47 | `flutter_kick` | 플러터 킥 | 수정 | 신규 · 애니만 | 68 |
| 48 | `hip_thrust_bw` | 맨몸 힙 스러스트 | 수정 | 신규 | 68 |
| 49 | `fire_hydrant` | 파이어 하이드런트 | 수정 | 기존+신규 | 24 |
| 50 | `glute_kickback_bw` | 동키 킥 | 수정 | 신규 | 24 |
| 51 | `sumo_squat` | 스모 스쿼트 | 수정 | 신규 | 48 |
| 52 | `jump_squat` | 점프 스쿼트 | 수정 | 기존+신규 | 68 |
| 53 | `pistol_squat` | 피스톨 스쿼트 | 수정 | 신규 | 68 |
| 54 | `reverse_lunge` | 리버스 런지 | 통과 |  | 48 |
| 55 | `side_lunge` | 사이드 런지 | 수정 | 신규 | 24 |
| 56 | `step_up` | 스텝업 | 수정 | 신규 | 24 |
| 57 | `nordic_curl` | 노르딕 컬 | 수정 | 신규 | 24 |
| 58 | `jumping_jack` | 점핑잭 | 통과 |  | 68 |
| 59 | `high_knees` | 하이 니즈 | 수정 | 신규 | 24 |
| 60 | `skater_jump` | 스케이터 점프 | 수정 | 신규 | 24 |
| 61 | `chin_up` | 친업 | 수정 | 기존+신규 | 24 |
| 62 | `hanging_knee_raise` | 행잉 니 레이즈 | 수정 | 신규 | 68 |
| 63 | `hanging_leg_raise` | 행잉 레그 레이즈 | 수정 | 신규 | 68 |
| 64 | `dead_hang` | 데드 행 | 수정 | 신규 | 24 |
| 65 | `band_squat` | 밴드 스쿼트 | 수정 | 신규 | 68 |
| 66 | `band_lateral_walk` | 밴드 사이드 워크 | 수정 | 신규 | 24 |
| 67 | `band_glute_bridge` | 밴드 힙브릿지 | 통과 |  | 68 |
| 68 | `band_face_pull` | 밴드 페이스풀 | 수정 | 신규 | 48 |
| 69 | `band_lat_pulldown` | 밴드 랫풀다운 | 수정 | 신규 | 68 |
| 70 | `band_chest_press` | 밴드 체스트 프레스 | 수정 | 신규 | 48 |
| 71 | `band_curl` | 밴드 바이셉 컬 | 수정 | 신규 | 68 |
| 72 | `band_triceps_ext` | 밴드 트라이셉스 익스텐션 | 수정 | 신규 | 24 |
| 73 | `db_lunge` | 덤벨 런지 | 통과 |  | 68 |
| 74 | `db_rdl` | 덤벨 루마니안 데드리프트 | 통과 |  | 89 |
| 75 | `db_step_up` | 덤벨 스텝업 | 수정 | 신규 | 24 |
| 76 | `db_floor_press` | 덤벨 플로어 프레스 | 통과 |  | 48 |
| 77 | `db_lateral_raise` | 덤벨 사이드 레터럴 레이즈 | 수정 | 신규 | 68 |
| 78 | `db_front_raise` | 덤벨 프론트 레이즈 | 통과 |  | 79 |
| 79 | `db_hammer_curl` | 덤벨 해머 컬 | 수정 | 신규 | 68 |
| 80 | `db_triceps_kickback` | 덤벨 트라이셉스 킥백 | 수정 | 신규 | 24 |
| 81 | `db_shrug` | 덤벨 슈러그 | 수정 | 기존 | 24 |
| 82 | `db_thruster` | 덤벨 스러스터 | 수정 | 신규 | 68 |
| 83 | `db_renegade_row` | 덤벨 레니게이드 로우 | 수정 | 신규 | 48 |
| 84 | `squat_hold` | 스쿼트 홀드 | 수정 | 신규 | 48 |
| 85 | `side_plank_hip_dip` | 사이드 플랭크 힙딥 | 수정 | 신규 | 24 |
| 86 | `inchworm` | 인치웜 | 수정 | 신규 | 68 |
| 87 | `bird_dog_crunch` | 버드독 크런치 | 수정 | 신규 | 24 |
| 88 | `crab_walk` | 크랩 워크 | 수정 | 신규 | 24 |
| 89 | `box_jump` | 박스 점프 | 수정 | 신규 | 24 |
| 90 | `broad_jump` | 제자리 멀리뛰기 | 수정 | 신규 | 24 |
| 91 | `hindu_pushup` | 힌두 푸시업 | 수정 | 신규 | 48 |
| 92 | `clap_pushup` | 클랩 푸시업 | 수정 | 신규 | 68 |
| 93 | `l_sit` | L-싯 | 수정 | 기존+신규 | 68 |
| 94 | `muscle_up` | 머슬업 | 수정 | 기존+신규 | 12 |
| 95 | `tuck_jump` | 턱 점프 | 통과 |  | 68 |
| 96 | `superman_hold` | 슈퍼맨 홀드 | 수정 | 신규 | 66 |
| 97 | `plank_leg_lift` | 플랭크 레그 리프트 | 수정 | 신규 | 68 |
| 98 | `pilates_hundred` | 필라테스 헌드레드 | 수정 | 신규 | 68 |
| 99 | `bridge_march` | 브릿지 마치 | 수정 | 신규 | 68 |
| 100 | `bicycle_hold` | 테이블탑 홀드 | 통과 |  | 70 |
| 101 | `db_bent_row` | 덤벨 벤트오버 로우 | 수정 | 신규 | 68 |
| 102 | `db_arnold_press` | 아놀드 프레스 | 수정 | 신규 | 48 |
| 103 | `db_fly_floor` | 덤벨 플로어 플라이 | 수정 | 신규 | 66 |
| 104 | `db_pullover` | 덤벨 풀오버 | 수정 | 신규 | 68 |
| 105 | `db_sumo_deadlift` | 덤벨 스모 데드리프트 | 수정 | 신규 | 48 |
| 106 | `db_goblet_lunge` | 고블릿 런지 | 통과 |  | 48 |
| 107 | `db_snatch` | 원암 덤벨 스내치 | 수정 | 신규 | 48 |
| 108 | `kb_clean` | 케틀벨 클린 | 수정 | 신규 | 89 |
| 109 | `kb_snatch` | 케틀벨 스내치 | 수정 | 신규 | 48 |
| 110 | `kb_turkish_getup` | 터키시 겟업 | 수정 | 신규 | 68 |
| 111 | `kb_halo` | 케틀벨 할로 | 수정 | 신규 | 48 |
| 112 | `kb_windmill` | 케틀벨 윈드밀 | 수정 | 신규 | 24 |
| 113 | `band_pull_through` | 밴드 풀스루 | 수정 | 신규 | 48 |
| 114 | `band_woodchop` | 밴드 우드찹 | 수정 | 신규 | 24 |
| 115 | `band_upright_row` | 밴드 업라이트 로우 | 수정 | 신규 | 48 |
| 116 | `band_lateral_raise` | 밴드 사이드 레이즈 | 수정 | 신규 | 68 |
| 117 | `band_deadlift` | 밴드 데드리프트 | 통과 |  | 48 |
| 118 | `kb_swing` | 케틀벨 스윙 | 수정 | 신규 | 68 |
| 119 | `kb_goblet_squat` | 케틀벨 고블릿 스쿼트 | 통과 |  | 68 |
| 120 | `kb_deadlift` | 케틀벨 데드리프트 | 수정 | 신규 | 89 |
| 121 | `kb_press` | 케틀벨 프레스 | 수정 | 신규 | 89 |
| 122 | `kb_row` | 케틀벨 로우 | 수정 | 신규 | 68 |
| 123 | `cossack_squat` | 코사크 스쿼트 | 수정 | 신규 · 애니만 | 12 |
| 124 | `plank_updown` | 플랭크 업다운 | 수정 | 신규 | 12 |
| 125 | `toe_touch_crunch` | 토 터치 크런치 | 수정 | 신규 · 애니만 | 12 |
| 126 | `prone_y_raise` | 프론 Y 레이즈 | 수정 | 신규 | 79 |
| 127 | `single_leg_calf_raise` | 한발 카프 레이즈 | 수정 | 신규 | 12 |
| 128 | `toes_to_bar` | 토즈 투 바 | 수정 | 신규 · 애니만 | 12 |
| 129 | `band_good_morning` | 밴드 굿모닝 | 수정 | 신규 · 애니만 | 12 |
| 130 | `band_straight_arm_pulldown` | 밴드 스트레이트 암 풀다운 | 수정 | 신규 | 12 |
| 131 | `band_front_raise` | 밴드 프런트 레이즈 | 수정 | 신규 · 애니만 | 12 |
| 132 | `db_side_bend` | 덤벨 사이드 벤드 | 수정 | 신규 | 12 |
| 133 | `db_skull_crusher` | 덤벨 스컬 크러셔 | 수정 | 신규 | 73 |
| 134 | `db_concentration_curl` | 컨센트레이션 컬 | 수정 | 신규 · 애니만 | 12 |
| 135 | `db_bulgarian_split_squat` | 덤벨 불가리안 스플릿 스쿼트 | 수정 | 신규 | 12 |
| 136 | `db_hip_thrust` | 덤벨 힙 쓰러스트 | 수정 | 신규 | 52 |
| 137 | `db_russian_twist` | 덤벨 러시안 트위스트 | 수정 | 신규 | 12 |
| 138 | `db_deadlift` | 덤벨 데드리프트 | 통과 |  | 84 |
| 139 | `db_woodchop` | 덤벨 우드찹 | 수정 | 신규 | 12 |
| 140 | `db_overhead_triceps_ext` | 덤벨 오버헤드 트라이셉스 익스텐션 | 수정 | 신규 · 애니만 | 12 |
| 141 | `db_reverse_fly` | 덤벨 리버스 플라이 | 수정 | 신규 | 12 |
| 142 | `kb_russian_twist` | 케틀벨 러시안 트위스트 | 수정 | 신규 | 12 |
| 143 | `kb_high_pull` | 케틀벨 하이 풀 | 통과 |  | 92 |
| 144 | `split_squat` | 스플릿 스쿼트 | 수정 | 신규 · 애니만 | 12 |
| 145 | `db_split_squat` | 덤벨 스플릿 스쿼트 | 수정 | 신규 | 12 |
| 146 | `kb_goblet_lunge` | 케틀벨 고블릿 런지 | 수정 | 신규 · 애니만 | 12 |
| 147 | `m_chest_press` | 체스트 프레스 머신 | 수정 | 신규 | 24 |
| 148 | `m_bench_press` | 바벨 벤치프레스 | 수정 | 기존+신규 | 24 |
| 149 | `m_pec_deck` | 펙덱 플라이 | 수정 | 신규 | 24 |
| 150 | `m_cable_crossover` | 케이블 크로스오버 | 수정 | 신규 | 24 |
| 151 | `m_incline_press` | 인클라인 프레스 머신 | 수정 | 신규 | 81 |
| 152 | `m_lat_pulldown` | 랫 풀다운 | 수정 | 신규 | 24 |
| 153 | `m_seated_row` | 시티드 케이블 로우 | 수정 | 신규 | 24 |
| 154 | `m_assisted_pullup` | 어시스트 풀업 머신 | 수정 | 기존+신규 | 63 |
| 155 | `m_tbar_row` | 티바 로우 | 수정 | 신규 | 24 |
| 156 | `m_deadlift` | 바벨 데드리프트 | 수정 | 신규 | 24 |
| 157 | `m_shoulder_press` | 숄더 프레스 머신 | 수정 | 신규 | 24 |
| 158 | `m_lateral_raise` | 사이드 레터럴 레이즈 | 수정 | 기존 | 79 |
| 159 | `m_rear_delt` | 리어 델트 펙덱 | 수정 | 신규 | 24 |
| 160 | `m_triceps_pushdown` | 케이블 삼두 푸시다운 | 수정 | 신규 | 24 |
| 161 | `m_biceps_curl` | 케이블·머신 바이셉 컬 | 수정 | 신규 | 24 |
| 162 | `m_dip_machine` | 딥스 머신 | 수정 | 신규 | 24 |
| 163 | `m_preacher_curl` | 프리처 컬 머신 | 수정 | 신규 | 24 |
| 164 | `m_leg_press` | 레그 프레스 | 수정 | 신규 | 24 |
| 165 | `m_leg_extension` | 레그 익스텐션 | 수정 | 신규 | 24 |
| 166 | `m_leg_curl` | 레그 컬 | 수정 | 신규 | 24 |
| 167 | `m_smith_squat` | 스미스 머신 스쿼트 | 수정 | 신규 | 24 |
| 168 | `m_hip_thrust` | 힙 쓰러스트 | 수정 | 신규 | 24 |
| 169 | `m_calf_raise` | 카프 레이즈 머신 | 수정 | 신규 | 24 |
| 170 | `m_hack_squat` | 핵 스쿼트 | 수정 | 기존+신규 | 24 |
| 171 | `m_abductor` | 어덕터·어브덕터 머신 | 수정 | 신규 | 68 |
| 172 | `m_rdl` | 루마니안 데드리프트 | 수정 | 신규 | 24 |
| 173 | `m_ab_crunch` | 앱 크런치 머신 | 통과 |  | 65 |
| 174 | `m_back_extension` | 백 익스텐션 | 수정 | 신규 | 24 |
| 175 | `m_cable_woodchop` | 케이블 우드찹 | 수정 | 신규 | 24 |
| 176 | `m_treadmill` | 트레드밀 | 수정 | 신규 | 24 |
| 177 | `m_rowing` | 로잉 머신 | 수정 | 신규 | 24 |
| 178 | `m_bike` | 싸이클 | 수정 | 신규 | 24 |
| 179 | `m_smith_bench` | 스미스 머신 벤치프레스 | 수정 | 신규 | 24 |
| 180 | `m_smith_incline_press` | 스미스 머신 인클라인 프레스 | 수정 | 신규 | 24 |
| 181 | `m_decline_press` | 디클라인 프레스 머신 | 수정 | 신규 | 24 |
| 182 | `m_high_row` | 하이 로우 머신 | 수정 | 기존+신규 | 68 |
| 183 | `m_low_row` | 로우 로우 머신 | 수정 | 신규 | 24 |
| 184 | `m_seated_row_machine` | 시티드 로우 머신(플레이트) | 수정 | 신규 | 24 |
| 185 | `m_smith_row` | 스미스 머신 바벨 로우 | 수정 | 신규 | 24 |
| 186 | `m_smith_deadlift` | 스미스 머신 데드리프트 | 수정 | 기존+신규 | 68 |
| 187 | `m_smith_overhead_press` | 스미스 머신 오버헤드 프레스 | 수정 | 신규 | 24 |
| 188 | `m_smith_shrug` | 스미스 머신 슈러그 | 수정 | 신규 | 12 |
| 189 | `m_triceps_extension` | 트라이셉스 익스텐션 머신 | 수정 | 신규 | 24 |
| 190 | `m_assisted_dip` | 어시스트 딥스 머신 | 수정 | 신규 | 68 |
| 191 | `m_smith_lunge` | 스미스 머신 런지 | 수정 | 신규 | 24 |
| 192 | `m_seated_calf` | 시티드 카프 레이즈 머신 | 수정 | 신규 | 68 |
| 193 | `m_glute_kickback` | 글루트 킥백 머신(힙 익스텐션) | 수정 | 신규 | 24 |
| 194 | `m_reverse_hyper` | 리버스 하이퍼 | 수정 | 신규 | 24 |
| 195 | `m_elliptical` | 일립티컬 | 수정 | 신규 | 68 |
| 196 | `m_stepper` | 스텝 머신 | 수정 | 신규 | 24 |
| 197 | `m_face_pull` | 케이블 페이스 풀 | 수정 | 신규 | 12 |
| 198 | `m_straight_arm_pulldown` | 케이블 스트레이트 암 풀다운 | 수정 | 신규 | 12 |
| 199 | `m_cable_crunch` | 케이블 크런치 | 수정 | 신규 | 12 |
| 200 | `m_barbell_row` | 바벨 로우 | 수정 | 신규 | 12 |
| 201 | `m_barbell_curl` | 바벨 컬 | 수정 | 신규 | 12 |
| 202 | `m_barbell_squat` | 바벨 스쿼트 | 통과 |  | 92 |
| 203 | `m_overhead_press` | 바벨 오버헤드 프레스 | 수정 | 신규 | 12 |
| 204 | `m_front_squat` | 프런트 스쿼트 | 수정 | 신규 | 12 |

---

# 종목별 리뷰 (204개, 목록 순서)

### squat
- 그림: 수정 — [신규] F2: 다른 네 장에 있는 빨간 수직선이 없고 이 장만 종아리까지 빨갛게 칠해져 애니메이션(a18·a120 부근)에서 선과 색이 깜빡임 → 발 가운데를 지나는 수직선을 넣고 종아리 빨강을 지움 ; [신규] F3: 엉덩이(대둔근)만 회색이라 빨강이 꺼졌다 켜짐 → 다른 장처럼 엉덩이를 빨갛게 칠함 ; [신규] (참고) F1만 종이 결이 달라 첫 구간에서 배경이 바뀌어 보이고 F4·F5는 거의 같은 자세임 → F1 배경을 다른 장과 맞춤
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비로 벌리고 발끝을 살짝 바깥으로 둡니다. 두 팔은 어깨 높이로 앞으로 뻗어 균형을 잡습니다. 숨을 들이쉬며 의자에 앉듯 엉덩이를 뒤로 빼고 허벅지가 바닥과 나란해질 때까지 내려갑니다. 숨을 내쉬며 발바닥 전체로 바닥을 밀어 일어납니다. 무릎이 안쪽으로 모이기 쉬우니 무릎을 발끝과 같은 방향으로 벌립니다. 허리가 둥글게 말리면 그 깊이에서 멈춥니다. 무릎이 아프면 내려가는 깊이를 줄입니다. 쉽게: 뒤에 의자를 두고 엉덩이가 닿으면 일어납니다. 어렵게: 내려간 자세에서 2초 멈추거나 덤벨을 가슴 앞에 듭니다.
- 설명(en): Stand with feet shoulder-width apart, toes turned slightly out. Reach both arms straight forward at shoulder height for balance. Breathe in and sit your hips back like sitting on a chair until your thighs are parallel to the floor. Breathe out and push the floor away with your whole foot to stand. Knees tend to cave in, so press them out in line with your toes. If your lower back starts to round, stop at that depth. If your knees hurt, squat less deep. Easier: Put a chair behind you and stand up when your hips touch it. Harder: Pause for 2 seconds at the bottom or hold a dumbbell at your chest.

### pushup
- 그림: 수정 — [신규] F1·F2: 앞쪽 손 아래에서 바닥 밑으로 내려가는 빨간 수직선이 떠 있음(뜻을 알 수 없는 선) → 지움 ; [신규] F3: F1·F2에 있는 어깨~발뒤꿈치 빨간 몸통선이 없어 애니메이션에서 선이 사라졌다 나타남 → 세 장 모두 넣거나 모두 뺌 ; [신규] (참고) 앞쪽 어깨(전면 삼각근)는 빨갛지 않고 F1·F2는 팔 앞쪽, F3는 팔 뒤쪽(삼두)만 빨개 장마다 다름 → 가슴·삼두·앞쪽 어깨로 통일
- 자극 부위·난이도 수정: 없음
- 설명(ko): 두 손을 어깨너비보다 조금 넓게 어깨 아래 바닥에 짚습니다. 다리를 뒤로 뻗어 머리부터 발뒤꿈치까지 일직선을 만듭니다. 숨을 들이쉬며 팔꿈치를 굽혀 가슴이 바닥에 닿기 직전까지 내려갑니다. 숨을 내쉬며 손바닥으로 바닥을 밀어 팔꿈치를 폅니다. 엉덩이가 처지거나 솟기 쉬우니 배와 엉덩이에 힘을 주어 몸통을 곧게 둡니다. 팔꿈치를 옆으로 활짝 벌리면 어깨에 부담이 가니 몸통 쪽으로 비스듬히 둡니다. 손목이나 어깨가 아프면 내려가는 깊이를 줄입니다. 쉽게: 무릎을 바닥에 대거나 손을 의자에 짚고 합니다. 어렵게: 발을 의자에 올리거나 내려간 자세에서 2초 멈춥니다.
- 설명(en): Place your hands on the floor under your shoulders, slightly wider than shoulder-width. Step your legs back so your body is one straight line from head to heels. Breathe in and bend your elbows until your chest is just above the floor. Breathe out and push the floor away until your elbows are straight. Hips tend to sag or pike, so tighten your belly and glutes to keep your trunk straight. Flaring the elbows wide loads the shoulders, so keep them angled toward your body. If your wrists or shoulders hurt, lower less deep. Easier: Put your knees on the floor or your hands on a chair. Harder: Put your feet on a chair or pause for 2 seconds at the bottom.

### plank
- 그림: 수정 — [기존] F1~F3: 네발 자세 → 팔 편 플랭크 → 팔꿈치 플랭크로 세 장이 다른 자세라 버티기가 아닌 동작으로 보임 → 세 장 모두 팔꿈치 플랭크로 그리고 호흡 정도의 작은 차이만 둠 ; [신규] F1: 발끝이 뭉개져 발가락이 보이지 않고 인물이 F2·F3보다 크게 그려짐 → 발을 다시 그리고 크기를 맞춤 ; [신규] F1~F3: 다른 종목과 달리 맨발이고 빨간 몸통선의 위치·기울기가 장마다 다름(F2는 몸 밖 오른쪽 끝까지 뻗음) → 운동화를 신기고 선은 머리~발뒤꿈치 한 줄로 통일 ; [신규] (참고) 목록에 없는 어깨(삼각근)가 배보다 진하게 빨감 → 어깨 빨강을 빼거나 옅게 ; 설명·그림 불일치: 설명은 팔꿈치로 버티는 자세만 말하는데 그림은 자세를 잡는 과정을 그림, 그림 쪽이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 팔꿈치를 어깨 바로 아래에 두고 팔뚝을 바닥에 댑니다. 다리를 뒤로 뻗어 발끝으로 바닥을 딛습니다. 머리부터 발뒤꿈치까지 일직선을 만듭니다. 배(복직근·복횡근)와 엉덩이에 힘을 주고 정해진 시간 동안 버팁니다. 숨을 참지 않고 고르게 쉽니다. 엉덩이가 처지거나 솟기 쉬우니 거울이나 카메라로 일직선인지 확인합니다. 허리가 아프거나 자세가 무너지면 바로 멈춥니다. 쉽게: 무릎을 바닥에 대고 버팁니다. 어렵게: 한 발을 바닥에서 살짝 들거나 버티는 시간을 늘립니다.
- 설명(en): Set your elbows directly under your shoulders with your forearms on the floor. Step your legs back and rest on your toes. Make one straight line from head to heels. Tighten your belly (rectus and transverse abdominis) and glutes and hold for the set time. Do not hold your breath; breathe evenly. Hips tend to sag or rise, so check the straight line in a mirror or camera. If your lower back hurts or your form breaks, stop right away. Easier: Hold with your knees on the floor. Harder: Lift one foot slightly off the floor or hold longer.

### lunge
- 그림: 수정 — [신규] F3: 뒷다리가 거의 펴진 채 뒷무릎이 바닥에서 높이 떠 있어 스트레칭 자세처럼 보임 → 보폭을 줄이고 뒷무릎을 바닥 바로 위까지 내림 ; [신규] F1~F3: 빨간 수직선이 F1·F2는 몸 가운데, F3는 앞 정강이로 옮겨 감 → 몸 가운데 한 위치로 통일 ; [신규] F1~F3: 자극 부위 둘째인 엉덩이(대둔근)가 한 장도 빨갛지 않음 → 앞다리 쪽 엉덩이를 빨갛게 칠함 ; [신규] 애니 a9·a60: 내딛는 발의 운동화가 검게 변함 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반너비로 벌리고 서서 두 손을 허리에 둡니다. 한 발을 크게 앞으로 내딛습니다. 숨을 들이쉬며 상체를 세운 채 뒷무릎이 바닥에 닿기 직전까지 내려갑니다. 숨을 내쉬며 앞발로 바닥을 밀어 처음 자세로 돌아옵니다. 한쪽을 마치면 반대쪽 다리도 같은 횟수로 합니다. 앞무릎이 안쪽으로 쏠리기 쉬우니 무릎을 발끝과 같은 방향으로 둡니다. 무릎이 아프면 보폭과 깊이를 줄입니다. 쉽게: 벽이나 의자를 한 손으로 잡고 발을 벌린 채 제자리에서 오르내립니다. 어렵게: 양손에 덤벨을 들거나 앞으로 걸어가며 이어서 합니다.
- 설명(en): Stand with feet hip-width apart and both hands on your hips. Take a long step forward with one foot. Breathe in and, keeping your torso upright, lower until your back knee is just above the floor. Breathe out and push through your front foot to return to the start. After one side, do the same number of reps on the other leg. The front knee tends to fall inward, so keep it in line with your toes. If your knees hurt, shorten the step and the depth. Easier: Hold a wall or chair with one hand and go up and down in a fixed split stance. Harder: Hold a dumbbell in each hand or keep walking forward rep after rep.

### burpee
- 그림: 수정 — [신규] 애니 a26·a43: 쪼그린 자세와 플랭크 사이에 다리를 편 채 허공에 뜬 숙인 자세가 끼어 인물이 갑자기 커지고 운동화가 검게 변함 → 손을 바닥에 둔 채 발만 뒤로 가도록 F2→F3 구간을 다시 굽기 ; [신규] F1·F2: 얼굴 앞에 빨간 수직선이 있고 F3에는 없음(균형선이 필요한 종목이 아님) → 선을 지움 ; [신규] F3: 엎드려 버티는 장인데 가슴·어깨는 회색이고 엉덩이·허벅지 뒤만 빨감 → F3는 가슴·어깨·삼두를 빨갛게 칠함 ; 설명·그림 불일치: 설명은 마지막에 뛰어오르는데 그림은 서기 → 쪼그리기 → 플랭크 세 장뿐이라 점프가 없음, 그림 쪽에 점프 장이 빠짐
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비로 벌리고 섭니다. 숨을 들이쉬며 쪼그려 앉아 두 손을 발 앞 바닥에 짚습니다. 두 발을 한꺼번에 뒤로 보내 팔을 편 엎드린 자세(플랭크)를 만듭니다. 두 발을 다시 손 쪽으로 당겨 쪼그려 앉습니다. 숨을 내쉬며 바닥을 밀고 일어나 가볍게 뛰어오릅니다. 엎드릴 때 허리가 처지기 쉬우니 배에 힘을 주어 몸통을 곧게 둡니다. 손목이나 허리가 아프거나 숨이 지나치게 차면 멈추고 쉽니다. 쉽게: 발을 한 발씩 뒤로 보내고 마지막 점프를 뺍니다. 어렵게: 엎드린 자세에서 푸시업을 한 번 넣습니다.
- 설명(en): Stand with feet shoulder-width apart. Breathe in, crouch down and place both hands on the floor in front of your feet. Jump both feet back together into a straight-arm plank. Jump both feet back in toward your hands into the crouch. Breathe out, push the floor away, stand up and do a light jump. The lower back tends to sag in the plank, so tighten your belly and keep your trunk straight. If your wrists or lower back hurt or you are badly out of breath, stop and rest. Easier: Step your feet back one at a time and skip the final jump. Harder: Add one push-up in the plank.

### situp
- 그림: 수정 — [기존] F1~F3: 세 장이 거의 같은 누운 자세이고 F3도 머리와 어깨만 살짝 들림 → F2는 등이 반쯤 들린 자세, F3는 상체가 무릎 가까이 세워진 자세 ; [신규] F1~F3: 허리 아래 바닥과 배 둘레 배경까지 빨강이 번져 있음 → 번진 빨강을 지우고 배(복직근)에만 칠함 ; [신규] (참고) 기구가 매트인데 매트가 그려져 있지 않고 고관절 굴곡근은 빨갛지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 누워 무릎을 세우고 발바닥을 바닥에 붙입니다. 두 팔을 가슴 위에 엇갈려 올립니다. 숨을 내쉬며 턱을 살짝 당기고 등을 위에서부터 말아 상체를 무릎 쪽으로 일으킵니다. 숨을 들이쉬며 허리부터 차례로 바닥에 닿게 천천히 내려갑니다. 반동으로 벌떡 일어나기 쉬우니 올라가는 속도를 늦춥니다. 발이 바닥에서 뜨면 올라가는 높이를 줄입니다. 허리나 목이 아프면 멈춥니다. 쉽게: 날개뼈(견갑골)가 바닥에서 떨어질 때까지만 올라옵니다. 어렵게: 손을 귀 옆에 가볍게 대거나 내려가는 구간을 3초에 걸쳐 합니다.
- 설명(en): Lie on a mat with knees bent and feet flat on the floor. Cross both arms over your chest. Breathe out, tuck your chin slightly and curl your back up from the top to bring your torso toward your knees. Breathe in and lower slowly, lower back touching down first. It is easy to jerk up with momentum, so slow down the way up. If your feet lift off the floor, come up less high. If your lower back or neck hurts, stop. Easier: Come up only until your shoulder blades leave the floor. Harder: Rest your hands lightly beside your ears or take 3 seconds to lower.

### legraise
- 그림: 수정 — [신규] F3: 엉덩이와 허리가 바닥에서 들려 몸통이 짧아지고 다리가 F1·F2보다 길게 그려짐(인물 비율이 바뀜) → 엉덩이를 바닥에 둔 채 다리만 수직으로 세우고 다리 길이를 맞춤 ; [신규] F3: 이 장에만 다리를 지나는 빨간 수직선이 있음 → 지우거나 세 장 모두 같은 기준으로 넣음 ; [신규] (참고) F1: 발뒤꿈치가 바닥에 놓여 있음 → 바닥에서 살짝 뜬 높이로 ; 설명·그림 불일치: 설명은 허리가 뜨지 않게 하라는데 F3는 허리와 엉덩이가 들려 있음, 그림 쪽이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 등을 대고 누워 두 다리를 곧게 펴 붙입니다. 두 손은 손바닥을 아래로 하여 엉덩이 옆 바닥에 둡니다. 숨을 내쉬며 다리를 편 채 발끝이 천장을 향할 때까지 들어 올립니다. 숨을 들이쉬며 발뒤꿈치가 바닥에 닿기 직전까지 천천히 내립니다. 다리를 내릴 때 허리가 바닥에서 뜨기 쉬우니 배에 힘을 주어 허리를 바닥에 붙입니다. 허리가 뜨기 시작하면 그 높이에서 다시 올립니다. 허리가 아프면 멈춥니다. 쉽게: 무릎을 굽힌 채 하거나 한 다리씩 번갈아 합니다. 어렵게: 다리를 내리는 구간을 3초에 걸쳐 하거나 발목에 가벼운 무게를 답니다.
- 설명(en): Lie on your back on a mat with both legs straight and together. Place your hands palms down on the floor beside your hips. Breathe out and raise your straight legs until your toes point at the ceiling. Breathe in and lower slowly until your heels are just above the floor. The lower back tends to lift as the legs come down, so tighten your belly and press your lower back into the floor. If your lower back starts to lift, raise the legs again from that height. If your lower back hurts, stop. Easier: Bend your knees or raise one leg at a time. Harder: Take 3 seconds to lower or add light ankle weights.

### pullup
- 그림: 수정 — [기존] F1~F3: 세 장 모두 팔이 거의 펴진 매달림이고 F3도 머리가 봉 아래라 턱이 봉 위로 가지 않음 → F2는 팔꿈치 직각, F3는 턱이 봉 위 ; [신규] F3: 봉을 잡은 손 간격이 F1·F2보다 눈에 띄게 넓어짐(손이 봉 위에서 미끄러진 것처럼 보임) → 세 장 모두 같은 간격으로 ; [신규] [추정] F1~F3: 주동근인 광배근(겨드랑이 아래 등 옆쪽)은 회색에 가깝고 뒤쪽 어깨와 허리 가운데가 빨감 → 등 옆쪽 넓은 근육을 빨갛게 하고 허리 가운데 빨강은 줄임 ; [신규] (참고) 애니 a26·a43: 무릎 사이에 작은 검은 얼룩
- 자극 부위·난이도 수정: 없음
- 설명(ko): 철봉을 어깨너비보다 조금 넓게, 손바닥이 앞을 보게 잡고 매달립니다. 팔을 완전히 펴고 두 다리를 가지런히 모읍니다. 숨을 내쉬며 팔꿈치를 옆구리 쪽으로 끌어내려 턱이 봉 위로 올라올 때까지 몸을 당깁니다. 숨을 들이쉬며 팔이 다 펴질 때까지 천천히 내려옵니다. 다리를 차며 반동을 쓰기 쉬우니 몸을 흔들지 않고 등(광배근)의 힘으로 당깁니다. 어깨가 귀 쪽으로 으쓱 올라가면 날개뼈(견갑골)를 먼저 아래로 내린 뒤 당깁니다. 어깨나 팔꿈치가 아프면 멈춥니다. 쉽게: 봉에 건 밴드에 발을 올려 도움을 받거나 뛰어올라 천천히 내려오기만 합니다. 어렵게: 꼭대기에서 2초 멈추거나 허리에 무게를 답니다.
- 설명(en): Hang from the bar with hands slightly wider than shoulder-width, palms facing forward. Straighten your arms fully and keep your legs together. Breathe out and drive your elbows down toward your sides until your chin clears the bar. Breathe in and lower slowly until your arms are fully straight. It is easy to kick and swing, so keep your body still and pull with your back (lats). If your shoulders shrug up toward your ears, pull your shoulder blades down first, then pull. If your shoulders or elbows hurt, stop. Easier: Put a foot in a band looped over the bar for help, or jump up and only lower slowly. Harder: Pause for 2 seconds at the top or hang weight from your waist.

### band_row
- 그림: 수정 — [신규] F1~F3: 배(복근)가 빨갛고 등은 칠해지지 않음(자극 부위는 등 중앙·광배근·이두) → 배 빨강을 지우고 등 쪽과 이두를 빨갛게 칠함 ; [신규] F1→F2·F3: 밴드가 F1은 가는 두 가닥, F2·F3는 넓은 한 가닥이고 발바닥이 아니라 발끝에 붙어 있음 → 발바닥을 감싸는 같은 밴드로 통일 ; [신규] (참고) F2·F3: 팔 위쪽 전체가 빨개 삼두까지 칠해짐
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바닥에 앉아 다리를 앞으로 뻗고 밴드를 두 발바닥 가운데에 겁니다. 밴드 양끝을 잡고 팔을 앞으로 편 채 허리를 곧게 세웁니다. 숨을 내쉬며 팔꿈치를 옆구리에 스치듯 뒤로 당겨 손이 갈비뼈 옆에 오게 합니다. 끝에서 날개뼈(견갑골)를 가운데로 모읍니다. 숨을 들이쉬며 팔을 천천히 펴 처음 자세로 돌아갑니다. 상체를 뒤로 젖혀 당기기 쉬우니 몸통은 세워 둔 채 팔만 움직입니다. 밴드가 발에서 벗겨지면 튈 수 있으니 당기기 전에 단단히 걸렸는지 확인합니다. 쉽게: 무릎을 살짝 굽히거나 더 약한 밴드를 씁니다. 어렵게: 밴드를 짧게 잡거나 당긴 자세에서 2초 멈춥니다.
- 설명(en): Sit on the floor with legs straight out and loop the band around the middle of both feet. Hold the ends with arms straight forward and sit tall. Breathe out and pull your elbows back along your sides until your hands reach the sides of your ribs. Squeeze your shoulder blades together at the end. Breathe in and straighten your arms slowly back to the start. It is easy to lean back to pull, so keep your trunk upright and move only your arms. The band can snap back if it slips off your feet, so check it is secure before you pull. Easier: Bend your knees slightly or use a lighter band. Harder: Grip the band shorter or pause for 2 seconds at the end.

### band_pullapart
- 그림: 수정 — [기존] F1~F3: 허벅지(앞·뒤)가 빨갛게 칠해져 있음 → 다리 빨강을 모두 지움 ; [기존] F1: 밴드가 가는 선 하나로 거의 보이지 않음(지금 F2·F3에는 밴드가 그려져 있어 메모와 조금 다름) → 두 손 사이에 밴드를 분명히 그림 ; [신규] F2·F3: 밴드가 막대처럼 곧고 F2는 주먹에서 어깨 뒤로, F3는 등 뒤를 지나감 → 가슴 앞에서 두 손을 잇는 늘어난 밴드로 그림 ; [신규] F3: 머리는 옆모습 그대로인데 몸만 뒷모습으로 돌아가 F2와 구도가 이어지지 않음 → 세 장을 같은 방향으로 통일 ; [신규] 애니 a43: 밴드 오른쪽 끝에 검은 덩어리가 생김 → 원화를 고친 뒤 다시 굽기 ; [신규] (참고) 균형선이 필요 없는 종목인데 빨간 수직선이 있음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반너비로 벌리고 서서 밴드를 어깨너비로 잡습니다. 손등이 위를 향하게 하고 두 팔을 어깨 높이로 앞으로 뻗습니다. 숨을 내쉬며 팔꿈치를 편 채 밴드가 가슴에 닿을 때까지 두 손을 양옆으로 벌립니다. 끝에서 날개뼈(견갑골)를 가운데로 모읍니다. 숨을 들이쉬며 밴드에 끌려가지 않게 천천히 처음 자세로 돌아옵니다. 어깨가 귀 쪽으로 으쓱 올라가기 쉬우니 어깨를 내린 채 당깁니다. 어깨가 아프면 벌리는 범위를 줄입니다. 쉽게: 더 약한 밴드를 쓰거나 밴드를 넓게 잡습니다. 어렵게: 밴드를 좁게 잡거나 벌린 자세에서 2초 멈춥니다.
- 설명(en): Stand with feet hip-width apart and hold the band at shoulder width. Turn the backs of your hands up and reach both arms forward at shoulder height. Breathe out and, with elbows straight, open your hands out to the sides until the band touches your chest. Squeeze your shoulder blades together at the end. Breathe in and return slowly to the start without letting the band pull you back. Shoulders tend to shrug up toward the ears, so keep them down as you pull. If your shoulders hurt, open less far. Easier: Use a lighter band or hold it wider. Harder: Hold the band narrower or pause for 2 seconds in the open position.

### band_press
- 그림: 수정 — [신규] F1·F3: 자극 부위가 아닌 허벅지 앞이 빨갛고 F2만 회색임 → 세 장 모두 다리 빨강을 지움 ; [신규] F3: 어깨(삼각근) 빨강이 사라지고 팔 안쪽만 빨감 → 어깨를 세 장 모두 빨갛게, 삼두는 팔 뒤쪽에 칠함 ; [신규] F1: 밴드 왼쪽 가닥이 없고 세 장 모두 두 주먹 사이가 딱딱한 막대처럼 그려져 머리 뒤를 지남 → 발밑에서 양손으로 올라오는 밴드 두 가닥을 분명히 그림 ; [신규] F1·F2: 두 장이 같은 자세라 중간 동작이 없음 → F2는 손이 정수리 높이까지 올라간 자세 ; [신규] F1·F2: 빨간 수직선이 몸 가운데가 아닌 한쪽 다리 위에 있고 F3에는 없음 → 가운데로 옮겨 세 장 모두 넣거나 모두 뺌 ; [신규] 애니 a31~a45: 머리 위에서 두 손이 좁게 모이며 밴드가 한 가닥으로 뭉개짐 → 원화를 고친 뒤 다시 굽기 ; 설명·그림 불일치: 설명은 손을 어깨 높이에서 시작하는데 그림 F1은 손이 머리 높이(팔꿈치가 어깨 높이), 그림 쪽 손을 어깨 옆으로 내리는 것이 맞음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 밴드 가운데를 두 발로 밟고 발을 어깨너비로 벌립니다. 밴드 양끝을 잡아 손을 어깨 높이로 올리고 손바닥이 앞을 보게 합니다. 숨을 내쉬며 두 손을 머리 위로 곧게 밀어 팔꿈치를 폅니다. 숨을 들이쉬며 손이 어깨 높이로 올 때까지 천천히 내립니다. 밀어 올릴 때 허리가 뒤로 꺾이기 쉬우니 배와 엉덩이에 힘을 줍니다. 밴드가 발에서 빠지면 튈 수 있으니 발바닥 가운데로 단단히 밟습니다. 어깨가 아프면 올리는 높이를 줄입니다. 쉽게: 더 약한 밴드를 쓰거나 한 팔씩 번갈아 밉니다. 어렵게: 발을 더 넓게 벌려 밴드를 팽팽하게 하거나 내리는 구간을 3초에 걸쳐 합니다.
- 설명(en): Stand on the middle of the band with feet shoulder-width apart. Hold the ends, bring your hands to shoulder height and face your palms forward. Breathe out and press both hands straight overhead until your elbows are straight. Breathe in and lower slowly until your hands are back at shoulder height. The lower back tends to arch as you press, so tighten your belly and glutes. The band can snap up if it slips, so stand on it firmly with the middle of your feet. If your shoulders hurt, press less high. Easier: Use a lighter band or press one arm at a time. Harder: Widen your stance to tighten the band or take 3 seconds to lower.

### db_goblet_squat
- 그림: 통과 — (참고) [신규] 무릎 앞의 짧은 빨간 수직선은 스쿼트(발 가운데를 지나는 긴 선)와 기준이 다르고, 자극 부위 셋째인 배(코어)는 빨갛지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 덤벨 하나를 세로로 세워 두 손으로 가슴 앞에 듭니다. 발을 어깨너비보다 조금 넓게 벌리고 발끝을 살짝 바깥으로 둡니다. 숨을 들이쉬며 가슴을 편 채 엉덩이를 뒤로 빼고 허벅지가 바닥과 나란해지거나 조금 더 낮아질 때까지 앉습니다. 내려간 자세에서 팔꿈치는 무릎 안쪽에 둡니다. 숨을 내쉬며 발바닥 전체로 바닥을 밀어 일어납니다. 덤벨 무게에 상체가 앞으로 숙여지기 쉬우니 덤벨을 가슴에 붙이고 등을 폅니다. 허리가 둥글게 말리거나 무릎이 아프면 깊이를 줄입니다. 쉽게: 덤벨 없이 하거나 뒤에 의자를 두고 엉덩이가 닿으면 일어납니다. 어렵게: 더 무거운 덤벨을 쓰거나 내려간 자세에서 2초 멈춥니다.
- 설명(en): Hold one dumbbell upright at your chest with both hands. Stand with feet slightly wider than shoulder-width, toes turned slightly out. Breathe in, keep your chest up and sit your hips back until your thighs are parallel to the floor or a little lower. At the bottom, keep your elbows inside your knees. Breathe out and push the floor away with your whole foot to stand. The weight tends to pull your torso forward, so keep the dumbbell against your chest and your back long. If your lower back rounds or your knees hurt, squat less deep. Easier: Do it without a dumbbell or stand up when your hips touch a chair behind you. Harder: Use a heavier dumbbell or pause for 2 seconds at the bottom.

### db_row
- 그림: 수정 — [신규] F1~F3: 벤치를 짚은 팔의 뒤쪽(삼두)이 빨갛고 덤벨을 당기는 팔의 이두는 칠해지지 않음 → 짚은 팔 빨강을 지우고 당기는 팔의 이두·뒤쪽 어깨를 빨갛게 칠함 ; [신규] F2·F3: 벤치 앞 모서리에 덤벨 머리 하나가 남아 붙어 있음 → 지움 ; [신규] F1: 덤벨이 벤치와 겹쳐 있어 어느 손이 덤벨을 쥐었는지 헷갈림 → 덤벨을 벤치 옆에서 팔을 편 채 든 모습으로 그림 ; [신규] 애니 a26·a43: 당기는 팔이 짙은 빨강·검정으로 변하고 덤벨이 벤치까지 내려갔다가 튀어 오름 → 원화를 고친 뒤 다시 굽기 ; [신규] (참고) 이 종목만 땋은 긴 머리로 그려짐 ; 설명·그림 불일치: 설명은 의자를 짚는데 그림은 낮은 벤치를 짚음, 어느 쪽도 틀리지 않아 설명에 벤치와 의자를 함께 적음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 벤치나 튼튼한 의자 앞에 서서 엉덩이를 뒤로 빼며 상체를 숙이고 한 손으로 벤치를 짚습니다. 반대 손으로 덤벨을 들고 등을 곧게 편 채 팔을 아래로 늘어뜨립니다. 숨을 내쉬며 팔꿈치를 뒤로 끌어 덤벨을 골반 옆까지 당깁니다. 숨을 들이쉬며 팔이 다 펴질 때까지 천천히 내립니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 몸통을 비틀어 덤벨을 끌어올리기 쉬우니 어깨와 골반을 바닥과 나란히 둡니다. 등이 굽거나 허리가 아프면 무게를 줄입니다. 쉽게: 더 가벼운 덤벨을 쓰거나 같은 쪽 무릎도 벤치에 올려 몸을 받칩니다. 어렵게: 당긴 자세에서 2초 멈추거나 내리는 구간을 3초에 걸쳐 합니다.
- 설명(en): Stand in front of a bench or sturdy chair, push your hips back to lean your torso forward and put one hand on the bench. Hold a dumbbell in the other hand and let the arm hang straight down with your back flat. Breathe out and drive your elbow back to pull the dumbbell to the side of your hip. Breathe in and lower slowly until your arm is fully straight. After one side, do the same number of reps on the other side. It is easy to twist the trunk to heave the weight up, so keep your shoulders and hips level with the floor. If your back rounds or your lower back hurts, use less weight. Easier: Use a lighter dumbbell or also rest the same-side knee on the bench for support. Harder: Pause for 2 seconds at the top or take 3 seconds to lower.

### db_press
- 그림: 수정 — [신규] F1·F2: 두 장이 같은 자세(덤벨이 귀 높이)라 중간 동작이 없음 → F2는 덤벨이 정수리 위까지 올라간 자세 ; [신규] F3: 어깨(삼각근)는 회색이고 팔 안쪽만 빨감 → 어깨를 세 장 모두 빨갛게, 삼두는 팔 뒤쪽에 칠함 ; [신규] (참고) 빨간 수직선이 몸 가운데가 아닌 한쪽 다리 위에 있고 F3에서는 흐림 ; 설명·그림 불일치: 설명은 덤벨을 어깨 높이에서 시작하는데 그림은 귀 높이(팔꿈치가 어깨 높이), 흔한 시작 자세라 설명을 그림에 맞춤
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비로 벌리고 서서 덤벨을 양손에 듭니다. 팔꿈치를 굽혀 덤벨을 귀 옆 높이에 두고 손바닥이 앞을 보게 합니다. 숨을 내쉬며 덤벨을 머리 위로 곧게 밀어 팔꿈치를 폅니다. 숨을 들이쉬며 덤벨이 귀 옆 높이로 올 때까지 천천히 내립니다. 밀어 올릴 때 허리가 뒤로 꺾이기 쉬우니 배와 엉덩이에 힘을 줍니다. 팔꿈치가 몸 뒤로 빠지지 않게 손목 바로 아래에 둡니다. 어깨가 아프면 무게나 올리는 높이를 줄입니다. 쉽게: 등받이 있는 의자에 앉아서 하거나 더 가벼운 덤벨을 씁니다. 어렵게: 한 팔씩 번갈아 밀거나 내리는 구간을 3초에 걸쳐 합니다.
- 설명(en): Stand with feet shoulder-width apart, a dumbbell in each hand. Bend your elbows to hold the dumbbells beside your ears, palms facing forward. Breathe out and press the dumbbells straight overhead until your elbows are straight. Breathe in and lower slowly until the dumbbells are back beside your ears. The lower back tends to arch as you press, so tighten your belly and glutes. Keep your elbows directly under your wrists so they do not drift behind your body. If your shoulders hurt, reduce the weight or the height. Easier: Sit on a chair with a backrest or use lighter dumbbells. Harder: Press one arm at a time or take 3 seconds to lower.

### db_curl
- 그림: 수정 — [기존] F1~F3: 팔 위쪽 빨강이 앞쪽(이두)만이 아니라 뒤쪽(삼두)까지 덮음(메모에 있는 몸통 옆 빨강은 지금 그림에서 보이지 않음) → 팔 앞쪽 이두와 전완만 빨갛게 칠함 ; [신규] F2: 덤벨 두 개가 붙어 머리 네 개가 한 줄로 이어진 한 덩어리로 보임 → 두 덤벨을 떨어뜨려 그림 ; [신규] F1~F3: 짧은 빨간 수직선 두세 개가 장마다 다른 곳(손 옆, 골반 옆, 팔꿈치 아래)에 있음 → 지우거나 팔꿈치 위치 한 곳으로 통일 ; [신규] 애니 a9·a60: 덤벨이 검게 뭉개지고 흰 원반이 생김 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반너비로 벌리고 서서 덤벨을 양손에 들고 팔을 몸 옆으로 내립니다. 손바닥이 앞을 보게 하고 팔꿈치를 옆구리에 붙입니다. 숨을 내쉬며 팔꿈치를 고정한 채 덤벨을 어깨 앞까지 들어 올립니다. 숨을 들이쉬며 팔이 다 펴질 때까지 천천히 내립니다. 상체를 뒤로 젖혀 반동을 쓰기 쉬우니 몸통을 세우고 팔만 움직입니다. 팔꿈치가 앞으로 나가면 어깨 힘을 쓰게 되니 옆구리에 붙여 둡니다. 손목이나 팔꿈치가 아프면 무게를 줄입니다. 쉽게: 더 가벼운 덤벨로 한 팔씩 번갈아 합니다. 어렵게: 내리는 구간을 3초에 걸쳐 하거나 꼭대기에서 1초 멈춥니다.
- 설명(en): Stand with feet hip-width apart, a dumbbell in each hand, arms down at your sides. Face your palms forward and pin your elbows to your sides. Breathe out and, keeping your elbows fixed, curl the dumbbells up to the front of your shoulders. Breathe in and lower slowly until your arms are fully straight. It is easy to lean back and swing, so keep your trunk upright and move only your arms. If your elbows drift forward your shoulders take over, so keep them at your sides. If your wrists or elbows hurt, use less weight. Easier: Use lighter dumbbells and curl one arm at a time. Harder: Take 3 seconds to lower or pause for 1 second at the top.

### glute_bridge
- 그림: 수정 — [신규] F1·F2: 시작 장인데 엉덩이가 이미 바닥에서 떠 있고 두 장이 거의 같음 → F1은 엉덩이가 바닥에 닿은 자세, F2는 중간 높이 ; [신규] F3: 엉덩이가 덜 올라가 어깨·골반·무릎이 일직선이 아니고 빨간 가로선(무릎 높이)에도 못 미침 → 골반을 일직선까지 올림 ; [신규] F1·F3: 허벅지 위쪽(앞, 대퇴사두)이 빨갛고 F2만 회색이라 깜빡임 → 허벅지 앞 빨강을 지우고 엉덩이와 허벅지 뒤(햄스트링)만 칠함 ; [신규] F1~F3: 발 옆 짧은 수직선은 세 장에, 가로선은 F3에만 있어 빨간 선이 장마다 다름 → 지우거나 통일 ; [신규] (참고) 이 종목만 곱슬 긴 머리로 그려지고 매트가 없음 ; 설명·그림 불일치: 설명은 어깨-골반-무릎이 일직선이 될 때까지 올리는데 그림은 거기까지 가지 않음, 그림 쪽이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 누워 무릎을 세우고 발을 골반너비로 벌려 엉덩이 가까이에 둡니다. 팔은 손바닥을 아래로 하여 몸 옆 바닥에 둡니다. 숨을 내쉬며 발뒤꿈치로 바닥을 밀어 엉덩이(대둔근)를 들어 올립니다. 어깨·골반·무릎이 일직선이 되면 엉덩이를 1초 조입니다. 숨을 들이쉬며 엉덩이를 천천히 바닥으로 내립니다. 허리를 꺾어 높이만 올리기 쉬우니 갈비뼈를 내리고 엉덩이 힘으로 올립니다. 허리가 아프면 올리는 높이를 줄입니다. 쉽게: 올리는 높이를 줄이고 멈추지 않고 내립니다. 어렵게: 한 다리를 들고 하거나 골반 위에 덤벨을 올립니다.
- 설명(en): Lie on a mat with knees bent and feet hip-width apart, close to your hips. Rest your arms on the floor at your sides, palms down. Breathe out and drive through your heels to lift your hips (glutes). When shoulders, hips and knees form a straight line, squeeze your glutes for 1 second. Breathe in and lower your hips slowly to the floor. It is easy to arch the lower back just to get higher, so keep your ribs down and lift with your glutes. If your lower back hurts, lift less high. Easier: Lift less high and lower without pausing. Harder: Do it with one leg raised or place a dumbbell on your hips.

### bird_dog
- 그림: 수정 — [기존] F1: 인물이 F2·F3보다 크고 위치도 달라 애니메이션에서 갑자기 작아짐 → 세 장의 크기·위치를 맞춤 ; [신규] F2·F3: 두 장이 거의 같아 움직임이 없음 → F2는 팔다리가 반쯤 올라간 자세 ; [신규] F1~F3: 빨간 가로선의 높이와 길이가 장마다 다름(F3는 몸을 가로지름) → 등 높이 한 줄로 통일하거나 지움 ; [신규] (참고) 자극 부위 첫째인 허리(척추 옆 근육)는 빨갛지 않고 배와 엉덩이만 빨감 ; [신규] [추정] F2·F3에서 뻗은 다리가 뻗은 팔의 반대쪽인지 그림으로 구분되지 않음 → 뻗은 팔의 반대쪽 다리가 뻗어 있음을 분명히 그림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 손과 무릎을 대고 엎드립니다. 손은 어깨 아래, 무릎은 골반 아래에 두고 등을 평평하게 폅니다. 숨을 내쉬며 한쪽 팔을 앞으로, 반대쪽 다리를 뒤로 뻗어 몸통과 같은 높이까지 올립니다. 1~2초 버틴 뒤 숨을 들이쉬며 처음 자세로 돌아옵니다. 팔과 다리를 바꿔 양쪽을 번갈아 같은 횟수로 합니다. 다리를 높이 들면 허리가 꺾이고 골반이 돌아가니 발뒤꿈치를 뒤로 밀듯이 뻗습니다. 허리가 아프면 팔다리를 드는 높이를 낮춥니다. 쉽게: 팔만 또는 다리만 따로 뻗습니다. 어렵게: 돌아올 때 팔꿈치와 무릎을 배 아래에서 맞댄 뒤 다시 뻗습니다.
- 설명(en): Get on your hands and knees on a mat. Set your hands under your shoulders and knees under your hips, back flat. Breathe out and reach one arm forward and the opposite leg back until both are level with your trunk. Hold for 1–2 seconds, then breathe in and return to the start. Switch arm and leg and alternate sides for the same number of reps. Lifting the leg too high arches the lower back and tilts the hips, so reach back as if pushing with your heel. If your lower back hurts, lift your arm and leg less high. Easier: Extend only the arm or only the leg. Harder: On the way back, touch elbow to knee under your belly, then extend again.

### superman
- 그림: 수정 — [신규] F1~F3: 팔 모양이 장마다 달라(F1 팔꿈치를 굽혀 바닥을 짚음, F2 팔을 몸 옆 뒤로 뻗음, F3 팔을 앞으로 뻗음) 한 동작으로 이어지지 않음 → 세 장 모두 팔을 머리 위로 뻗고 F1 바닥, F2 조금 듦, F3 더 높이 듦으로 통일 ; [신규] F2~F3: 다리가 바닥에서 거의 뜨지 않음 → 허벅지까지 뜬 것이 보이게 ; [신규] F1~F3: 바닥에 빨간 가로선이 있음(균형·바 경로 종목이 아님) → 삭제 ; [신규] 애니 a9·a26·a60 부근: 팔이 푸시업처럼 바닥을 짚었다가 사라지고 다시 생김 → 원화를 고친 뒤 다시 굽기 ; (참고) 어깨와 허벅지 뒤가 빨갛고 목록의 등 상부는 빨갛지 않음 ; 설명·그림 불일치: 설명은 팔다리를 함께 들어 버티는 동작인데 그림은 팔 위치가 계속 바뀌는 다른 동작처럼 보임 — 그림 쪽이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 엎드려 팔을 머리 위로 곧게 뻗고 다리는 골반 너비로 폅니다. 시선은 바닥에 두어 목을 길게 유지합니다. 숨을 내쉬며 팔과 가슴, 다리를 동시에 바닥에서 조금 들어 올립니다. 엉덩이(대둔근)와 허리(척추기립근)에 힘을 준 채 숨을 참지 않고 고르게 쉬며 버팁니다. 높이 들려고 고개를 젖히거나 허리를 꺾기 쉬우니 손끝과 발끝을 멀리 뻗는다는 느낌으로 듭니다. 허리가 찌릿하면 드는 높이를 낮추거나 멈춥니다. 쉽게: 오른팔과 왼다리만 들고 버틴 뒤 반대쪽으로 바꿉니다. 어렵게: 든 자세에서 팔꿈치를 옆구리 쪽으로 당겼다가 다시 뻗기를 반복합니다.
- 설명(en): Lie face down on a mat with your arms straight overhead and legs hip-width apart. Look at the floor to keep your neck long. Breathe out and lift your arms, chest and legs a little off the floor together. Squeeze your glutes and lower back (erectors) and hold, breathing evenly. Do not throw your head back or over-arch to get higher; reach long through your fingers and toes instead. If your lower back pinches, lift lower or stop. Easier: Lift only the right arm and left leg, hold, then switch sides. Harder: While holding, pull your elbows to your ribs and reach out again, over and over.

### incline_pushup
- 그림: 수정 — [신규] F1: 가슴이 아니라 옆구리(겨드랑이~골반)에 넓은 빨강이 칠해져 있고 F2·F3에서는 사라짐 → F1 옆구리 빨강을 지우고 세 장 모두 가슴·삼두로 통일 ; (참고) 앞쪽 어깨는 빨갛지 않음 ; (참고) 배경이 단색이 아니라 거친 벽 질감
- 자극 부위·난이도 수정: 없음
- 설명(ko): 밀리지 않는 튼튼한 벤치나 탁자 가장자리를 어깨너비보다 조금 넓게 짚습니다. 발을 뒤로 보내 머리부터 발뒤꿈치까지 한 줄로 만듭니다. 숨을 들이쉬며 팔꿈치를 굽혀 가슴이 벤치에 닿을 듯한 곳까지 내려갑니다. 숨을 내쉬며 손바닥으로 벤치를 밀어 팔을 폅니다. 엉덩이가 처지거나 솟기 쉬우니 배와 엉덩이에 힘을 줘 몸을 곧게 지킵니다. 팔꿈치가 양옆으로 활짝 벌어지면 어깨가 불편할 수 있으니 팔꿈치를 몸통 쪽으로 조금 모읍니다. 손목이나 어깨가 아프면 범위를 줄이거나 멈춥니다. 쉽게: 더 높은 탁자나 벽을 짚습니다. 어렵게: 더 낮은 받침을 쓰거나 3초에 걸쳐 천천히 내려갑니다.
- 설명(en): Place your hands slightly wider than shoulder-width on the edge of a sturdy bench or table that will not slide. Walk your feet back until your body is one line from head to heels. Breathe in and bend your elbows until your chest almost touches the bench. Breathe out and push the bench away to straighten your arms. Hips tend to sag or pike, so tighten your abs and glutes to stay straight. Flared elbows can bother the shoulders, so keep them angled a little toward your body. If your wrists or shoulders hurt, shorten the range or stop. Easier: Use a higher table or a wall. Harder: Use a lower surface or take 3 seconds to lower.

### pike_pushup
- 그림: 수정 — [신규] F2~F3: 팔꿈치가 거의 굽혀지지 않고 어깨만 앞으로 내려가 다운독 스트레칭처럼 보임(F3는 F2보다 팔이 오히려 더 펴짐) → F2 팔꿈치 반쯤, F3 팔꿈치를 깊게 굽혀 정수리가 손 앞 바닥 가까이 오게 ; [신규] F1~F3: 빨강이 어깨보다 위팔 전체에 칠해져 주동근(앞쪽 어깨)이 또렷하지 않음 → 어깨(삼각근)를 중심으로 칠하고 삼두는 팔 뒤쪽만 ; (참고) 빨간 수직선이 엉덩이와 손 두 곳에 있음 — 머리가 내려가는 길 하나면 충분
- 자극 부위·난이도 수정: 없음
- 설명(ko): 손을 어깨너비보다 조금 넓게 바닥에 짚고 발을 손 쪽으로 걸어와 엉덩이를 높이 듭니다. 몸을 ㅅ자로 만들고 무릎은 편안한 만큼만 폅니다. 숨을 들이쉬며 팔꿈치를 굽혀 정수리를 두 손보다 조금 앞쪽 바닥에 닿기 직전까지 내립니다. 숨을 내쉬며 바닥을 밀어 팔을 펴고 처음 자세로 돌아옵니다. 엉덩이가 내려가 일반 푸시업처럼 되기 쉬우니 엉덩이를 높이 둔 채 머리만 내린다는 느낌으로 합니다. 머리를 바닥에 찧지 않게 천천히 내려갑니다. 어깨나 손목이 아프면 범위를 줄이거나 멈춥니다. 쉽게: 내려가는 깊이를 절반으로 줄입니다. 어렵게: 발을 의자 위에 올립니다.
- 설명(en): Place your hands slightly wider than shoulder-width on the floor and walk your feet toward them to lift your hips high. Form an inverted V, straightening your knees only as far as is comfortable. Breathe in and bend your elbows to lower the crown of your head to just above the floor, slightly in front of your hands. Breathe out and press the floor away to straighten your arms and return. Hips tend to drop into a regular push-up, so keep them high and think of lowering only the head. Lower slowly so your head does not hit the floor. If your shoulders or wrists hurt, shorten the range or stop. Easier: Lower only halfway. Harder: Put your feet up on a chair.

### diamond_pushup
- 그림: 수정 — [신규] F1~F2: 두 손이 붙어 있지 않고 어깨너비쯤 벌어져 있어 다이아몬드 모양이 아님(일반 푸시업으로 읽힘) → 가슴 아래에서 엄지·검지를 맞댄 손 모양으로 ; [신규] F1~F2: 두 장이 거의 같고 F2에서도 팔꿈치가 거의 펴져 있음 → F2는 팔꿈치를 옆구리에 붙여 가슴이 손 가까이 내려간 자세로 ; (참고) 손 아래 바닥 밑으로 내려가는 빨간 수직선은 뜻이 불분명 ; (참고) 배경이 거친 벽 질감 ; 설명·그림 불일치: 설명은 손을 모은 다이아몬드인데 그림은 벌린 손 — 그림 쪽이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 가슴 아래 바닥에 두 손을 모아 엄지끼리, 검지끼리 맞대어 마름모를 만듭니다. 다리를 뒤로 뻗어 머리부터 발뒤꿈치까지 한 줄로 만듭니다. 숨을 들이쉬며 팔꿈치를 옆구리 가까이 둔 채 굽혀 가슴이 손등에 닿을 듯한 곳까지 내려갑니다. 숨을 내쉬며 바닥을 밀어 팔을 끝까지 폅니다. 팔꿈치가 옆으로 벌어지기 쉬우니 팔꿈치가 발 쪽을 향하게 합니다. 허리가 처지면 배와 엉덩이에 힘을 다시 줍니다. 손목이나 팔꿈치가 아프면 두 손 사이를 조금 벌립니다. 쉽게: 무릎을 바닥에 대거나 손을 벤치에 올립니다. 어렵게: 3초에 걸쳐 내려가거나 발을 낮은 받침에 올립니다.
- 설명(en): Put your hands together on the floor under your chest, thumbs touching and index fingers touching to form a diamond. Extend your legs back so your body is one line from head to heels. Breathe in and bend your elbows close to your ribs until your chest almost touches the backs of your hands. Breathe out and press the floor away until your arms are straight. Elbows tend to flare out, so point them toward your feet. If your lower back sags, re-tighten your abs and glutes. If your wrists or elbows hurt, move your hands a little apart. Easier: Drop your knees to the floor or put your hands on a bench. Harder: Take 3 seconds to lower or put your feet on a low step.

### chair_dip
- 그림: 수정 — [신규] F2~F3: 순서가 뒤바뀜(F2가 가장 깊이 내려간 자세, F3이 중간 높이)이라 애니메이션이 위→맨 아래→중간→맨 아래→위로 출렁임 → F2와 F3을 맞바꾸기 ; [신규] F1~F3: 벤치 다리가 한쪽에만 있고 바닥 근처에 가로대가 떠 있으며 그 사이에 빨간 점선 수직선이 있음 → 다리가 양쪽에 보이는 의자·벤치로 고치고 점선 삭제 ; (참고) 설명은 의자, 그림은 벤치 — 어느 쪽이든 무방
- 자극 부위·난이도 수정: 없음
- 설명(ko): 움직이지 않는 의자나 벤치 끝에 걸터앉아 엉덩이 바로 옆 가장자리를 손으로 잡습니다. 손가락은 앞을 향하게 하고 엉덩이를 의자 앞으로 빼 팔로 몸을 받칩니다. 다리는 앞으로 뻗어 발뒤꿈치를 바닥에 둡니다. 숨을 들이쉬며 팔꿈치를 뒤로 굽혀 팔꿈치가 직각이 될 때까지 엉덩이를 수직으로 내립니다. 숨을 내쉬며 손바닥으로 의자를 눌러 팔을 폅니다. 어깨가 귀 쪽으로 솟거나 엉덩이가 의자에서 멀어지기 쉬우니 어깨를 내리고 등을 의자 가까이 둡니다. 어깨 앞쪽이 아프면 더 얕게 내려가거나 멈춥니다. 쉽게: 무릎을 굽혀 발바닥을 몸 가까이 둡니다. 어렵게: 발을 다른 의자 위에 올립니다.
- 설명(en): Sit on the edge of a chair or bench that will not move and grip the edge right beside your hips. Point your fingers forward and slide your hips off the front so your arms hold you up. Extend your legs forward with your heels on the floor. Breathe in and bend your elbows straight back, lowering your hips straight down until the elbows reach a right angle. Breathe out and press into the chair to straighten your arms. Shoulders tend to shrug up and hips drift away from the chair, so keep your shoulders down and your back close to the chair. If the front of your shoulder hurts, lower less or stop. Easier: Bend your knees and bring your feet closer. Harder: Put your feet up on another chair.

### inverted_row
- 그림: 수정 — [기존] F1~F3: 몸이 거의 서 있고 봉이 머리 위에 있어 매달려 일어서는 모양 → 봉을 허리 높이로 낮추고 몸을 눕혀 발뒤꿈치만 바닥에 둔 자세로 ; [기존] F2: 허벅지 뒤가 빨강 → 다리 빨강을 지우고 등 중앙·광배근·이두로 ; [신규] F3: F2보다 팔이 다시 펴져 보여 당김의 끝 자세로 읽히지 않음 [추정] → 팔꿈치가 몸통 뒤로 가고 가슴이 봉에 닿은 자세로 ; [신규] F3: 손에서 발까지 몸을 가로지르는 빨간 사선이 있음 → 삭제 ; [신규] 애니 a37~a45 부근: 얼굴이 사라지고 뒤통수로 바뀌는 등 머리가 뒤집히고 팔 사이에 흰 얼룩이 생김 → 원화를 고친 뒤 다시 굽기 ; 설명·그림 불일치: 설명은 탁자 가장자리, 그림은 기둥에 달린 봉 — 자세는 그림 쪽이 틀렸고, 기구는 다시 그릴 때 한쪽으로 맞추기(새 설명은 낮은 봉과 탁자를 함께 적음)
- 자극 부위·난이도 수정: 없음
- 설명(ko): 무게를 실어도 움직이지 않는 허리 높이의 봉이나 튼튼한 탁자 아래에 누워 가장자리를 어깨너비보다 조금 넓게 잡습니다. 다리를 뻗어 발뒤꿈치를 바닥에 두고 팔을 편 채 매달립니다. 몸은 머리부터 발뒤꿈치까지 한 줄로 굳힙니다. 숨을 내쉬며 날개뼈(견갑골)를 모으고 팔꿈치를 뒤로 당겨 가슴을 봉이나 탁자 쪽으로 끌어올립니다. 숨을 들이쉬며 팔이 다 펴질 때까지 천천히 내려옵니다. 엉덩이가 처지거나 턱만 내밀기 쉬우니 엉덩이에 힘을 주고 가슴이 먼저 올라가게 합니다. 어깨나 손목이 아프면 범위를 줄이거나 멈춥니다. 쉽게: 무릎을 굽혀 발바닥을 바닥에 둡니다. 어렵게: 발을 의자에 올리거나 맨 위에서 2초 멈춥니다.
- 설명(en): Lie under a waist-high bar or a sturdy table that will not move under your weight and grip the edge slightly wider than shoulder-width. Extend your legs with your heels on the floor and hang with straight arms. Keep your body rigid in one line from head to heels. Breathe out, squeeze your shoulder blades together and pull your elbows back to bring your chest up to the bar or table. Breathe in and lower slowly until your arms are fully straight. Hips tend to sag and the chin tends to poke forward, so squeeze your glutes and lead with your chest. If your shoulders or wrists hurt, shorten the range or stop. Easier: Bend your knees and put your feet flat on the floor. Harder: Put your feet on a chair or pause for 2 seconds at the top.

### towel_row
- 그림: 수정 — [신규] F3: 팔꿈치가 몸 뒤로 가지 않고 얼굴 앞에서 접히며 엉덩이가 뒤로 빠져 몸이 꺾임 → 몸을 한 줄로 둔 채 손이 갈비뼈 옆, 팔꿈치가 몸통 뒤로 간 자세로 ; [신규] F1~F3: 수건이 기둥 꼭대기에 걸쳐만 있고 한쪽 끝만 잡고 있어 당기면 빠질 모양 → 기둥을 감아 양끝을 두 손으로 잡는 모양으로 ; [신규] F1~F2: 등에서 다리까지 굽은 빨간 선이 있고 F3에는 없음 → 삭제하거나 세 장 통일 ; (참고) 위팔 빨강이 이두(앞쪽)보다 팔 뒤쪽에 칠해져 보임 [추정] ; (참고) 배경이 거친 벽 질감
- 자극 부위·난이도 수정: 없음
- 설명(ko): 튼튼한 수건을 움직이지 않는 기둥이나 닫아서 잠근 문의 손잡이에 감아 걸고 양끝을 한 손씩 잡습니다. 발을 기둥 가까이에 두고 팔이 펴질 때까지 몸을 뒤로 기울입니다. 몸은 머리부터 발뒤꿈치까지 한 줄로 둡니다. 숨을 내쉬며 날개뼈(견갑골)를 모으고 팔꿈치를 옆구리 뒤로 당겨 가슴을 손 쪽으로 끌어옵니다. 숨을 들이쉬며 팔을 천천히 펴 돌아갑니다. 엉덩이를 뒤로 빼거나 어깨를 으쓱하기 쉬우니 몸을 판자처럼 굳히고 어깨를 내립니다. 수건이 빠지면 뒤로 넘어지니 당기기 전에 체중을 조금 실어 단단한지 확인합니다. 쉽게: 발을 뒤로 옮겨 몸을 더 세웁니다. 어렵게: 발을 기둥 쪽으로 더 넣어 몸을 더 눕힙니다.
- 설명(en): Wrap a strong towel around a fixed post or the handle of a closed, locked door and hold one end in each hand. Set your feet close to the post and lean back until your arms are straight. Keep your body in one line from head to heels. Breathe out, squeeze your shoulder blades together and pull your elbows back past your ribs to bring your chest to your hands. Breathe in and straighten your arms slowly to return. Hips tend to drop back and shoulders tend to shrug, so stay stiff like a plank and keep your shoulders down. A slipping towel means a fall backward, so test it with a little weight before you pull. Easier: Step your feet back to stand more upright. Harder: Walk your feet further toward the post to lean back more.

### underhand_row
- 그림: 수정 — [기존] F1~F3: 봉 높이가 장마다 다름(F1 머리 위, F2 턱 높이, F3 얼굴 높이) → 허리 높이 봉 하나로 고정 ; [기존] F3: 똑바로 서서 봉을 얼굴 앞에 든 모양 → 몸을 눕힌 채 가슴이 봉에 닿은 자세로 ; [신규] F1: 봉이 두 개(잡은 봉과 허리 뒤의 봉) 그려짐 → 하나만 ; [신규] F1~F2: 허벅지 뒤와 종아리가 빨강이고 F1은 등에 빨강이 없음 → 다리 빨강을 지우고 이두·광배근으로 ; [신규] F1~F3: 등에서 다리로 이어지는 빨간 선 → 삭제 ; [신규] F1~F3: 손바닥이 얼굴을 보는 언더그립인지 알아보기 어려움 [추정] → 손바닥 방향이 보이게 ; [신규] 애니 전 구간(24프레임): 봉이 두세 겹으로 겹치고 인물이 반투명하게 겹쳐 보이는 잔상 → 원화를 고친 뒤 다시 굽기 ; 설명·그림 불일치: 설명에는 무엇을 잡는지 없고 그림은 봉 — 탁자 가장자리는 언더그립으로 잡기 어려우므로 설명에 낮은 봉을 적어야 함(설명 쪽 보완)
- 자극 부위·난이도 수정: 자극 부위: 이두, 광배근, 등 중앙(능형근) / 난이도: 2
- 설명(ko): 무게를 실어도 움직이지 않는 허리 높이의 낮은 봉을 손바닥이 얼굴을 보게 어깨너비로 잡습니다. 봉 아래로 몸을 넣어 다리를 뻗고 발뒤꿈치를 바닥에 둡니다. 팔을 편 채 몸을 머리부터 발뒤꿈치까지 한 줄로 굳힙니다. 숨을 내쉬며 팔꿈치를 옆구리에 붙여 뒤로 당기고 가슴 아래쪽을 봉 가까이 끌어올립니다. 숨을 들이쉬며 팔이 다 펴질 때까지 천천히 내려옵니다. 손목이 꺾이거나 엉덩이가 처지기 쉬우니 손목을 곧게 두고 엉덩이에 힘을 줍니다. 팔꿈치 안쪽이나 손목이 아프면 범위를 줄이거나 멈춥니다. 쉽게: 무릎을 굽혀 발바닥을 바닥에 두거나 더 높은 봉을 잡습니다. 어렵게: 발을 의자에 올리거나 3초에 걸쳐 내려옵니다.
- 설명(en): Grip a waist-high bar that will not move under your weight with your palms facing your face, hands shoulder-width apart. Slide under the bar, extend your legs and rest your heels on the floor. Hang with straight arms and keep your body rigid from head to heels. Breathe out, pull your elbows back along your ribs and bring your lower chest up to the bar. Breathe in and lower slowly until your arms are fully straight. Wrists tend to bend and hips tend to sag, so keep your wrists straight and squeeze your glutes. If the inside of your elbow or your wrist hurts, shorten the range or stop. Easier: Bend your knees with feet flat on the floor, or use a higher bar. Harder: Put your feet on a chair or take 3 seconds to lower.

### bulgarian_split_squat
- 그림: 수정 — [신규] F3: 앞다리 종아리 전체가 빨강(F1·F2에는 없음) → 종아리 빨강을 지우고 허벅지 앞·엉덩이만 ; (참고) F1~F3: 뒷다리 허벅지 뒤도 빨강 — 앞다리만 칠하는 편이 맞음 ; (참고) 빨간 수직선이 몸통과 앞발 두 곳에 서로 다른 위치로 나뉘어 그려짐
- 자극 부위·난이도 수정: 없음
- 설명(ko): 무릎 높이의 의자나 벤치를 등지고 큰 걸음 하나만큼 앞에 섭니다. 한쪽 발등을 의자에 올리고 손은 허리에 둡니다. 숨을 들이쉬며 앞다리 무릎을 굽혀 앞 허벅지가 바닥과 나란해질 때까지 엉덩이를 수직으로 내립니다. 숨을 내쉬며 앞발 전체로 바닥을 밀어 일어섭니다. 앞무릎이 안쪽으로 무너지기 쉬우니 무릎을 발끝과 같은 방향으로 둡니다. 무릎이 아프면 내려가는 깊이를 줄입니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 쉽게: 벽이나 의자 등받이를 한 손으로 잡거나 뒷발을 바닥에 두고 합니다. 어렵게: 양손에 덤벨을 들거나 내려간 자세에서 2초 멈춥니다.
- 설명(en): Stand one big step in front of a knee-high chair or bench, facing away from it. Rest the top of one foot on the chair and put your hands on your hips. Breathe in and bend the front knee, lowering your hips straight down until the front thigh is parallel to the floor. Breathe out and push the floor away with your whole front foot to stand. The front knee tends to cave in, so keep it pointing the same way as your toes. If your knee hurts, do not go as deep. After one side, do the same number of reps on the other. Easier: Hold a wall or chair back with one hand, or keep the back foot on the floor. Harder: Hold a dumbbell in each hand or pause for 2 seconds at the bottom.

### wall_sit
- 그림: 수정 — [신규] F2: 정강이에도 빨강이 칠해짐(F1·F3에는 없음) → 삭제 ; [신규] F2~F3: 손으로 허벅지를 짚고 있음(버티기를 쉽게 만드는 흔한 실수이고 F1과 팔 모양도 다름) → 팔을 가슴 앞에 모으거나 옆으로 내린 모습으로 세 장 통일 ; [신규] 애니 전 구간: 벽 그림자가 각진 덩어리로 끊기며 프레임마다 모양이 바뀌고 배경 밝기가 좌우로 갈림 → 배경을 맞춰 다시 굽기 ; (참고) 엉덩이도 빨강(목록은 허벅지 앞만) ; (참고) 빨간 수직선 두 줄(몸 앞·발끝)의 뜻이 불분명
- 자극 부위·난이도 수정: 없음
- 설명(ko): 벽에 등을 대고 서서 발을 벽에서 두 발 길이쯤 앞으로 내딛습니다. 발은 골반 너비로 벌리고 발끝은 앞을 향하게 둡니다. 등을 벽에 붙인 채 미끄러져 내려가 허벅지가 바닥과 나란해지면 멈춥니다. 무릎은 발목 바로 위에 두어 직각을 만듭니다. 숨을 참지 않고 고르게 쉬며 정한 시간만큼 버팁니다. 손으로 허벅지를 짚고 버티기 쉬우니 팔은 가슴 앞에 모으거나 옆으로 내립니다. 무릎이 아프면 더 높은 자세로 올라와 버팁니다. 쉽게: 허벅지가 바닥과 나란해지기 전의 높은 위치에서 버팁니다. 어렵게: 버티는 시간을 늘리거나 한쪽 발을 바닥에서 살짝 듭니다.
- 설명(en): Stand with your back against a wall and step your feet about two foot-lengths away from it. Set your feet hip-width apart with toes pointing forward. Slide down the wall with your back flat against it and stop when your thighs are parallel to the floor. Keep your knees right above your ankles at a right angle. Hold for the set time, breathing evenly without holding your breath. It is tempting to rest your hands on your thighs, so cross your arms over your chest or let them hang instead. If your knees hurt, slide up to a higher position and hold there. Easier: Hold a higher position before your thighs reach parallel. Harder: Hold longer or lift one foot slightly off the floor.

### calf_raise_bw
- 그림: 수정 — [신규] F2~F3: 발끝이 아래를 향한 채 발이 바닥 그림자 위에 떠 있어 뛰어오른 것처럼 보임 → 앞꿈치는 바닥에 붙이고 뒤꿈치만 든 발로 ; [신규] F2: 손이 허리가 아니라 옆으로 내려와 F1·F3과 다름 → 손을 허리에 ; [신규] 애니 a26~a43 부근: 빨간 수직선이 톱니처럼 울퉁불퉁해짐 → 다시 굽기 ; (참고) F3 종아리가 다른 장보다 눈에 띄게 굵음 ; 설명·그림 불일치: 설명은 계단 끝에서 뒤꿈치를 계단 아래로 내리는 방식, 그림은 평평한 바닥 — 기구 없음·난이도 1에는 바닥이 맞으므로 설명 쪽을 고침(계단은 '어렵게'로 옮김)
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌리고 서서 손은 허리에 둡니다. 균형이 어려우면 벽이나 의자를 가볍게 짚습니다. 숨을 내쉬며 앞꿈치로 바닥을 눌러 뒤꿈치를 최대한 높이 듭니다. 맨 위에서 1초 멈춰 종아리(비복근·가자미근)를 조입니다. 숨을 들이쉬며 뒤꿈치를 천천히 바닥까지 내립니다. 발목이 바깥으로 꺾이거나 반동으로 튀기 쉬우니 엄지발가락 쪽에 체중을 싣고 천천히 움직입니다. 발목이나 발뒤꿈치 힘줄(아킬레스건)이 아프면 범위를 줄이거나 멈춥니다. 쉽게: 벽을 짚고 낮게만 듭니다. 어렵게: 계단 끝에 앞꿈치만 올려 뒤꿈치를 계단 아래까지 내리거나 한 발로 합니다.
- 설명(en): Stand with feet hip-width apart and hands on your hips. If balance is hard, lightly touch a wall or chair. Breathe out and press through the balls of your feet to lift your heels as high as you can. Pause for 1 second at the top and squeeze your calves (gastrocnemius, soleus). Breathe in and lower your heels slowly back to the floor. Ankles tend to roll outward and reps tend to bounce, so keep your weight over the big toes and move slowly. If your ankle or Achilles tendon hurts, shorten the range or stop. Easier: Hold a wall and rise only partway. Harder: Stand with the balls of your feet on a step and let the heels drop below it, or do it on one leg.

### single_leg_bridge
- 그림: 수정 — [신규] F1~F2: 빨강이 바닥을 미는 다리가 아니라 들어 올린 다리의 허벅지 뒤에 칠해짐 → 받친 다리 쪽 엉덩이·허벅지 뒤로 옮기기 ; [신규] F3: 받친 다리의 종아리가 빨강 → 삭제 ; [신규] F1~F3: 든 다리 각도가 장마다 다름(F1 비스듬히, F3 수직) → 한 각도로 고정 ; [신규] F2~F3: 빨간 선이 장마다 다름(F2 발 위 짧은 수직선, F3 어깨~무릎 사선과 정강이 수직선) → 삭제하거나 세 장 통일 ; [신규] 애니 전 구간(24프레임): 든 다리가 둘로 겹쳐 보이는 잔상 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 등을 대고 누워 한쪽 무릎을 세우고 발바닥을 엉덩이 가까이에 둡니다. 반대쪽 다리는 천장 쪽으로 뻗고 팔은 몸 옆 바닥에 둡니다. 숨을 내쉬며 세운 발의 뒤꿈치로 바닥을 밀어 어깨부터 무릎까지 한 줄이 될 때까지 골반을 들어 올립니다. 숨을 들이쉬며 엉덩이를 천천히 바닥 가까이 내립니다. 골반이 든 다리 쪽으로 기울거나 허리가 꺾이기 쉬우니 배에 힘을 주고 엉덩이(대둔근)로 밀어 양쪽 골반 높이를 맞춥니다. 허리가 아프면 드는 높이를 줄입니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 쉽게: 두 발을 모두 바닥에 두고 합니다. 어렵게: 맨 위에서 3초 멈추거나 받친 발을 의자에 올립니다.
- 설명(en): Lie on your back with one knee bent and that foot flat on the floor close to your hips. Extend the other leg toward the ceiling and rest your arms on the floor by your sides. Breathe out and drive through the planted heel to lift your hips until your shoulders and knee form one line. Breathe in and lower your hips slowly to just above the floor. The pelvis tends to tilt toward the raised leg and the lower back tends to arch, so tighten your abs, push with your glutes and keep both hips level. If your lower back hurts, do not lift as high. After one side, do the same number of reps on the other. Easier: Keep both feet on the floor. Harder: Pause for 3 seconds at the top or put the planted foot on a chair.

### good_morning_bw
- 그림: 통과 — (참고) [신규] 허벅지 빨강이 뒤쪽(햄스트링)뿐 아니라 옆·앞까지 넓게 칠해짐 ; (참고) [신규] F3에만 등 위 빨간 가로선이 있고 수직선 길이가 장마다 다름 ; (참고) F2~F3 무릎이 '살짝'보다 조금 더 굽어 보임
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌리고 서서 양손을 머리 뒤에 가볍게 댑니다. 무릎은 살짝만 굽히고 가슴을 폅니다. 숨을 들이쉬며 엉덩이를 뒤로 빼면서 등을 편 채 상체를 숙입니다. 허벅지 뒤(햄스트링)가 당기는 곳이나 상체가 바닥과 거의 나란한 곳까지 내려갑니다. 숨을 내쉬며 엉덩이(대둔근)에 힘을 줘 골반을 앞으로 밀며 일어섭니다. 등이 둥글게 말리거나 무릎이 많이 굽혀지기 쉬우니 등이 말리기 직전 깊이에서 멈춥니다. 허리가 아프면 숙이는 범위를 줄입니다. 쉽게: 손을 허리에 두고 절반만 숙입니다. 어렵게: 3초에 걸쳐 내려가거나 덤벨을 가슴에 안고 합니다.
- 설명(en): Stand with feet hip-width apart and rest your hands lightly behind your head. Bend your knees only slightly and lift your chest. Breathe in and push your hips back as you tip your torso forward with a flat back. Go down until you feel a stretch in the back of your thighs (hamstrings) or your torso is nearly parallel to the floor. Breathe out, squeeze your glutes and drive your hips forward to stand. The back tends to round and the knees tend to bend too much, so stop just before your back starts to round. If your lower back hurts, do not bend as far. Easier: Put your hands on your hips and bend only halfway. Harder: Take 3 seconds to lower or hug a dumbbell to your chest.

### side_plank
- 그림: 수정 — [기존] F1~F3: 인물 크기가 장마다 다름(F1·F2는 크고 F3은 작음) → 같은 크기·구도로 ; [기존] F3: 팔을 편 사이드 플랭크에 위쪽 팔까지 들어 자세가 바뀜 → 팔꿈치 받침 자세로 통일 ; [신규] F1~F2: 이 두 장도 팔꿈치가 아니라 편 팔과 주먹으로 짚고 있음 → 팔꿈치를 어깨 아래에 두고 아래팔로 받치게 ; [신규] F2~F3: 가슴은 앞을 보는데 골반에는 엉덩이 두 쪽이 뒤에서 본 것처럼 그려져 몸통이 뒤틀림 → 가슴과 골반이 같은 방향을 보게 ; [신규] F2~F3: 배 앞면(복직근)과 엉덩이 전체가 빨강 → 옆구리와 엉덩이 옆쪽 위주로 ; [신규] F3: 몸을 가로지르는 빨간 사선 → 삭제 ; 설명·그림 불일치: 설명은 팔꿈치 받침, 그림은 편 팔 — 그림 쪽이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 옆으로 누워 아래쪽 팔꿈치를 어깨 바로 아래에 두고 아래팔로 바닥을 짚습니다. 두 다리를 곧게 뻗어 발을 포개고 위쪽 손은 허리에 둡니다. 숨을 내쉬며 골반을 들어 머리부터 발까지 한 줄로 만듭니다. 숨을 참지 않고 고르게 쉬며 정한 시간만큼 버팁니다. 골반이 아래로 처지거나 엉덩이가 뒤로 빠지기 쉬우니 옆구리(복사근)와 엉덩이에 힘을 줘 골반을 앞으로 밀어 줍니다. 받친 어깨가 아프면 멈춥니다. 한쪽을 마치면 반대쪽도 같은 시간만큼 합니다. 쉽게: 아래쪽 무릎을 굽혀 바닥에 대고 버팁니다. 어렵게: 위쪽 다리를 들어 올리거나 위쪽 팔을 천장으로 뻗습니다.
- 설명(en): Lie on your side with the bottom elbow right under your shoulder and your forearm on the floor. Straighten both legs, stack your feet and put your top hand on your hip. Breathe out and lift your hips so your body is one line from head to feet. Hold for the set time, breathing evenly without holding your breath. Hips tend to sag down or drift back, so tighten your side (obliques) and glutes and push your hips forward. If the supporting shoulder hurts, stop. After one side, hold the other side for the same time. Easier: Bend the bottom knee and rest it on the floor. Harder: Raise the top leg or reach the top arm to the ceiling.

### dead_bug
- 그림: 수정 — [신규] F2: 팔이 세 개(천장으로 든 팔, 머리 뒤로 뻗은 팔, 옆 바닥으로 뻗은 팔) → 한 팔은 천장, 반대 팔만 머리 위로 ; [신규] F3: 굽힌 무릎이 사라져 두 다리가 모두 바닥에 펴져 있고 팔도 세 개로 보임 → F2의 좌우를 바꾼 자세(한 무릎은 엉덩이 위, 반대 다리만 뻗음)로 ; [신규] F2~F3: 뻗은 다리가 바닥에 닿아 있는 듯 보임 [추정] → 바닥에서 살짝 띄우기 ; [신규] 애니 a9·a60 부근: 검게 칠해진 팔이 나타났다 사라지고 a32~a37에서 굽힌 다리가 갑자기 없어짐 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 등을 대고 누워 두 팔을 천장으로 뻗습니다. 두 무릎을 직각으로 굽혀 엉덩이 위로 들어 올립니다. 배 깊은 곳(복횡근)에 힘을 줘 허리를 바닥에 붙입니다. 숨을 내쉬며 오른팔은 머리 위로, 왼다리는 앞으로 천천히 뻗어 바닥 가까이까지 내립니다. 숨을 들이쉬며 처음 자세로 돌아온 뒤 반대쪽 팔다리로 같은 동작을 합니다. 팔다리를 내릴 때 허리가 바닥에서 뜨기 쉬우니 허리가 뜨기 직전 높이까지만 내립니다. 허리가 아프면 범위를 줄이거나 멈춥니다. 쉽게: 팔은 그대로 두고 다리만 번갈아 뻗습니다. 어렵게: 뻗은 자세에서 3초 멈춥니다.
- 설명(en): Lie on your back and reach both arms toward the ceiling. Bend both knees to a right angle and lift them over your hips. Tighten your deep abs (transversus) to press your lower back into the floor. Breathe out and slowly reach your right arm overhead and your left leg forward until both are just above the floor. Breathe in, return to the start, then repeat with the opposite arm and leg. The lower back tends to lift as the limbs go down, so lower only as far as you can before it lifts. If your lower back hurts, shorten the range or stop. Easier: Keep your arms up and extend only the legs, one at a time. Harder: Pause for 3 seconds in the extended position.

### bicycle_crunch
- 그림: 수정 — [신규] F2~F3: 손이 머리 뒤가 아니라 굽힌 무릎을 잡고 있어 무릎 당기기 스트레칭처럼 보임 → 손은 머리 뒤, 반대쪽 팔꿈치가 무릎으로 가는 비틀기로 ; [신규] F1~F3: 머리와 어깨가 바닥에 붙어 있고 몸통 비틀기가 없음 → 어깨뼈를 띄우고 비튼 상체로 ; [신규] F2~F3: 두 장의 다리 모양이 거의 같아 좌우 교대가 보이지 않음 [추정] → F3는 반대쪽 무릎·팔꿈치가 만나는 자세로 ; [신규] F1~F3: 머리 높이에 화면을 가로지르는 빨간 가로선 → 삭제 ; [신규] 애니 a9·a26·a60 부근: 다리가 세 개로 보이고 손이 몸에서 떨어져 떠 있음 → 원화를 고친 뒤 다시 굽기 ; 설명·그림 불일치: 설명은 팔꿈치와 무릎을 번갈아 맞대기인데 그림은 손으로 무릎 잡기 — 그림 쪽이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 등을 대고 누워 양손을 머리 뒤에 가볍게 대고 팔꿈치를 옆으로 엽니다. 두 무릎을 직각으로 들어 올리고 어깨뼈가 바닥에서 뜰 만큼 상체를 말아 올립니다. 숨을 내쉬며 몸통을 비틀어 오른쪽 팔꿈치와 왼쪽 무릎을 가까이 가져갑니다. 이때 오른다리는 바닥에 닿지 않게 앞으로 뻗습니다. 숨을 들이쉬며 가운데로 돌아온 뒤 반대쪽으로 같은 동작을 번갈아 합니다. 손으로 목을 당기거나 팔꿈치만 움직이기 쉬우니 어깨 전체를 돌린다는 느낌으로 배(복직근·복사근)로 비틉니다. 허리가 바닥에서 뜨거나 목이 아프면 다리를 더 높이 뻗고 속도를 늦춥니다. 쉽게: 발을 바닥에 두고 한쪽 무릎씩만 당겨 팔꿈치와 맞댑니다. 어렵게: 비튼 자세마다 2초 멈추거나 뻗는 다리를 바닥 가까이 낮춥니다.
- 설명(en): Lie on your back with your hands lightly behind your head and elbows open wide. Lift both knees to a right angle and curl up until your shoulder blades leave the floor. Breathe out and twist your torso to bring your right elbow and left knee close together. At the same time extend your right leg forward without letting it touch the floor. Breathe in, return to the middle, then repeat to the other side and keep alternating. It is easy to pull on the neck or move only the elbows, so rotate your whole shoulder and twist with your abs (rectus abdominis, obliques). If your lower back lifts off the floor or your neck hurts, extend the leg higher and slow down. Easier: Keep your feet on the floor and bring up one knee at a time to meet the elbow. Harder: Pause for 2 seconds in each twist or lower the extended leg closer to the floor.

### mountain_climber
- 그림: 수정 — [신규] F2~F3: 두 장 모두 같은 쪽 다리가 앞에 있어 다리 교대가 보이지 않음(F3는 무릎이 조금 더 들어간 정도) → F3는 반대쪽 무릎을 당긴 자세로 ; [신규] F1~F3: 빨강이 어깨와 엉덩이에 칠해지고 배는 빨갛지 않음 → 배(복부)와 골반 앞쪽(고관절 굴곡근)으로 ; [신규] 애니 a26·a43 부근: 골반·허벅지가 진한 빨강과 흰 줄로 번쩍이는 색 튐 → 다시 굽기 ; (참고) 어깨에서 발까지 이어지는 빨간 사선은 수직선 규칙과 다름
- 자극 부위·난이도 수정: 없음
- 설명(ko): 어깨 바로 아래 바닥을 두 손으로 짚고 다리를 뒤로 뻗어 팔을 편 플랭크를 만듭니다. 머리부터 발뒤꿈치까지 한 줄로 두고 배에 힘을 줍니다. 한쪽 무릎을 가슴 쪽으로 빠르게 당깁니다. 그 발을 뒤로 보내면서 동시에 반대쪽 무릎을 당겨 달리듯 번갈아 반복합니다. 숨을 참지 않고 발을 바꾸는 리듬에 맞춰 짧게 내쉬고 들이쉽니다. 엉덩이가 솟거나 어깨가 손보다 뒤로 밀리기 쉬우니 어깨를 손 위에 두고 엉덩이 높이를 지킵니다. 손목이나 허리가 아프면 속도를 늦추거나 멈춥니다. 쉽게: 한 발씩 천천히 걸어 들어오듯 하거나 손을 벤치에 올립니다. 어렵게: 속도를 높이거나 무릎을 반대쪽 팔꿈치 쪽으로 당깁니다.
- 설명(en): Place your hands on the floor right under your shoulders and extend your legs back into a straight-arm plank. Keep one line from head to heels and tighten your abs. Drive one knee quickly toward your chest. Send that foot back as the other knee drives forward, alternating as if running. Do not hold your breath; breathe out and in with short breaths in rhythm with your feet. Hips tend to pike up and shoulders tend to drift behind the hands, so keep your shoulders over your hands and your hips level. If your wrists or lower back hurt, slow down or stop. Easier: Step one foot in at a time slowly, or put your hands on a bench. Harder: Go faster or drive each knee toward the opposite elbow.

### hollow_hold
- 그림: 수정 — [신규] F1~F3: 세 장 모두 머리·팔·어깨·다리가 바닥에 닿은 채 누워 있어 바나나 모양으로 뜬 자세가 없음(F3도 발뒤꿈치가 살짝 뜬 정도) → F2는 어깨뼈와 다리를 한 뼘, F3는 팔·어깨·다리를 조금 더 들어 얕은 바나나 모양으로 다시 그리기 ; [신규] F1·F3: 팔이 머리 위로 곧게 뻗지 않고 머리 뒤에서 굽혀 있고 F2만 곧게 뻗음 → 세 장 모두 팔을 귀 옆으로 곧게 ; [신규] 애니 전체: 원화가 거의 같아 움직임이 보이지 않고 a4·a8 등에서 팔 주변이 반투명하게 겹쳐 보임[추정] → 원화를 고친 뒤 다시 굽기 ; (참고) [신규] 인물이 화면 세로의 1/10쯤으로 얇게 보임
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바닥에 누워 팔을 귀 옆으로 곧게 뻗고 다리를 모아 폅니다. 배에 힘을 주어 허리를 바닥에 눌러 붙입니다. 어깨뼈와 다리를 바닥에서 한 뼘쯤 들어 몸을 얕은 바나나 모양으로 만듭니다. 그 자세로 정한 시간 동안 버팁니다. 숨을 참지 않고 짧고 고르게 쉽니다. 허리가 바닥에서 뜨기 쉬우니 뜨면 다리를 더 높이 듭니다. 목이나 허리가 아프면 멈추고 쉽니다. 쉽게: 무릎을 굽혀 가슴 쪽으로 당기고 팔은 몸 옆으로 뻗습니다. 어렵게: 팔다리를 바닥에 더 가깝게 낮추거나 몸을 앞뒤로 작게 흔듭니다.
- 설명(en): Lie on your back with arms straight by your ears and legs together. Brace your abs and press your lower back into the floor. Lift your shoulder blades and legs about a hand-width off the floor into a shallow banana shape. Hold that shape for the set time. Do not hold your breath; keep it short and even. The lower back tends to lift, so raise your legs higher if it does. Stop and rest if your neck or lower back hurts. Easier: Bend your knees toward your chest and reach your arms along your sides. Harder: Lower your arms and legs closer to the floor or rock gently back and forth.

### knee_pushup
- 그림: 수정 — [신규] F3(애니 a26~a43): 다리가 곧게 펴지고 발끝으로 버텨 무릎이 바닥에서 떨어진 일반 푸시업처럼 보임 → 무릎을 바닥에 댄 채 가슴만 내려간 자세로 ; [신규] F1: 엉덩이가 뒤로 빠진 네발 자세라 무릎부터 머리까지 일직선이 아님 → 무릎을 뒤로 옮겨 허벅지와 몸통을 한 줄로 ; [신규] F1→F3: 무릎 위치가 뒤로 미끄러지며 다리가 펴짐 → 세 장 모두 무릎과 손 위치 고정 ; (참고) [신규] F1의 팔 빨강이 위팔 앞쪽(이두 자리)에 칠해졌고 앞쪽 어깨는 빨갛지 않음 ; 설명·그림 불일치: 지금 설명은 발을 들어 올린다고 하지만 그림은 세 장 모두 발끝을 바닥에 둠 — 둘 다 쓰는 방식이라 틀린 쪽은 없고 새 설명을 그림(발끝 바닥)에 맞춤
- 자극 부위·난이도 수정: 없음
- 설명(ko): 무릎을 바닥에 대고 손을 어깨 아래에 짚습니다. 엉덩이를 앞으로 내밀어 무릎부터 머리까지 한 줄로 만듭니다. 발끝은 바닥에 가볍게 둡니다. 숨을 들이쉬며 팔꿈치를 굽혀 가슴을 바닥에서 한 뼘 위까지 내립니다. 숨을 내쉬며 손바닥으로 바닥을 밀어 팔을 폅니다. 엉덩이만 뒤에 남기 쉬우니 배와 엉덩이에 힘을 주어 몸통을 함께 움직입니다. 손목이나 어깨가 아프면 내려가는 깊이를 줄입니다. 쉽게: 손을 의자나 탁자 위에 짚고 합니다. 어렵게: 3초에 걸쳐 천천히 내려가거나 무릎을 떼고 일반 푸시업을 합니다.
- 설명(en): Kneel and place your hands under your shoulders. Push your hips forward to make a straight line from knees to head. Rest your toes lightly on the floor. Breathe in and bend your elbows to lower your chest to a hand-width above the floor. Breathe out and press the floor away to straighten your arms. The hips tend to stay behind, so tighten your abs and glutes and move the torso as one piece. If your wrists or shoulders hurt, lower less deep. Easier: Put your hands on a chair or table. Harder: Take 3 seconds to lower, or lift your knees and do full push-ups.

### wide_pushup
- 그림: 수정 — [신규] F1: 손 간격이 어깨너비라 일반 푸시업 시작 자세로 보임 → 손을 어깨너비의 1.5배로 벌려 그리기 ; [신규] F1→F3: 손 간격이 장마다 넓어져 손이 움직인 것처럼 보임 → 세 장의 손 위치를 고정 ; (참고) [신규] F1의 팔 빨강이 위팔 앞쪽(이두 자리)에 칠해짐
- 자극 부위·난이도 수정: 없음
- 설명(ko): 손을 어깨너비의 1.5배로 넓게 짚고 손끝을 살짝 바깥으로 돌립니다. 발끝으로 버텨 머리부터 발뒤꿈치까지 한 줄로 만듭니다. 숨을 들이쉬며 팔꿈치를 옆으로 굽혀 가슴을 바닥에서 한 뼘 위까지 내립니다. 숨을 내쉬며 가슴을 모으듯 바닥을 밀어 올라옵니다. 허리가 처지기 쉬우니 배와 엉덩이에 힘을 줍니다. 팔꿈치가 어깨 높이까지 벌어지기 쉬우니 팔꿈치를 어깨보다 조금 아래로 둡니다. 어깨 앞쪽이 아프면 손 간격을 좁히거나 깊이를 줄입니다. 쉽게: 무릎을 바닥에 대고 합니다. 어렵게: 내려간 자세에서 2초 멈추거나 발을 낮은 받침 위에 올립니다.
- 설명(en): Place your hands 1.5 times shoulder-width apart, fingers turned slightly out. Hold yourself on your toes in a straight line from head to heels. Breathe in and bend your elbows out to the sides to lower your chest to a hand-width above the floor. Breathe out and press up as if squeezing your chest together. The lower back tends to sag, so tighten your abs and glutes. Elbows tend to flare up to shoulder height, so keep them slightly below your shoulders. If the front of your shoulder hurts, narrow your hands or lower less deep. Easier: Do it with your knees on the floor. Harder: Pause for 2 seconds at the bottom or put your feet on a low step.

### decline_pushup
- 그림: 수정 — [신규] F1~F3: 발을 의자 앉는 판이 아니라 등받이 꼭대기에 걸쳐 놓음(불안정하고 너무 높음) → 발끝을 의자 앉는 판 위에 올린 자세로 다시 그리기 ; (참고) [신규] F3: 엉덩이에서 몸이 꺾여 머리부터 발까지 일직선이 아님 ; (참고) [신규] 가슴 위쪽보다 삼두 빨강이 더 넓게 보임
- 자극 부위·난이도 수정: 없음
- 설명(ko): 흔들리지 않는 의자나 계단을 벽에 붙여 둡니다. 손을 어깨너비보다 조금 넓게 바닥에 짚고 발끝을 의자 앉는 판 위에 올립니다. 배와 엉덩이에 힘을 주어 머리부터 발까지 한 줄로 만듭니다. 숨을 들이쉬며 팔꿈치를 굽혀 이마가 바닥에서 한 뼘 위에 올 때까지 내려갑니다. 숨을 내쉬며 바닥을 밀어 팔을 폅니다. 허리가 처지거나 엉덩이가 솟기 쉬우니 몸통을 한 줄로 둔 채 움직입니다. 어깨나 손목이 아프면 발을 더 낮은 곳에 올립니다. 쉽게: 발을 낮은 계단 한 칸에 올립니다. 어렵게: 발 받침을 더 높이거나 3초에 걸쳐 천천히 내려갑니다.
- 설명(en): Set a stable chair or step against a wall. Place your hands on the floor slightly wider than your shoulders and put your toes on the chair seat. Tighten your abs and glutes to make a straight line from head to feet. Breathe in and bend your elbows until your forehead is a hand-width above the floor. Breathe out and press the floor away to straighten your arms. The lower back tends to sag or the hips pike up, so keep the torso in one line as you move. If your shoulders or wrists hurt, put your feet on something lower. Easier: Put your feet on a single low step. Harder: Raise the foot support or take 3 seconds to lower.

### archer_pushup
- 그림: 수정 — [신규] F2·F3: 편 팔의 손이 바닥을 짚지 않고 공중에 떠 있음 → 손바닥을 옆 바닥에 짚은 채 팔을 곧게 편 자세로 ; [신규] F2·F3: 받치는 팔이 곧게 펴져 있고 가슴이 내려가지 않아 한 팔 플랭크로 보임(F2와 F3도 거의 같음) → F2는 팔꿈치를 반쯤 굽히고 F3는 가슴이 굽힌 쪽 손 위 한 뼘까지 내려간 자세로 ; [신규] F1: 손 간격이 어깨너비 → 어깨너비의 두 배쯤으로 넓게 ; [신규] 애니 a2~a6·a20~a24: 팔이 반투명하게 둘로 겹치는 잔상 → 원화를 고친 뒤 다시 굽기 ; 설명·그림 불일치: 설명은 두 손을 바닥에 짚고 한쪽 팔을 굽혀 내려가는데 그림은 한 손을 들고 팔을 편 채 버팀 — 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 손을 어깨너비의 두 배쯤으로 넓게 짚고 발끝으로 버텨 몸을 한 줄로 만듭니다. 숨을 들이쉬며 한쪽 팔꿈치를 굽혀 가슴을 그쪽 손 위 한 뼘까지 내립니다. 이때 반대쪽 팔은 손을 바닥에 짚은 채 옆으로 곧게 폅니다. 숨을 내쉬며 굽힌 팔로 바닥을 밀어 가운데로 돌아옵니다. 좌우를 번갈아 같은 횟수로 합니다. 골반이 굽힌 쪽으로 돌아가기 쉬우니 배에 힘을 주어 골반을 바닥과 나란히 둡니다. 편 팔의 팔꿈치나 어깨가 아프면 내려가는 깊이를 줄입니다. 쉽게: 무릎을 바닥에 대고 합니다. 어렵게: 편 팔의 손끝만 바닥에 대어 굽힌 팔에 몸무게를 더 싣습니다.
- 설명(en): Place your hands about twice shoulder-width apart and hold a straight line on your toes. Breathe in and bend one elbow to lower your chest to a hand-width above that hand. Keep the other arm straight out to the side with its hand on the floor. Breathe out and press with the bent arm to return to the centre. Alternate sides for the same number of reps. The hips tend to rotate toward the bent arm, so brace your abs and keep the pelvis level with the floor. If the elbow or shoulder of the straight arm hurts, lower less deep. Easier: Do it with your knees on the floor. Harder: Rest only the fingertips of the straight arm on the floor to load the bent arm more.

### plank_shoulder_tap
- 그림: 수정 — [신규] F2·F3: 두 장이 같은 손·같은 자세(먼 쪽 손이 가까운 쪽 어깨를 두드림)라 좌우를 번갈아 하는 것이 보이지 않음 → F3는 반대 손으로 반대쪽 어깨를 두드리는 자세로 ; [신규] F1~F3: 맨발이고 발이 모여 있음(다른 종목은 운동화, 설명은 발을 넓게) → 운동화를 신기고 발을 골반보다 넓게 벌려 그리기 ; [신규] F3: 배경이 매끈한 회색으로 바뀌고 어깨 빨강이 F3에만 있음 → 세 장의 배경 결과 빨강 범위를 통일 ; [신규] 애니 a2·a22·a24: 내려 짚는 팔이 움직이지 않고 반투명하게 겹쳐 나타났다 사라짐 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 손을 어깨 바로 아래에 짚고 팔을 편 플랭크 자세를 만듭니다. 발은 골반보다 넓게 벌립니다. 배와 엉덩이에 힘을 주어 머리부터 발뒤꿈치까지 한 줄로 둡니다. 숨을 내쉬며 한 손을 떼어 반대쪽 어깨를 가볍게 두드립니다. 숨을 들이쉬며 손을 제자리에 내려놓고 반대 손으로 같은 횟수만큼 합니다. 골반이 좌우로 흔들리기 쉬우니 받치는 손으로 바닥을 밀며 천천히 합니다. 손목이나 어깨가 아프면 멈춥니다. 쉽게: 무릎을 바닥에 대거나 발을 더 넓게 벌립니다. 어렵게: 발을 모으거나 어깨를 두드린 손을 2초 동안 떼고 있습니다.
- 설명(en): Place your hands directly under your shoulders in a straight-arm plank. Set your feet wider than your hips. Tighten your abs and glutes to keep a straight line from head to heels. Breathe out, lift one hand and lightly tap the opposite shoulder. Breathe in, put the hand back down and repeat with the other hand for the same number of reps. The hips tend to rock side to side, so push the floor with the supporting hand and move slowly. Stop if your wrists or shoulders hurt. Easier: Put your knees on the floor or set your feet wider. Harder: Bring your feet together or keep the tapping hand off the floor for 2 seconds.

### bear_crawl_hold
- 그림: 통과 — (참고) [신규] F3: 무릎이 골반 아래가 아니라 뒤로 빠져 다리가 길게 펴진 편이라, 무릎을 골반 아래에 두고 한 뼘만 띄운 모습이면 더 정확함 ; (참고) [신규] 빨강이 복부에만 있고 자극 부위의 어깨·허벅지 앞은 칠해지지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 손을 어깨 아래에, 무릎을 골반 아래에 두고 네발 자세를 만듭니다. 발끝을 세워 바닥을 딛습니다. 배에 힘을 주고 등을 평평하게 만든 뒤 무릎을 바닥에서 한 뼘쯤 띄웁니다. 그 높이를 지키며 정한 시간 동안 버팁니다. 숨을 참지 않고 고르게 쉽니다. 엉덩이가 높이 솟기 쉬우니 엉덩이를 어깨 높이로 낮춥니다. 손목이 아프면 멈추고 손목을 풉니다. 쉽게: 10초 버티고 무릎을 내려 쉬기를 되풀이합니다. 어렵게: 한 손이나 한 발을 번갈아 바닥에서 살짝 뗍니다.
- 설명(en): Get on all fours with hands under shoulders and knees under hips. Tuck your toes onto the floor. Brace your abs, flatten your back and lift your knees about a hand-width off the floor. Keep that height and hold for the set time. Do not hold your breath; breathe evenly. The hips tend to rise, so lower them to shoulder height. If your wrists hurt, stop and loosen them. Easier: Hold for 10 seconds, rest your knees down, and repeat. Harder: Lift one hand or one foot slightly off the floor, alternating.

### handstand_hold
- 그림: 수정 — [신규] F3: 몸통(배·가슴)은 벽을 향하는데 얼굴과 손끝은 벽 반대쪽을 향해 목이 뒤로 돌아간 것처럼 보임 → 배가 벽을 향하면 얼굴과 손끝도 벽 쪽으로 통일 ; [신규] F1·F2: 벽에 올린 발 높이와 몸 기울기가 같아 올라가는 중간 단계가 없고 F3에서 갑자기 수직이 됨 → F1 낮은 높이에서 벽 타기 시작, F2 45도, F3 수직으로 단계를 나누기 ; [신규] F3: 벽 위치와 인물 배율이 F1·F2와 달라 구도가 튐 → 세 장의 벽 위치와 배율 통일 ; [신규] 애니 전체: 벽이 짧은 얼룩으로 끊겨 있고 F3 수직 자세가 한 번도 나오지 않으며(순서 표시도 1·2뿐) a39에서 다리가 겹쳐 보임 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 벽을 등지고 서서 손을 어깨너비로 바닥에 짚습니다. 발로 벽을 한 걸음씩 타고 올라가며 손을 벽 쪽으로 옮깁니다. 배가 벽을 향한 채 팔꿈치를 곧게 펴고 몸을 한 줄로 버팁니다. 숨을 참지 않고 고르게 쉽니다. 허리가 꺾이기 쉬우니 배와 엉덩이에 힘을 주어 갈비뼈를 안으로 당깁니다. 팔에 힘이 남아 있을 때 손을 앞으로 걸어 나오며 발을 내립니다. 손목이나 어깨가 아프거나 어지러우면 바로 내려옵니다. 쉽게: 몸이 45도쯤 기운 높이까지만 올라가 버팁니다. 어렵게: 손을 벽에 더 가까이 옮기거나 버티는 시간을 늘립니다.
- 설명(en): Stand facing away from a wall and place your hands on the floor shoulder-width apart. Walk your feet up the wall one step at a time while moving your hands toward the wall. With your belly facing the wall, lock your elbows and hold your body in one line. Do not hold your breath; breathe evenly. The lower back tends to arch, so tighten your abs and glutes and pull your ribs in. Walk your hands forward and bring your feet down while your arms still have strength left. Come down at once if your wrists or shoulders hurt or you feel dizzy. Easier: Walk up only until your body is at about 45 degrees and hold there. Harder: Move your hands closer to the wall or hold longer.

### crunch
- 그림: 통과 — (참고) [신규] 원화 F1만 배경이 어두운 회색이라 F2·F3과 밝기가 다름 ; (참고) [신규] F3: 턱이 가슴 쪽으로 당겨지지 않고 얼굴이 천장을 향함(목 자세로는 무난) ; (참고) [신규] F1~F3 운동화 밑창에 빨간 선이 살짝 묻어 있음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 누워 무릎을 세우고 발바닥을 바닥에 둡니다. 손끝을 귀 옆에 가볍게 대고 팔꿈치를 옆으로 벌립니다. 숨을 내쉬며 배를 말아 어깨뼈가 바닥에서 뜰 때까지 상체를 올립니다. 허리는 바닥에 붙인 채로 둡니다. 숨을 들이쉬며 천천히 내려갑니다. 손으로 머리를 당기기 쉬우니 턱과 가슴 사이에 주먹 하나 간격을 둡니다. 목이 아프면 멈춥니다. 쉽게: 팔을 앞으로 뻗어 손이 무릎 쪽으로 미끄러지게 합니다. 어렵게: 올라간 자세에서 2초 멈추거나 팔을 머리 위로 뻗습니다.
- 설명(en): Lie on a mat with knees bent and feet flat on the floor. Rest your fingertips lightly by your ears with elbows out to the sides. Breathe out and curl your abs to lift your upper body until the shoulder blades leave the floor. Keep your lower back on the floor. Breathe in and lower slowly. The hands tend to pull on the head, so keep a fist-width gap between chin and chest. Stop if your neck hurts. Easier: Reach your arms forward and slide your hands toward your knees. Harder: Pause for 2 seconds at the top or reach your arms overhead.

### reverse_crunch
- 그림: 통과 — (참고) [신규] 애니메이션 순서 표시가 처음부터 끝까지 1로만 나옴 ; 설명·그림 불일치: 지금 설명은 무릎을 90도로 든 자세에서 시작하는데 F1과 애니메이션은 다리를 천장으로 곧게 세운 자세에서 시작하고 그 자세로 돌아감 — 둘 다 쓰는 방식이라 틀린 쪽은 없고, 새 설명은 무릎 90도(F2)를 기본으로 쓰고 곧게 편 다리는 어렵게 변형으로 적음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 누워 팔을 몸 옆에 두고 손바닥으로 바닥을 짚습니다. 다리를 들어 무릎을 90도로 굽히고 정강이를 바닥과 나란히 둡니다. 숨을 내쉬며 배 아래쪽에 힘을 주어 골반을 말아 올립니다. 엉덩이가 바닥에서 살짝 뜨고 무릎이 가슴 위로 올 때까지 당깁니다. 숨을 들이쉬며 엉덩이를 천천히 내려 처음 자세로 돌아옵니다. 다리를 휘둘러 반동을 쓰기 쉬우니 2초에 걸쳐 올리고 2초에 걸쳐 내립니다. 허리가 바닥에서 뜨며 아프면 다리를 덜 내립니다. 쉽게: 엉덩이를 들지 않고 무릎만 가슴 쪽으로 당깁니다. 어렵게: 그림 첫 장처럼 다리를 천장으로 곧게 세운 자세에서 시작합니다.
- 설명(en): Lie on a mat with arms by your sides and palms on the floor. Lift your legs with knees bent at 90° and shins parallel to the floor. Breathe out and tighten your lower abs to curl your pelvis up. Pull until your hips leave the floor slightly and your knees are over your chest. Breathe in and lower your hips slowly back to the start. The legs tend to swing for momentum, so take 2 seconds up and 2 seconds down. If your lower back lifts off the floor and hurts, lower your legs less. Easier: Keep your hips down and only draw your knees toward your chest. Harder: Start with your legs straight up toward the ceiling, as in the first picture.

### v_up
- 그림: 통과 — (참고) [신규] F3만 배경이 매끈한 회색이고 머리(묶은 머리)와 상의가 F1·F2와 달라 인물이 바뀐 것처럼 보임 ; (참고) [신규] F2: 다리만 들리고 상체는 바닥에 남아 있어 상체와 다리를 동시에 든다는 설명의 중간 단계와 조금 다름 ; (참고) [신규] 빨강이 복부에만 있고 고관절 굴곡근은 칠해지지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 누워 팔을 머리 위로 뻗고 다리를 모아 곧게 폅니다. 숨을 내쉬며 상체와 다리를 동시에 들어 올립니다. 손이 발끝에 닿아 몸이 V자가 될 때까지 접습니다. 이때 엉덩이만 바닥에 닿습니다. 숨을 들이쉬며 천천히 펴서 팔다리가 바닥에 닿기 직전까지 내립니다. 반동으로 튕겨 올라오기 쉬우니 내려가는 속도를 늦춥니다. 허리가 아프면 멈추고 쉬운 변형으로 바꿉니다. 쉽게: 무릎을 굽혀 가슴으로 당기며 상체를 일으킵니다. 어렵게: V자 자세에서 2초 멈춥니다.
- 설명(en): Lie on a mat with arms reaching overhead and legs straight together. Breathe out and lift your torso and legs at the same time. Fold until your hands reach your toes and your body makes a V. Only your hips touch the floor at this point. Breathe in and open slowly until your arms and legs are just above the floor. It is easy to bounce up with momentum, so slow down the lowering. If your lower back hurts, stop and switch to the easier version. Easier: Bend your knees and pull them to your chest as you sit up. Harder: Pause for 2 seconds in the V.

### russian_twist
- 그림: 수정 — [신규] F3: 가까운 쪽 팔꿈치와 팔뚝으로 바닥을 짚고 기대어 있고 두 손이 모여 있지 않음 → 두 손을 모아 먼 쪽 엉덩이 옆으로 돌린 자세로 ; [신규] F2·F3: 두 장 모두 손이 카메라 쪽으로만 가서 좌우 회전이 보이지 않고 가슴도 돌아가지 않음 → F2는 한쪽, F3는 반대쪽으로 어깨와 가슴이 돌아간 모습으로 ; [신규] F1~F3: 상체가 거의 누울 만큼 뒤로 젖혀져 있음 → 바닥에서 45도쯤 세운 상체로 ; (참고) [신규] 머리가 곱슬 묶음머리로 다른 종목 인물과 다름 ; (참고) [신규] 애니 a9·a60: 손 모양이 뭉개져 보임[추정]
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 앉아 무릎을 굽히고 상체를 45도쯤 뒤로 기울입니다. 두 손을 가슴 앞에서 모으고 발을 바닥에서 살짝 띄웁니다. 숨을 내쉬며 몸통을 한쪽으로 돌려 모은 손을 엉덩이 옆 바닥에 가볍게 댑니다. 숨을 들이쉬며 가운데로 돌아온 뒤 반대쪽으로 똑같이 돌립니다. 좌우를 번갈아 같은 횟수로 합니다. 팔만 움직이기 쉬우니 가슴과 어깨가 손을 따라 함께 돌게 합니다. 등이 둥글게 말리거나 허리가 아프면 상체를 더 세우고 범위를 줄입니다. 쉽게: 발뒤꿈치를 바닥에 대고 합니다. 어렵게: 덤벨이나 물병을 두 손으로 들고 합니다.
- 설명(en): Sit on a mat with knees bent and lean your torso back about 45 degrees. Bring your hands together in front of your chest and lift your feet slightly off the floor. Breathe out and rotate your torso to one side until your hands lightly touch the floor by your hip. Breathe in, return to the centre and rotate the same way to the other side. Alternate sides for the same number of reps. It is easy to move only the arms, so let your chest and shoulders turn with your hands. If your back rounds or your lower back hurts, sit taller and reduce the range. Easier: Keep your heels on the floor. Harder: Hold a dumbbell or water bottle in both hands.

### flutter_kick
- 그림: 수정 — [신규] F2(애니 a18·a52): 먼 쪽 다리가 50도쯤까지 높이 올라가 작은 발차기가 아니라 큰 가위차기로 보임 → 두 다리를 바닥에서 한두 뼘 높이로 낮추고 위아래 차이를 작게 ; (참고) [신규] F1: 다리가 바닥에 놓인 휴식 자세라 애니메이션에서 매번 다리를 바닥에 내려놓는 것처럼 보임 ; (참고) [신규] 빨강이 복부 전체에 있고 고관절 굴곡근은 칠해지지 않음 ; 설명·그림 불일치: 설명은 다리를 한 뼘 띄워 작게 교차하는데 F2는 다리를 높이 듦 — 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 누워 팔을 몸 옆에 두고 손바닥으로 바닥을 짚습니다. 배에 힘을 주어 허리를 바닥에 붙입니다. 두 다리를 곧게 펴서 바닥에서 한 뼘쯤 띄웁니다. 한쪽 다리를 조금 올리고 다른 쪽을 내리며 작고 빠르게 번갈아 찹니다. 숨을 참지 않고 고르게 쉬며 정한 시간 동안 이어 갑니다. 허리가 바닥에서 뜨기 쉬우니 뜨면 다리를 더 높이 듭니다. 허리가 아프면 멈춥니다. 쉽게: 손을 엉덩이 밑에 깔거나 무릎을 살짝 굽힙니다. 어렵게: 머리와 어깨를 바닥에서 살짝 들고 합니다.
- 설명(en): Lie on a mat with arms by your sides and palms on the floor. Brace your abs and press your lower back into the floor. Straighten both legs and lift them about a hand-width off the floor. Raise one leg a little as the other lowers, kicking in small, quick alternations. Do not hold your breath; breathe evenly and keep going for the set time. The lower back tends to lift, so raise your legs higher if it does. Stop if your lower back hurts. Easier: Tuck your hands under your hips or bend your knees slightly. Harder: Lift your head and shoulders slightly off the floor as you kick.

### hip_thrust_bw
- 그림: 수정 — [신규] F1~F3: 세 장의 골반 높이가 거의 같고 F3도 엉덩이가 무릎보다 훨씬 낮게 처져 있음 → F1은 엉덩이가 바닥 가까이, F2는 중간, F3는 골반이 무릎 높이까지 올라가 몸통이 바닥과 나란한 자세로 ; [신규] F1~F3: 벤치에 등 위쪽이 아니라 머리와 목만 걸쳐 있음 → 어깨뼈 아래쪽이 벤치 모서리에 닿게 ; [신규] F3(애니 a26~a49): 빨강이 허벅지 앞(대퇴사두근)에 칠해짐 → 엉덩이와 허벅지 뒤(햄스트링)로 ; (참고) [신규] 손이 바닥을 짚고 있어 팔로 몸을 받치는 것처럼 보임 ; 설명·그림 불일치: 설명은 등 위쪽을 기대고 골반을 무릎 높이까지 올리는데 그림은 목만 걸치고 골반이 올라가지 않음 — 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 흔들리지 않는 의자나 소파 앞에 앉아 어깨뼈 아래쪽을 모서리에 기댑니다. 무릎을 굽히고 발을 골반 너비로 벌려 바닥에 둡니다. 숨을 내쉬며 발뒤꿈치로 바닥을 밀어 골반을 무릎 높이까지 올립니다. 위에서 엉덩이(대둔근)를 1초 조입니다. 숨을 들이쉬며 엉덩이가 바닥에 닿기 직전까지 천천히 내립니다. 허리를 꺾어 높이 올리기 쉬우니 턱을 당기고 갈비뼈를 내린 채 엉덩이 힘으로 올립니다. 허리나 목이 아프면 멈추고 등을 기댄 위치를 다시 맞춥니다. 쉽게: 바닥에 누워 엉덩이를 들어 올리는 동작(글루트 브리지)으로 바꿉니다. 어렵게: 한쪽 다리를 들고 한 다리로 하거나 골반 위에 무게를 올립니다.
- 설명(en): Sit in front of a stable chair or sofa and rest the bottom of your shoulder blades on its edge. Bend your knees and place your feet flat, hip-width apart. Breathe out and push through your heels to lift your hips to knee height. Squeeze your glutes for 1 second at the top. Breathe in and lower slowly until your hips are just above the floor. It is easy to arch the lower back to get higher, so tuck your chin, keep your ribs down and lift with your glutes. If your lower back or neck hurts, stop and reset where your back rests. Easier: Switch to a glute bridge, lying on the floor and lifting your hips. Harder: Lift one leg and do it single-leg, or place a weight on your hips.

### fire_hydrant
- 그림: 수정 — [기존] F3: 다리를 옆이 아니라 뒤 위로 차올려 동키 킥 모양 → 무릎을 90도로 굽힌 채 허벅지를 옆으로 골반 높이까지 연 자세로 ; [신규] F1·F2: 두 장이 거의 같아 다리가 들리는 중간 단계가 없음 → F2는 무릎을 옆으로 조금 든 자세로 ; [신규] F3: 인물 크기와 위치가 F1·F2와 다르고 빨강이 반대쪽 엉덩이로 옮겨 감 → 구도를 통일하고 드는 다리 쪽 엉덩이 옆(중둔근)에만 빨강 ; [신규] 애니 a8~a18: 몸과 다리가 반투명하게 둘로 겹치는 잔상 → 원화를 고친 뒤 다시 굽기 ; (참고) [신규] 빨강이 엉덩이 옆(중둔근)보다 엉덩이 전체(대둔근)에 넓게 칠해짐
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트 위에서 손을 어깨 아래에, 무릎을 골반 아래에 두고 네발 자세를 만듭니다. 숨을 내쉬며 무릎을 90도로 굽힌 채 한쪽 다리를 옆으로 들어 올립니다. 허벅지가 골반 높이에 오거나 골반이 돌아가기 직전까지만 올립니다. 숨을 들이쉬며 천천히 내립니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 몸통이 반대쪽으로 기울기 쉬우니 배에 힘을 주고 양손으로 바닥을 고르게 누릅니다. 허리나 엉덩이 관절(고관절)이 아프면 드는 높이를 줄입니다. 쉽게: 드는 높이를 절반으로 줄입니다. 어렵게: 무릎 위에 밴드를 걸거나 올린 자세에서 2초 멈춥니다.
- 설명(en): On a mat, get on all fours with hands under shoulders and knees under hips. Breathe out and lift one leg out to the side with the knee bent at 90°. Lift only until the thigh reaches hip height or just before the pelvis starts to rotate. Breathe in and lower slowly. Finish one side, then do the same number of reps on the other. The torso tends to lean away, so brace your abs and press both hands evenly into the floor. If your lower back or hip joint hurts, lift less high. Easier: Lift only half as high. Harder: Loop a band above your knees or pause for 2 seconds at the top.

### glute_kickback_bw
- 그림: 수정 — [신규] F3: 다리가 거의 펴진 채 몸통 선보다 훨씬 높이 차올려져 허리를 꺾는 동작으로 보이고 발바닥도 천장을 향하지 않음 → 무릎을 90도로 굽힌 채 허벅지가 몸통과 한 줄이 되는 높이까지만 ; [신규] F3: 복부가 빨갛고 햄스트링 빨강이 사라짐 → 엉덩이와 허벅지 뒤만 빨강 ; [신규] F1·F2: 허벅지 앞쪽과 바닥에 둔 받치는 다리까지 빨갛게 칠해짐 → 차올리는 다리의 엉덩이와 허벅지 뒤만 빨강 ; [신규] F3: 배경 밝기와 인물 위치가 F1·F2와 다름 → 세 장 통일 ; [신규] 애니 a2·a10~a16·a22~a24: 다리와 몸이 반투명하게 겹치는 잔상 → 원화를 고친 뒤 다시 굽기 ; 설명·그림 불일치: 설명은 허리가 꺾이지 않는 높이까지만 올리는데 F3는 그보다 훨씬 높이 참 — 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트 위에서 손을 어깨 아래에, 무릎을 골반 아래에 두고 네발 자세를 만듭니다. 숨을 내쉬며 무릎을 굽힌 채 한쪽 다리를 뒤로 들어 발바닥이 천장을 향하게 합니다. 허벅지가 몸통과 한 줄이 되는 높이에서 엉덩이(대둔근)를 조입니다. 숨을 들이쉬며 무릎이 바닥에 닿기 직전까지 천천히 내립니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 다리를 높이 차려고 허리를 꺾기 쉬우니 배에 힘을 주고 허리가 움직이지 않는 높이까지만 올립니다. 허리가 아프면 드는 높이를 줄입니다. 쉽게: 팔꿈치를 바닥에 대고 엎드린 자세에서 합니다. 어렵게: 발목에 무게를 차거나 올린 자세에서 2초 멈춥니다.
- 설명(en): On a mat, get on all fours with hands under shoulders and knees under hips. Breathe out and lift one bent leg behind you so the sole faces the ceiling. Squeeze your glute when the thigh is in line with your torso. Breathe in and lower slowly until the knee is just above the floor. Finish one side, then do the same number of reps on the other. It is easy to arch the lower back to kick higher, so brace your abs and lift only as high as your lower back stays still. If your lower back hurts, lift less high. Easier: Do it resting on your forearms. Harder: Wear an ankle weight or pause for 2 seconds at the top.

### sumo_squat
- 그림: 수정 — [신규] F2·F3: 인물이 F1보다 1.3배쯤 크게 그려져 앉았는데도 머리 높이가 거의 내려가지 않음 → F1과 같은 배율로 맞춰 앉을수록 머리가 내려가게 ; [신규] F1: 배경 결이 F2·F3과 다르고 발끝이 조금만 바깥을 향함 → 배경을 통일하고 발끝을 45도 바깥으로 ; (참고) [신규] F2는 주먹, F3는 편 손으로 손 모양이 다르고 두 손이 모여 있지 않으며, 애니메이션은 팔을 내린 채 앉아 원화와 다름 ; (참고) [신규] 애니메이션은 인물 크기가 고르게 이어지지만 순서 표시가 끝까지 1로만 나옴 ; (참고) [신규] 빨강이 허벅지 앞쪽에 넓고 안쪽(내전근)은 뚜렷이 구분되지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비의 1.5배쯤으로 넓게 벌리고 발끝을 45도 바깥으로 둡니다. 두 손은 가슴 앞에 모아 균형을 잡습니다. 숨을 들이쉬며 가슴을 편 채 엉덩이를 아래로 내려 허벅지가 바닥과 나란해질 때까지 앉습니다. 숨을 내쉬며 발바닥 전체로 바닥을 밀어 일어납니다. 무릎이 안쪽으로 모이기 쉬우니 무릎을 발끝과 같은 방향으로 벌립니다. 상체가 앞으로 숙여지면 그 깊이에서 멈춥니다. 무릎이나 사타구니가 아프면 발 간격과 깊이를 줄입니다. 쉽게: 의자 등받이를 잡고 반만 앉습니다. 어렵게: 덤벨을 두 손으로 다리 사이에 들거나 내려간 자세에서 2초 멈춥니다.
- 설명(en): Stand with feet about 1.5 times shoulder-width apart, toes turned out 45°. Bring your hands together at your chest for balance. Breathe in, keep your chest up and lower your hips straight down until your thighs are parallel to the floor. Breathe out and push the floor away with your whole foot to stand. Knees tend to cave in, so press them out in line with your toes. If your torso tips forward, stop at that depth. If your knees or groin hurt, narrow your stance and squat less deep. Easier: Hold the back of a chair and squat halfway. Harder: Hold a dumbbell with both hands between your legs or pause for 2 seconds at the bottom.

### jump_squat
- 그림: 수정 — [기존] F2: 인물 크기가 F1·F3과 맞지 않음(화면에서 차지하는 키는 훨씬 크지만 머리·신발은 오히려 작게 그려짐, 머리 폭 약 120px 대 145px [추정]) → 세 장의 머리·신발 크기와 바닥선을 맞춤 ; [신규] F1~F3: 빨간 수직선이 F1·F3은 무릎 아래 짧은 선, F2는 다리 가운데 긴 선으로 위치와 길이가 다름 → 빼거나 발 가운데 한 자리로 통일 ; (참고) [신규] 목록의 종아리가 세 장 모두 빨갛지 않음, F3가 F1과 같은 그림이라 착지하며 무릎이 굽는 중간 모습이 없음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비로 벌리고 섭니다. 숨을 들이쉬며 엉덩이를 뒤로 빼고 허벅지가 바닥과 나란해질 때까지 앉습니다. 팔은 엉덩이 뒤로 보냅니다. 숨을 내쉬며 발바닥으로 바닥을 힘껏 밀어 뛰어오르고 팔을 머리 위로 뻗습니다. 발 앞쪽부터 닿은 뒤 무릎을 굽혀 소리 없이 착지하고 그대로 다음 스쿼트로 이어갑니다. 착지할 때 무릎이 안쪽으로 모이기 쉬우니 무릎을 발끝과 같은 방향으로 벌립니다. 무릎이나 발목이 아프면 멈추고 점프 높이를 낮춥니다. 쉽게: 뛰지 않고 일어설 때 발뒤꿈치만 드는 스쿼트로 합니다. 어렵게: 앉은 자세에서 1초 멈췄다가 더 높이 뜁니다.
- 설명(en): Stand with feet shoulder-width apart. Breathe in and sit your hips back until your thighs are parallel to the floor. Swing your arms back behind your hips. Breathe out, push hard through your feet to jump, and reach your arms overhead. Land on the balls of your feet first, bend your knees to land quietly, and flow straight into the next squat. Knees tend to cave in on landing, so keep them in line with your toes. If your knees or ankles hurt, stop and jump lower. Easier: Skip the jump and just rise onto your toes as you stand. Harder: Pause for 1 second at the bottom, then jump higher.

### pistol_squat
- 그림: 수정 — [신규] F3: 버티는 발 뒤에 신발 앞코가 하나 더 그려져 바닥에 발이 둘, 들린 발까지 셋으로 보임 → 버티는 발 하나만 남김 ; [신규] F1~F3: 인물이 F3로 갈수록 커지고(머리 폭 약 120px → 140px) 버티는 발의 바닥 높이가 장마다 다름 → 크기와 바닥선을 맞춤 ; (참고) [신규] 빨간 수직선이 F1·F3에서 버티는 발 위가 아니라 몸 앞쪽에 서 있음, 목록의 발목 안정근은 빨강 없음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 한 발로 서서 반대쪽 다리를 앞으로 곧게 뻗어 듭니다. 두 팔은 앞으로 나란히 뻗어 균형을 잡습니다. 숨을 들이쉬며 엉덩이를 뒤로 빼고 버티는 다리의 무릎을 굽혀 엉덩이가 발뒤꿈치 가까이 올 때까지 천천히 내려갑니다. 숨을 내쉬며 발바닥 전체로 바닥을 밀어 일어납니다. 발뒤꿈치가 뜨거나 무릎이 안쪽으로 쏠리기 쉬우니 뒤꿈치를 바닥에 붙이고 무릎을 발끝과 같은 방향으로 둡니다. 무릎이 아프거나 허리가 심하게 말리면 그 깊이에서 멈춥니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 쉽게: 의자나 문틀을 잡고 하거나 의자에 앉았다 일어나는 한 다리 스쿼트로 합니다. 어렵게: 맨 아래에서 2초 멈추거나 덤벨을 가슴 앞에 듭니다.
- 설명(en): Stand on one leg and hold the other leg straight out in front. Reach both arms forward for balance. Breathe in, sit your hips back, and bend the standing knee to lower slowly until your hips are close to your heel. Breathe out and push the floor away with your whole foot to stand. The heel tends to lift and the knee tends to cave in, so keep the heel down and the knee in line with your toes. If your knee hurts or your lower back rounds a lot, stop at that depth. Finish one side, then do the same number on the other. Easier: Hold a chair or door frame, or do single-leg sit-to-stands from a chair. Harder: Pause for 2 seconds at the bottom or hold a dumbbell at your chest.

### reverse_lunge
- 그림: 통과 — (참고) [신규] F1만 종이 결 배경이고 F2·F3은 매끈한 회색이라 애니메이션 첫 구간에서 배경이 바뀌어 보임
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌리고 서서 두 손을 허리에 올립니다. 숨을 들이쉬며 한 발을 뒤로 크게 내딛고 발 앞쪽으로 바닥을 짚습니다. 두 무릎을 굽혀 뒷무릎이 바닥에 닿기 직전까지 곧게 내려갑니다. 숨을 내쉬며 앞발 발바닥 전체로 바닥을 밀어 처음 자세로 돌아옵니다. 상체가 앞으로 쏠리거나 앞무릎이 안쪽으로 모이기 쉬우니 가슴을 세우고 무릎을 발끝과 같은 방향으로 둡니다. 무릎이 아프면 내려가는 깊이를 줄입니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 쉽게: 벽이나 의자를 한 손으로 잡고 절반만 내려갑니다. 어렵게: 양손에 덤벨을 들거나 내려간 자세에서 2초 멈춥니다.
- 설명(en): Stand with feet hip-width apart, hands on your hips. Breathe in, step one foot far back, and land on the ball of that foot. Bend both knees and lower straight down until the rear knee is just above the floor. Breathe out and push through the whole front foot to return to standing. The torso tends to tip forward and the front knee tends to cave in, so keep your chest up and the knee in line with your toes. If your knees hurt, lower less deep. Finish one side, then do the same number on the other. Easier: Hold a wall or chair with one hand and lower only halfway. Harder: Hold dumbbells or pause for 2 seconds at the bottom.

### side_lunge
- 그림: 수정 — [신규] F3: 두 발끝과 굽힌 무릎이 정면이 아니라 옆을 향해 있어, 상체만 정면으로 튼 앞 런지처럼 보임 → 두 발끝이 정면을 향하고 편 다리 발바닥이 바닥에 붙은 채 엉덩이를 굽힌 다리 쪽 뒤로 빼고 앉은 모습으로 ; [신규] 애니 a2~a24 거의 전 구간: 다리가 반투명하게 둘로 겹치는 잔상 → 원화를 고친 뒤 다시 굽기 ; (참고) [신규] F1만 종이 결 배경, F3에서 편 다리의 허벅지 뒤와 종아리까지 빨강
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발끝이 정면을 향하게 발을 골반 너비로 벌리고 서서 두 팔을 앞으로 뻗습니다. 숨을 들이쉬며 한 발을 옆으로 크게 내딛고 그쪽 무릎을 굽혀 엉덩이를 뒤로 빼며 앉습니다. 반대쪽 다리는 곧게 편 채 발바닥 전체를 바닥에 붙입니다. 숨을 내쉬며 굽힌 쪽 발로 바닥을 밀어 처음 자세로 돌아옵니다. 굽힌 무릎이 안쪽으로 쏠리기 쉬우니 무릎을 발끝과 같은 방향으로 둡니다. 허벅지 안쪽이나 무릎이 아프면 보폭과 깊이를 줄입니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 쉽게: 보폭을 좁히고 절반만 앉습니다. 어렵게: 덤벨을 가슴 앞에 들거나 앉은 자세에서 2초 멈춥니다.
- 설명(en): Stand with feet hip-width apart, toes pointing forward, arms reaching forward. Breathe in, step one foot far out to the side, bend that knee, and sit your hips back. Keep the other leg straight with the whole foot flat on the floor. Breathe out and push off the bent-leg foot to return to standing. The bent knee tends to cave in, so keep it in line with your toes. If your inner thigh or knee hurts, shorten the step and the depth. Finish one side, then do the same number on the other. Easier: Take a shorter step and sit only halfway. Harder: Hold a dumbbell at your chest or pause for 2 seconds at the bottom.

### step_up
- 그림: 수정 — [신규] F2: F1과 거의 같은 그림이라 올라서는 중간 모습이 없음 → 뒷발이 바닥에서 떨어지고 의자 위 무릎이 절반쯤 펴진 모습으로 ; [신규] F3: 의자가 좌우로 뒤집혀 등받이가 반대쪽에 있고 위치와 크기도 달라짐 → F1과 같은 의자·같은 자리 위에 선 모습으로 ; [신규] 애니 a8~a16: 의자가 둘로 겹치고 인물이 반투명하게 겹치는 잔상 → 원화를 고친 뒤 다시 굽기 ; [신규] F1·F2: 바닥에 둔 뒷다리의 허벅지 뒤와 종아리가 빨갛고 올라서는 쪽 엉덩이는 회색 → 의자 위 다리의 허벅지 앞과 엉덩이만 빨강 ; (참고) [신규] F1·F2에서 두 손으로 무릎을 짚어 손으로 밀고 올라가는 것처럼 보임
- 자극 부위·난이도 수정: 없음
- 설명(ko): 벽에 붙여 둔 무릎 높이의 튼튼한 의자나 계단 앞에 서서 한 발을 발바닥 전체로 올립니다. 상체를 살짝 앞으로 기울이고 배에 힘을 줍니다. 숨을 내쉬며 올린 발로만 밀어 무릎과 엉덩이를 펴고 올라섭니다. 숨을 들이쉬며 같은 발로 버티면서 반대 발을 천천히 바닥에 내립니다. 바닥의 뒷발로 차고 올라가기 쉬우니 뒷발은 발끝만 가볍게 대고 시작합니다. 올라설 때 무릎이 안쪽으로 쏠리거나 아프면 더 낮은 높이로 바꿉니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 쉽게: 낮은 계단에서 하거나 벽을 한 손으로 짚습니다. 어렵게: 양손에 덤벨을 들거나 3초에 걸쳐 내려옵니다.
- 설명(en): Stand in front of a sturdy knee-high chair or step set against a wall, and place one whole foot on it. Lean your torso slightly forward and brace your abs. Breathe out and drive through the top foot only, straightening the knee and hip to stand up on it. Breathe in and lower the other foot slowly to the floor, controlling with the same leg. It is easy to push off the back foot, so start with only its toes resting lightly on the floor. If the knee caves in or hurts as you step up, switch to a lower step. Finish one side, then do the same number on the other. Easier: Use a low step or keep one hand on a wall. Harder: Hold dumbbells or take 3 seconds to lower.

### nordic_curl
- 그림: 수정 — [신규] F1~F3: 허벅지 앞(대퇴사두근)까지 빨갛게 칠해짐 → 허벅지 뒤(햄스트링)만 빨강 ; [신규] F2·F3: 기울기가 작고(F3도 손이 가슴 앞, 20~30° 정도 [추정]) 엉덩이가 뒤로 빠져 무릎부터 머리까지 일직선이 아님 → F2 약 30°, F3 약 60°로 곧게 기울고 손이 바닥을 받으려는 모습 ; [신규] F1~F3: 발목 띠가 어디에도 걸려 있지 않아 발목을 고정한 것으로 읽히지 않음 → 소파 밑이나 파트너의 손 같은 고정물을 그림 ; (참고) [신규] 애니메이션 전 구간에 옅은 겹침
- 자극 부위·난이도 수정: 없음
- 설명(ko): 무릎 밑에 매트나 수건을 깔고 무릎을 꿇습니다. 발목을 소파 밑이나 파트너의 손에 단단히 고정하고 두 손은 가슴 앞에 둡니다. 숨을 들이쉬며 무릎부터 머리까지 일직선을 유지한 채 몸을 앞으로 최대한 천천히 기울입니다. 더 버틸 수 없으면 두 손으로 바닥을 짚어 몸을 받습니다. 숨을 내쉬며 손으로 바닥을 살짝 밀고 허벅지 뒤(햄스트링)로 당겨 처음 자세로 돌아옵니다. 엉덩이가 뒤로 빠지며 허리가 접히기 쉬우니 엉덩이(대둔근)에 힘을 주어 골반을 앞으로 밉니다. 허벅지 뒤가 찌릿하거나 쥐가 나면 바로 멈춥니다. 쉽게: 기울이는 범위를 절반으로 줄이거나 앞에 놓은 의자를 손으로 짚습니다. 어렵게: 손으로 밀지 않고 허벅지 뒤 힘만으로 올라옵니다.
- 설명(en): Kneel on a mat or folded towel. Anchor your ankles firmly under a sofa or in a partner's hands, and hold your hands in front of your chest. Breathe in and lean your body forward as slowly as you can, keeping a straight line from knees to head. When you can no longer hold, catch yourself with both hands on the floor. Breathe out, push lightly off the floor, and pull back up with the backs of your thighs (hamstrings). The hips tend to shoot back and fold, so squeeze your glutes and keep the pelvis pushed forward. If the back of your thigh twinges or cramps, stop right away. Easier: Lean only half as far or catch yourself on a chair placed in front. Harder: Come back up with the hamstrings alone, without pushing off your hands.

### jumping_jack
- 그림: 통과 — (참고) [신규] F1·F2는 발끝이 아래로 늘어져 떠 있는 모습이고 바닥 그림자가 F3에만 있음, 빨강은 허벅지 앞과 정강이·종아리 쪽에만 있음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 모으고 팔을 몸 옆에 붙여 곧게 섭니다. 가볍게 뛰면서 발을 어깨너비보다 넓게 벌리고 두 팔을 옆으로 들어 머리 위에서 모읍니다. 다시 뛰면서 발을 모으고 팔을 몸 옆으로 내립니다. 숨을 참지 않고 박자에 맞춰 고르게 쉽니다. 발뒤꿈치로 쿵쿵 떨어지기 쉬우니 발 앞쪽으로 가볍게 착지하고 무릎을 살짝 굽힙니다. 무릎이나 발목이 아프면 멈추고, 어깨가 불편하면 팔을 어깨 높이까지만 듭니다. 쉽게: 뛰지 않고 한 발씩 옆으로 내딛으며 팔을 올립니다. 어렵게: 박자를 빠르게 하거나 발을 벌릴 때 살짝 앉습니다.
- 설명(en): Stand tall with feet together and arms at your sides. Hop lightly, jump your feet wider than shoulder-width, and raise your arms out to the sides until your hands meet overhead. Hop again, bring your feet together, and lower your arms to your sides. Do not hold your breath; breathe evenly with the rhythm. It is easy to thud down on the heels, so land lightly on the balls of your feet with knees slightly bent. If your knees or ankles hurt, stop; if your shoulders are uncomfortable, raise the arms only to shoulder height. Easier: Skip the jump and step one foot out at a time as you raise your arms. Harder: Speed up the rhythm or dip into a small squat as the feet go wide.

### high_knees
- 그림: 수정 — [신규] F2·F3: 두 장 모두 같은 쪽 다리를 들고 있어 좌우를 번갈아 뛰는 동작이 보이지 않음 → F3를 반대쪽 무릎을 든 모습으로 ; [신규] F3: 팔이 주먹을 지르듯 앞으로 곧게 뻗어 있음 → 팔꿈치를 굽혀 달리듯 흔드는 팔로 ; [신규] 애니 a2~a4, a22~a24: 든 다리와 팔이 반투명하게 겹치는 잔상 → 원화를 고친 뒤 다시 굽기 ; (참고) [신규] F2는 엉덩이가 빨갛고 F3는 회색이라 빨강 범위가 다름, F3에만 바닥 그림자가 없음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌리고 곧게 서서 팔꿈치를 굽힙니다. 제자리에서 달리듯 한쪽 무릎을 골반 높이까지 빠르게 끌어올립니다. 그 발이 바닥에 닿는 순간 반대쪽 무릎을 올리며 좌우를 번갈아 이어갑니다. 올린 무릎의 반대쪽 팔을 앞으로 보내며 달리듯 팔을 흔듭니다. 숨을 참지 않고 짧고 고르게 쉬면서 정해진 시간 동안 박자를 유지합니다. 상체가 뒤로 젖혀지기 쉬우니 배에 힘을 주고 가슴을 세웁니다. 발 앞쪽으로 가볍게 착지하고 무릎이나 발목이 아프면 멈춥니다. 쉽게: 뛰지 않고 제자리걸음으로 무릎을 번갈아 높이 듭니다. 어렵게: 박자를 더 빠르게 하거나 골반 높이에 둔 손바닥을 무릎으로 칩니다.
- 설명(en): Stand tall with feet hip-width apart and elbows bent. Run on the spot, driving one knee quickly up to hip height. As that foot touches down, drive the other knee up and keep alternating. Swing the arm opposite the raised knee forward, pumping your arms as if running. Do not hold your breath; breathe short and evenly and keep the rhythm for the set time. The torso tends to lean back, so brace your abs and keep your chest up. Land lightly on the balls of your feet, and stop if your knees or ankles hurt. Easier: March on the spot without jumping, lifting each knee high. Harder: Go faster, or hold your palms at hip height and tap them with your knees.

### skater_jump
- 그림: 수정 — [신규] F3: F1과 같은 쪽 발로 서 있어 반대 발로 착지한 모습이 아님 → F1의 좌우를 뒤집은 자세(반대 발 착지, 다른 다리가 뒤로 교차)로 ; [신규] F1·F3: 무릎이 거의 펴지고 상체가 곧게 서 있으며 바닥 그림자가 없어 한 발로 착지해 버티는 자세로 읽히지 않음(공중에서 달리는 모습처럼 보임) → 착지한 무릎을 굽히고 상체를 살짝 숙인 자세에 바닥 그림자를 넣음 ; [신규] 애니 a2~a24 거의 전 구간: 인물이 둘셋으로 겹치는 잔상 → 원화를 고친 뒤 다시 굽기 ; (참고) [신규] F2는 옆으로 뛰는 모습보다 다리를 앞뒤로 벌린 점프처럼 보임 [추정]
- 자극 부위·난이도 수정: 없음
- 설명(ko): 한 발로 서서 무릎을 살짝 굽히고 반대쪽 다리는 뒤로 교차해 발끝을 띄웁니다. 상체를 조금 앞으로 숙이고 배에 힘을 줍니다. 숨을 내쉬며 디딘 발로 바닥을 밀어 옆으로 크게 뜁니다. 숨을 들이쉬며 반대 발로 착지하고 무릎과 엉덩이를 굽혀 충격을 받습니다. 뒷다리는 뒤로 교차하고 팔은 스케이트를 타듯 흔들며 좌우로 반복합니다. 착지한 무릎이 안쪽으로 꺾이기 쉬우니 무릎을 발끝과 같은 방향으로 둡니다. 무릎이나 발목이 아프면 멈추고 뛰는 폭을 줄입니다. 쉽게: 뛰지 않고 옆으로 한 걸음씩 내딛으며 뒷발 끝을 바닥에 댑니다. 어렵게: 더 멀리 뛰고 착지한 자세에서 1초 버팁니다.
- 설명(en): Stand on one foot with the knee slightly bent and the other leg crossed behind, toes off the floor. Lean your torso slightly forward and brace your abs. Breathe out and push off the standing foot to leap wide to the side. Breathe in as you land on the other foot, bending the knee and hip to absorb the impact. Sweep the free leg behind and swing your arms like a skater, repeating side to side. The landing knee tends to buckle inward, so keep it in line with your toes. If your knees or ankles hurt, stop and shorten the leap. Easier: Step side to side without jumping and tap the back toes on the floor. Harder: Leap farther and hold each landing for 1 second.

### chin_up
- 그림: 수정 — [기존] F1~F3: F1·F2가 거의 같은 매달림이고(F2는 팔꿈치가 조금만 굽음) F3도 머리 꼭대기가 봉 높이에서 멈춰 턱이 봉 위로 오지 않음, 뒤에서 본 구도라 손바닥이 몸을 향한 그립인지 읽히지 않아 풀업과 구분되지 않음 → 앞이나 비스듬한 앞에서 본 구도로 손바닥이 몸을 향한 그립을 보이고 F2 팔꿈치 90°, F3 턱이 봉 위 ; [신규] F3: 손 간격이 F1·F2(어깨너비)보다 넓어지고 팔꿈치가 옆으로 벌어져 넓게 잡은 풀업처럼 보임 → 세 장 모두 어깨너비, 팔꿈치는 몸 앞 아래로 ; [신규] F1~F3: 주동근으로 적힌 이두는 보이지 않고 팔 뒤쪽·어깨 뒤와 허리 가운데가 빨강 → 이두·광배근·등 위쪽이 보이는 구도와 빨강으로 ; [신규] 빨간 수직선이 F3에만 있음 → 세 장을 통일하거나 뺌 ; [신규] 애니 a8~a10, a16~a18: 머리와 팔이 둘로 겹치는 잔상 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 자극 부위: 광배근, 이두, 등 위쪽 / Lats, Biceps, Upper back [추정: 당기는 주동근은 광배근이고 풀업보다 이두 비중이 큰 정도] / 난이도: 3 그대로(풀업 4와 견주어 맞음)
- 설명(ko): 손바닥이 몸을 향하게 봉을 어깨너비로 잡고 팔을 다 펴고 매달립니다. 어깨를 귀에서 멀리 끌어내리고 배에 힘을 줍니다. 숨을 내쉬며 팔꿈치를 옆구리 쪽으로 당겨 턱이 봉 위로 올라올 때까지 몸을 끌어올립니다. 숨을 들이쉬며 팔이 다 펴질 때까지 천천히 내려옵니다. 다리를 차거나 몸을 흔들어 올라가기 쉬우니 흔들림이 멎은 뒤에 다음 횟수를 시작합니다. 턱만 내밀어 봉을 넘기지 말고 가슴을 봉 쪽으로 가져갑니다. 팔꿈치나 어깨, 손목이 아프면 멈춥니다. 쉽게: 의자를 딛고 올라간 자세에서 천천히 내려오기만 하거나 봉에 건 밴드에 발을 올립니다. 어렵게: 위에서 2초 멈추거나 4초에 걸쳐 내려옵니다.
- 설명(en): Grip the bar shoulder-width with palms facing you and hang with arms fully straight. Pull your shoulders down away from your ears and brace your abs. Breathe out and pull your elbows down toward your sides until your chin clears the bar. Breathe in and lower slowly until your arms are fully straight. It is easy to kick or swing to get up, so let the swing settle before each rep. Bring your chest toward the bar instead of just poking your chin over it. If your elbows, shoulders or wrists hurt, stop. Easier: Step up on a chair to the top position and only lower slowly, or loop a band over the bar and stand in it. Harder: Pause for 2 seconds at the top or take 4 seconds to lower.

### hanging_knee_raise
- 그림: 수정 — [신규] F1~F3: 머리와 목은 뒤통수(모자 뒤 조임끈)로, 몸통은 배가 보이는 앞모습으로 그려져 머리가 뒤로 돌아간 것처럼 보임 → 얼굴이 보이는 앞모습으로 통일 ; [신규] F3: 무릎 높이가 F2와 같은 골반 높이이고 다리만 옆으로 틀어져 있어 가슴 쪽으로 더 끌어올린 끝 자세가 아님 → 정면 그대로 무릎이 가슴 앞까지 올라가고 골반이 말려 올라간 모습으로 ; (참고) [신규] F1·F2는 배 전체, F3는 배 아래쪽만 빨강이라 빨강 범위가 다름, 목록의 악력(전완)은 빨강 없음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 봉을 어깨너비로 잡고 팔과 다리를 펴고 매달립니다. 어깨를 귀에서 멀리 끌어내리고 배에 힘을 줍니다. 숨을 내쉬며 무릎을 굽혀 가슴 쪽으로 끌어올리고 끝에서 골반을 살짝 말아 올립니다. 숨을 들이쉬며 다리를 천천히 내립니다. 반동으로 다리를 차올리기 쉬우니 내린 뒤 잠깐 멈춰 흔들림을 없앱니다. 내릴 때 허리가 심하게 꺾이지 않게 배의 힘을 끝까지 유지합니다. 어깨나 허리가 아프거나 손이 미끄러지면 내려옵니다. 쉽게: 무릎을 골반 높이까지만 올리거나 바닥에 누워 무릎을 당기는 동작으로 바꿉니다. 어렵게: 위에서 2초 멈추거나 다리를 펴고 올립니다.
- 설명(en): Grip the bar shoulder-width and hang with arms and legs straight. Pull your shoulders down away from your ears and brace your abs. Breathe out, bend your knees and draw them up toward your chest, curling your pelvis up slightly at the top. Breathe in and lower your legs slowly. It is easy to kick the legs up with momentum, so pause briefly at the bottom to kill the swing. Keep your abs tight all the way down so your lower back does not arch hard. If your shoulders or lower back hurt, or your grip slips, come down. Easier: Raise the knees only to hip height, or do knee tucks lying on your back. Harder: Pause for 2 seconds at the top or raise straight legs.

### hanging_leg_raise
- 그림: 수정 — [신규] F3: 배(복부)는 회색이고 허벅지 뒤(햄스트링)가 빨강 → F1·F2처럼 배를 빨강으로 하고 허벅지 뒤 빨강은 뺌(애니 a26~a49도 같은 문제) ; [신규] 빨간 수직선이 F1·F3에만 있고 F2에는 없음 → 세 장을 통일하거나 뺌 ; 설명·그림 불일치: 지금 설명은 다리를 '바닥과 평행할 때까지' 올리는데 F3는 평행을 넘겨 발을 봉 쪽으로 더 올림 → 난이도 4 기준으로는 설명이 맞고 그림이 범위를 넘김 [추정], F2를 약 45°, F3를 평행으로 고치거나 설명에 '힘이 남으면 더 높이'를 넣어 맞춤 ; (참고) [신규] 목록의 악력(전완)은 빨강 없음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 봉을 어깨너비로 잡고 팔과 다리를 펴고 매달립니다. 어깨를 귀에서 멀리 끌어내리고 배에 힘을 줍니다. 숨을 내쉬며 두 다리를 곧게 편 채 바닥과 나란해질 때까지 들어 올립니다. 숨을 들이쉬며 다리를 천천히 내리고 몸이 흔들리지 않게 멈춥니다. 반동을 쓰거나 무릎이 굽기 쉬우니 속도를 늦추고 버틸 수 있는 높이까지만 올립니다. 내릴 때 허리가 꺾이지 않게 배의 힘을 유지합니다. 어깨나 허리가 아프거나 손이 미끄러지면 내려옵니다. 쉽게: 무릎을 굽혀 올리는 행잉 니 레이즈로 합니다. 어렵게: 나란한 높이를 넘겨 발끝을 봉 쪽으로 더 올립니다.
- 설명(en): Grip the bar shoulder-width and hang with arms and legs straight. Pull your shoulders down away from your ears and brace your abs. Breathe out and raise both legs, kept straight, until they are parallel to the floor. Breathe in, lower the legs slowly, and stop without letting your body swing. It is easy to use momentum or bend the knees, so slow down and raise only as high as you can control. Keep your abs tight on the way down so your lower back does not arch. If your shoulders or lower back hurt, or your grip slips, come down. Easier: Do hanging knee raises with bent knees. Harder: Go past parallel and bring your toes up toward the bar.

### dead_hang
- 그림: 수정 — [신규] F2: 배경만 매끈한 회색이고(F1·F3은 종이 결) 등 아래 바깥쪽(광배근)이 빨갛게 칠해져 애니메이션(a7·a19 부근)에서 배경과 빨강이 깜박임 → F1·F3과 같은 배경으로 하고 빨강은 전완으로 통일 ; (참고) [신규] 세 장이 거의 같아 어깨를 으쓱한 자세(F1)와 끌어내린 자세(F2·F3)의 차이가 잘 보이지 않음, 목록의 어깨 안정근은 빨강 없음, 버티는 종목인데 빨간 수직선이 있음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 봉을 어깨너비로 잡고 엄지까지 감아 쥡니다. 발을 바닥에서 떼고 팔을 편 채 매달립니다. 어깨를 귀에서 멀리 끌어내려 목을 길게 만듭니다. 배에 힘을 주어 몸이 흔들리지 않게 하고 정해진 시간 동안 버팁니다. 숨을 참지 않고 고르게 쉽니다. 어깨가 귀까지 올라간 채 축 늘어지기 쉬우니 날개뼈(견갑골)를 아래로 당긴 자세를 유지합니다. 어깨나 팔꿈치가 아프면 멈추고, 손이 풀리기 전에 발을 딛고 내려옵니다. 쉽게: 발끝을 의자나 바닥에 살짝 대고 체중을 덜어 매달립니다. 어렵게: 버티는 시간을 늘리거나 한 손씩 번갈아 매달립니다.
- 설명(en): Grip the bar shoulder-width and wrap your thumbs around it. Lift your feet off the floor and hang with straight arms. Pull your shoulders down away from your ears so your neck feels long. Brace your abs to keep your body still and hold for the set time. Do not hold your breath; breathe evenly. It is easy to sag with the shoulders shrugged up to the ears, so keep your shoulder blades pulled down. If your shoulders or elbows hurt, stop, and step down before your grip gives out. Easier: Keep your toes lightly on a chair or the floor to take some weight off. Harder: Hold longer or hang from one hand at a time, alternating.

### band_squat
- 그림: 수정 — [신규] F1~F3: 인물이 F1에서 F3로 갈수록 커짐(머리 폭 약 135px → 165px, 신발 길이 약 150px → 210px) → 세 장의 인물 크기와 바닥선을 맞춤 ; (참고) [신규] F2가 이미 허벅지가 거의 수평이라 F3와 깊이 차이가 작음, 앉은 자세에서도 밴드가 팽팽한 막대처럼 곧게 그려짐
- 자극 부위·난이도 수정: 없음
- 설명(ko): 밴드 가운데를 두 발로 단단히 밟고 발을 어깨너비로 벌립니다. 밴드 양 끝을 잡아 어깨 앞까지 올리고 팔꿈치를 몸 가까이 둡니다. 숨을 들이쉬며 엉덩이를 뒤로 빼고 허벅지가 바닥과 나란해질 때까지 앉습니다. 숨을 내쉬며 발바닥 전체로 바닥을 밀어 밴드를 늘이며 일어납니다. 일어설수록 밴드가 세게 당겨 상체가 앞으로 숙여지기 쉬우니 가슴을 세우고 손을 어깨에 붙여 둡니다. 무릎이 안쪽으로 모이지 않게 발끝과 같은 방향으로 벌립니다. 무릎이나 허리가 아프면 앉는 깊이를 줄입니다. 쉽게: 얇은 밴드를 쓰거나 밴드 없이 스쿼트를 합니다. 어렵게: 두꺼운 밴드를 쓰거나 밴드를 짧게 잡습니다.
- 설명(en): Stand firmly on the middle of the band with both feet, shoulder-width apart. Hold the ends of the band in front of your shoulders with elbows close to your body. Breathe in and sit your hips back until your thighs are parallel to the floor. Breathe out and push through your whole foot to stand, stretching the band. The band pulls harder as you rise and tips the torso forward, so keep your chest up and your hands pinned to your shoulders. Keep your knees pressed out in line with your toes so they do not cave in. If your knees or lower back hurt, squat less deep. Easier: Use a lighter band or squat without one. Harder: Use a heavier band or grip it shorter.

### band_lateral_walk
- 그림: 수정 — [신규] F1~F3: 무릎이 거의 펴진 선 자세라 '살짝 앉은 자세'가 아님 → 무릎과 엉덩이를 굽힌 낮은 자세로 ; [신규] F3: 정면이 아닌 비스듬한 구도에 앞으로 걷는 발 모양이고 배경 색도 달라 옆걸음으로 읽히지 않음 → F1·F2와 같은 정면·같은 배경에서 몸 전체가 한 걸음 옆으로 옮겨간 모습으로 ; [신규] 애니 a8~a16: 다리와 밴드가 겹쳐 보이는 잔상 → 원화를 고친 뒤 다시 굽기 ; [신규] F2: 빨강이 엉덩이 옆이 아니라 허벅지 바깥쪽 전체에 칠해짐 → F1·F3처럼 골반 옆 위쪽(중둔근)으로
- 자극 부위·난이도 수정: 없음
- 설명(ko): 고리 밴드를 두 무릎 바로 위에 두르고 발을 골반 너비로 벌려 무릎과 엉덩이를 살짝 굽힙니다. 한 발을 옆으로 내딛어 밴드를 팽팽하게 늘입니다. 반대 발을 골반 너비까지만 천천히 따라 옮깁니다. 한 방향으로 정한 걸음 수를 간 뒤 반대 방향으로 같은 걸음 수를 돌아옵니다. 숨을 참지 않고 걸음에 맞춰 고르게 쉽니다. 발이 모이거나 무릎이 안쪽으로 쏠리기 쉬우니 밴드가 늘 팽팽하도록 무릎을 바깥으로 밉니다. 무릎이나 골반 옆이 아프면 멈추고 더 약한 밴드로 바꿉니다. 쉽게: 밴드 없이 하거나 덜 앉은 자세로 합니다. 어렵게: 밴드를 발목에 두르거나 더 낮게 앉습니다.
- 설명(en): Loop a mini band just above both knees, stand with feet hip-width apart, and bend your knees and hips slightly. Step one foot out to the side until the band is taut. Bring the other foot in slowly, only back to hip width. Take the set number of steps one way, then the same number back the other way. Do not hold your breath; breathe evenly with your steps. The feet tend to drift together and the knees cave in, so keep pressing your knees out so the band stays taut. If your knees or the sides of your hips hurt, stop and switch to a lighter band. Easier: Do it without a band or stand taller. Harder: Put the band around your ankles or sit lower.

### band_glute_bridge
- 그림: 통과 — (참고) [신규] F1만 배경이 어두운 회색이라 애니메이션 첫 구간에서 배경 밝기가 바뀌어 보이고 a6·a63에서 엉덩이 빨강이 주황빛으로 번져 보임, 옆에서 본 구도라 무릎을 바깥으로 미는 모습과 엉덩이 옆 빨강은 보이지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 고리 밴드를 두 무릎 바로 위에 두르고 누워 무릎을 세웁니다. 발은 골반 너비로 벌려 엉덩이 가까이 두고 팔은 몸 옆 바닥에 둡니다. 숨을 내쉬며 무릎을 바깥으로 밀어 밴드를 팽팽하게 한 채 발뒤꿈치로 바닥을 눌러 엉덩이를 들어 올립니다. 어깨와 골반과 무릎이 일직선이 되면 엉덩이(대둔근)를 조이고 1초 멈춥니다. 숨을 들이쉬며 엉덩이를 천천히 내립니다. 허리를 꺾어 더 높이 올리기 쉬우니 갈비뼈를 내리고 배에 힘을 줍니다. 무릎이 안쪽으로 모이거나 허리가 아프면 올리는 높이를 줄입니다. 쉽게: 밴드 없이 하거나 얇은 밴드를 씁니다. 어렵게: 위에서 3초 멈추거나 한 다리를 펴고 한쪽씩 합니다.
- 설명(en): Loop a mini band just above both knees, lie on your back, and bend your knees. Set your feet hip-width apart close to your hips, arms on the floor by your sides. Breathe out, press your knees out to keep the band taut, and drive through your heels to lift your hips. When shoulders, hips and knees form a straight line, squeeze your glutes and pause for 1 second. Breathe in and lower your hips slowly. It is easy to arch the lower back to get higher, so keep your ribs down and your abs braced. If your knees cave in or your lower back hurts, lift less high. Easier: Do it without a band or use a lighter band. Harder: Hold the top for 3 seconds or extend one leg and work one side at a time.

### band_face_pull
- 그림: 수정 — [신규] F1~F3: 바닥에 앉아 밴드를 발에 걸고 아래에서 비스듬히 위로 당기는 그림이라 '얼굴 높이에 고정'한 페이스풀이 아님 → 얼굴 높이의 문고리나 기둥에 건 밴드를 서서 수평으로 당기는 그림으로 ; [신규] F2·F3: 팔꿈치가 몸 앞 아래를 향하고 두 손이 이마 앞에 모여 있어 팔을 굽혀 올리는 동작처럼 보임 → 팔꿈치가 어깨 높이에서 옆·뒤로 벌어지고 손이 귀 옆에 오는 끝 자세로 ; [신규] F2·F3: 두 장이 거의 같음 → F2는 절반 당긴 모습, F3는 끝 자세 ; [신규] 애니 a11~a35: 인물이 비스듬한 구도로 바뀌고 팔꿈치를 든 다른 자세가 되어 원화 F2·F3와 어긋남 → 원화를 고친 뒤 다시 굽기 ; 설명·그림 불일치: 설명은 밴드를 얼굴 높이에 고정, 그림은 발에 걸고 앉은 자세 → 그림이 틀림 ; (참고) [신규] 빨강이 어깨 옆 전체이고 등 위쪽(승모근 중·하부)은 빨강 없음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 밴드를 얼굴 높이의 문고리나 기둥에 단단히 걸고 당겨서 빠지지 않는지 확인합니다. 밴드 양 끝을 잡고 팔을 앞으로 뻗은 채 밴드가 팽팽해질 때까지 뒤로 물러섭니다. 숨을 내쉬며 팔꿈치를 어깨 높이로 들어 옆으로 벌리면서 밴드를 얼굴 쪽으로 당깁니다. 두 손이 귀 옆에 오고 날개뼈(견갑골)가 모이면 1초 멈춥니다. 숨을 들이쉬며 팔을 천천히 앞으로 폅니다. 상체를 뒤로 젖히거나 어깨를 으쓱하기 쉬우니 갈비뼈를 내리고 어깨를 귀에서 멀리 둡니다. 어깨 앞쪽이 아프면 당기는 범위를 줄입니다. 쉽게: 얇은 밴드를 쓰거나 고정한 곳에 더 가까이 섭니다. 어렵게: 끝에서 2초 멈추거나 더 뒤로 물러서 밴드를 팽팽하게 합니다.
- 설명(en): Anchor the band securely at face height on a door handle or post, and tug it to check it will not slip. Hold both ends with arms straight in front and step back until the band is taut. Breathe out, lift your elbows to shoulder height and out to the sides, and pull the band toward your face. When your hands are beside your ears and your shoulder blades squeeze together, pause for 1 second. Breathe in and straighten your arms forward slowly. It is easy to lean back or shrug, so keep your ribs down and your shoulders away from your ears. If the front of your shoulder hurts, pull through a smaller range. Easier: Use a lighter band or stand closer to the anchor. Harder: Pause for 2 seconds at the end or step farther back for more tension.

### band_lat_pulldown
- 그림: 수정 — [신규] F1~F3: 광배근 빨강이 허리 옆(옆구리, 복사근 자리)의 가는 띠로 칠해져 주동근이 등이 아니라 옆구리로 읽히고, F2만 겨드랑이 옆에도 빨강이 있어 장마다 자리가 다름 → 세 장 모두 겨드랑이 아래부터 갈비뼈 옆까지 날개 모양으로 같은 자리에 칠하기 ; [신규] F1: 위팔 전체(이두와 삼두 자리)가 빨강이고 F3은 위팔 안쪽 가는 띠뿐 → 세 장 모두 위팔 앞쪽(이두)만 ; (참고) [신규] F1만 배경이 더 어두운 회색이라 애니 첫 구간에서 배경 밝기가 바뀜
- 자극 부위·난이도 수정: 없음
- 설명(ko): 밴드 가운데를 문 위나 튼튼한 봉에 걸고 그 아래에 무릎을 꿇습니다. 양 끝을 잡고 팔을 머리 위로 뻗어 밴드를 팽팽하게 만듭니다. 숨을 내쉬며 팔꿈치를 옆구리 쪽으로 끌어내려 손이 어깨 높이에 올 때까지 당깁니다. 숨을 들이쉬며 밴드에 끌려가지 않게 천천히 팔을 폅니다. 어깨가 귀 쪽으로 올라가기 쉬우니 날개뼈(견갑골)를 먼저 아래로 내리고 당깁니다. 허리가 뒤로 젖혀지면 배에 힘을 주어 갈비뼈를 내립니다. 밴드가 풀리면 얼굴에 맞을 수 있으니 걸린 곳이 단단한지 먼저 확인합니다. 쉽게: 저항이 약한 밴드를 쓰거나 한쪽 무릎을 세워 균형을 잡습니다. 어렵게: 더 두꺼운 밴드를 쓰거나 당긴 자세에서 2초 멈춥니다.
- 설명(en): Loop the middle of the band over a door top or a sturdy bar and kneel under it. Hold both ends and reach your arms straight up until the band is taut. Breathe out and pull your elbows down toward your ribs until your hands reach shoulder height. Breathe in and straighten your arms slowly without letting the band pull you up. Shoulders tend to rise toward the ears, so draw your shoulder blades down first, then pull. If your lower back arches, tighten your abs and bring your ribs down. A band that slips can snap into your face, so check the anchor is secure before you start. Easier: Use a lighter band or raise one knee for balance. Harder: Use a thicker band or pause for 2 seconds at the bottom.

### band_chest_press
- 그림: 수정 — [신규] F1~F3: 밴드가 등을 감싸지 않고 어깨 뒤 허공으로 길게 뻗어 끝이 떠 있음(고정된 곳도 없고 길이도 장마다 다름) → 밴드가 겨드랑이 아래로 날개뼈 높이의 등을 감싸 양손으로 이어지게 ; [신규] F2: 손이 가슴 앞에 그대로 있어 F1과 거의 같은 자세라 중간 동작이 없음 → 팔꿈치가 직각쯤 펴진 중간 자세로 ; (참고) [신규] 삼두는 한 장도 빨갛지 않고 가슴과 어깨만 빨강
- 자극 부위·난이도 수정: 없음
- 설명(ko): 밴드를 등 뒤 날개뼈 높이에 두르고 겨드랑이 아래로 빼서 양 끝을 잡습니다. 발을 어깨너비로 벌리고 서서 주먹을 가슴 옆에 둡니다. 숨을 내쉬며 양손을 가슴 높이에서 앞으로 밀어 팔을 폅니다. 숨을 들이쉬며 밴드의 힘을 버티면서 천천히 주먹을 가슴 옆으로 되돌립니다. 어깨가 앞으로 말리기 쉬우니 가슴을 펴고 날개뼈(견갑골)를 뒤로 모은 채 밉니다. 팔꿈치가 어깨 높이까지 들리면 어깨보다 조금 낮게 내립니다. 손목이 꺾이거나 어깨 앞쪽이 아프면 더 약한 밴드로 바꿉니다. 쉽게: 얇은 밴드를 쓰거나 밴드를 길게 잡습니다. 어렵게: 밴드를 짧게 잡거나 한 발을 앞에 두고 한 팔씩 밉니다.
- 설명(en): Wrap the band around your back at shoulder-blade height, bring it under your armpits and hold both ends. Stand with feet shoulder-width apart, fists beside your chest. Breathe out and press both hands forward at chest height until your arms are straight. Breathe in and bring your fists back to your chest slowly, resisting the band. Shoulders tend to roll forward, so keep your chest open and your shoulder blades pulled back as you press. If your elbows lift to shoulder height, drop them slightly below the shoulders. If your wrists bend back or the front of your shoulders hurts, switch to a lighter band. Easier: Use a thinner band or hold the band longer. Harder: Hold the band shorter, or stagger your feet and press one arm at a time.

### band_curl
- 그림: 수정 — [신규] F2: 손이 이미 어깨 앞까지 올라가 F3과 거의 같음(팔꿈치가 직각인 중간 자세가 없음) → F2는 아래팔이 바닥과 나란한 자세로 ; [신규] 애니 a9·a60 부근: 몸이 카메라 쪽으로 돌아서고 발 위치가 바뀌었다가 옆모습으로 되돌아와 인물이 튐 → F2를 고친 뒤 같은 옆모습으로 다시 굽기 ; [신규][추정] F1: 빨강이 위팔 뒤쪽(삼두 자리)까지 덮음 → 위팔 앞쪽(이두)만 ; (참고) [신규] 전완은 한 장도 빨갛지 않고, F2·F3에서 앞쪽 밴드 가닥이 발 밑이 아니라 발끝 앞 바닥에 닿아 있음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌려 밴드 가운데를 밟고 양 끝을 잡습니다. 팔을 몸 옆으로 내리고 손바닥이 앞을 보게 합니다. 숨을 내쉬며 팔꿈치를 옆구리에 붙인 채 손을 어깨 앞까지 말아 올립니다. 숨을 들이쉬며 밴드에 끌려가지 않게 천천히 팔을 끝까지 폅니다. 팔꿈치가 앞으로 나가거나 몸을 뒤로 젖히기 쉬우니 위팔을 옆구리에 고정합니다. 손목이 꺾이지 않게 주먹과 아래팔을 일직선으로 둡니다. 밴드가 발에서 빠지면 다칠 수 있으니 발바닥 가운데로 단단히 밟습니다. 쉽게: 한 발로만 밟아 밴드를 느슨하게 합니다. 어렵게: 발을 넓게 벌려 밟거나 내리는 동작을 3초에 걸쳐 합니다.
- 설명(en): Stand on the middle of the band with feet hip-width apart and hold both ends. Let your arms hang at your sides, palms facing forward. Breathe out and curl your hands to the front of your shoulders with your elbows pinned to your sides. Breathe in and straighten your arms all the way slowly, without letting the band pull you down. Elbows tend to drift forward and the body tends to lean back, so keep your upper arms fixed against your ribs. Keep your fists in line with your forearms so the wrists do not bend. A band that slips off your feet can hurt you, so stand firmly on it with the middle of your feet. Easier: Stand on the band with one foot only so it is slacker. Harder: Stand on it with feet wide, or take 3 seconds to lower.

### band_triceps_ext
- 그림: 수정 — [신규] F1: 손이 머리 높이까지 올라가고 팔꿈치가 가슴 앞으로 들려 있어 시작 자세(팔꿈치를 옆구리에 붙이고 직각)가 아님 → 위팔을 몸통 옆에 붙이고 손은 가슴 높이로 ; [신규] F2: 한 손은 머리 높이, 한 손은 가슴 앞이라 양손 높이가 다름 → 양손을 나란히 배꼽 높이쯤으로 ; [신규] F3: 빨강이 전혀 없음 → 위팔 뒤쪽(삼두) 빨강 ; [신규] F1~F3: 밴드가 F1·F2는 두 가닥인데 F3은 한 가닥에 막대 손잡이로 바뀜 → 같은 밴드와 같은 잡는 법으로 통일 ; [신규] 애니 a4·a10~a16·a22: 들어 올린 팔과 밴드가 반투명하게 겹쳐 보이는 잔상 → 원화를 고친 뒤 다시 굽기 ; (참고) [신규] 세 장 모두 배경에 거친 종이 결이 있어 단색 배경 규칙과 다름
- 자극 부위·난이도 수정: 없음
- 설명(ko): 밴드를 문 위나 봉처럼 머리보다 높은 곳에 고정하고 마주 보고 섭니다. 양 끝을 잡고 팔꿈치를 옆구리에 붙여 직각으로 굽힙니다. 숨을 내쉬며 위팔은 그대로 두고 손을 허벅지 옆까지 눌러 팔을 폅니다. 숨을 들이쉬며 손이 가슴 높이에 올 때까지 천천히 되돌립니다. 팔꿈치가 앞뒤로 흔들리기 쉬우니 위팔을 옆구리에 붙여 둡니다. 상체를 숙여 몸무게로 누르면 허리를 세우고 팔 뒤쪽(삼두)의 힘으로 폅니다. 팔꿈치가 아프면 끝까지 세게 펴지 않고 범위를 줄입니다. 쉽게: 얇은 밴드를 쓰거나 고정한 곳에 한 걸음 다가섭니다. 어렵게: 한 걸음 물러서 밴드를 더 팽팽하게 하거나 편 자세에서 2초 멈춥니다.
- 설명(en): Anchor the band above head height, such as over a door top or a bar, and stand facing it. Hold both ends with your elbows pinned to your sides and bent to a right angle. Breathe out and push your hands down to the sides of your thighs until your arms are straight, upper arms still. Breathe in and return slowly until your hands reach chest height. Elbows tend to swing forward and back, so keep your upper arms against your ribs. If you lean over and push with your body weight, stand tall and straighten with the back of your arms (triceps). If your elbows hurt, do not snap them straight and shorten the range. Easier: Use a thinner band or step closer to the anchor. Harder: Step back so the band is tighter, or pause for 2 seconds with your arms straight.

### db_lunge
- 그림: 통과 — (참고) [신규] 빨간 수직선이 F1은 몸 가운데, F2·F3은 앞발 정강이에 있어 애니에서 선이 앞으로 옮겨 감 ; (참고) [신규] 세 장 모두 배경에 종이 결이 있음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 양손에 덤벨을 들고 팔을 몸 옆으로 내린 채 발을 골반 너비로 벌려 섭니다. 숨을 들이쉬며 한 발을 크게 앞으로 내딛고 뒷무릎이 바닥 바로 위에 올 때까지 내려갑니다. 숨을 내쉬며 앞발 발바닥 전체로 바닥을 밀어 처음 자리로 돌아옵니다. 앞무릎이 안쪽으로 무너지기 쉬우니 무릎을 발끝과 같은 방향으로 둡니다. 상체가 앞으로 쏠리면 보폭을 조금 넓히고 가슴을 세웁니다. 무릎이 아프면 내려가는 깊이를 줄입니다. 한쪽을 마치면 반대쪽 발도 같은 횟수로 합니다. 쉽게: 덤벨 없이 하거나 절반 깊이까지만 내려갑니다. 어렵게: 더 무거운 덤벨을 들거나 내려간 자세에서 2초 멈춥니다.
- 설명(en): Stand with feet hip-width apart, a dumbbell in each hand, arms hanging at your sides. Breathe in, take a long step forward and lower until your rear knee is just above the floor. Breathe out and push the floor away with your whole front foot to return to the start. The front knee tends to cave in, so keep it pointing the same way as your toes. If your torso tips forward, take a slightly longer step and lift your chest. If your knees hurt, lower less deep. When one side is done, do the same number of reps with the other leg. Easier: Do it without dumbbells or go only halfway down. Harder: Use heavier dumbbells or pause for 2 seconds at the bottom.

### db_rdl
- 그림: 통과 — (참고) [신규] F3: 덤벨이 정강이에서 떨어져 발끝 앞쪽에 내려와 있고 빨간 선도 발끝 앞에 있음(F1·F2는 발 가운데) → 다시 그릴 때 덤벨을 정강이 가까이 ; (참고) [신규] 세 장 모두 배경에 종이 결이 있음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌리고 덤벨을 허벅지 앞에 손등이 앞을 보게 듭니다. 무릎을 살짝 굽힌 채 숨을 들이쉬며 엉덩이를 뒤로 빼고 상체를 숙입니다. 덤벨을 다리 가까이 붙여 정강이 중간까지 내립니다. 숨을 내쉬며 엉덩이(대둔근)에 힘을 주고 골반을 앞으로 밀어 일어섭니다. 등이 둥글게 말리기 쉬우니 가슴을 펴고 등을 곧게 폅니다. 무릎을 많이 굽혀 스쿼트처럼 앉게 되면 엉덩이를 더 뒤로 보냅니다. 허리가 아프거나 등이 말리기 시작하면 그 높이에서 멈춥니다. 쉽게: 덤벨을 무릎 높이까지만 내립니다. 어렵게: 내리는 동작을 3초에 걸쳐 하거나 한 다리로 섭니다.
- 설명(en): Stand with feet hip-width apart, dumbbells in front of your thighs, knuckles facing forward. With knees slightly bent, breathe in, push your hips back and hinge your torso forward. Keep the dumbbells close to your legs and lower them to mid-shin. Breathe out, squeeze your glutes and drive your hips forward to stand. The back tends to round, so keep your chest open and your back flat. If you bend your knees a lot and sit like a squat, send your hips further back instead. If your lower back hurts or your back starts to round, stop at that height. Easier: Lower the dumbbells only to knee height. Harder: Take 3 seconds to lower, or stand on one leg.

### db_step_up
- 그림: 수정 — [신규] F3: 발판이 F1·F2와 다른 상자(손잡이 구멍과 뚜껑이 있고 자리도 오른쪽으로 옮겨짐)라 애니 a8~a18에서 상자와 몸이 반투명하게 겹치는 잔상이 생김 → F1과 같은 상자, 같은 자리로 다시 그린 뒤 다시 굽기 ; [신규] F2: 뒷발만 바닥에서 뜨고 상체와 무릎 각도는 F1과 같아 올라가는 중간으로 읽히지 않음 → 무릎이 반쯤 펴지고 몸이 상자 위로 올라온 자세로 ; [신규] F2: 배경만 민무늬(F1·F3은 종이 결) → 통일 ; (참고) [신규] F3은 자극 부위에 없는 종아리까지 빨강이고, F1·F2는 덤벨을 몸 옆이 아니라 무릎 앞에 모아 듦
- 자극 부위·난이도 수정: 없음
- 설명(ko): 양손에 덤벨을 들고 흔들리지 않는 무릎 높이 발판에 한 발을 발바닥 전체가 닿게 올립니다. 숨을 내쉬며 올린 발로만 발판을 눌러 무릎과 엉덩이를 펴고 올라섭니다. 숨을 들이쉬며 같은 발로 버티면서 뒷발을 천천히 바닥에 내립니다. 바닥에 있는 발로 튕겨 오르기 쉬우니 뒷발은 가볍게 떼기만 합니다. 올린 쪽 무릎이 안쪽으로 모이면 무릎을 발끝과 같은 방향으로 벌립니다. 무릎이 아프면 더 낮은 발판으로 바꿉니다. 정한 횟수를 마치면 반대쪽 발도 같은 횟수로 합니다. 쉽게: 덤벨 없이 낮은 계단에서 합니다. 어렵게: 발판을 높이거나 내려오는 동작을 3초에 걸쳐 합니다.
- 설명(en): Hold a dumbbell in each hand and place one whole foot on a stable knee-high box. Breathe out and press through the top foot only, straightening the knee and hip to stand on the box. Breathe in and lower the rear foot to the floor slowly, controlling with the same leg. It is easy to bounce off the floor foot, so just lift it lightly. If the knee of the top leg caves in, press it out in line with your toes. If your knee hurts, switch to a lower box. When the set is done, do the same number of reps with the other leg. Easier: Do it without dumbbells on a low step. Harder: Use a higher box or take 3 seconds to lower.

### db_floor_press
- 그림: 통과 — (참고) [신규] F2가 이미 팔이 거의 다 펴진 자세라 F3과 차이가 작음 → 다시 그릴 때 F2는 팔꿈치가 반쯤 펴진 자세로
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바닥에 누워 무릎을 세우고 발바닥을 바닥에 붙입니다. 양손에 덤벨을 들고 위팔을 몸통에서 비스듬히 벌려 팔꿈치를 바닥에 댑니다. 숨을 내쉬며 덤벨을 어깨 위로 밀어 올려 팔을 폅니다. 숨을 들이쉬며 위팔 뒤쪽이 바닥에 가볍게 닿을 때까지 천천히 내립니다. 팔꿈치를 바닥에 쿵 떨어뜨리기 쉬우니 닿기 직전에 속도를 줄입니다. 팔꿈치가 어깨 높이까지 옆으로 벌어지면 겨드랑이를 반쯤 닫습니다. 손목이 뒤로 꺾이거나 어깨가 아프면 무게를 줄입니다. 쉽게: 가벼운 덤벨로 하거나 한 팔씩 번갈아 밉니다. 어렵게: 내린 자세에서 2초 멈추거나 다리를 곧게 펴고 합니다.
- 설명(en): Lie on the floor with knees bent and feet flat. Hold a dumbbell in each hand with your upper arms angled out from your torso and your elbows resting on the floor. Breathe out and press the dumbbells up over your shoulders until your arms are straight. Breathe in and lower slowly until the backs of your upper arms lightly touch the floor. It is easy to drop the elbows onto the floor, so slow down just before they touch. If your elbows flare out to shoulder height, tuck them about halfway in. If your wrists bend back or your shoulders hurt, use less weight. Easier: Use light dumbbells or press one arm at a time. Harder: Pause for 2 seconds at the bottom or do it with legs straight.

### db_lateral_raise
- 그림: 수정 — [신규] F2: 팔꿈치를 직각으로 접어 덤벨이 어깨 위로 올라가 있어 숄더 프레스 시작이나 컬처럼 보이고 레터럴 레이즈의 중간이 아님(motions.py 동작 문장도 같은 내용) → 팔꿈치는 살짝만 굽히고 팔을 옆으로 반쯤 든 자세로 ; [신규] F3: 빨강이 어깨가 아니라 위팔(이두 자리)에 크게 칠해짐 → F1·F2처럼 어깨 옆(측면 삼각근)만 ; (참고) [신규] F3은 팔꿈치가 완전히 펴져 있고(설명은 살짝 굽힘), 세 장 모두 배경에 종이 결이 있음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌리고 덤벨을 몸 옆에 손바닥이 몸을 보게 듭니다. 팔꿈치를 살짝 굽힌 채 숨을 내쉬며 팔을 옆으로 들어 올립니다. 손과 팔꿈치가 어깨 높이에 오면 멈춥니다. 숨을 들이쉬며 덤벨이 툭 떨어지지 않게 천천히 내립니다. 어깨를 으쓱하기 쉬우니 어깨를 귀에서 멀리 내린 채 듭니다. 몸을 흔들어 반동으로 올리게 되면 무게를 줄입니다. 어깨가 집히듯 아프면 어깨보다 낮은 높이까지만 듭니다. 쉽게: 더 가벼운 덤벨로 하거나 한 팔씩 번갈아 듭니다. 어렵게: 올린 자세에서 2초 멈추거나 내리는 동작을 3초에 걸쳐 합니다.
- 설명(en): Stand with feet hip-width apart, dumbbells at your sides, palms facing your body. With elbows slightly bent, breathe out and raise your arms out to the sides. Stop when your hands and elbows reach shoulder height. Breathe in and lower slowly so the dumbbells do not drop. It is easy to shrug, so keep your shoulders down away from your ears as you lift. If you swing your body to get the weights up, use less weight. If you feel a pinch in the shoulder, lift only to below shoulder height. Easier: Use lighter dumbbells or raise one arm at a time. Harder: Pause for 2 seconds at the top or take 3 seconds to lower.

### db_front_raise
- 그림: 통과 — (참고) [신규] F1만 완전한 옆모습에 종이 결 배경이고 F2·F3은 비스듬한 앞모습에 민무늬 배경이라 애니 첫 구간에서 몸이 살짝 돌고 배경이 바뀜 → 다시 그릴 때 F1을 F2·F3과 같은 각도와 배경으로
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌리고 덤벨을 허벅지 앞에 손등이 앞을 보게 듭니다. 숨을 내쉬며 팔을 편 채 덤벨을 앞으로 어깨 높이까지 들어 올립니다. 숨을 들이쉬며 천천히 허벅지 앞으로 내립니다. 몸을 뒤로 젖히며 반동으로 올리기 쉬우니 배에 힘을 주고 상체를 세웁니다. 어깨가 귀 쪽으로 올라가면 무게를 줄입니다. 팔꿈치는 잠그지 않고 아주 살짝 굽혀 둡니다. 어깨 앞쪽이 아프면 어깨보다 낮은 높이까지만 듭니다. 쉽게: 가벼운 덤벨로 한 팔씩 번갈아 듭니다. 어렵게: 올린 자세에서 2초 멈추거나 내리는 동작을 3초에 걸쳐 합니다.
- 설명(en): Stand with feet hip-width apart, dumbbells in front of your thighs, knuckles facing forward. Breathe out and raise the dumbbells forward to shoulder height with straight arms. Breathe in and lower slowly to the front of your thighs. It is easy to lean back and swing the weights up, so tighten your abs and stay upright. If your shoulders rise toward your ears, use less weight. Keep your elbows unlocked with a very slight bend. If the front of your shoulder hurts, lift only to below shoulder height. Easier: Use light dumbbells and raise one arm at a time. Harder: Pause for 2 seconds at the top or take 3 seconds to lower.

### db_hammer_curl
- 그림: 수정 — [신규] 애니 a9·a60 부근: 몸이 카메라 쪽으로 돌아서고 덤벨이 서너 개로 겹쳐 보였다가 옆모습으로 되돌아와 인물이 튐 → 세 장을 같은 옆모습으로 맞춘 뒤 다시 굽기 ; [신규] F1: 종이 결 배경(F2·F3은 민무늬) → 통일 ; [신규][추정] F1: 빨강이 위팔 뒤쪽(삼두 자리)까지 덮음 → 위팔 앞쪽과 바깥쪽(이두, 상완근)만 ; (참고) [신규] 전완은 한 장도 빨갛지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌리고 덤벨을 몸 옆에 손바닥이 서로 마주 보게 듭니다. 숨을 내쉬며 팔꿈치를 옆구리에 붙인 채 덤벨을 어깨 앞까지 말아 올립니다. 올리는 동안 손목을 돌리지 않고 엄지가 위를 향하게 둡니다. 숨을 들이쉬며 천천히 팔을 끝까지 폅니다. 팔꿈치가 앞으로 나가거나 몸을 흔들기 쉬우니 위팔을 옆구리에 고정합니다. 손목이 꺾이지 않게 주먹과 아래팔을 일직선으로 둡니다. 팔꿈치나 손목이 아프면 무게를 줄입니다. 쉽게: 앉아서 하거나 한 팔씩 번갈아 올립니다. 어렵게: 더 무거운 덤벨을 쓰거나 내리는 동작을 3초에 걸쳐 합니다.
- 설명(en): Stand with feet hip-width apart, dumbbells at your sides, palms facing each other. Breathe out and curl the dumbbells to the front of your shoulders with your elbows pinned to your sides. Do not rotate your wrists on the way up and keep your thumbs pointing up. Breathe in and straighten your arms all the way slowly. Elbows tend to drift forward and the body tends to swing, so keep your upper arms fixed against your ribs. Keep your fists in line with your forearms so the wrists do not bend. If your elbows or wrists hurt, use less weight. Easier: Do it seated or curl one arm at a time. Harder: Use heavier dumbbells or take 3 seconds to lower.

### db_triceps_kickback
- 그림: 수정 — [신규] F2: F1과 거의 같은 자세(팔꿈치 직각, 덤벨이 아래)라 중간 동작이 없음 → 아래팔이 뒤로 반쯤 펴진 자세로 ; [신규] 애니 a8~a12·a16~a18: 내린 팔·덤벨과 뒤로 편 팔·덤벨이 반투명하게 함께 보이는 잔상 → F2를 고친 뒤 다시 굽기 ; (참고) [신규] 인물이 땋은 머리라 다른 종목의 짧은 머리와 다름 ; 설명·그림 불일치: 그림은 한 손으로 벤치를 짚고 한 팔만 하는데 지금 설명에는 벤치와 한 팔씩 한다는 말이 없음 → 그림은 맞고 설명이 모자라므로 설명을 그림에 맞춰 보완
- 자극 부위·난이도 수정: 없음
- 설명(ko): 한 손으로 벤치를 짚고 엉덩이를 뒤로 빼며 상체를 바닥과 거의 나란하게 숙입니다. 반대 손에 덤벨을 들고 위팔을 몸통 옆에 붙여 팔꿈치를 직각으로 굽힙니다. 숨을 내쉬며 위팔은 그대로 두고 덤벨을 뒤로 밀어 팔을 곧게 폅니다. 숨을 들이쉬며 천천히 팔꿈치를 직각으로 되돌립니다. 팔꿈치가 아래로 떨어지거나 팔 전체를 흔들기 쉬우니 위팔을 몸통 높이에 고정합니다. 허리가 아프면 벤치를 짚은 팔에 체중을 더 싣고 등을 곧게 폅니다. 정한 횟수를 마치면 반대쪽 팔도 같은 횟수로 합니다. 쉽게: 더 가벼운 덤벨을 쓰거나 범위를 줄입니다. 어렵게: 편 자세에서 2초 멈추거나 벤치 없이 양팔을 동시에 합니다.
- 설명(en): Place one hand on a bench, push your hips back and hinge your torso until it is nearly parallel to the floor. Hold a dumbbell in the other hand, pin the upper arm to your side and bend the elbow to a right angle. Breathe out and push the dumbbell back until the arm is straight, upper arm still. Breathe in and return slowly to a right angle at the elbow. The elbow tends to drop and the whole arm tends to swing, so keep the upper arm fixed at torso height. If your lower back hurts, put more weight on the bench hand and flatten your back. When the set is done, do the same number of reps with the other arm. Easier: Use a lighter dumbbell or shorten the range. Harder: Pause for 2 seconds with the arm straight, or do both arms at once without the bench.

### db_shrug
- 그림: 수정 — [기존] F1~F3: 빨강이 장마다 바뀜(F1 목 옆만, F2 빨강 없음, F3 어깨 전체와 위팔까지) → 세 장 모두 목 옆에서 어깨 끝까지(승모근 상부)만 ; [기존] F1~F3: 어깨 높이가 세 장 거의 같아 으쓱 올리는 동작이 보이지 않음 → F2는 절반, F3은 어깨가 귀 가까이 올라간 모습으로 ; (참고) 메모에 없는 새 문제는 찾지 못함
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌리고 덤벨을 몸 옆에 손바닥이 몸을 보게 듭니다. 팔을 편 채 숨을 내쉬며 어깨를 귀 쪽으로 곧게 끌어올립니다. 가장 높은 곳에서 1초 멈춥니다. 숨을 들이쉬며 어깨를 천천히 끝까지 내립니다. 어깨를 앞뒤로 돌리기 쉬우니 위아래로만 움직입니다. 팔꿈치를 굽혀 팔 힘으로 들게 되면 무게를 줄입니다. 목이 아프면 턱을 살짝 당기고 올리는 높이를 줄입니다. 쉽게: 가벼운 덤벨로 하거나 맨몸으로 동작만 익힙니다. 어렵게: 더 무거운 덤벨을 쓰거나 위에서 3초 멈춥니다.
- 설명(en): Stand with feet hip-width apart, dumbbells at your sides, palms facing your body. With arms straight, breathe out and lift your shoulders straight up toward your ears. Pause for 1 second at the top. Breathe in and lower your shoulders slowly all the way down. It is easy to roll the shoulders forward and back, so move them only up and down. If you bend your elbows and lift with your arms, use less weight. If your neck hurts, tuck your chin slightly and shrug less high. Easier: Use light dumbbells or practise the movement with no weight. Harder: Use heavier dumbbells or pause for 3 seconds at the top.

### db_thruster
- 그림: 수정 — [신규] F1~F3: 어깨와 삼두가 한 장도 빨갛지 않음(F3에서 머리 위로 미는데 팔과 어깨가 회색) → F2·F3에 어깨와 위팔 뒤쪽 빨강 추가 ; [신규] F1~F3: 자극 부위에 없는 종아리·정강이까지 빨강 → 허벅지 앞과 엉덩이만 ; [신규] F1~F3: 빨간 수직선이 발끝 앞 허공에 짧게 서 있어 덤벨이 지나는 길(발 가운데 위)을 가리키지 않음 → 발 가운데에서 머리 위 덤벨까지 잇거나 빼기 ; (참고) [신규] F1만 배경이 더 어두운 회색
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비로 벌리고 덤벨을 어깨 앞에 손바닥이 서로 마주 보게 올립니다. 숨을 들이쉬며 가슴을 세운 채 허벅지가 바닥과 나란해질 때까지 앉습니다. 숨을 내쉬며 발바닥 전체로 바닥을 밀어 빠르게 일어섭니다. 일어서는 힘을 이어 덤벨을 머리 위로 밀어 팔을 곧게 폅니다. 덤벨을 어깨로 내리면서 바로 다음 스쿼트로 이어 갑니다. 앉을 때 팔꿈치가 떨어져 상체가 숙여지기 쉬우니 팔꿈치를 앞으로 들어 둡니다. 머리 위에서 허리가 젖혀지면 배에 힘을 주고 무게를 줄입니다. 쉽게: 가벼운 덤벨로 스쿼트와 밀기를 끊어서 합니다. 어렵게: 더 무거운 덤벨을 쓰거나 쉬지 않고 이어서 반복합니다.
- 설명(en): Stand with feet shoulder-width apart, dumbbells at the front of your shoulders, palms facing each other. Breathe in and squat with your chest up until your thighs are parallel to the floor. Breathe out and push the floor away with your whole foot to stand up fast. Carry that drive into pressing the dumbbells overhead until your arms are straight. Lower the dumbbells to your shoulders and go straight into the next squat. Elbows tend to drop in the squat and tip the torso forward, so keep them lifted in front. If your lower back arches at the top, tighten your abs and use less weight. Easier: Use light dumbbells and do the squat and the press as two separate moves. Harder: Use heavier dumbbells or repeat without pausing.

### db_renegade_row
- 그림: 수정 — [신규] F1~F3: 빨강이 옆구리(복사근)에만 있고 주동근인 등(광배근)과 어깨가 회색 → 당기는 쪽 겨드랑이 아래 등과 짚은 쪽 어깨에 빨강 추가 ; [신규] F2: 덤벨이 이미 옆구리까지 올라가 F3과 거의 같음 → F2는 덤벨이 바닥과 옆구리 중간에 있는 자세로 ; (참고) [신규] 옆모습이라 설명의 "발을 넓게"가 그림에서는 보이지 않음(두 발이 붙어 보임)
- 자극 부위·난이도 수정: 없음
- 설명(ko): 각진 덤벨 두 개를 어깨너비로 바닥에 놓고 손잡이를 잡아 팔을 편 엎드린 자세를 만듭니다. 발을 어깨너비보다 넓게 벌리고 머리부터 발뒤꿈치까지 일직선을 만듭니다. 숨을 내쉬며 한쪽 덤벨을 팔꿈치가 등 위로 올라올 때까지 옆구리 쪽으로 당깁니다. 숨을 들이쉬며 덤벨을 천천히 바닥에 내려놓습니다. 좌우를 번갈아 같은 횟수로 합니다. 골반이 돌아가기 쉬우니 배와 엉덩이에 힘을 주어 골반을 바닥과 나란하게 둡니다. 덤벨이 구르면 손목을 다칠 수 있으니 손목을 곧게 세우고 덤벨을 어깨 바로 아래에 둡니다. 쉽게: 무릎을 바닥에 대고 합니다. 어렵게: 발 간격을 좁히거나 당기기 사이에 팔굽혀펴기를 한 번 넣습니다.
- 설명(en): Set two hex dumbbells on the floor shoulder-width apart, grip the handles and get into a straight-arm plank. Place your feet wider than shoulder-width and make a straight line from head to heels. Breathe out and row one dumbbell toward your ribs until the elbow rises above your back. Breathe in and set the dumbbell down slowly. Alternate sides for the same number of reps. The hips tend to twist, so tighten your abs and glutes and keep your hips level with the floor. A rolling dumbbell can hurt your wrist, so keep your wrists straight and the dumbbells directly under your shoulders. Easier: Do it with your knees on the floor. Harder: Bring your feet closer together or add a push-up between rows.

### squat_hold
- 그림: 수정 — [신규] F2: 두 손으로 허벅지를 짚고 있어 팔로 기대어 버티는 자세로 배우게 됨 → 손을 떼고 F3처럼 팔을 앞으로 뻗거나 가슴 앞에 모으기 ; [신규] F1~F3: 빨간 수직선이 F1은 무릎 앞, F2는 발뒤꿈치 뒤, F3은 발끝 앞으로 장마다 다른 곳에 있음 → 발 가운데 위 한 자리로 통일하거나 빼기 ; [신규] F1: 종이 결 배경(F2·F3은 민무늬) → 통일 ; (참고) [신규] F2·F3은 자극 부위에 없는 정강이·종아리까지 빨강 ; (참고) [신규] 애니 처음과 끝(a3·a47)에서 무릎이 많이 펴져 버티기보다 앉았다 일어서는 동작처럼 보임
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비로 벌리고 발끝을 살짝 바깥으로 둡니다. 엉덩이를 뒤로 빼며 허벅지가 바닥과 나란해질 때까지 앉습니다. 팔을 앞으로 나란히 뻗어 균형을 잡고 그 자세로 정한 시간 동안 버팁니다. 버티는 동안 숨을 참지 않고 고르게 쉽니다. 뒤꿈치가 뜨기 쉬우니 발바닥 전체로 바닥을 누릅니다. 무릎이 안쪽으로 모이면 무릎을 발끝과 같은 방향으로 벌립니다. 무릎이 아프거나 허리가 둥글게 말리면 조금 높이 올라와서 버팁니다. 쉽게: 등을 벽에 기대고 버티거나 덜 깊이 앉습니다. 어렵게: 버티는 시간을 늘리거나 덤벨을 가슴 앞에 듭니다.
- 설명(en): Stand with feet shoulder-width apart, toes turned slightly out. Sit your hips back and lower until your thighs are parallel to the floor. Reach your arms straight forward for balance and hold that position for the set time. Do not hold your breath and keep breathing evenly. Heels tend to lift, so press your whole foot into the floor. If your knees cave in, press them out in line with your toes. If your knees hurt or your lower back rounds, come up a little and hold there. Easier: Hold with your back against a wall or sit less deep. Harder: Hold for longer or hold a dumbbell at your chest.

### side_plank_hip_dip
- 그림: 수정 — [신규] F1~F3: 세 장의 몸 자세가 똑같아 엉덩이가 내려가지도 올라가지도 않고 빨강만 바뀜(애니도 몸이 움직이지 않음) → F2는 엉덩이가 바닥 가까이 내려간 자세, F3은 일직선보다 조금 높이 올린 자세로 ; [신규] F1~F3: 빨강이 장마다 바뀜(F1 갈비뼈 옆 작은 조각, F2 골반 두 곳, F3 배 앞쪽 복직근 전체와 엉덩이 두 덩이) → 세 장 모두 옆구리(복사근)와 위쪽 엉덩이 옆(중둔근)만 ; [신규] F3: 몸통은 정면인데 엉덩이 두 덩이가 앞쪽에 둥글게 그려져 앞뒤가 섞인 몸으로 보이고 머리는 뒤로 젖혀 위를 봄 → 정면에서 본 골반으로 다시 그리고 시선은 앞으로
- 자극 부위·난이도 수정: 없음
- 설명(ko): 옆으로 누워 아래쪽 손을 어깨 바로 아래 바닥에 짚고 팔을 폅니다. 두 발을 포개고 위쪽 손을 골반에 올린 뒤 몸을 들어 머리부터 발까지 일직선을 만듭니다. 숨을 들이쉬며 엉덩이를 바닥에 닿기 직전까지 천천히 내립니다. 숨을 내쉬며 옆구리(복사근)의 힘으로 엉덩이를 일직선보다 조금 높게 들어 올립니다. 엉덩이가 뒤로 빠지거나 가슴이 바닥 쪽으로 돌아가기 쉬우니 몸 앞면이 정면을 보게 합니다. 짚은 어깨가 귀 쪽으로 주저앉으면 어깨에 무리가 가니 손으로 바닥을 밀어냅니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 쉽게: 팔꿈치와 아래쪽 무릎을 바닥에 대고 합니다. 어렵게: 위쪽 다리를 들고 하거나 위쪽 골반에 덤벨을 올립니다.
- 설명(en): Lie on your side, place the bottom hand on the floor directly under your shoulder and straighten the arm. Stack your feet, rest the top hand on your hip and lift your body into a straight line from head to feet. Breathe in and lower your hip slowly until it nearly touches the floor. Breathe out and lift the hip slightly above the straight line using your side abs (obliques). The hips tend to drift back and the chest tends to turn toward the floor, so keep the front of your body facing forward. If the supporting shoulder sinks toward your ear it gets strained, so push the floor away with your hand. When one side is done, do the same number of reps on the other side. Easier: Do it on your elbow with the bottom knee on the floor. Harder: Lift the top leg or rest a dumbbell on your top hip.

### inchworm
- 그림: 수정 — [신규] F1·F2: 두 장이 거의 같고(손이 발 앞에서 반 뼘 더 나간 정도) 서 있는 시작 자세가 없음 → F1은 서서 상체를 숙여 손을 짚는 장면, F2는 손이 절반쯤 걸어 나가 엉덩이가 높은 ㅅ자 장면으로 차이를 벌리기 ; [신규] F3: 앞 두 장은 옆모습인데 F3만 앞쪽 대각선 시점이고 인물이 화면 위로 올라가 애니 a26~a37에서 몸과 발 위치가 튐 → 같은 옆모습·같은 바닥선에서 발은 그대로 두고 손만 앞으로 나간 플랭크로 다시 그리기 ; [신규] F1~F3: 자극 부위 둘째인 어깨가 어느 장에도 빨갛지 않음 → 어깨(삼각근)에 빨강 추가
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌리고 서서 상체를 숙여 두 손을 발 앞 바닥에 짚습니다. 다리는 되도록 편 채 손을 한 손씩 앞으로 걸어 보냅니다. 손이 어깨 아래에 오고 몸이 일자가 되는 플랭크(엎드려 뻗친 자세)까지 갑니다. 다시 손을 발 쪽으로 걸어 돌아와 천천히 일어섭니다. 움직이는 동안 숨을 참지 않고 고르게 쉽니다. 플랭크에서 허리가 아래로 처지기 쉬우니 배와 엉덩이에 힘을 주어 몸을 일자로 만듭니다. 허벅지 뒤(햄스트링)가 많이 당기거나 손목이 아프면 무릎을 조금 굽히고 걸어 나가는 거리를 줄입니다. 쉽게: 무릎을 굽힌 채 손을 짚고 절반만 걸어 나갔다 돌아옵니다. 어렵게: 플랭크에서 푸시업을 한 번 하고 돌아옵니다.
- 설명(en): Stand with feet hip-width apart, fold forward and place both hands on the floor in front of your feet. Keep your legs as straight as you can and walk your hands forward one at a time. Go until your hands are under your shoulders and your body is one straight line in a plank. Walk your hands back toward your feet and stand up slowly. Breathe steadily the whole time and do not hold your breath. Hips tend to sag in the plank, so tighten your belly and glutes to keep the body straight. If the backs of your thighs (hamstrings) pull hard or your wrists hurt, bend your knees a little and walk out a shorter distance. Easier: Bend your knees, place your hands down and walk out only halfway before coming back. Harder: Do one push-up in the plank before walking back.

### bird_dog_crunch
- 그림: 수정 — [신규] F3: 지지하는 팔이 접혀 팔꿈치와 주먹이 바닥에 닿고 당긴 다리의 발도 바닥에 놓여 웅크려 엎드린 자세로 보임 → 지지하는 손과 무릎은 F1 그대로 두고 반대쪽 팔꿈치와 무릎이 배 아래 공중에서 만나게 그리기 ; [신규] F3: 배경이 결 없는 진한 회색이고 인물이 더 크게 그려져 F1·F2와 다름 → 같은 배경·같은 크기로 맞추기 ; [신규] F2: 뻗었던 팔만 가슴 옆에 주먹으로 붙고 다리는 그대로 뻗어 있어 중간 동작으로 읽히지 않음 → 팔꿈치와 무릎이 함께 반쯤 가까워진 장면으로 ; [신규] 애니 a8~a16: 뻗은 다리와 웅크린 몸이 반투명하게 겹치는 잔상 → 원화를 고친 뒤 다시 굽기 ; (참고) 자극 부위 둘째인 허리는 빨갛지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트 위에서 손은 어깨 아래, 무릎은 골반 아래에 두고 네발 자세를 만듭니다. 숨을 들이쉬며 한쪽 팔을 앞으로, 반대쪽 다리를 뒤로 바닥과 나란하게 뻗습니다. 숨을 내쉬며 등을 살짝 둥글게 말고 뻗었던 팔꿈치와 무릎을 배 아래에서 맞닿게 당깁니다. 다시 들이쉬며 팔과 다리를 길게 뻗습니다. 골반이 옆으로 돌아가거나 몸이 흔들리기 쉬우니 배에 힘을 주고 천천히 움직입니다. 다리를 엉덩이보다 높이 들어 허리가 꺾이면 드는 높이를 낮춥니다. 정한 횟수를 마치면 반대쪽 팔다리로 같은 횟수를 합니다. 쉽게: 두 손은 바닥에 둔 채 다리만 뻗었다 당깁니다. 어렵게: 뻗은 자세와 당긴 자세에서 2초씩 멈춥니다.
- 설명(en): Start on all fours on a mat with hands under shoulders and knees under hips. Breathe in and reach one arm forward and the opposite leg back, both parallel to the floor. Breathe out, round your back slightly and draw that elbow and knee together under your belly. Breathe in and reach the arm and leg long again. The pelvis tends to twist and the body wobbles, so tighten your belly and move slowly. If lifting the leg above hip height makes your lower back arch, lift it lower. After your reps, switch to the other arm and leg for the same number. Easier: Keep both hands on the floor and only extend and tuck the leg. Harder: Pause for 2 seconds in both the reach and the crunch.

### crab_walk
- 그림: 수정 — [신규] F1~F3: 세 장 모두 손이 같은 자리에 있고 F2에서 한 발만 반 걸음 나갔다가 F3에서 F1과 똑같은 자세로 돌아와 걷는 동작으로 읽히지 않음 → F2는 한 손과 반대쪽 발을, F3는 나머지 손과 발을 내디뎌 몸이 한 걸음씩 나아가게 그리기 ; [신규] 애니 a2~a3·a12~a15·a22~a24: 내딛는 발이 반투명하게 둘로 겹치는 잔상 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바닥에 앉아 무릎을 세우고 발을 골반 너비로 둡니다. 두 손은 엉덩이 뒤 바닥에 짚고 손가락이 발 쪽을 향하게 합니다. 손과 발로 바닥을 밀어 엉덩이를 바닥에서 들어 올립니다. 한 손과 반대쪽 발을 함께 내딛는 식으로 앞으로 몇 걸음 걷고, 같은 방법으로 뒤로 돌아옵니다. 정한 시간 동안 숨을 참지 않고 고르게 쉽니다. 엉덩이가 처져 바닥에 닿기 쉬우니 엉덩이(대둔근)에 힘을 주어 높이를 지킵니다. 손목이나 어깨가 아프면 걸음 폭을 줄이거나 멈춥니다. 쉽게: 걷지 않고 엉덩이를 든 자세로 버팁니다. 어렵게: 엉덩이를 무릎 높이 가까이 올린 채 걷습니다.
- 설명(en): Sit on the floor with knees bent and feet hip-width apart. Place both hands on the floor behind your hips with fingers pointing toward your feet. Push through hands and feet to lift your hips off the floor. Step one hand and the opposite foot together to walk a few steps forward, then walk back the same way. Breathe steadily for the set time and do not hold your breath. Hips tend to sag and touch the floor, so squeeze your glutes to keep them up. If your wrists or shoulders hurt, take smaller steps or stop. Easier: Do not walk and just hold the lifted position. Harder: Walk with your hips raised close to knee height.

### box_jump
- 그림: 수정 — [신규] F1~F3: 인물이 상자를 등지고 있어(얼굴은 왼쪽, 상자는 오른쪽 뒤) 뒤로 뛰어오르는 것처럼 보임 → 상자를 얼굴이 향한 앞쪽에 두기 ; [신규] F1: 시작 장면인데 발이 이미 바닥에서 떠 있음 → 두 발을 바닥에 붙이고 팔을 뒤로 뺀 반쯤 앉은 자세로 ; [신규] F3: 상자가 앞 두 장보다 좁고 높아지고 자리도 바뀜 → 세 장의 상자 크기·위치를 고정 ; [신규] 애니 a2~a6·a8~a16·a18~a22: 몸과 다리가 둘로 겹치고 상자 윤곽이 녹는 잔상 → 원화를 고친 뒤 다시 굽기 ; [신규][추정] F1~F3: 상자가 무릎보다 높은 허벅지~골반 높이로 보여 설명의 "무릎 높이"와 다름 → 무릎 높이 상자로 그리기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 무릎 높이의 튼튼한 상자 앞에 한 걸음쯤 떨어져 발을 어깨너비로 벌리고 섭니다. 숨을 들이쉬며 팔을 뒤로 빼고 엉덩이를 뒤로 보내 반쯤 앉습니다. 숨을 내쉬며 팔을 앞으로 휘두르고 두 발로 바닥을 세게 밀어 뛰어오릅니다. 두 발바닥 전체가 상자 위에 올라오게 무릎을 굽혀 조용히 착지한 뒤 일어섭니다. 내려올 때는 뛰지 않고 한 발씩 걸어 내려옵니다. 착지할 때 무릎이 안쪽으로 모이기 쉬우니 무릎을 발끝과 같은 방향으로 벌립니다. 지쳐서 발이 상자에 걸릴 것 같으면 멈추거나 더 낮은 상자로 바꿉니다. 쉽게: 낮은 계단이나 발판에 뛰어오르거나 한 발씩 걸어 올라갑니다. 어렵게: 상자 높이를 조금씩 올립니다.
- 설명(en): Stand about one step away from a sturdy knee-high box with feet shoulder-width apart. Breathe in, swing your arms back and sit your hips back into a half squat. Breathe out, swing your arms forward and push hard off both feet to jump up. Land quietly with both whole feet on the box and knees bent, then stand tall. Step down one foot at a time instead of jumping down. Knees tend to cave in on landing, so keep them in line with your toes. If you are tired and might clip the box, stop or switch to a lower box. Easier: Jump onto a low step or platform, or step up one foot at a time. Harder: Raise the box height little by little.

### broad_jump
- 그림: 수정 — [신규] 애니 a2~a6·a8~a16·a20~a24: 앉은 인물과 뛰는 인물이 반투명하게 둘로 겹치고 뒤쪽에 일그러진 형체가 남는 잔상 → 세 장의 인물 위치를 맞춘 뒤 다시 굽기 ; [신규] F1~F3: 빨간 수직선이 장마다 위치(발 앞→발 뒤→화면 오른쪽 끝)와 길이가 달라 무엇을 가리키는지 알 수 없음 → 출발선 하나로 고정하거나 빼기 ; [신규] F2: 공중에서도 앉은 자세 그대로라 몸을 펴며 앞으로 나가는 도약으로 읽히지 않음 → 몸을 비스듬히 길게 편 도약 장면으로 ; (참고) F3 착지 위치가 F1보다 조금만 앞이라 멀리 뛴 것으로 잘 보이지 않고, 자극 부위 셋째인 햄스트링은 빨갛지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 앞에 넉넉한 빈 공간을 두고 발을 어깨너비로 벌려 섭니다. 숨을 들이쉬며 팔을 뒤로 빼고 엉덩이를 뒤로 보내 반쯤 앉습니다. 숨을 내쉬며 팔을 앞으로 힘껏 휘두르고 두 발로 바닥을 밀어 앞으로 멀리 뜁니다. 두 발로 동시에 착지하며 무릎과 엉덩이를 굽혀 충격을 받아냅니다. 착지할 때 무릎이 안쪽으로 모이기 쉬우니 무릎을 발끝과 같은 방향으로 둡니다. 미끄러운 바닥에서는 하지 않습니다. 무릎이나 발목이 아프면 뛰는 거리를 줄입니다. 쉽게: 절반 힘으로 짧게 뛰고 조용한 착지에 집중합니다. 어렵게: 착지하자마자 쉬지 않고 이어서 다시 뜁니다.
- 설명(en): Stand with feet shoulder-width apart and plenty of clear space in front of you. Breathe in, swing your arms back and sit your hips back into a half squat. Breathe out, swing your arms forward hard and push off both feet to leap as far forward as you can. Land on both feet at once and bend your knees and hips to absorb the landing. Knees tend to cave in on landing, so keep them in line with your toes. Do not do this on a slippery floor. If your knees or ankles hurt, jump a shorter distance. Easier: Jump short at half effort and focus on a quiet landing. Harder: Jump again right after landing without resting.

### hindu_pushup
- 그림: 수정 — [신규] F3: 엉덩이가 내려가지 않아 고개만 든 푸시업 위 자세로 보임 → 골반을 바닥 가까이 내리고 가슴을 앞으로 든 자세로 ; [신규] F3: 인물이 머리를 묶고 밝은 모자를 쓴 다른 얼굴이고 F2만 배경에 종이 결이 있음 → 세 장의 인물·배경을 통일 ; (참고) 애니메이션은 중간 프레임이 매끄럽고 잔상이 없으며 끝 자세에서 골반이 원화보다 낮게 나옴
- 자극 부위·난이도 수정: 없음
- 설명(ko): 손을 어깨너비보다 조금 넓게 짚고 발도 넓게 벌려 엉덩이를 높이 든 ㅅ자 자세를 만듭니다. 숨을 들이쉬며 팔꿈치를 굽혀 머리와 가슴을 두 손 사이 바닥 가까이로 내립니다. 가슴이 바닥을 스치듯 앞으로 지나가게 합니다. 숨을 내쉬며 팔을 펴고 골반은 낮춘 채 가슴을 앞으로 들어 올립니다. 다시 엉덩이를 뒤로 높이 밀어 올려 처음 자세로 돌아옵니다. 끝 자세에서 어깨가 귀 쪽으로 올라가고 허리만 꺾이기 쉬우니 어깨를 내리고 엉덩이에 힘을 줍니다. 허리나 어깨가 아프면 가슴을 드는 높이를 줄입니다. 쉽게: 무릎을 바닥에 대고 같은 순서로 합니다. 어렵게: 돌아올 때도 가슴을 바닥 가까이 스치며 같은 길을 거꾸로 지나갑니다.
- 설명(en): Place your hands slightly wider than shoulder-width and your feet wide, hips high in an inverted V. Breathe in and bend your elbows to lower your head and chest toward the floor between your hands. Let your chest skim forward just above the floor. Breathe out, straighten your arms and lift your chest forward while your hips stay low. Push your hips back up high to return to the start. Shoulders tend to shrug and the lower back takes all the bend at the top, so pull your shoulders down and squeeze your glutes. If your lower back or shoulders hurt, lift your chest less. Easier: Do the same sequence with your knees on the floor. Harder: Return along the same path in reverse, skimming your chest close to the floor.

### clap_pushup
- 그림: 수정 — [신규] F2: 두 손이 머리 옆으로 넓게 벌어져 있어 박수 장면이 없음 → 가슴 아래에서 두 손바닥이 맞닿는 장면으로 ; [신규] F2: 발까지 바닥에서 떠 온몸이 날고 있음 → 발끝은 바닥에 둔 채 손과 상체만 뜨게 그리기 ; (참고) F1은 팔꿈치 굽힘이 얕아 가슴이 바닥에서 높고, 애니메이션 잔상은 없음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 손을 어깨너비보다 조금 넓게 짚고 머리부터 발뒤꿈치까지 일자로 만듭니다. 숨을 들이쉬며 팔꿈치를 굽혀 가슴을 바닥 가까이 내립니다. 숨을 내쉬며 바닥을 힘껏 밀어 손이 바닥에서 뜨게 합니다. 발끝은 바닥에 둔 채 가슴 아래에서 박수를 한 번 칩니다. 손을 원래 자리에 짚고 팔꿈치를 굽히며 부드럽게 내려갑니다. 팔을 편 채 착지하거나 허리가 처지기 쉬우니 팔꿈치를 살짝 굽혀 받고 배에 힘을 줍니다. 손목이나 어깨가 아프면 멈춥니다. 쉽게: 박수 없이 손만 살짝 띄우거나 무릎을 바닥에 대고 합니다. 어렵게: 발을 낮은 발판에 올리고 합니다.
- 설명(en): Place your hands slightly wider than shoulder-width and hold a straight line from head to heels. Breathe in and bend your elbows to lower your chest close to the floor. Breathe out and push the floor away hard so your hands leave the floor. Keep your toes on the floor and clap once under your chest. Put your hands back in place and bend your elbows to lower softly. Landing on locked arms or letting the hips sag is common, so catch yourself with slightly bent elbows and a tight belly. If your wrists or shoulders hurt, stop. Easier: Skip the clap and just lift your hands slightly, or do it on your knees. Harder: Put your feet on a low platform.

### l_sit
- 그림: 수정 — [기존] F3: 엉덩이가 바닥에 닿은 채 다리만 들어 L자 지지가 아님 → 손으로 바닥을 눌러 엉덩이와 다리가 모두 뜬 장면으로 ; [기존] F1: 배경이 다른 두 장보다 어두운 회색 → 배경 톤 통일 ; [신규] F1~F3: 손이 엉덩이 뒤에 있고 상체가 뒤로 기울어 있음 → 손을 엉덩이 바로 옆에 짚고 상체를 세운 자세로 ; (참고) 자극 부위의 고관절 굴곡근·삼두는 빨갛지 않고 배만 빨강이며, 애니메이션 잔상은 없음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 다리를 앞으로 뻗고 앉아 두 손을 엉덩이 바로 옆 바닥에 짚습니다. 손가락은 앞을 향하게 하고 팔꿈치를 끝까지 폅니다. 어깨를 귀에서 멀어지게 내리며 손으로 바닥을 눌러 엉덩이를 띄웁니다. 배에 힘을 주어 두 다리를 곧게 편 채 바닥에서 들어 올리고 몸을 L자로 버팁니다. 버티는 동안 숨을 참지 않고 짧고 고르게 쉽니다. 어깨가 으쓱 올라가고 등이 굽기 쉬우니 가슴을 펴고 바닥을 계속 밀어냅니다. 손목이나 어깨가 아프면 내려와 쉽니다. 쉽게: 튼튼한 의자 두 개를 짚고 무릎을 굽혀 가슴 쪽으로 당긴 채 버팁니다. 어렵게: 다리를 골반보다 높이 들거나 버티는 시간을 늘립니다.
- 설명(en): Sit with your legs straight in front and place both hands on the floor right beside your hips. Point your fingers forward and lock your elbows. Pull your shoulders down away from your ears and press into the floor to lift your hips. Tighten your belly, lift both straight legs off the floor and hold your body in an L. Take short, steady breaths while you hold and do not hold your breath. Shoulders tend to shrug and the back rounds, so lift your chest and keep pushing the floor away. If your wrists or shoulders hurt, come down and rest. Easier: Hold on two sturdy chairs with your knees bent and tucked toward your chest. Harder: Lift your legs above hip height or hold longer.

### muscle_up
- 그림: 수정 — [기존] F1·F2: 매달린 자세와 팔을 굽힌 턱걸이 중간까지만 있어 봉 위로 올라가는 동작이 없음 → 가슴이 봉 위로 넘어가는 장면과 봉 위에서 팔을 편 장면을 추가 ; [신규] F2: 턱이 아직 봉 아래에 있어 턱걸이 꼭대기에도 못 미침 → 가슴이 봉 높이까지 올라온 장면으로 ; [신규] 애니 a2~a4·a10~a12: 머리와 팔이 반투명하게 둘로 겹치는 잔상 → 원화를 고친 뒤 다시 굽기 ; (참고) 뒷모습이라 자극 부위의 가슴·삼두는 보이지 않고 등만 빨강
- 자극 부위·난이도 수정: 없음
- 설명(ko): 봉을 어깨너비보다 조금 넓게, 손등이 내 쪽을 보게 잡고 팔을 펴 매달립니다. 배에 힘을 주고 다리를 모아 몸이 흔들리지 않게 합니다. 숨을 내쉬며 봉을 아래로 끌어내리듯 힘껏 당겨 가슴을 봉 높이까지 올립니다. 곧바로 두 팔꿈치를 뒤에서 위로 넘기며 가슴을 봉 위로 기울입니다. 봉을 아래로 밀어 팔을 끝까지 폅니다. 숨을 들이쉬며 같은 길을 거꾸로 천천히 내려옵니다. 한쪽 팔꿈치만 먼저 넘기면 어깨와 팔꿈치에 무리가 가기 쉬우니 두 팔꿈치를 함께 넘기고, 아프면 멈춥니다. 쉽게: 가슴이 봉에 닿을 만큼 높이 당기는 턱걸이와 봉 위에서 하는 딥스를 따로 연습합니다. 어렵게: 다리 반동 없이 천천히 올라갑니다.
- 설명(en): Grip the bar slightly wider than shoulder-width with the backs of your hands facing you and hang with straight arms. Tighten your belly and keep your legs together so your body does not swing. Breathe out and pull hard, as if dragging the bar down, until your chest reaches bar height. Right away, drive both elbows from behind to above the bar and lean your chest over it. Push the bar down until your arms are fully straight. Breathe in and lower slowly along the same path in reverse. Letting one elbow go over first can strain the shoulder and elbow, so bring both over together and stop if it hurts. Easier: Practise high pull-ups that bring your chest to the bar and dips on top of the bar separately. Harder: Go up slowly with no leg swing.

### tuck_jump
- 그림: 통과 — (참고) [신규] 자극 부위 둘째인 고관절 굴곡근은 빨갛지 않고 허벅지 앞만 빨강이며, 애니메이션 잔상은 없음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌리고 팔을 몸 옆에 두고 섭니다. 숨을 들이쉬며 무릎을 살짝 굽혀 앉고 팔을 뒤로 뺍니다. 숨을 내쉬며 바닥을 힘껏 밀어 위로 곧게 뛰어오릅니다. 공중에서 두 무릎을 가슴 쪽으로 빠르게 끌어올립니다. 다리를 다시 펴고 발 앞쪽부터 닿으며 무릎을 굽혀 조용히 착지합니다. 상체를 숙여 가슴을 무릎으로 가져가기 쉬우니 가슴은 세운 채 무릎을 끌어올립니다. 착지할 때 무릎이 안쪽으로 모이거나 무릎·발목이 아프면 높이를 줄이거나 멈춥니다. 쉽게: 무릎을 당기지 않고 제자리에서 낮게 뛰거나 한 번 뛸 때마다 자세를 다시 잡습니다. 어렵게: 착지하자마자 쉬지 않고 이어서 뜁니다.
- 설명(en): Stand with feet hip-width apart and arms by your sides. Breathe in, bend your knees slightly and swing your arms back. Breathe out and push hard off the floor to jump straight up. Pull both knees quickly toward your chest in the air. Straighten your legs again, touch down on the balls of your feet and bend your knees to land quietly. It is common to fold the chest down to the knees, so keep your chest up and bring the knees to it. If your knees cave in on landing or your knees or ankles hurt, jump lower or stop. Easier: Jump low on the spot without tucking, or reset your stance after every jump. Harder: Jump again right after landing without resting.

### superman_hold
- 그림: 수정 — [신규] F3: 배와 골반까지 바닥에서 떠 몸 전체가 일자로 공중에 떠 있는 것처럼 보임(몸 아래에 그림자만 있음) → 배와 골반은 바닥에 붙이고 팔·가슴과 허벅지만 들린 완만한 활 모양으로 그리기 ; (참고) F2와 F3의 들린 높이 차이가 작고, 자극 부위에 없는 햄스트링도 빨강
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 엎드려 두 팔을 머리 위로 뻗고 다리는 골반 너비로 곧게 폅니다. 시선은 바닥을 보아 목을 길게 둡니다. 숨을 내쉬며 엉덩이(대둔근)와 허리(척추기립근)에 힘을 주어 팔·가슴·허벅지를 바닥에서 한 뼘쯤 함께 들어 올립니다. 배와 골반은 바닥에 붙인 채 버팁니다. 버티는 동안 숨을 참지 않고 고르게 쉽니다. 고개를 젖혀 앞을 보거나 너무 높이 들어 허리가 꺾이기 쉬우니 높이보다 몸을 길게 늘인다는 느낌으로 듭니다. 허리가 아프면 높이를 낮추거나 멈춥니다. 쉽게: 팔을 몸 옆에 두고 가슴만 들거나 한쪽 팔과 반대쪽 다리만 듭니다. 어렵게: 버티는 시간을 늘리거나 든 채로 팔다리를 작게 위아래로 흔듭니다.
- 설명(en): Lie face down on a mat with both arms reaching overhead and legs straight, hip-width apart. Keep your eyes on the floor so your neck stays long. Breathe out, tighten your glutes and lower back (spinal erectors) and lift your arms, chest and thighs together about a hand-width off the floor. Keep your belly and pelvis on the floor and hold. Breathe steadily while you hold and do not hold your breath. Looking forward or lifting too high tends to pinch the lower back, so think of reaching long rather than high. If your lower back hurts, lift lower or stop. Easier: Keep your arms by your sides and lift only your chest, or lift just one arm and the opposite leg. Harder: Hold longer, or make small up-and-down flutters with arms and legs while lifted.

### plank_leg_lift
- 그림: 수정 — [신규] F3: 바닥을 딛는 다리가 그려지지 않아 팔꿈치와 든 다리만으로 몸이 떠 있음 → 지지하는 다리와 바닥 그림자를 넣기 ; [신규] F3: 배경이 결 없는 진한 회색이라 F1·F2와 다름 → 배경 통일 ; [신규] 애니 a26~a43: 두 다리가 하나로 합쳐지며 지지 다리가 사라짐 → 원화를 고친 뒤 다시 굽기 ; (참고) 세 장 모두 맨발이라 신발을 신은 다른 종목과 다르고, F2는 든 다리 무릎이 살짝 굽어 있으며, 자극 부위 셋째인 허리는 빨갛지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 엎드려 팔꿈치를 어깨 바로 아래에 두고 아래팔을 바닥에 댑니다. 발끝을 세워 몸을 들고 머리부터 발뒤꿈치까지 일자로 만듭니다. 숨을 내쉬며 한쪽 다리를 곧게 편 채 엉덩이 높이까지 들어 올립니다. 숨을 들이쉬며 천천히 내리고 반대쪽 다리도 같은 횟수로 번갈아 합니다. 다리를 들 때 골반이 옆으로 돌아가거나 허리가 꺾이기 쉬우니 배와 엉덩이에 힘을 주고 엉덩이 높이까지만 듭니다. 허리가 아프거나 엉덩이가 처지면 멈추고 쉽니다. 쉽게: 무릎을 바닥에 댄 플랭크에서 한 다리씩 뒤로 뻗어 듭니다. 어렵게: 다리를 든 자세에서 2~3초 멈춥니다.
- 설명(en): Lie face down on a mat with elbows directly under your shoulders and forearms on the floor. Tuck your toes, lift your body and make a straight line from head to heels. Breathe out and lift one straight leg up to hip height. Breathe in, lower it slowly and alternate with the other leg for the same number of reps. The pelvis tends to twist and the lower back arches as the leg lifts, so tighten your belly and glutes and lift only to hip height. If your lower back hurts or your hips sag, stop and rest. Easier: Hold the plank on your knees and reach one leg back and up at a time. Harder: Pause for 2–3 seconds with the leg lifted.

### pilates_hundred
- 그림: 수정 — [신규] F2·F3: 팔을 천장을 향해 수직까지 들어 올려 몸 옆에서 작게 흔드는 헌드레드 동작과 다름 → F2는 팔이 바닥에서 한 뼘 위, F3는 바닥 바로 위에 있는 작은 오르내림으로 그리기 ; [신규] F3: 배경이 결 없는 진한 회색이고 바닥선·그림자가 없어 몸이 떠 보임 → F1·F2와 통일 ; [신규] 애니 a26~a29·a40~a43: 팔이 접히며 손이 얼굴 앞에 뭉치는 일그러짐 → 원화를 고친 뒤 다시 굽기 ; 설명·그림 불일치: 설명은 팔을 "작게" 흔든다고 하는데 그림은 수직까지 크게 듦 — 그림이 틀림 ; (참고) 다리 각도가 설명의 45도보다 낮은 30도쯤이고 머리·어깨 들림이 작음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 누워 두 팔을 몸 옆에 길게 두고 손바닥이 바닥을 보게 합니다. 턱을 살짝 당겨 머리와 어깨를 바닥에서 들고 시선은 배꼽 쪽을 봅니다. 두 다리를 모아 비스듬히 위로 곧게 뻗습니다. 팔을 편 채 바닥에서 한 뼘쯤 띄워 위아래로 작고 빠르게 흔듭니다. 다섯 번 흔드는 동안 들이쉬고 다음 다섯 번 동안 내쉬기를 정한 시간 동안 이어 갑니다. 허리가 바닥에서 뜨거나 목에 힘이 들어가기 쉬우니 배에 힘을 주어 허리를 바닥에 붙입니다. 허리가 뜨면 다리를 더 높이 들고, 목이 아프면 머리를 내려놓습니다. 쉽게: 무릎을 굽혀 정강이를 바닥과 나란히 두고 합니다. 어렵게: 허리가 뜨지 않는 데까지 다리를 바닥 쪽으로 낮춥니다.
- 설명(en): Lie on your back on a mat with both arms long by your sides, palms down. Tuck your chin slightly, lift your head and shoulders off the floor and look toward your navel. Squeeze your legs together and reach them straight up on a diagonal. Keep your arms straight, hover them about a hand-width off the floor and pump them up and down in small, quick beats. Breathe in for five pumps and out for the next five, and keep going for the set time. The lower back tends to lift and the neck tenses, so tighten your belly and press your lower back into the floor. If your back lifts, raise your legs higher; if your neck hurts, rest your head down. Easier: Bend your knees with shins parallel to the floor. Harder: Lower your legs toward the floor as far as you can without your back lifting.

### bridge_march
- 그림: 수정 — [신규] F3: 든 다리를 천장으로 곧게 편 한 다리 브릿지 장면이라 무릎을 번갈아 드는 '행진'이 아님 → F3는 든 발을 내려놓고 반대쪽 무릎을 든 장면으로 그리기 ; 설명·그림 불일치: 설명은 무릎을 굽힌 채 가슴 쪽으로 드는데 F3는 다리를 곧게 폄 — 그림이 틀림 ; (참고) F1·F2에만 골반 높이의 빨간 수평선이 있고 F3에는 없으며, 든 다리의 허벅지 앞쪽까지 빨강이고, 애니메이션 잔상은 없음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 누워 무릎을 세우고 발을 골반 너비로 엉덩이 가까이 둡니다. 팔은 몸 옆 바닥에 두고 손바닥으로 바닥을 누릅니다. 발뒤꿈치로 바닥을 밀어 어깨부터 무릎까지 일자가 되게 엉덩이를 들어 올립니다. 숨을 내쉬며 엉덩이 높이를 지킨 채 한쪽 무릎을 굽힌 그대로 가슴 쪽으로 들어 올립니다. 숨을 들이쉬며 발을 내려놓고 반대쪽 무릎도 같은 횟수로 번갈아 듭니다. 발을 뗄 때 골반이 한쪽으로 기울거나 엉덩이가 내려가기 쉬우니 딛고 있는 쪽 엉덩이(대둔근)에 힘을 주고 천천히 듭니다. 허리가 꺾이거나 허벅지 뒤(햄스트링)에 쥐가 나면 엉덩이를 조금 낮추거나 쉽니다. 쉽게: 발을 바닥에서 살짝만 뗐다 놓습니다. 어렵게: 무릎을 든 자세에서 2초 멈춥니다.
- 설명(en): Lie on your back on a mat with knees bent and feet hip-width apart, close to your hips. Rest your arms on the floor by your sides and press your palms down. Push through your heels and lift your hips until shoulders, hips and knees form a straight line. Breathe out, keep your hips at that height and lift one knee, still bent, toward your chest. Breathe in, set the foot down and alternate with the other knee for the same number of reps. The pelvis tends to tilt and the hips drop as a foot leaves the floor, so squeeze the glute of the standing leg and lift slowly. If your lower back arches or the back of your thigh (hamstring) cramps, lower your hips a little or rest. Easier: Lift each foot just slightly off the floor and set it back. Harder: Pause for 2 seconds with the knee lifted.

### bicycle_hold
- 그림: 통과 — (참고) [신규] F2만 배경에 거친 종이 결이 있어 F1·F3와 다르고, 세 장 모두 신발 밑창에 자극 부위가 아닌 빨간 선이 있으며, 애니메이션 잔상은 없음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 누워 무릎을 세우고 두 손으로 머리 뒤를 가볍게 받칩니다. 배에 힘을 주어 허리를 바닥에 붙입니다. 한 다리씩 들어 올려 무릎이 골반 바로 위에 오게 합니다. 무릎을 직각으로 굽혀 정강이가 바닥과 나란한 자세로 버팁니다. 버티는 동안 숨을 참지 않고 고르게 쉽니다. 무릎이 가슴 쪽으로 당겨지거나 허리가 바닥에서 뜨기 쉬우니 무릎을 골반 위에 두고 배꼽을 바닥 쪽으로 누릅니다. 허리가 계속 뜨거나 아프면 발을 내려놓고 쉽니다. 쉽게: 한 발은 바닥에 둔 채 한 다리씩 번갈아 들고 버팁니다. 어렵게: 허리를 붙인 채 한 발씩 번갈아 내려 발끝으로 바닥을 살짝 찍고 돌아옵니다.
- 설명(en): Lie on your back on a mat with knees bent and both hands lightly supporting the back of your head. Tighten your belly and press your lower back into the floor. Lift one leg at a time until your knees are directly above your hips. Bend your knees to a right angle with shins parallel to the floor and hold. Breathe steadily while you hold and do not hold your breath. Knees tend to drift toward the chest or the lower back lifts off the floor, so keep your knees over your hips and press your navel down. If your back keeps lifting or hurts, put your feet down and rest. Easier: Keep one foot on the floor and hold one leg up at a time. Harder: With your back pressed down, lower one foot at a time to tap the toes on the floor and return.

### db_bent_row
- 그림: 수정 — [신규] F3: 팔꿈치가 등 위에서 꺾여 아래팔이 위로 서고 덤벨이 머리보다 높이 올라가 있어 로우가 아니며 관절도 불가능한 모양 → 아래팔은 바닥 쪽으로 늘어뜨리고 덤벨이 옆구리에, 팔꿈치가 등보다 조금 위에 오는 장면으로 다시 그리기 ; [신규] F2·F3: 위팔부터 아래팔까지 팔 전체가 빨강 → 등(광배근·날개뼈 사이)을 중심으로 칠하고 팔은 이두와 뒤쪽 어깨만 ; [신규] F1~F3: 무릎이 뒤로 젖혀질 만큼 펴져 있고 허리가 과하게 꺾임 → 무릎을 살짝 굽히고 등을 평평하게 ; [신규] 애니 a29~a40: 덤벨이 머리 위로 올라가는 구간이 그대로 재생됨 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 양손에 덤벨을 들고 발을 골반 너비로 벌려 섭니다. 무릎을 살짝 굽히고 엉덩이를 뒤로 빼며 등을 편 채 상체를 45도쯤 숙입니다. 손바닥이 서로 마주 보게 덤벨을 잡고 팔을 어깨 아래로 늘어뜨립니다. 숨을 내쉬며 팔꿈치를 몸 가까이 붙여 뒤로 당기고 덤벨을 옆구리까지 끌어올립니다. 위에서 날개뼈(견갑골)를 등 가운데로 모은 뒤 숨을 들이쉬며 팔이 다 펴질 때까지 천천히 내립니다. 상체를 들썩여 반동으로 당기거나 등이 둥글게 말리기 쉬우니 무게를 줄이고 상체 각도를 고정합니다. 허리가 아프면 멈춥니다. 쉽게: 한 손으로 의자를 짚고 한 팔씩 당기며 반대쪽도 같은 횟수로 합니다. 어렵게: 위에서 2초 멈추거나 덤벨 무게를 올립니다.
- 설명(en): Hold a dumbbell in each hand and stand with feet hip-width apart. Bend your knees slightly, push your hips back and lean your torso forward to about 45° with a flat back. Grip the dumbbells with palms facing each other and let your arms hang under your shoulders. Breathe out, pull your elbows back close to your body and row the dumbbells up to your ribs. Squeeze your shoulder blades together at the top, then breathe in and lower slowly until your arms are straight. Jerking the torso for momentum or rounding the back is common, so use less weight and keep your torso angle fixed. If your lower back hurts, stop. Easier: Support one hand on a chair and row one arm at a time, same reps on each side. Harder: Pause for 2 seconds at the top or use heavier dumbbells.

### db_arnold_press
- 그림: 수정 — [신규] F1~F3: 주동근인 어깨(삼각근)는 회색이고 위팔(F1 팔 바깥쪽, F2 위팔 아래쪽, F3 삼두)만 빨강 → 어깨 앞·옆(삼각근)을 빨강으로 칠하고 삼두는 보조로 남기기 ; [신규] F1: 두 덤벨의 안쪽 머리가 하나로 합쳐져 머리가 셋 달린 덤벨처럼 보임 → 덤벨 두 개를 조금 떨어뜨려 머리 넷이 보이게 ; (참고) 애니메이션은 손바닥이 돌아가는 중간 프레임이 매끄럽고 잔상이 없음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비로 벌리고 서서 배와 엉덩이에 힘을 줍니다. 덤벨을 가슴 위쪽 높이에 들고 손바닥이 얼굴을 향하게, 팔꿈치는 몸 앞에 둡니다. 숨을 내쉬며 팔꿈치를 옆으로 벌리면서 손바닥을 앞으로 돌려 덤벨을 밀어 올립니다. 귀 높이를 지나 머리 위에서 팔을 끝까지 폅니다. 숨을 들이쉬며 손바닥을 다시 얼굴 쪽으로 돌리면서 같은 길로 가슴 앞까지 내립니다. 밀어 올릴 때 허리가 뒤로 꺾이기 쉬우니 갈비뼈를 내리고 배에 힘을 줍니다. 어깨가 집히듯 아프면 무게를 줄이거나 멈춥니다. 쉽게: 등받이가 있는 의자에 앉아 가벼운 덤벨로 합니다. 어렵게: 3초에 걸쳐 천천히 내리거나 덤벨 무게를 올립니다.
- 설명(en): Stand with feet shoulder-width apart and tighten your belly and glutes. Hold the dumbbells at upper-chest height with palms facing your face and elbows in front of your body. Breathe out, open your elbows out to the sides while turning your palms forward and press the dumbbells up. Pass ear height and straighten your arms fully overhead. Breathe in and lower along the same path to your chest, turning your palms back toward your face. The lower back tends to arch as you press, so pull your ribs down and keep your belly tight. If you feel a pinching pain in your shoulders, use less weight or stop. Easier: Sit on a chair with a backrest and use light dumbbells. Harder: Take 3 seconds to lower or use heavier dumbbells.

### db_fly_floor
- 그림: 수정 — [신규] F2: 옆에서 본 구도라 두 팔이 머리 쪽과 배 쪽으로 갈라진 것처럼 보여 '양옆으로 벌리기'로 읽히지 않음 → 머리 쪽(또는 발 쪽)에서 비스듬히 본 구도로 세 장을 다시 그려 양팔이 좌우로 벌어지는 것이 보이게 ; [신규] F3: 먼 쪽 팔과 덤벨이 보이지 않고 가까운 팔은 접힌 채 덤벨이 머리 옆에 놓여 T자가 아님 → 양 위팔이 어깨 옆 바닥에 닿고 팔꿈치가 살짝 굽은 T자로 ; [신규] 애니 a25~a41 무렵: 먼 쪽 덤벨이 엉덩이 옆으로 흘렀다가 사라짐 → 원화를 고친 뒤 다시 굽기 ; (참고) 앞쪽 어깨(보조근)는 빨강이 없음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바닥에 누워 무릎을 세우고 발바닥을 바닥에 붙입니다. 덤벨을 양손에 들고 손바닥이 마주 보게 가슴 위로 뻗으며 팔꿈치는 살짝 굽힙니다. 숨을 들이쉬며 팔꿈치 각도를 그대로 둔 채 팔을 양옆으로 크게 벌려 위팔이 바닥에 가볍게 닿을 때까지 내립니다. 숨을 내쉬며 가슴(대흉근)을 모으는 느낌으로 큰 나무를 안듯 덤벨을 가슴 위로 되돌립니다. 내려갈 때 팔꿈치가 점점 접히면 프레스가 되니 팔꿈치 각도를 처음 그대로 지킵니다. 팔을 바닥에 툭 떨어뜨리지 말고 천천히 내려놓습니다. 어깨 앞쪽이 아프면 벌리는 범위를 줄이거나 무게를 낮춥니다. 쉽게: 더 가벼운 덤벨로 팔꿈치를 조금 더 굽혀서 합니다. 어렵게: 3초에 걸쳐 천천히 내리거나 위에서 1초 동안 가슴을 조입니다.
- 설명(en): Lie on the floor with knees bent and feet flat. Hold a dumbbell in each hand over your chest, palms facing each other, elbows slightly bent. Breathe in and open your arms wide to the sides, keeping the same elbow angle, until your upper arms lightly touch the floor. Breathe out and squeeze your chest (pecs) to bring the dumbbells back over your chest, as if hugging a big tree. If your elbows bend more on the way down, it turns into a press, so keep the elbow angle fixed. Lower your arms slowly instead of dropping them onto the floor. If the front of your shoulder hurts, open less wide or use lighter weights. Easier: Use lighter dumbbells and bend your elbows a little more. Harder: Take 3 seconds to lower, or squeeze your chest for 1 second at the top.

### db_pullover
- 그림: 수정 — [신규] F3: 엉덩이가 바닥에서 뜨고 허리가 크게 꺾여 브리지처럼 보임(갈비뼈를 내리라는 설명과 반대) → 엉덩이와 허리를 바닥에 둔 F1과 같은 몸통으로 ; [신규] F3: 팔꿈치가 깊게 접혀 덤벨이 이마 위에 있어 누워서 하는 삼두 익스텐션처럼 읽힘 → 팔꿈치는 살짝만 굽히고 덤벨이 머리 뒤 바닥 가까이 가게 ; [신규] F1~F3: 빨강이 거의 가슴에만 있고 목록 첫 항목인 광배근(겨드랑이 아래 옆등)은 F2·F3에 조금 보일 뿐 F1에는 없음 → 세 장 모두 옆등까지 칠하기 ; [신규] 애니 a26~a43 무렵: F3을 따라 엉덩이가 들렸다 내려옴 → 원화를 고친 뒤 다시 굽기 ; (참고) F1·F2와 F3의 종이 결이 다름
- 자극 부위·난이도 수정: 자극 부위: 가슴, 광배근, 삼두 / 난이도: 2 유지 — 부위 분류가 chest 이고 팔꿈치를 살짝 굽힌 풀오버는 가슴이 크게 쓰인다는 보고가 있어 순서를 맞추는 편이 일관됨 [추정]
- 설명(ko): 바닥에 누워 무릎을 세우고 발바닥을 바닥에 붙입니다. 덤벨 하나를 두 손으로 감싸 쥐고 가슴 위로 들며 팔꿈치는 살짝 굽힙니다. 숨을 들이쉬며 팔꿈치 각도를 그대로 둔 채 덤벨을 머리 뒤로 반원을 그리며 바닥 가까이까지 내립니다. 숨을 내쉬며 겨드랑이 아래 옆등(광배근)과 가슴으로 당겨 덤벨을 가슴 위로 되돌립니다. 내릴 때 갈비뼈가 들리고 허리가 뜨기 쉬우니 배에 힘을 주어 허리를 바닥 쪽으로 누릅니다. 팔꿈치가 많이 접히면 팔 뒤쪽(삼두) 운동이 되니 팔꿈치 각도를 고정합니다. 어깨가 찝히거나 아프면 내리는 범위를 줄입니다. 쉽게: 가벼운 덤벨로 정수리 위까지만 내립니다. 어렵게: 벤치에 등을 대고 누워 더 깊이 내리거나 3초에 걸쳐 천천히 내립니다.
- 설명(en): Lie on the floor with knees bent and feet flat. Hold one dumbbell with both hands over your chest, elbows slightly bent. Breathe in and, keeping the same elbow angle, lower the dumbbell in an arc behind your head until it is close to the floor. Breathe out and pull with the side of your back under the armpits (lats) and your chest to bring it back over the chest. Ribs tend to flare and the lower back lifts on the way down, so brace your abs and press your lower back toward the floor. If your elbows bend a lot, it becomes a triceps exercise, so keep the elbow angle fixed. If your shoulders pinch or hurt, shorten the range. Easier: Use a light dumbbell and stop when it is above the top of your head. Harder: Lie back on a bench to go deeper, or take 3 seconds to lower.

### db_sumo_deadlift
- 그림: 수정 — [신규] F1~F3: 정면 구도라 목록 첫 항목인 엉덩이와 햄스트링이 보이지 않고 허벅지 앞쪽 전체(대퇴사두 포함)가 빨강 → 비스듬한 옆·뒤 구도로 엉덩이가 보이게 하거나, 정면을 유지한다면 빨강을 허벅지 안쪽으로 좁히기 ; [신규] 애니 a11~a39: 덤벨이 육각 단면 하나에서 손잡이가 보이는 세로 덤벨로 모양이 바뀜 → 덤벨 방향을 원화와 같게 고정해 다시 굽기 ; (참고) F1만 종이 결이 거칠어 다른 두 장과 배경이 다름
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비보다 훨씬 넓게 벌리고 발끝을 바깥으로 돌립니다. 덤벨 하나를 두 발 사이 바닥에 두고 엉덩이를 낮춰 두 손으로 잡습니다. 가슴을 펴고 등을 곧게 만든 뒤 숨을 내쉬며 발바닥으로 바닥을 밀어 일어섭니다. 다 일어서면 엉덩이(대둔근)를 조여 골반을 폅니다. 숨을 들이쉬며 엉덩이를 뒤로 빼고 무릎을 굽혀 덤벨을 다리 사이로 바닥 가까이 내립니다. 무릎이 안쪽으로 모이기 쉬우니 무릎을 발끝과 같은 방향으로 벌립니다. 등이 둥글게 말리면 그 깊이에서 멈춥니다. 쉽게: 덤벨을 낮은 받침 위에 올려 덜 내려갑니다. 어렵게: 더 무거운 덤벨을 쓰거나 3초에 걸쳐 내려갑니다.
- 설명(en): Stand with feet much wider than shoulder-width, toes turned out. Put one dumbbell on the floor between your feet, lower your hips and grip it with both hands. Lift your chest and flatten your back, then breathe out and push the floor away to stand. At the top, squeeze your glutes to bring your hips fully forward. Breathe in, push your hips back and bend your knees to lower the dumbbell between your legs close to the floor. Knees tend to cave in, so press them out in line with your toes. If your back starts to round, stop at that depth. Easier: Set the dumbbell on a low block so you lower less. Harder: Use a heavier dumbbell or take 3 seconds to lower.

### db_goblet_lunge
- 그림: 통과 — (참고) [신규] F1·F2는 종이 결이 거칠고 F3만 매끈해 배경이 다름 ; 애니 a17~a33 무렵 빨간 수직선이 머리 위까지 길어졌다 줄어듦
- 자극 부위·난이도 수정: 없음
- 설명(ko): 덤벨 하나를 세로로 세워 두 손으로 윗머리를 받쳐 가슴 앞에 붙이고 섭니다. 숨을 들이쉬며 한 발을 크게 앞으로 내딛고 뒤 무릎이 바닥 바로 위에 올 때까지 두 무릎을 굽힙니다. 숨을 내쉬며 앞발 발바닥 전체로 바닥을 밀어 처음 자리로 돌아옵니다. 상체가 앞으로 쏠리기 쉬우니 팔꿈치를 옆구리에 붙이고 가슴을 세웁니다. 앞 무릎이 안쪽으로 무너지지 않게 무릎을 발끝과 같은 방향으로 둡니다. 무릎이 아프면 내려가는 깊이를 줄입니다. 한쪽을 마치면 반대쪽 다리도 같은 횟수로 합니다. 쉽게: 덤벨 없이 하거나 발을 뒤로 빼는 런지로 바꿉니다. 어렵게: 내려간 자세에서 2초 멈추거나 더 무거운 덤벨을 듭니다.
- 설명(en): Stand holding one dumbbell upright at your chest, both hands cupping the top end. Breathe in, take a big step forward and bend both knees until the back knee is just above the floor. Breathe out and push through the whole front foot to return to the start. The torso tends to tip forward, so tuck your elbows to your sides and keep your chest up. Keep the front knee in line with your toes so it does not cave in. If your knees hurt, lower less deep. After one side, do the same number of reps with the other leg. Easier: Do it without a dumbbell, or step backward into the lunge instead. Harder: Pause for 2 seconds at the bottom or hold a heavier dumbbell.

### db_snatch
- 그림: 수정 — [신규] F1: 등·팔·허벅지까지 거의 온몸이 빨강인데 F2·F3은 엉덩이만 빨강이라 장마다 다름(어깨·햄스트링은 F2·F3에 없음) → 세 장 모두 엉덩이·햄스트링·어깨만 같은 범위로 ; [신규] F2: 팔꿈치가 옆구리에 붙고 덤벨이 가슴 앞에 선 해머 컬 자세로 읽힘 → 팔꿈치를 손보다 높이 들어 덤벨이 몸 가까이 가슴 높이를 지나는 모습으로 ; [신규] 애니 전 구간: 온몸 근육이 빨갛게 칠해지고 a11~a15·a35 무렵에는 덤벨을 팔 앞으로 뻗어 드는 모습 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비보다 조금 넓게 벌리고 앉아 두 발 사이 바닥의 덤벨을 한 손으로 잡고 등을 곧게 폅니다. 숨을 내쉬며 다리와 엉덩이를 힘차게 펴서 덤벨을 몸 가까이 수직으로 끌어올립니다. 덤벨이 가슴 높이를 지날 때 팔꿈치를 높이 들었다가 손을 뒤집어 머리 위에서 팔을 곧게 펴 받습니다. 숨을 들이쉬며 덤벨을 몸 가까이 천천히 내려 바닥으로 되돌립니다. 팔 힘으로만 들기 쉬우니 다리와 엉덩이를 펴는 힘으로 덤벨을 띄웁니다. 등이 말리거나 머리 위에서 팔이 흔들리면 무게를 낮춥니다. 한쪽을 마치면 반대쪽 팔도 같은 횟수로 합니다. 쉽게: 가벼운 덤벨을 무릎 높이에서 시작해 올립니다. 어렵게: 무게를 올리거나 바닥에 내려놓지 않고 이어서 합니다.
- 설명(en): Stand with feet a bit wider than shoulder-width, squat down, grip the dumbbell on the floor between your feet with one hand and flatten your back. Breathe out and drive your legs and hips straight to pull the dumbbell straight up close to your body. As it passes chest height, lift your elbow high, then flip your hand under and catch it overhead with a straight arm. Breathe in and lower the dumbbell slowly, close to your body, back to the floor. It is easy to lift with the arm only, so let the leg and hip drive float the dumbbell. If your back rounds or the arm wobbles overhead, use a lighter weight. After one side, do the same number of reps with the other arm. Easier: Use a light dumbbell and start from knee height. Harder: Go heavier, or link the reps without setting the dumbbell down.

### kb_clean
- 그림: 수정 — [신규] 애니 a19~a30·a68~a75 무렵: 케틀벨이 팔 길이만큼 몸 앞으로 멀리 돌아 올라가 스윙처럼 보임 → 팔꿈치를 옆구리에 붙이고 몸 가까이 올리는 중간 원화를 넣어 다시 굽기 ; [신규] 애니 a34~a64 무렵: 받는 자세에서 케틀벨이 얼굴 앞까지 올라가고 아래팔이 가슴을 가로질러 꺾여 F3 원화와 다름 → F3 자세(주먹이 쇄골 앞, 팔꿈치는 옆구리)에 맞춰 다시 굽기 ; (참고) [신규] F3 케틀벨이 주먹 아래에 매달려 있어 아래팔 바깥에 얹힌 모습으로는 덜 읽힘 ; F1·F2는 종이 결이 거칠고 F3만 매끈함 ; 허벅지 앞쪽도 빨강
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비보다 조금 넓게 벌리고 엉덩이를 뒤로 빼며 상체를 숙여 한 손으로 케틀벨을 다리 사이에 늘어뜨립니다. 숨을 내쉬며 엉덩이를 앞으로 힘차게 펴서 케틀벨을 몸 가까이 띄워 올립니다. 팔꿈치를 옆구리에 붙인 채 손을 손잡이 안으로 돌려 넣어 케틀벨을 어깨 앞 아래팔 바깥쪽에 부드럽게 얹습니다. 숨을 들이쉬며 케틀벨을 몸 가까이 내려 다시 다리 사이로 보냅니다. 케틀벨이 몸에서 멀리 돌면 아래팔을 세게 치니 옷 지퍼를 올리듯 몸에 붙여 올립니다. 등이 둥글게 말리거나 손목이 뒤로 꺾이면 무게를 낮춥니다. 한쪽을 마치면 반대쪽 팔도 같은 횟수로 합니다. 쉽게: 가벼운 케틀벨로 허벅지 높이에서 시작해 받는 동작만 연습합니다. 어렵게: 받은 뒤 머리 위로 밀어 올리는 동작을 잇거나 양손에 하나씩 듭니다.
- 설명(en): Stand with feet a bit wider than shoulder-width, push your hips back, lean forward and let the kettlebell hang between your legs in one hand. Breathe out and snap your hips forward to float the bell up close to your body. Keep your elbow against your side and slide your hand around the handle so the bell lands softly on the outside of your forearm in front of the shoulder. Breathe in and drop the bell close to your body back between your legs. If the bell swings far from your body it bangs the forearm, so pull it up close like zipping a jacket. If your back rounds or your wrist bends back, use a lighter bell. After one side, do the same number of reps with the other arm. Easier: Use a light bell, start from thigh height and practise only the catch. Harder: Add an overhead press after the catch, or use a bell in each hand.

### kb_snatch
- 그림: 수정 — [신규] F2: 팔꿈치가 옆구리에 붙고 케틀벨이 가슴 앞에 멈춘 모습이라 클린의 받는 자세처럼 읽힘 → 팔꿈치를 높이 들고 케틀벨이 얼굴 높이를 몸 가까이 지나는 모습으로 ; [신규] F2·F3: 허벅지 빨강이 앞쪽(대퇴사두)까지 칠해짐 → 엉덩이와 허벅지 뒤쪽(햄스트링)으로 ; (참고) [신규] 어깨(목록 셋째)가 세 장 모두 빨갛지 않음 ; 애니 a1~a8·a45~a48 무렵 반대쪽 팔이 손을 편 채 앞으로 뻗어 있음(원화에는 없음)
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비보다 조금 넓게 벌리고 엉덩이를 뒤로 빼며 상체를 숙여 한 손으로 케틀벨을 다리 사이 뒤로 보냅니다. 숨을 내쉬며 엉덩이를 앞으로 힘차게 펴서 케틀벨을 몸 가까이 위로 띄웁니다. 케틀벨이 얼굴 높이를 지날 때 손을 위로 찔러 넣듯 뻗어 머리 위에서 팔을 곧게 펴고 케틀벨을 손목 뒤에 얹습니다. 숨을 들이쉬며 케틀벨을 몸 가까이 떨어뜨려 다시 다리 사이 뒤로 보냅니다. 케틀벨이 크게 원을 그리며 넘어오면 아래팔을 세게 치니 몸 가까이 끌어올려 손을 빠르게 뻗습니다. 머리 위에서 어깨가 아프거나 허리가 젖혀지면 멈추고 무게를 낮춥니다. 한쪽을 마치면 반대쪽 팔도 같은 횟수로 합니다. 쉽게: 한 손 스윙과 클린을 먼저 익히고 가벼운 케틀벨로 합니다. 어렵게: 무게를 올리거나 정해진 시간 동안 쉬지 않고 이어서 합니다.
- 설명(en): Stand with feet a bit wider than shoulder-width, push your hips back, lean forward and hike the kettlebell back between your legs with one hand. Breathe out and snap your hips forward to float the bell up close to your body. As it passes face height, punch your hand up through the handle, lock your arm out overhead and let the bell rest on the back of your wrist. Breathe in and let the bell drop close to your body back between your legs. If the bell flips over in a big arc it bangs the forearm, so pull it up close and punch your hand through fast. If your shoulder hurts overhead or your lower back arches, stop and use a lighter bell. After one side, do the same number of reps with the other arm. Easier: Learn the one-arm swing and the clean first, and use a light bell. Harder: Go heavier, or keep going without rest for a set time.

### kb_turkish_getup
- 그림: 수정 — [신규] F1~F3: 누운 자세에서 손을 짚고 엉덩이를 드는 데까지만 그려져 무릎 꿇기와 일어서기가 없음(동작의 절반) → 한쪽 무릎을 꿇은 자세와 선 자세를 더해 5장으로 ; [신규] F1·F3: 두 무릎을 모두 세움 → 케틀벨 든 쪽 무릎만 세우고 반대쪽 다리는 비스듬히 펴기(F3에서는 편 다리를 몸 아래로 빼는 동작으로 이어지게) ; (참고) [신규] F1 바닥 팔이 몸에 붙어 있음(비스듬히 벌려 짚어야 일어나기 쉬움) ; F3 시선이 케틀벨을 향하지 않음 ; 애니 잔상은 보이지 않음 ; 설명·그림 불일치: 지금 설명은 무릎을 거쳐 일어서는 데까지인데 그림은 엉덩이 들기에서 끝남 — 그림이 모자람
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바닥에 누워 한 손으로 케틀벨을 천장 쪽으로 곧게 들고 같은 쪽 무릎을 세웁니다. 시선을 케틀벨에 두고 반대쪽 팔꿈치, 손 순서로 바닥을 짚으며 상체를 일으킵니다. 엉덩이를 들어 편 다리를 몸 아래로 빼 무릎을 꿇은 뒤 상체를 세워 일어섭니다. 같은 순서를 거꾸로 밟아 천천히 누운 뒤 반대쪽 팔로도 같은 횟수를 합니다. 숨은 참지 않고 단계마다 고르게 쉽니다. 서두르면 케틀벨 든 팔이 기울기 쉬우니 단계마다 잠깐 멈춰 팔을 바닥과 수직으로 세웁니다. 어깨나 손목이 불안하면 바로 내려놓고 무게를 낮춥니다. 쉽게: 케틀벨 없이 주먹 위에 신발을 올려 떨어뜨리지 않게 연습합니다. 어렵게: 무게를 올리거나 단계마다 2초씩 멈춥니다.
- 설명(en): Lie on your back, press the kettlebell straight toward the ceiling with one hand and bend the knee on the same side. Keep your eyes on the bell and rise onto the opposite elbow, then onto that hand. Lift your hips, sweep the straight leg under you to kneel, then bring your torso upright and stand. Reverse the same steps to lie back down slowly, then do the same number of reps with the other arm. Do not hold your breath; breathe evenly at each step. Rushing makes the bell arm tilt, so pause briefly at each step and keep the arm vertical. If your shoulder or wrist feels unstable, set the bell down at once and use a lighter one. Easier: Practise without a bell, balancing a shoe on your fist. Harder: Go heavier or pause for 2 seconds at each step.

### kb_halo
- 그림: 수정 — [신규] 애니 a11~a19·a27~a35: 한 손이 손잡이에서 떨어져 모자 챙을 짚거나 손가락을 편 손이 따로 보임(두 손으로 잡는 운동) → 두 손이 계속 손잡이 양옆을 잡게 다시 굽기 ; (참고) [신규] 원화 세 장은 문제없음 ; F3만 발 간격이 조금 넓음 ; 코어(보조근)는 빨강이 없음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비로 벌리고 서서 케틀벨을 거꾸로 뒤집어 손잡이 양옆을 두 손으로 잡아 가슴 앞에 둡니다. 케틀벨을 한쪽 귀 옆으로 올려 머리 뒤를 지나 반대쪽 귀 옆으로 돌린 뒤 가슴 앞으로 되돌립니다. 팔꿈치는 머리 가까이 붙이고 케틀벨이 머리에 스치듯 가깝게 돌립니다. 숨은 참지 않고 한 바퀴에 한 번씩 고르게 쉽니다. 머리나 몸통이 케틀벨을 따라 같이 돌기 쉬우니 배와 엉덩이에 힘을 주어 몸통을 고정합니다. 허리가 뒤로 젖혀지거나 어깨가 아프면 원을 작게 그리거나 무게를 낮춥니다. 한 방향을 마치면 반대 방향으로도 같은 횟수를 돕니다. 쉽게: 가벼운 케틀벨로 천천히 돕니다. 어렵게: 한쪽 무릎을 꿇은 자세로 하거나 무게를 올립니다.
- 설명(en): Stand with feet shoulder-width apart, turn the kettlebell upside down and hold the sides of the handle with both hands at your chest. Lift the bell beside one ear, pass it behind your head to the other ear, then bring it back to your chest. Keep your elbows close to your head and circle the bell as if it brushes your hair. Do not hold your breath; take one even breath per circle. The head and torso tend to follow the bell, so tighten your abs and glutes to keep your torso still. If your lower back arches or your shoulders hurt, make a smaller circle or use a lighter bell. After one direction, do the same number of circles the other way. Easier: Circle slowly with a light bell. Harder: Do it half-kneeling or use a heavier bell.

### kb_windmill
- 그림: 수정 — [신규] F3: F1·F2에서는 화면 왼쪽 팔이 케틀벨을 들었는데 F3에서는 몸이 반대로 기울어 화면 오른쪽 팔이 들고 있음(좌우가 뒤집힘) → F2에서 빈손이 짚은 다리 쪽(화면 오른쪽)으로 숙이고 같은 팔이 케틀벨을 든 모습으로 다시 그리기 ; [신규] 애니 a7~a11·a15~a17: 두 자세가 겹쳐 반투명 유령처럼 보이는 잔상, 전체 24프레임으로 짧음 → F3을 고친 뒤 다시 굽기 ; [신규] F1·F2: 배 앞쪽(복직근)이 주로 빨강이고 주동근인 옆구리(복사근)는 덜 칠해짐 → 옆구리 중심으로 ; (참고) F1·F2는 종이 결이 거칠고 F3만 매끈함 ; 정면 구도라 햄스트링은 보이지 않고 허벅지 안쪽이 빨강
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비보다 넓게 벌려 두 발끝을 케틀벨 반대쪽으로 비스듬히 돌리고, 한 손으로 케틀벨을 머리 위로 곧게 들어 시선을 케틀벨에 둡니다. 숨을 들이쉬며 엉덩이를 케틀벨 쪽 뒤로 밀고 상체를 반대쪽으로 숙여 빈손을 다리 안쪽을 따라 정강이나 발목까지 내립니다. 숨을 내쉬며 옆구리(복사근)와 엉덩이 힘으로 상체를 세워 돌아옵니다. 케틀벨 든 팔이 앞이나 옆으로 기울기 쉬우니 내려가는 내내 팔을 바닥과 수직으로 둡니다. 허리를 둥글게 말아 내려가지 말고 등이 펴지는 깊이까지만 숙입니다. 어깨가 불안하거나 허리가 아프면 멈추고 무게를 낮춥니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 쉽게: 케틀벨 없이 팔만 들고 하거나 빈손을 무릎까지만 내립니다. 어렵게: 무게를 올리거나 빈손이 바닥에 닿을 때까지 내려갑니다.
- 설명(en): Stand with feet wider than shoulder-width and turn both toes diagonally away from the bell side, then press the kettlebell straight overhead with one hand and look at it. Breathe in, push your hips back toward the bell side and lean your torso the other way, sliding your free hand down the inside of the leg to the shin or ankle. Breathe out and use your side abs (obliques) and glutes to stand back up. The bell arm tends to tilt forward or sideways, so keep it vertical the whole way. Do not round your back to get lower; lean only as far as your back stays flat. If your shoulder feels unstable or your lower back hurts, stop and use a lighter bell. After one side, do the same number of reps on the other side. Easier: Do it with no bell and just the arm raised, or slide the free hand only to the knee. Harder: Go heavier or lower until the free hand touches the floor.

### band_pull_through
- 그림: 수정 — [신규] F1~F3: 밴드가 손에서 정강이 앞으로 내려와 발목을 돌아 뒤 기둥으로 가고 손은 허벅지 앞에 있음(밴드를 밟고 하는 데드리프트처럼 읽힘) → 밴드가 뒤 기둥에서 다리 사이를 지나 곧장 손으로 오고 두 손은 허벅지 사이에서 잡는 모습으로 ; [신규] F1·F2는 발끝 앞에 짧은 빨간 선, F3은 몸을 지나는 긴 빨간 선으로 장마다 다름 → 이 종목에서는 수직선을 빼기 ; (참고) 애니에서도 빨간 선 두 개가 길이가 바뀌며 따라다님 ; 설명·그림 불일치: 설명은 다리 사이로 잡는다고 하는데 그림은 몸 앞에서 잡음 — 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 밴드를 등 뒤 낮은 곳(발목에서 무릎 높이)에 단단히 고정합니다. 고정한 곳을 등지고 서서 다리 사이로 밴드를 두 손으로 잡고 밴드가 팽팽해질 때까지 앞으로 걸어 나옵니다. 발을 어깨너비보다 조금 넓게 벌리고 무릎을 살짝 굽힙니다. 숨을 들이쉬며 등을 편 채 엉덩이를 뒤로 빼고 손이 다리 사이 뒤로 끌려가게 상체를 숙입니다. 숨을 내쉬며 엉덩이(대둔근)를 조여 골반을 앞으로 밀고 똑바로 섭니다. 팔로 밴드를 당기기 쉬우니 팔은 편 채 줄처럼 두고 엉덩이 힘으로만 일어섭니다. 허리가 둥글게 말리거나 아프면 숙이는 범위를 줄입니다. 쉽게: 더 약한 밴드를 쓰거나 고정한 곳에 가까이 섭니다. 어렵게: 더 멀리 서거나 일어선 자세에서 엉덩이를 2초 조입니다.
- 설명(en): Anchor the band firmly at a low point behind you (ankle to knee height). Face away from the anchor, hold the band with both hands between your legs and walk forward until it is taut. Set your feet a bit wider than shoulder-width and bend your knees slightly. Breathe in, keep your back flat and push your hips back so your hands are pulled back between your legs. Breathe out, squeeze your glutes to drive your hips forward and stand tall. It is easy to pull with the arms, so keep them straight like ropes and stand up with the hips only. If your back rounds or hurts, hinge less deep. Easier: Use a lighter band or stand closer to the anchor. Harder: Stand farther away or squeeze your glutes for 2 seconds at the top.

### band_woodchop
- 그림: 수정 — [신규] F1: 두 손이 머리 좌우로 넓게 벌어져 밴드를 막대처럼 머리 위에 걸쳐 잡음 → 두 손을 모아 고정한 쪽 어깨 위에서 잡기 ; [신규] F3: 기둥이 둥근 봉에서 네모난 나무 기둥으로 바뀌고 위치도 달라지며 밴드 끝에 손잡이와 손목 끈이 새로 생김 → F1·F2와 같은 기둥·밴드로 ; [신규] 애니 a3~a21 대부분: 팔·밴드·기둥이 겹쳐 반투명 잔상, 전체 24프레임으로 짧음 → 원화를 맞춘 뒤 다시 굽기 ; [신규] F1~F3: 배 앞쪽(복직근)이 주로 빨강이고 주동근인 옆구리(복사근)는 가장자리만 칠해짐 → 옆구리 중심으로 ; (참고) F3에서 몸통이 거의 돌지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 밴드를 머리보다 높은 곳에 단단히 고정하고 고정한 곳이 옆에 오게 섭니다. 발을 어깨너비보다 조금 넓게 벌리고 두 손을 모아 고정한 쪽 어깨 위에서 밴드를 잡습니다. 숨을 내쉬며 팔을 거의 편 채 몸통을 돌려 밴드를 반대쪽 무릎 바깥까지 대각선으로 당겨 내립니다. 숨을 들이쉬며 밴드에 끌려가지 않게 천천히 처음 자리로 돌아옵니다. 팔만 휘두르기 쉬우니 가슴과 배꼽이 손을 따라 함께 돌게 합니다. 허리가 아프면 도는 범위를 줄이고 더 약한 밴드로 바꿉니다. 한쪽을 마치면 반대쪽으로 돌아서서 같은 횟수로 합니다. 쉽게: 약한 밴드로 가슴 높이까지만 당깁니다. 어렵게: 더 멀리 서서 밴드를 팽팽하게 하거나 내려간 자세에서 1초 멈춥니다.
- 설명(en): Anchor the band firmly above head height and stand side-on to the anchor. Set your feet a bit wider than shoulder-width and hold the band with both hands together above the shoulder nearer the anchor. Breathe out and, with arms nearly straight, turn your torso to pull the band diagonally down to the outside of the opposite knee. Breathe in and return slowly to the start without letting the band yank you back. It is easy to swing only the arms, so let your chest and belly button turn with your hands. If your lower back hurts, turn less far and switch to a lighter band. After one side, face the other way and do the same number of reps. Easier: Use a light band and pull only to chest height. Harder: Stand farther away to tighten the band, or pause for 1 second at the bottom.

### band_upright_row
- 그림: 수정 — [신규] 애니 전 구간(a1~a48): 손이 배 높이까지만 올라갔다 내려와 F3(쇄골 높이까지 당긴 자세)이 한 번도 나오지 않음 → F3까지 포함해 다시 굽기 ; [신규] 애니 a9~a37: 두 손 사이 밴드가 양끝에 마개가 달린 딱딱한 막대처럼 보이고 손 간격이 원화보다 넓어짐 → 원화의 밴드 모양과 손 간격으로 ; (참고) [신규] 원화 세 장은 이어짐 ; F3에서 빨강이 어깨 옆에서 목 옆(승모근)으로 옮겨감 ; 설명·그림 불일치: 지금 설명은 양손을 모아 잡는다고 하는데 그림은 골반~어깨너비로 벌려 잡음 — 넓게 잡는 쪽이 어깨에 부담이 덜하므로 설명을 그림에 맞춰 고침
- 자극 부위·난이도 수정: 없음
- 설명(ko): 밴드 가운데를 두 발로 밟고 발을 골반 너비로 섭니다. 손등이 앞을 보게 밴드를 어깨너비로 잡고 허벅지 앞에 둡니다. 숨을 내쉬며 팔꿈치를 양옆으로 벌려 올리며 손을 몸 가까이 가슴 위쪽까지 끌어올립니다. 팔꿈치가 어깨 높이에 오면 멈춥니다. 숨을 들이쉬며 밴드에 끌려가지 않게 천천히 내립니다. 손목이 팔꿈치보다 높이 올라가기 쉬우니 팔꿈치가 손보다 먼저 올라가게 합니다. 어깨가 찝히는 느낌이 들면 손 간격을 넓히고 올리는 높이를 낮춥니다. 쉽게: 밴드를 길게 잡아 저항을 줄입니다. 어렵게: 밴드를 짧게 잡거나 위에서 1초 멈춥니다.
- 설명(en): Stand on the middle of the band with feet hip-width apart. Hold the band with a shoulder-width grip, backs of the hands facing forward, in front of your thighs. Breathe out and lead with your elbows out to the sides to pull your hands up close to your body to upper-chest height. Stop when your elbows reach shoulder height. Breathe in and lower slowly without letting the band pull you down. Wrists tend to rise above the elbows, so let the elbows go up first. If your shoulders pinch, widen your grip and pull less high. Easier: Hold the band longer for less resistance. Harder: Hold the band shorter or pause for 1 second at the top.

### band_lateral_raise
- 그림: 수정 — [신규] F2·F3: 빨강이 어깨를 넘어 위팔 전체(팔꿈치 근처까지)로 번짐 → F1처럼 어깨 옆(측면 삼각근)만 ; [신규] F2에만 손잡이가 달려 있고 F1·F3은 손잡이 없는 밴드 → 한 가지로 통일 ; [신규] 애니 a9~a20·a49~a60 무렵: 손잡이가 생겼다 사라지고 빨강 범위가 바뀜 → 원화를 맞춘 뒤 다시 굽기 ; (참고) F2만 종이 결이 거칠어 배경이 다름 ; F3 팔꿈치가 완전히 펴져 있음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 밴드 가운데를 두 발로 밟고 발을 골반 너비로 섭니다. 밴드 양 끝을 잡고 손바닥이 몸을 보게 허벅지 옆에 둡니다. 숨을 내쉬며 팔꿈치를 살짝 굽힌 채 팔을 양옆으로 벌려 어깨 높이까지 올립니다. 숨을 들이쉬며 밴드에 끌려가지 않게 천천히 내립니다. 어깨가 귀 쪽으로 으쓱 올라가기 쉬우니 어깨를 내리고 팔꿈치가 손을 이끌게 합니다. 몸을 흔들어 반동을 쓰게 되면 밴드를 길게 잡아 저항을 줄입니다. 어깨가 아프면 올리는 높이를 낮춥니다. 쉽게: 한 팔씩 번갈아 하거나 밴드를 길게 잡습니다. 어렵게: 밴드를 짧게 잡거나 위에서 2초 멈춥니다.
- 설명(en): Stand on the middle of the band with feet hip-width apart. Hold the ends with palms facing your body, hands beside your thighs. Breathe out and, with elbows slightly bent, raise your arms out to the sides up to shoulder height. Breathe in and lower slowly without letting the band pull you down. Shoulders tend to shrug toward the ears, so keep them down and let the elbows lead the hands. If you start rocking your body for momentum, hold the band longer to reduce the resistance. If your shoulders hurt, raise less high. Easier: Raise one arm at a time or hold the band longer. Harder: Hold the band shorter or pause for 2 seconds at the top.

### band_deadlift
- 그림: 통과 — (참고) [신규] F1만 종이 결이 거칠어 배경이 다름 ; 종아리까지 빨강이 칠해져 목록(햄스트링·엉덩이·허리)보다 넓음 ; 애니 잔상은 보이지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 밴드 가운데를 두 발로 밟고 발을 골반 너비로 섭니다. 엉덩이를 뒤로 빼며 상체를 숙여 밴드 양쪽을 발 가까이에서 짧게 잡습니다. 등을 곧게 펴고 무릎은 살짝만 굽힙니다. 숨을 내쉬며 발바닥으로 바닥을 밀고 엉덩이를 앞으로 밀어 똑바로 섭니다. 숨을 들이쉬며 엉덩이를 뒤로 빼고 손이 다리를 따라 내려가게 숙입니다. 등이 둥글게 말리기 쉬우니 가슴을 펴고 손을 다리 가까이 둡니다. 허리가 아프면 숙이는 범위를 줄입니다. 쉽게: 밴드를 길게 잡아 저항을 줄입니다. 어렵게: 더 짧게 잡거나 두꺼운 밴드로 바꿉니다.
- 설명(en): Stand on the middle of the band with feet hip-width apart. Push your hips back, lean forward and grip both sides of the band short, close to your feet. Flatten your back and keep only a slight bend in the knees. Breathe out, push the floor away and drive your hips forward to stand tall. Breathe in, push your hips back and let your hands travel down along your legs as you hinge. The back tends to round, so lift your chest and keep your hands close to your legs. If your lower back hurts, hinge less deep. Easier: Hold the band longer for less resistance. Harder: Hold it shorter or switch to a thicker band.

### kb_swing
- 그림: 수정 — [신규] F1: 케틀벨이 허벅지 앞에 늘어져 있고 상체가 조금만 숙여져, 케틀벨을 다리 사이 뒤로 보내는 구간이 세 장 어디에도 없음 → F1을 엉덩이를 뒤로 빼고 아래팔이 허벅지 안쪽에 닿으며 케틀벨이 엉덩이 뒤로 간 자세로 ; [신규] 애니 a9·a26·a43·a60 무렵: 숙일 때 케틀벨이 정강이 앞 아래로 내려가 앉았다 들어 올리는 것처럼 보임 → F1을 고친 뒤 다시 굽기 ; [신규] F2·F3: 허벅지 빨강이 앞쪽(대퇴사두)에 칠해지고 뒤쪽(햄스트링)은 회색 → 허벅지 뒤쪽으로 ; (참고) 세 장 모두 종이 결이 거침
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비보다 조금 넓게 벌리고 두 손으로 케틀벨 손잡이를 잡습니다. 숨을 들이쉬며 무릎을 살짝 굽히고 엉덩이를 뒤로 빼 케틀벨을 다리 사이 뒤로 보냅니다. 숨을 짧게 내쉬며 엉덩이를 앞으로 힘차게 펴서 케틀벨을 가슴 높이까지 띄웁니다. 다 섰을 때는 엉덩이(대둔근)와 배에 힘을 주어 몸을 일직선으로 세웁니다. 케틀벨이 내려오면 아래팔이 허벅지 안쪽에 닿을 때까지 기다렸다가 다시 엉덩이를 뒤로 뺍니다. 팔로 들어 올리거나 스쿼트처럼 깊이 앉기 쉬우니 팔은 줄처럼 두고 엉덩이를 뒤로 빼는 움직임으로 합니다. 등이 둥글게 말리거나 허리가 아프면 멈추고 무게를 낮춥니다. 쉽게: 케틀벨을 들고 엉덩이를 뒤로 뺐다 펴는 데드리프트부터 익힙니다. 어렵게: 무게를 올리거나 한 손 스윙으로 바꿉니다.
- 설명(en): Stand with feet a bit wider than shoulder-width and hold the kettlebell handle with both hands. Breathe in, bend your knees slightly and push your hips back to hike the bell back between your legs. Breathe out sharply and snap your hips forward to float the bell up to chest height. At the top, tighten your glutes and abs so your body stands in a straight line. As the bell falls, wait until your forearms touch your inner thighs, then push your hips back again. It is easy to lift with the arms or to squat down, so keep the arms loose like ropes and move by pushing the hips back. If your back rounds or your lower back hurts, stop and use a lighter bell. Easier: First learn the kettlebell deadlift, pushing the hips back and standing up. Harder: Go heavier or switch to one-hand swings.

### kb_goblet_squat
- 그림: 통과 — (참고) [신규] F1·F2는 종이 결이 거칠고 F3만 매끈해 배경이 다름 ; 빨간 수직선이 F3에서 짧아짐 ; 애니 잔상은 보이지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비보다 조금 넓게 벌리고 발끝을 살짝 바깥으로 둡니다. 케틀벨을 거꾸로 세워 손잡이 양옆을 두 손으로 잡고 가슴 앞에 붙입니다. 숨을 들이쉬며 상체를 세운 채 엉덩이를 뒤로 빼고 허벅지가 바닥과 나란해질 때까지 앉습니다. 내려간 자세에서 팔꿈치가 무릎 안쪽에 오게 합니다. 숨을 내쉬며 발바닥 전체로 바닥을 밀어 일어섭니다. 발뒤꿈치가 뜨거나 무릎이 안쪽으로 모이기 쉬우니 뒤꿈치를 바닥에 붙이고 무릎을 발끝과 같은 방향으로 벌립니다. 허리가 둥글게 말리거나 무릎이 아프면 그 깊이에서 멈춥니다. 쉽게: 뒤에 의자를 두고 엉덩이가 닿으면 일어납니다. 어렵게: 내려간 자세에서 2초 멈추거나 무게를 올립니다.
- 설명(en): Stand with feet a bit wider than shoulder-width, toes turned slightly out. Turn the kettlebell upside down, hold the sides of the handle with both hands and keep it against your chest. Breathe in, keep your torso upright, sit your hips back and squat until your thighs are parallel to the floor. At the bottom, let your elbows come inside your knees. Breathe out and push the floor away with your whole foot to stand. Heels tend to lift and knees to cave in, so keep your heels down and press your knees out in line with your toes. If your lower back rounds or your knees hurt, stop at that depth. Easier: Put a chair behind you and stand up when your hips touch it. Harder: Pause for 2 seconds at the bottom or use a heavier bell.

### kb_deadlift
- 그림: 수정 — [신규] F1·F2: 팔 전체와 종아리까지 빨갛고 F3에서는 회색이라 장마다 색이 달라짐(팔·종아리는 자극 부위가 아님) → 세 장 모두 허벅지 뒤·엉덩이·허리만 빨강으로 통일 ; [신규] F1·F2: 케틀벨이 발 가운데가 아니라 발끝 선 앞쪽에 놓여 있음 → 케틀벨을 두 복숭아뼈 사이로 옮겨 그리기 ; (참고) 무릎이 거의 펴져 있어 엉덩이를 조금 더 낮추면 케틀벨 데드리프트로 더 잘 읽힘 ; 설명·그림 불일치: 설명은 케틀벨을 "발 사이"에 두는데 그림은 발끝 앞 — 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 케틀벨을 두 발 사이 바닥에 두고 발을 어깨너비보다 조금 넓게 벌립니다. 엉덩이를 뒤로 빼며 상체를 숙여 두 손으로 손잡이를 잡습니다. 숨을 내쉬며 등을 편 채 엉덩이를 앞으로 밀어 똑바로 일어섭니다. 숨을 들이쉬며 엉덩이를 다시 뒤로 빼서 같은 길로 내려놓습니다. 등이 둥글게 말리기 쉬우니 가슴을 펴고 케틀벨을 몸 가까이 둡니다. 다 일어섰을 때 허리를 뒤로 젖히지 않습니다. 허리가 아프면 멈추고 무게를 줄입니다. 쉽게: 케틀벨을 낮은 받침 위에 올려 숙이는 깊이를 줄입니다. 어렵게: 더 무거운 케틀벨을 쓰거나 3초에 걸쳐 천천히 내립니다.
- 설명(en): Set the kettlebell on the floor between your feet, feet a little wider than shoulder-width. Push your hips back and bend down to grip the handle with both hands. Breathe out and stand tall by driving your hips forward with a flat back. Breathe in, push your hips back again and lower the bell along the same path. The back tends to round, so lift your chest and keep the bell close to your body. Do not lean back at the top. If your lower back hurts, stop and use a lighter bell. Easier: Put the bell on a low block so you bend less. Harder: Use a heavier bell or take 3 seconds to lower it.

### kb_press
- 그림: 수정 — [신규] F1~F3: 허리에 올린 쉬는 팔의 어깨·위팔이 케틀벨을 든 팔보다 더 넓게 빨강으로 칠해짐 → 케틀벨을 든 쪽 어깨·삼두(와 배)만 빨강, 쉬는 팔은 회색 ; [신규] F3: 발 간격이 좁아지고 몸이 옆으로 돌아가 있어 애니메이션(a34~a49)에서 다리가 튐 → F1·F2와 같은 발 위치·몸 각도로 다시 그리기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비로 벌리고 서서 한 손으로 케틀벨을 어깨 앞에 들고 반대 손은 허리에 둡니다. 손목을 곧게 세우고 케틀벨 몸통을 팔뚝 바깥쪽에 얹습니다. 숨을 내쉬며 팔꿈치가 다 펴질 때까지 머리 위로 밀어 올립니다. 숨을 들이쉬며 같은 길로 어깨 앞까지 천천히 내립니다. 허리가 뒤로 젖혀지기 쉬우니 배와 엉덩이에 힘을 주어 갈비뼈를 내립니다. 어깨가 아프면 올리는 높이를 줄이거나 멈춥니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 쉽게: 더 가벼운 케틀벨을 쓰거나 의자에 앉아서 합니다. 어렵게: 위에서 2초 멈추고 3초에 걸쳐 내립니다.
- 설명(en): Stand with feet shoulder-width apart, hold the kettlebell at one shoulder and rest the other hand on your hip. Keep the wrist straight with the bell resting on the outside of your forearm. Breathe out and press overhead until the elbow is fully straight. Breathe in and lower slowly along the same path to the shoulder. The lower back tends to arch, so tighten your abs and glutes to keep the ribs down. If your shoulder hurts, press less high or stop. Finish one side, then do the same number of reps on the other. Easier: Use a lighter bell or press while seated on a chair. Harder: Pause 2 seconds at the top and take 3 seconds to lower.

### kb_row
- 그림: 수정 — [신규] F3: 벤치를 짚은 팔의 위팔이 빨갛게 바뀌고 당기는 쪽 어깨는 희고 크게 부풀어 두 팔이 한 어깨에서 나온 것처럼 보임(애니 a29~a40에도 그대로) → F1·F2처럼 당기는 쪽 등·뒤쪽 어깨만 빨강, 짚은 팔은 회색으로 F3 다시 그리기 ; (참고) 두 무릎이 완전히 펴져 있어 살짝 굽혀 그리면 허리 부담이 덜해 보임 ; 설명·그림 불일치: 지금 설명은 한 손과 무릎을 벤치에 올리는데 그림은 손만 짚고 두 발이 바닥에 있음 — 둘 다 쓰는 방식이므로 그림은 두고 설명을 그림에 맞춰 고침
- 자극 부위·난이도 수정: 없음
- 설명(ko): 한 손으로 벤치를 짚고 두 발은 바닥에 어깨너비로 두어 무릎을 살짝 굽힙니다. 등을 곧게 펴고 상체를 바닥과 거의 나란하게 숙인 뒤 반대 손으로 케틀벨을 잡아 팔을 늘어뜨립니다. 숨을 내쉬며 팔꿈치를 몸 옆에 붙여 뒤로 끌고 케틀벨을 갈비뼈 옆까지 당깁니다. 숨을 들이쉬며 팔이 다 펴질 때까지 천천히 내립니다. 몸통을 비틀어 올리기 쉬우니 양쪽 어깨를 바닥과 나란하게 둡니다. 허리가 둥글게 말리면 멈추고 무게를 줄입니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 쉽게: 가벼운 케틀벨을 쓰고 짚은 손과 같은 쪽 무릎도 벤치에 올려 몸을 받칩니다. 어렵게: 위에서 2초 멈추고 3초에 걸쳐 내립니다.
- 설명(en): Put one hand on a bench and keep both feet on the floor shoulder-width apart with knees slightly bent. Flatten your back, lean your torso almost parallel to the floor and let the kettlebell hang from the other hand. Breathe out and pull the bell to the side of your ribs, driving the elbow back close to your body. Breathe in and lower slowly until the arm is straight. The torso tends to twist, so keep both shoulders level with the floor. If your lower back rounds, stop and use a lighter bell. Finish one side, then do the same number of reps on the other. Easier: Use a lighter bell and put the same-side knee on the bench for support. Harder: Pause 2 seconds at the top and take 3 seconds to lower.

### cossack_squat
- 그림: 수정 — [신규] 애니 a2~a6·a8~a12: 선 몸과 앉은 몸이 반투명하게 겹쳐 머리가 둘로 보이고 길게 늘어난 잔상이 남음 → 원화(F1·F2)는 통과, 중간 원화를 1장 넣거나 애니메이션을 다시 굽기
- 자극 부위·난이도 수정: 자극 부위: 허벅지 앞, 엉덩이, 허벅지 안쪽 / 난이도: 3 (그대로) — 깊이 앉았다 일어서는 힘은 굽힌 다리의 허벅지 앞과 엉덩이가 주로 내고 허벅지 안쪽은 늘어나며 돕는 쪽임 [추정]
- 설명(ko): 발을 어깨너비의 두 배쯤 넓게 벌리고 서서 두 손을 가슴 앞에서 맞잡습니다. 숨을 들이쉬며 몸무게를 한쪽으로 옮겨 그쪽 발뒤꿈치 위로 깊이 앉습니다. 반대쪽 다리는 곧게 펴고 발끝을 위로 세웁니다. 숨을 내쉬며 굽힌 다리로 바닥을 밀어 가운데로 일어선 뒤 반대쪽으로 앉습니다. 굽힌 쪽 뒤꿈치가 뜨기 쉬우니 뒤꿈치를 바닥에 붙일 수 있는 깊이까지만 내려갑니다. 굽힌 무릎은 발끝과 같은 방향을 향하게 합니다. 무릎이나 사타구니가 아프면 깊이를 줄입니다. 쉽게: 의자나 문틀을 잡고 허벅지가 바닥과 나란해지는 높이까지만 앉습니다. 어렵게: 덤벨을 가슴 앞에 들거나 다 일어서지 않고 낮은 자세로 좌우를 옮깁니다.
- 설명(en): Stand with feet about twice shoulder-width apart and clasp your hands in front of your chest. Breathe in, shift your weight to one side and sit deep over that heel. Keep the other leg straight with the toes pointing up. Breathe out, push the floor with the bent leg to return to the middle, then sit to the other side. The heel of the bent leg tends to lift, so go only as deep as you can keep it down. Point the bent knee the same way as your toes. If your knee or groin hurts, go less deep. Easier: Hold a chair or door frame and sit only until your thigh is parallel to the floor. Harder: Hold a dumbbell at your chest or shift side to side while staying low.

### plank_updown
- 그림: 수정 — [신규] F1→F2: 한 손만 짚은 중간 장면이 없어 두 팔을 한꺼번에 펴는 것처럼 보임 → 한 손은 바닥을 짚고 다른 팔은 팔꿈치로 받친 원화를 사이에 추가 ; [신규] 애니 a3~a5·a9~a11: 굽힌 팔과 편 팔이 반투명하게 겹쳐 보이는 잔상 → 중간 원화를 넣은 뒤 다시 굽기 ; (참고) 이 종목만 신발 없이 맨발로 그려짐
- 자극 부위·난이도 수정: 없음
- 설명(ko): 팔꿈치를 어깨 아래에 두고 엎드려 팔뚝과 발끝으로 몸을 받칩니다. 머리부터 발뒤꿈치까지 한 줄이 되게 배와 엉덩이에 힘을 줍니다. 한 손씩 차례로 팔꿈치가 있던 자리를 짚고 팔을 펴 올라갑니다. 다시 한 팔씩 팔꿈치를 내려 처음 자세로 돌아옵니다. 올라갈 때 숨을 내쉬고 내려올 때 들이쉽니다. 골반이 좌우로 흔들리기 쉬우니 발을 조금 넓게 벌리고 천천히 합니다. 허리가 처지거나 손목·어깨가 아프면 멈춥니다. 쉽게: 무릎을 바닥에 대고 합니다. 어렵게: 발을 모으고 하거나 횟수마다 먼저 짚는 손을 바꿉니다.
- 설명(en): Start face down on your forearms and toes with elbows under your shoulders. Tighten your abs and glutes so your body is one line from head to heels. Place one hand, then the other, where your elbows were and press up to straight arms. Lower back down one forearm at a time to the start. Breathe out as you press up and breathe in as you lower. The hips tend to rock side to side, so set your feet a little wider and move slowly. If your lower back sags or your wrists or shoulders hurt, stop. Easier: Do it with your knees on the floor. Harder: Keep your feet together or switch the leading hand every rep.

### toe_touch_crunch
- 그림: 수정 — [신규] 애니 a2~a6·a8~a12: 누운 몸과 올라온 몸이 반투명하게 겹쳐 머리와 팔이 둘로 보이는 잔상 → 원화(F1·F2)는 통과, 애니메이션만 다시 굽기 ; (참고) 기구가 매트인데 매트가 그려져 있지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 누워 두 다리를 모아 천장 쪽으로 곧게 올립니다. 두 팔도 천장 쪽으로 뻗습니다. 숨을 내쉬며 어깨와 등 위쪽을 바닥에서 떼고 손끝을 발끝 쪽으로 뻗습니다. 숨을 들이쉬며 어깨가 바닥에 닿을 때까지 천천히 내려옵니다. 목을 앞으로 당겨 올라오기 쉬우니 턱과 가슴 사이에 주먹 하나 간격을 두고 배 힘으로 올라옵니다. 다리가 앞뒤로 흔들리지 않게 엉덩이 위에 세워 둡니다. 목이나 허리가 아프면 멈춥니다. 쉽게: 무릎을 살짝 굽히고 손끝을 정강이 쪽으로 뻗습니다. 어렵게: 위에서 2초 멈추거나 가벼운 덤벨을 두 손으로 들고 합니다.
- 설명(en): Lie on a mat and raise both legs together straight toward the ceiling. Reach both arms toward the ceiling too. Breathe out, lift your shoulders and upper back off the floor and reach your fingertips toward your toes. Breathe in and lower slowly until your shoulders touch the floor. People tend to pull the neck forward, so keep a fist of space between chin and chest and rise with your abs. Keep your legs stacked over your hips so they do not swing. If your neck or lower back hurts, stop. Easier: Bend your knees slightly and reach toward your shins. Harder: Pause 2 seconds at the top or hold a light dumbbell in both hands.

### prone_y_raise
- 그림: 수정 — [신규] F1·F2: 빨강이 반바지 바로 위 허리(기립근 자리)에 칠해져 승모근 아래쪽으로 읽히지 않음 → 날개뼈 사이에서 등 가운데까지로 옮겨 칠하기 ; [신규] F2: 팔이 바닥에서 지나치게 높이 들려 허리를 꺾어야 나오는 범위로 보임 → 팔을 귀 높이쯤까지만 든 모습으로 고치기 ; (참고) 옆에서 본 구도라 두 팔의 Y자 벌림이 보이지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 매트에 엎드려 이마를 바닥 가까이 두고 다리를 곧게 폅니다. 두 팔을 머리 위 비스듬히 뻗어 Y자를 만들고 엄지를 위로 세웁니다. 숨을 내쉬며 날개뼈(견갑골)를 엉덩이 쪽으로 끌어내리듯 모아 두 팔을 바닥에서 들어 올립니다. 위에서 1초 멈춘 뒤 숨을 들이쉬며 천천히 내립니다. 허리를 꺾어 가슴을 높이 들기 쉬우니 가슴은 바닥 가까이 두고 팔만 조금 듭니다. 어깨가 귀 쪽으로 으쓱 올라가지 않게 합니다. 어깨나 목이 아프면 드는 범위를 줄입니다. 쉽게: 한 팔씩 번갈아 들거나 팔꿈치를 굽혀 W자로 듭니다. 어렵게: 양손에 물병이나 아주 가벼운 덤벨을 들고 위에서 3초 멈춥니다.
- 설명(en): Lie face down on a mat with your forehead near the floor and legs straight. Reach both arms overhead at an angle to make a Y, thumbs up. Breathe out, draw your shoulder blades down toward your hips and lift both arms off the floor. Pause 1 second at the top, then breathe in and lower slowly. People tend to arch the lower back to lift the chest, so keep the chest near the floor and lift only the arms a little. Do not shrug your shoulders toward your ears. If your shoulders or neck hurt, lift less high. Easier: Lift one arm at a time or bend the elbows into a W. Harder: Hold water bottles or very light dumbbells and pause 3 seconds at the top.

### single_leg_calf_raise
- 그림: 수정 — [신규] F2: 선 다리 정강이 앞쪽에 따로 떨어진 빨간 조각이 그려짐 → 조각을 지우고 종아리 뒤쪽만 빨강 ; [신규] F1·F2: 뒤로 들어 쉬는 다리의 종아리도 똑같이 빨강 → 선 다리 종아리만 빨강, 든 다리는 회색 ; (참고) 벽이 가는 세로선 하나라 벽으로 읽히기 어렵고, 애니 a3~a5에서 신발이 살짝 겹쳐 보임
- 자극 부위·난이도 수정: 없음
- 설명(ko): 두 손으로 벽을 짚고 한 발로 서서 반대쪽 다리는 무릎을 굽혀 뒤로 듭니다. 선 다리의 무릎을 편 채 숨을 내쉬며 뒤꿈치를 최대한 높이 듭니다. 위에서 1초 멈춘 뒤 숨을 들이쉬며 뒤꿈치를 천천히 내립니다. 반동으로 튕기기 쉬우니 올라갈 때와 내려올 때 속도를 같게 합니다. 발목이 바깥으로 꺾이지 않게 엄지발가락 쪽으로 바닥을 누릅니다. 발목이나 발뒤꿈치 위 힘줄(아킬레스건)이 아프면 멈춥니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 쉽게: 두 발로 함께 올라갑니다. 어렵게: 계단 끝에 앞꿈치만 걸치고 뒤꿈치를 계단 아래까지 내렸다가 올라갑니다.
- 설명(en): Put both hands on a wall, stand on one foot and bend the other knee to lift that foot behind you. Keep the standing knee straight, breathe out and raise your heel as high as you can. Pause 1 second at the top, then breathe in and lower the heel slowly. People tend to bounce, so move up and down at the same speed. Press through the big-toe side so the ankle does not roll outward. If your ankle or the tendon above your heel (Achilles tendon) hurts, stop. Finish one side, then do the same number of reps on the other. Easier: Rise on both feet together. Harder: Stand with only the ball of your foot on a step and lower the heel below the step before rising.

### toes_to_bar
- 그림: 수정 — [신규] 애니 a3~a6·a8~a11: 다리가 휘둘러 올라가지 않고 편 다리와 접어 올린 다리가 겹친 채 흐려지는 잔상 → 원화(F1·F2)는 통과, 다리가 골반 높이인 중간 원화를 넣어 다시 굽기 ; (참고) F1·F2 손 위 철봉에 짧은 빨간 선 토막이 남아 있음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 철봉을 어깨너비보다 조금 넓게 손등이 보이게 잡고 매달립니다. 어깨를 귀에서 멀리 끌어내리고 배에 힘을 줍니다. 숨을 내쉬며 다리를 곧게 편 채 들어 올려 발끝을 두 손 사이의 봉에 댑니다. 숨을 들이쉬며 다리를 천천히 내려 매달린 자세로 돌아옵니다. 몸을 앞뒤로 흔들어 반동으로 올리기 쉬우니 내려온 뒤 흔들림을 멈추고 다음 횟수를 합니다. 어깨 힘을 풀고 축 늘어져 매달리지 않습니다. 어깨나 허리가 아프거나 손이 미끄러지면 바로 내려옵니다. 쉽게: 무릎을 굽혀 가슴까지 올리거나 편 다리를 골반 높이까지만 올립니다. 어렵게: 5초에 걸쳐 다리를 내립니다.
- 설명(en): Hang from the bar with an overhand grip a little wider than shoulder-width. Pull your shoulders down away from your ears and tighten your abs. Breathe out and lift straight legs until your toes touch the bar between your hands. Breathe in and lower your legs slowly back to the hang. People tend to swing for momentum, so stop the swing at the bottom before the next rep. Do not hang loose with relaxed shoulders. If your shoulders or lower back hurt or your grip slips, come down right away. Easier: Bring bent knees to your chest or lift straight legs only to hip height. Harder: Take 5 seconds to lower your legs.

### band_good_morning
- 그림: 수정 — [신규] 애니 a2~a6·a8~a12: 선 자세와 숙인 자세가 반투명하게 겹쳐 머리와 밴드가 둘로 보이는 잔상 → 원화(F1·F2)는 통과, 중간 원화를 1장 넣거나 애니메이션을 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비로 벌려 밴드를 밟고 밴드의 반대쪽을 목 뒤 어깨 위에 걸칩니다. 두 손으로 어깨 앞의 밴드를 잡아 목이 눌리지 않게 합니다. 숨을 들이쉬며 무릎을 살짝 굽힌 채 엉덩이를 뒤로 빼고 상체가 바닥과 거의 나란해질 때까지 숙입니다. 숨을 내쉬며 엉덩이(대둔근)에 힘을 주어 엉덩이를 앞으로 밀고 일어섭니다. 등이 둥글게 말리기 쉬우니 가슴을 펴고 시선은 한 걸음 앞 바닥에 둡니다. 무릎을 많이 굽혀 스쿼트처럼 앉지 않습니다. 허리가 아프거나 허벅지 뒤가 심하게 당기면 숙이는 깊이를 줄입니다. 쉽게: 밴드 없이 두 손을 가슴에 모으고 같은 동작을 합니다. 어렵게: 더 두꺼운 밴드를 쓰거나 3초에 걸쳐 숙입니다.
- 설명(en): Stand on the band with feet shoulder-width apart and loop the other end behind your neck across your shoulders. Hold the band in front of your shoulders with both hands so it does not press on your neck. Breathe in, keep your knees slightly bent, push your hips back and lean forward until your torso is almost parallel to the floor. Breathe out, squeeze your glutes and drive your hips forward to stand. The back tends to round, so lift your chest and look at the floor one step ahead. Do not bend the knees so much that it turns into a squat. If your lower back hurts or your hamstrings pull hard, lean less far. Easier: Do the same move without a band, hands at your chest. Harder: Use a thicker band or take 3 seconds to lean forward.

### band_straight_arm_pulldown
- 그림: 수정 — [신규] F1·F2: 빨강이 한쪽 옆구리의 작은 조각뿐이라 광배근이 아니라 옆구리 근육으로 읽힘 → 양쪽 겨드랑이 아래 등 옆면(광배근)을 빨강으로 칠하거나 등이 보이는 각도로 다시 그리기 ; [신규] 애니 a2~a6·a8~a12: 올린 팔·밴드와 내린 팔·밴드가 반투명하게 겹쳐 보이는 잔상 → 원화를 고친 뒤 다시 굽기 ; (참고) 주먹 아래로 밴드 고리가 늘어져 있고, 팔을 비스듬히 앞이 아니라 머리 바로 위로 뻗고 시작함
- 자극 부위·난이도 수정: 없음
- 설명(ko): 밴드를 문 위나 철봉처럼 머리보다 높은 곳에 단단히 겁니다. 한 걸음 물러서서 발을 어깨너비로 벌리고 두 손으로 밴드 양 끝을 잡아 팔을 위로 뻗습니다. 숨을 내쉬며 팔을 편 채 큰 원을 그리듯 손을 허벅지 옆까지 당겨 내립니다. 숨을 들이쉬며 같은 길로 천천히 팔을 올립니다. 팔꿈치를 굽혀 당기기 쉬우니 팔꿈치 각도를 처음부터 끝까지 그대로 둡니다. 허리가 젖혀지지 않게 배에 힘을 주고 갈비뼈를 내립니다. 어깨가 아프면 팔을 올리는 높이를 줄입니다. 쉽게: 얇은 밴드를 쓰거나 밴드를 건 곳에 더 가까이 섭니다. 어렵게: 뒤로 더 물러서거나 허벅지 옆에서 2초 멈춥니다.
- 설명(en): Anchor the band firmly above head height, such as over a door or on a pull-up bar. Step back one pace, stand with feet shoulder-width apart and hold the band ends with arms reaching up. Breathe out and sweep straight arms down in a wide arc until your hands are beside your thighs. Breathe in and raise your arms slowly along the same path. People tend to bend the elbows to pull, so keep the elbow angle the same from start to finish. Tighten your abs and keep your ribs down so your lower back does not arch. If your shoulders hurt, raise your arms less high. Easier: Use a thinner band or stand closer to the anchor. Harder: Step farther back or pause 2 seconds beside your thighs.

### band_front_raise
- 그림: 수정 — [신규] 애니 a3~a6·a8~a11: 내린 팔과 든 팔이 반투명하게 겹쳐 팔이 넷으로 보이는 잔상 → 원화(F1·F2)는 통과, 애니메이션만 다시 굽기 ; (참고) 정면 구도라 F2에서 팔을 앞으로 든 것이 주먹을 어깨 옆에 올린 것처럼 보일 수 있고, 빨강이 다른 종목보다 진함
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌려 밴드 가운데를 밟고 섭니다. 양손에 밴드 끝을 하나씩 잡고 손등이 앞을 보게 허벅지 옆에 둡니다. 숨을 내쉬며 팔을 편 채 두 손을 어깨 높이까지 앞으로 들어 올립니다. 숨을 들이쉬며 밴드에 끌려가지 않게 천천히 내립니다. 몸을 뒤로 젖혀 반동을 쓰기 쉬우니 배에 힘을 주고 상체를 세워 둡니다. 어깨가 귀 쪽으로 으쓱 올라가지 않게 합니다. 어깨가 아프면 올리는 높이를 줄입니다. 쉽게: 얇은 밴드를 쓰거나 한 팔씩 번갈아 듭니다. 어렵게: 밴드를 짧게 잡거나 어깨 높이에서 2초 멈춥니다.
- 설명(en): Stand on the middle of the band with feet hip-width apart. Hold one end in each hand beside your thighs, knuckles facing forward. Breathe out and raise both straight arms forward to shoulder height. Breathe in and lower slowly without letting the band pull you down. People tend to lean back for momentum, so tighten your abs and stay upright. Do not shrug your shoulders toward your ears. If your shoulders hurt, raise less high. Easier: Use a thinner band or raise one arm at a time. Harder: Grip the band shorter or pause 2 seconds at shoulder height.

### db_side_bend
- 그림: 수정 — [신규] F2: F1에서 머리 뒤에 대고 있던 손이 머리 위로 길게 뻗은 팔로 바뀜 → F1처럼 손을 머리 뒤에 둔 채 상체만 옆으로 기울인 모습으로 다시 그리기 ; [신규] 애니 a2~a6·a8~a12: 선 몸과 기운 몸이 겹쳐 머리와 덤벨이 둘로 보이는 잔상 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비로 벌리고 서서 한 손에 덤벨을 들어 허벅지 옆에 둡니다. 반대 손은 머리 뒤에 가볍게 댑니다. 숨을 들이쉬며 덤벨 쪽으로 상체를 옆으로 기울여 덤벨을 무릎 옆 쪽으로 내립니다. 숨을 내쉬며 반대쪽 옆구리(복사근) 힘으로 상체를 똑바로 세웁니다. 상체가 앞으로 숙여지거나 골반이 옆으로 밀리기 쉬우니 벽에 등을 댄 것처럼 옆으로만 움직입니다. 허리가 아프면 기울이는 범위를 줄입니다. 한쪽을 마치면 덤벨을 바꿔 들고 반대쪽도 같은 횟수로 합니다. 쉽게: 덤벨 없이 손을 허벅지 옆에 대고 합니다. 어렵게: 더 무거운 덤벨을 쓰거나 3초에 걸쳐 기울입니다.
- 설명(en): Stand with feet shoulder-width apart and hold one dumbbell beside your thigh. Rest the other hand lightly behind your head. Breathe in and bend sideways toward the dumbbell so it slides down toward the side of your knee. Breathe out and pull your torso upright with the obliques on the opposite side. The torso tends to lean forward or the hips shift sideways, so move only sideways as if your back were against a wall. If your lower back hurts, bend less far. Finish one side, then switch hands and do the same number of reps on the other. Easier: Do it without a dumbbell, hand on your thigh. Harder: Use a heavier dumbbell or take 3 seconds to bend down.

### db_skull_crusher
- 그림: 수정 — [신규] F2: 덤벨이 세로로 돌아가 아래쪽 끝이 이마(모자챙)에 닿아 있음 → F1과 같은 방향으로 잡은 채 머리 옆으로 내려 얼굴과 간격을 둔 모습으로 다시 그리기 ; [신규] F1·F2: 팔과 덤벨이 하나만 보임 → 뒤쪽 팔과 덤벨을 조금 어긋나게 그려 양손임을 보이기 ; 설명·그림 불일치: 설명(en은 dumbbells)은 덤벨 두 개를 이마 옆으로 내리는데 그림은 덤벨 하나가 이마에 닿음 — 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바닥이나 벤치에 누워 무릎을 세우고 발바닥을 바닥에 붙입니다. 양손에 덤벨을 들고 손바닥이 마주 보게 하여 어깨 위로 팔을 곧게 폅니다. 숨을 들이쉬며 위팔은 세운 채 팔꿈치만 굽혀 덤벨을 이마 양옆까지 천천히 내립니다. 숨을 내쉬며 팔꿈치를 펴서 처음 자세로 올립니다. 팔꿈치가 바깥으로 벌어지기 쉬우니 팔꿈치를 어깨너비로 모읍니다. 덤벨이 얼굴에 닿지 않게 머리 옆으로 내립니다. 팔꿈치가 아프면 내리는 깊이나 무게를 줄입니다. 쉽게: 덤벨 하나를 두 손으로 잡고 합니다. 어렵게: 3초에 걸쳐 내리거나 위팔을 머리 쪽으로 조금 기울인 채 합니다.
- 설명(en): Lie on the floor or a bench with knees bent and feet flat. Hold a dumbbell in each hand, palms facing each other, arms straight above your shoulders. Breathe in, keep your upper arms upright and bend only the elbows to lower the dumbbells slowly to either side of your forehead. Breathe out and straighten your elbows back to the start. The elbows tend to flare out, so keep them shoulder-width apart. Lower the dumbbells beside your head so they never touch your face. If your elbows hurt, lower less far or use lighter dumbbells. Easier: Hold one dumbbell with both hands. Harder: Take 3 seconds to lower or keep your upper arms tilted slightly toward your head.

### db_concentration_curl
- 그림: 수정 — [신규] 애니 a2~a6·a8~a12: 내린 덤벨과 올린 덤벨이 함께 보이고 팔뚝이 둘로 겹치는 잔상 → 원화(F1·F2)는 통과, 애니메이션만 다시 굽기 ; (참고) 벤치가 다리 없이 판만 그려져 오른쪽으로 흐려짐
- 자극 부위·난이도 수정: 없음
- 설명(ko): 벤치 끝에 앉아 다리를 넓게 벌리고 상체를 조금 숙입니다. 한 손에 덤벨을 들고 그 팔꿈치를 같은 쪽 허벅지 안쪽에 대며 반대 손은 무릎에 올립니다. 숨을 내쉬며 팔꿈치를 굽혀 덤벨을 어깨 쪽으로 감아 올립니다. 숨을 들이쉬며 팔이 거의 펴질 때까지 천천히 내립니다. 팔꿈치가 허벅지에서 떨어지기 쉬우니 몸통은 그대로 두고 팔뚝만 움직입니다. 손목이나 팔꿈치가 아프면 무게를 줄입니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 쉽게: 더 가벼운 덤벨을 쓰거나 반대 손으로 살짝 받쳐 올립니다. 어렵게: 위에서 2초 조이고 3초에 걸쳐 내립니다.
- 설명(en): Sit on the end of a bench with legs wide and lean forward slightly. Hold a dumbbell in one hand, brace that elbow against the inside of the same-side thigh and rest the other hand on your knee. Breathe out and bend the elbow to curl the dumbbell toward your shoulder. Breathe in and lower slowly until the arm is almost straight. The elbow tends to lift off the thigh, so keep your torso still and move only the forearm. If your wrist or elbow hurts, use a lighter dumbbell. Finish one side, then do the same number of reps on the other. Easier: Use a lighter dumbbell or help a little with the other hand. Harder: Squeeze 2 seconds at the top and take 3 seconds to lower.

### db_bulgarian_split_squat
- 그림: 수정 — [신규] F1: 몸을 지나는 빨간 수직선이 F1에만 있고 F2에는 없음 → 두 장 모두 같은 자리에 넣거나 둘 다 빼기 ; [신규] 애니 a3~a6·a8~a11: 선 몸과 내려간 몸이 겹쳐 머리가 둘로 보이는 잔상 → 중간 원화를 1장 넣어 다시 굽기 ; (참고) 자극 부위 둘째인 엉덩이는 회색이고 벤치에 올린 뒷다리 허벅지가 빨강으로 칠해짐
- 자극 부위·난이도 수정: 없음
- 설명(ko): 양손에 덤벨을 들고 벤치를 등진 채 큰 걸음 하나 앞에 섭니다. 한 발을 뒤로 뻗어 발끝이나 발등을 벤치에 올립니다. 숨을 들이쉬며 앞다리 무릎을 굽혀 앞 허벅지가 바닥과 나란해질 때까지 곧게 내려갑니다. 숨을 내쉬며 앞발바닥 전체로 바닥을 밀어 일어섭니다. 앞무릎이 안쪽으로 모이기 쉬우니 무릎을 발끝과 같은 방향으로 둡니다. 무릎이 아프거나 균형을 잃으면 내려가는 깊이를 줄입니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 쉽게: 덤벨 없이 하거나 한 손으로 벽을 짚습니다. 어렵게: 더 무거운 덤벨을 들거나 아래에서 2초 멈춥니다.
- 설명(en): Hold a dumbbell in each hand and stand one big step in front of a bench, facing away from it. Reach one foot back and rest the toes or top of the foot on the bench. Breathe in, bend the front knee and lower straight down until the front thigh is parallel to the floor. Breathe out and push the floor with your whole front foot to stand. The front knee tends to cave in, so keep it pointing the same way as your toes. If your knee hurts or you lose balance, go less deep. Finish one side, then do the same number of reps on the other. Easier: Do it without dumbbells or hold a wall with one hand. Harder: Use heavier dumbbells or pause 2 seconds at the bottom.

### db_hip_thrust
- 그림: 수정 — [신규] F1·F2: 벤치가 등 위쪽이 아니라 머리와 목 밑에 놓여 머리로 받치는 자세로 보임 → 벤치 모서리를 날개뼈 아래쪽에 대고 머리는 벤치 위로 띄운 모습으로 다시 그리기 ; (참고) 덤벨이 끝면만 보여 원판 묶음처럼 보임 ; 설명·그림 불일치: 설명은 등 위쪽을 벤치에 대는데 그림은 머리·목이 벤치에 얹힘 — 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 벤치 옆 바닥에 앉아 날개뼈(견갑골) 아래쪽을 벤치 모서리에 댑니다. 무릎을 세워 발을 골반 너비로 두고 덤벨을 골반 위에 올려 두 손으로 잡습니다. 숨을 내쉬며 발뒤꿈치로 바닥을 밀어 몸통과 허벅지가 한 줄이 될 때까지 엉덩이를 들어 올립니다. 위에서 엉덩이(대둔근)를 1초 조입니다. 숨을 들이쉬며 엉덩이가 바닥에 닿기 직전까지 천천히 내립니다. 위에서 허리를 꺾어 더 올리기 쉬우니 턱을 살짝 당기고 갈비뼈를 내립니다. 허리나 목이 아프면 멈추고 벤치에 닿는 위치를 다시 맞춥니다. 쉽게: 덤벨 없이 맨몸으로 합니다. 어렵게: 더 무거운 덤벨을 쓰거나 한 다리를 들고 합니다.
- 설명(en): Sit on the floor beside a bench and rest the bottom of your shoulder blades on its edge. Bend your knees with feet hip-width apart and hold a dumbbell on your hips with both hands. Breathe out and push through your heels to lift your hips until your torso and thighs form one line. Squeeze your glutes for 1 second at the top. Breathe in and lower slowly until your hips are just above the floor. People tend to arch the lower back to go higher, so tuck your chin slightly and keep your ribs down. If your lower back or neck hurts, stop and reset where the bench touches your back. Easier: Do it with body weight only. Harder: Use a heavier dumbbell or lift one leg off the floor.

### db_russian_twist
- 그림: 수정 — [신규] F1·F2: 상체가 바닥에서 20~30° 정도로 거의 누워 있고 고개를 뒤로 젖힌 채 눈을 감고 있어 크런치처럼 보임 → 상체를 45° 안팎으로 세우고 시선이 앞을 보게 다시 그리기 ; [신규] F2: 가까운 쪽 팔꿈치와 아래팔이 바닥에 닿아 팔로 몸을 받친 것처럼 보임 → 팔꿈치를 띄우고 가슴이 덤벨 쪽으로 돌아간 모습으로 ; [신규] 애니 a3~a5·a9~a11: 원화 두 장을 겹쳐 넘기는 방식이라 팔과 덤벨이 반투명하게 둘로 보이는 잔상 → 원화를 고친 뒤 중간 동작 프레임을 넣어 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바닥에 앉아 무릎을 굽히고 덤벨 하나를 두 손으로 가슴 앞에 잡습니다. 등을 편 채 상체를 뒤로 비스듬히 기울이고 발을 바닥에서 살짝 띄웁니다. 숨을 내쉬며 옆구리(복사근) 힘으로 가슴과 어깨를 함께 한쪽으로 돌려 덤벨을 골반 옆으로 가져갑니다. 숨을 들이쉬며 가운데로 돌아온 뒤 반대쪽도 같은 방법으로 돌립니다. 팔만 좌우로 흔들기 쉬우니 시선과 가슴이 덤벨을 따라가게 합니다. 등이 둥글게 말리면 상체를 조금 더 세웁니다. 허리가 아프면 도는 범위를 줄이거나 멈춥니다. 쉽게: 발뒤꿈치를 바닥에 내려놓고 덤벨 없이 합니다. 어렵게: 더 무거운 덤벨을 쓰거나 양쪽 끝에서 1초씩 멈춥니다.
- 설명(en): Sit on the floor with knees bent and hold one dumbbell at your chest with both hands. Lean your torso back at a slant with a flat back and lift your feet slightly off the floor. Breathe out and use your side abs (obliques) to turn your chest and shoulders together to one side until the dumbbell is beside your hip. Breathe in as you return to the center, then turn to the other side the same way. It is easy to swing only the arms, so let your eyes and chest follow the dumbbell. If your back starts to round, sit a little more upright. If your lower back hurts, turn less or stop. Easier: Rest your heels on the floor and do it without a dumbbell. Harder: Use a heavier dumbbell or pause for 1 second on each side.

### db_deadlift
- 그림: 통과 — (참고) [신규] F1은 목록에 없는 허벅지 앞까지 빨갛고 F2는 허리(기립근) 빨강이 빠져 있음 ; 설명·그림 불일치: 지금 설명은 덤벨을 발 앞 바닥에 두고 잡는다고 하지만 그림은 덤벨을 든 채 정강이 중간까지만 내려감 — 그림 방식이 초보자에게 무난하므로 설명을 그림에 맞춤
- 자극 부위·난이도 수정: 자극 부위: 엉덩이, 햄스트링, 허리(기립근), 허벅지 앞 / 난이도: 2 (그대로) — [추정] 그림처럼 무릎을 많이 굽혀 내려가는 방식이라 허벅지 앞 추가
- 설명(ko): 발을 골반 너비로 벌리고 서서 양손에 든 덤벨을 허벅지 앞에 둡니다. 숨을 들이쉬며 엉덩이를 뒤로 빼고 무릎을 굽혀 덤벨을 다리를 따라 정강이 중간까지 내립니다. 등은 곧게 펴고 시선은 두세 걸음 앞 바닥에 둡니다. 숨을 내쉬며 발바닥 전체로 바닥을 밀고 엉덩이(대둔근)를 앞으로 밀어 똑바로 섭니다. 등이 둥글게 말리기 쉬우니 가슴을 펴고 덤벨을 몸 가까이 붙입니다. 다 일어섰을 때 허리를 뒤로 젖히지 않습니다. 허리가 아프면 내려가는 깊이를 줄이거나 멈춥니다. 쉽게: 덤벨을 무릎 바로 아래까지만 내립니다. 어렵게: 덤벨을 바닥 가까이까지 내리거나 3초에 걸쳐 천천히 내려갑니다.
- 설명(en): Stand with feet hip-width apart and hold the dumbbells in front of your thighs. Breathe in, push your hips back and bend your knees to lower the dumbbells along your legs to mid-shin. Keep your back flat and look at the floor two or three steps ahead. Breathe out, push the floor away with your whole foot and drive your hips (glutes) forward to stand tall. The back tends to round, so keep your chest open and the dumbbells close to your body. Do not lean back at the top. If your lower back hurts, lower less or stop. Easier: Lower the dumbbells only to just below the knees. Harder: Lower the dumbbells close to the floor or take 3 seconds on the way down.

### db_woodchop
- 그림: 수정 — [신규] 애니 a3~a5·a9~a11: 원화 두 장을 겹쳐 넘겨 팔과 덤벨이 골반 옆과 머리 위에 동시에 보이는 잔상 → 중간 동작 프레임을 넣어 다시 굽기 ; [신규] F2: 덤벨이 그림 위쪽 가장자리에 거의 닿아 여백이 없음 → 인물을 조금 내리거나 줄여 위 여백 확보 ; (참고) [신규] F1·F2 모두 가슴이 정면을 보고 F2는 옆으로 기울기만 해서 몸통을 돌리는 동작이 잘 읽히지 않음 → 가슴과 골반이 덤벨 쪽으로 돌아가고 뒤쪽 발뒤꿈치가 들린 모습 권장
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 어깨너비보다 넓게 벌리고 무릎을 살짝 굽힌 채 덤벨 하나를 두 손으로 한쪽 골반 옆에 듭니다. 숨을 내쉬며 몸통을 반대쪽으로 돌리면서 팔을 편 채 덤벨을 반대쪽 어깨 위로 대각선으로 들어 올립니다. 숨을 들이쉬며 같은 길로 천천히 골반 옆까지 내립니다. 팔 힘으로만 휘두르기 쉬우니 뒤쪽 발뒤꿈치를 들어 골반과 가슴이 덤벨을 따라 돌게 합니다. 허리가 뒤로 젖혀지거나 아프면 올리는 높이를 줄입니다. 한쪽을 정한 횟수만큼 한 뒤 반대쪽도 같은 횟수로 합니다. 쉽게: 덤벨 없이 두 손을 모아 같은 길로 움직입니다. 어렵게: 더 무거운 덤벨을 쓰거나 내리는 구간을 3초로 늘립니다.
- 설명(en): Stand with feet wider than shoulder-width, knees slightly bent, and hold one dumbbell in both hands beside one hip. Breathe out, rotate your torso to the other side and lift the dumbbell diagonally with straight arms to above the opposite shoulder. Breathe in and lower it slowly along the same path to the hip. It is easy to swing with the arms only, so lift your back heel and let your hips and chest turn with the dumbbell. If your lower back arches or hurts, do not lift as high. Finish your reps on one side, then do the same number on the other side. Easier: Clasp your hands with no dumbbell and follow the same path. Harder: Use a heavier dumbbell or take 3 seconds to lower it.

### db_overhead_triceps_ext
- 그림: 수정 — [신규] 애니 a3~a5·a9~a11: 원화 두 장을 겹쳐 넘겨 덤벨과 아래팔이 머리 위와 머리 뒤에 동시에 보이는 잔상 → 중간 동작 프레임을 넣어 다시 굽기 ; (참고) [신규] F2: 먼 쪽 팔꿈치 둘레에 정리되지 않은 선이 남아 있고 덤벨을 잡은 손 모양이 뭉개져 있음. 원화의 자세·프레임 순서·빨강(삼두)은 맞음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌리고 서서 덤벨 하나를 두 손으로 잡아 머리 위로 뻗습니다. 위팔은 귀 옆에 붙여 세웁니다. 숨을 들이쉬며 팔꿈치만 굽혀 덤벨을 머리 뒤로 천천히 내립니다. 아래팔이 바닥과 나란해질 만큼 내려가면 숨을 내쉬며 팔 뒤쪽(삼두근) 힘으로 팔꿈치를 폅니다. 팔꿈치가 바깥으로 벌어지기 쉬우니 위팔을 귀 옆에 모아 둡니다. 허리가 뒤로 젖혀지지 않게 배에 힘을 줍니다. 어깨나 팔꿈치가 아프면 내리는 깊이를 줄이거나 멈춥니다. 쉽게: 의자에 앉아 가벼운 덤벨로 합니다. 어렵게: 더 무거운 덤벨을 쓰거나 3초에 걸쳐 내립니다.
- 설명(en): Stand with feet hip-width apart and hold one dumbbell in both hands, arms straight overhead. Keep your upper arms upright beside your ears. Breathe in and bend only the elbows to lower the dumbbell slowly behind your head. When your forearms are about parallel to the floor, breathe out and straighten the elbows using the back of your arms (triceps). Elbows tend to flare out, so keep your upper arms close to your ears. Tighten your abs so your lower back does not arch. If your shoulders or elbows hurt, lower less or stop. Easier: Sit on a chair and use a light dumbbell. Harder: Use a heavier dumbbell or take 3 seconds to lower it.

### db_reverse_fly
- 그림: 수정 — [신규] F1·F2: 주동근인 뒤쪽 어깨는 칠해지지 않고 날개뼈 아래부터 등 가운데·아래쪽까지 넓게 빨강 → 뒤쪽 어깨와 날개뼈 사이(능형근)만 빨갛게 ; [신규] F1·F2: 무릎이 뒤로 휘어 보일 만큼 완전히 펴져 있음 → 무릎을 살짝 굽힌 모습으로 ; [신규] F2: 덤벨이 F1보다 훨씬 크게 그려지고 팔이 짧게 눌려 양옆으로 벌린 동작인지 알기 어려움 → 덤벨 크기를 F1과 맞추고 팔꿈치가 어깨 높이에서 옆으로 벌어진 것이 보이는 비스듬한 시점으로 ; [신규] 애니 a3~a5·a9~a11: 내려뜨린 팔과 들어 올린 팔이 겹쳐 덤벨이 둘로 보이는 잔상 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 양손에 덤벨을 들고 발을 골반 너비로 벌려 섭니다. 무릎을 살짝 굽히고 엉덩이를 뒤로 빼며 등을 편 채 상체를 숙여 팔을 어깨 아래로 늘어뜨립니다. 숨을 내쉬며 팔꿈치를 살짝 굽힌 채 날개뼈(견갑골)를 모으면서 덤벨을 양옆으로 어깨 높이까지 들어 올립니다. 숨을 들이쉬며 천천히 처음 자리로 내립니다. 상체를 들썩여 반동을 쓰기 쉬우니 상체 각도를 그대로 두고 가벼운 덤벨을 씁니다. 허리가 둥글게 말리거나 아프면 상체를 조금 세우거나 멈춥니다. 쉽게: 의자 끝에 앉아 상체를 허벅지 쪽으로 숙이고 합니다. 어렵게: 덤벨이 가장 높은 곳에서 1초 멈춥니다.
- 설명(en): Hold a dumbbell in each hand and stand with feet hip-width apart. Bend your knees slightly, push your hips back and lean forward with a flat back so your arms hang below your shoulders. Breathe out and, with a slight elbow bend, squeeze your shoulder blades together as you raise the dumbbells out to the sides to shoulder height. Breathe in and lower them slowly to the start. It is easy to bob the torso for momentum, so keep the torso angle fixed and use light dumbbells. If your lower back rounds or hurts, stand a little taller or stop. Easier: Sit on the edge of a chair and lean your chest toward your thighs. Harder: Pause for 1 second at the top.

### kb_russian_twist
- 그림: 수정 — [신규] 애니 a3~a5·a9~a11: 원화 두 장을 겹쳐 넘겨 상체와 케틀벨이 반투명하게 둘로 보이는 잔상 → 중간 동작 프레임을 넣어 다시 굽기 ; [신규] F1·F2: 고개를 뒤로 젖히고 눈을 감고 있음 → 턱을 당기고 시선이 앞을 보는 모습으로 ; (참고) [신규] F2: 케틀벨이 바닥에 놓이고 가까운 쪽 팔꿈치가 바닥에 닿을 듯해 몸을 기댄 것처럼 보임 → 케틀벨과 팔꿈치를 바닥에서 살짝 띄우기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바닥에 앉아 무릎을 굽히고 발뒤꿈치를 바닥에 둡니다. 케틀벨 손잡이 양옆을 두 손으로 잡아 가슴 앞에 듭니다. 등을 편 채 상체를 뒤로 비스듬히 기울입니다. 숨을 내쉬며 가슴과 어깨를 함께 한쪽으로 돌려 케틀벨을 골반 옆으로 내립니다. 숨을 들이쉬며 가운데로 돌아온 뒤 반대쪽으로 똑같이 돌립니다. 케틀벨을 바닥에 내려놓고 쉬기 쉬우니 바닥에 닿기 직전에 멈춰 방향을 바꿉니다. 등이 둥글게 말리거나 허리가 아프면 상체를 더 세우거나 멈춥니다. 쉽게: 가벼운 케틀벨로 도는 범위를 줄입니다. 어렵게: 발을 바닥에서 살짝 띄우고 합니다.
- 설명(en): Sit on the floor with knees bent and heels on the floor. Hold the kettlebell by the sides of the handle with both hands at your chest. Lean your torso back at a slant with a flat back. Breathe out and turn your chest and shoulders together to one side, lowering the kettlebell beside your hip. Breathe in as you return to the center, then turn to the other side the same way. It is easy to rest the kettlebell on the floor, so stop just before it touches and change direction. If your back rounds or your lower back hurts, sit more upright or stop. Easier: Use a light kettlebell and turn through a smaller range. Harder: Lift your feet slightly off the floor.

### kb_high_pull
- 그림: 통과 — (참고) [신규] 목록 둘째 자극 부위인 승모근은 빨갛게 칠해지지 않음(어깨·엉덩이·허벅지만 빨강) ; (참고) [신규] 애니 a27~a35·a58~a66: 팔을 편 채 케틀벨이 몸 앞으로 멀리 나갔다가 올라와 스윙처럼 보임 → 케틀벨이 몸 가까이에서 위로 올라가게 ; 설명·그림 불일치: 지금 설명은 케틀벨을 발 사이 바닥에 두고 잡는다고 하지만 그림 F1은 정강이 높이에 든 채 시작함 — 큰 차이는 아니어서 설명을 그림에 맞춤
- 자극 부위·난이도 수정: 자극 부위: 어깨, 승모근, 엉덩이, 햄스트링 / 난이도: 3 (그대로) — [추정] 일어서는 힘을 쓰는 종목이고 그림도 허벅지 뒤를 칠하고 있어 햄스트링 추가
- 설명(ko): 발을 어깨너비보다 조금 넓게 벌리고 케틀벨 손잡이를 두 손으로 위에서 잡습니다. 등을 편 채 엉덩이를 뒤로 빼고 무릎을 살짝 굽혀 케틀벨을 정강이 앞에 늘어뜨립니다. 숨을 내쉬며 엉덩이와 무릎을 힘차게 펴서 일어섭니다. 그 힘을 이어 팔꿈치를 옆 위로 끌어올려 케틀벨을 가슴 높이까지 당깁니다. 숨을 들이쉬며 케틀벨을 몸 가까이로 내리고 다시 엉덩이를 뒤로 뺍니다. 팔 힘만으로 들어 올리기 쉬우니 다리와 엉덩이로 먼저 일어선 뒤에 당깁니다. 어깨가 집히듯 아프면 당기는 높이를 명치까지로 낮춥니다. 쉽게: 가벼운 케틀벨로 일어서기와 당기기를 나누어 천천히 합니다. 어렵게: 더 무거운 케틀벨을 쓰거나 한 손으로 합니다.
- 설명(en): Stand with feet a little wider than shoulder-width and grip the kettlebell handle with both hands, palms down. Keep your back flat, push your hips back and bend your knees slightly so the kettlebell hangs in front of your shins. Breathe out and stand up by straightening your hips and knees with power. Carry that drive into pulling your elbows up and out until the kettlebell reaches chest height. Breathe in, lower the kettlebell close to your body and push your hips back again. It is easy to lift with the arms only, so stand up with your legs and hips first, then pull. If you feel a pinching pain in the shoulder, pull only to the bottom of your breastbone. Easier: Use a light kettlebell and do the stand and the pull slowly as two separate steps. Harder: Use a heavier kettlebell or do it with one hand.

### split_squat
- 그림: 수정 — [신규] 애니 a2~a5·a9~a12: 원화 두 장을 겹쳐 넘겨 선 자세의 다리와 내려간 자세의 다리가 반투명하게 겹쳐 보이는 잔상 → 중간 동작 프레임을 넣어 다시 굽기 ; (참고) [신규] F2: 인물이 F1보다 조금 크게(상체가 약 10% 길게) 그려져 머리가 거의 내려가지 않음 → F1과 같은 크기로 맞춰 머리와 골반이 수직으로 내려간 것이 보이게. 원화의 자세·발 위치·빨강(허벅지 앞·엉덩이)은 맞음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 한 발은 앞에, 다른 발은 뒤에 넓게 벌려 서고 뒷발은 뒤꿈치를 듭니다. 손은 허리에 두고 상체를 세웁니다. 숨을 들이쉬며 두 무릎을 굽혀 뒷무릎이 바닥에 닿기 직전까지 몸을 수직으로 내립니다. 숨을 내쉬며 앞발 전체로 바닥을 밀어 올라옵니다. 앞무릎이 안쪽으로 쏠리기 쉬우니 무릎이 발끝과 같은 방향을 향하게 합니다. 무릎이 아프면 내려가는 깊이를 줄입니다. 한쪽을 정한 횟수만큼 한 뒤 발을 바꿔 같은 횟수로 합니다. 쉽게: 벽이나 의자를 한 손으로 잡고 절반 깊이까지만 내려갑니다. 어렵게: 내려간 자세에서 2초 멈추거나 뒷발을 의자에 올립니다.
- 설명(en): Stand in a long split stance, one foot forward and one back, with the back heel lifted. Put your hands on your hips and keep your torso upright. Breathe in and bend both knees to lower straight down until the back knee is just above the floor. Breathe out and push the floor away with your whole front foot to rise. The front knee tends to cave in, so keep it pointing the same way as your toes. If your knees hurt, lower less. Finish your reps on one side, then switch feet and do the same number. Easier: Hold a wall or chair with one hand and lower only halfway. Harder: Pause for 2 seconds at the bottom or put your back foot on a chair.

### db_split_squat
- 그림: 수정 — [신규] F2: 두 발과 바닥선이 F1보다 화면에서 위로 올라가 있고 머리·골반 높이는 거의 그대로여서, 몸이 내려가는 대신 발이 떠오르는 것처럼 보임 → 두 발을 F1과 똑같은 자리에 두고 머리·골반·덤벨이 아래로 내려간 모습으로 다시 그리기 ; [신규] 애니 a2~a5·a9~a12: 원화 두 장을 겹쳐 넘겨 다리와 신발이 위아래 둘로 보이는 잔상 → 원화를 고친 뒤 중간 동작 프레임을 넣어 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 양손에 덤벨을 들어 몸 옆에 늘어뜨리고 두 발을 앞뒤로 넓게 벌려 섭니다. 뒷발은 뒤꿈치를 들고 상체를 세웁니다. 숨을 들이쉬며 두 무릎을 굽혀 뒷무릎이 바닥에 닿기 직전까지 몸을 수직으로 내립니다. 숨을 내쉬며 앞발 전체로 바닥을 밀어 올라옵니다. 덤벨 무게에 상체가 앞으로 숙여지기 쉬우니 가슴을 펴고 어깨를 뒤로 당깁니다. 앞무릎이 안쪽으로 쏠리거나 아프면 내려가는 깊이를 줄입니다. 한쪽을 정한 횟수만큼 한 뒤 발을 바꿔 같은 횟수로 합니다. 쉽게: 덤벨 없이 맨몸으로 하거나 절반 깊이까지만 내려갑니다. 어렵게: 더 무거운 덤벨을 쓰거나 3초에 걸쳐 내려갑니다.
- 설명(en): Hold a dumbbell in each hand at your sides and stand in a long split stance. Lift your back heel and keep your torso upright. Breathe in and bend both knees to lower straight down until the back knee is just above the floor. Breathe out and push the floor away with your whole front foot to rise. The weight tends to pull your torso forward, so keep your chest open and your shoulders back. If the front knee caves in or hurts, lower less. Finish your reps on one side, then switch feet and do the same number. Easier: Do it with no dumbbells or lower only halfway. Harder: Use heavier dumbbells or take 3 seconds on the way down.

### kb_goblet_lunge
- 그림: 수정 — [신규] 애니 a2~a5·a9~a12: 원화 두 장을 겹쳐 넘겨 선 자세와 런지 자세의 인물 전체가 반투명하게 겹쳐 두 사람처럼 보이는 잔상 → 발을 뒤로 딛는 중간 원화를 넣어 다시 굽기 ; (참고) 원화 F1·F2의 자세·앞발 위치·빨강(허벅지 앞·엉덩이)은 맞고, 케틀벨은 몸통이 위로 가게 뒤집어 손잡이 양옆을 잡은 모습임
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌리고 서서 케틀벨 손잡이 양옆을 두 손으로 잡아 가슴 앞에 붙입니다. 숨을 들이쉬며 한 발을 뒤로 크게 딛고 두 무릎을 굽혀 내려갑니다. 뒷무릎이 바닥에 닿기 직전에 멈춥니다. 숨을 내쉬며 앞발 전체로 바닥을 밀어 뒷발을 제자리로 가져옵니다. 케틀벨 무게에 상체가 앞으로 숙여지기 쉬우니 가슴을 펴고 케틀벨을 몸에 붙입니다. 앞무릎이 안쪽으로 쏠리거나 아프면 내려가는 깊이를 줄입니다. 한쪽 발로 정한 횟수만큼 한 뒤 반대쪽 발로 같은 횟수를 합니다. 쉽게: 케틀벨 없이 맨몸으로 하거나 뒤로 딛는 폭을 줄입니다. 어렵게: 더 무거운 케틀벨을 쓰거나 내려간 자세에서 2초 멈춥니다.
- 설명(en): Stand with feet hip-width apart and hold the kettlebell by the sides of the handle against your chest. Breathe in, step one foot far back and bend both knees to lower. Stop when the back knee is just above the floor. Breathe out and push the floor away with your whole front foot to bring the back foot home. The weight tends to tip your torso forward, so keep your chest open and the kettlebell against your body. If the front knee caves in or hurts, lower less. Finish your reps stepping back with one foot, then do the same number with the other foot. Easier: Do it with no kettlebell or take a shorter step back. Harder: Use a heavier kettlebell or pause for 2 seconds at the bottom.

### m_chest_press
- 그림: 수정 — [신규] F3: 손잡이를 앞으로 미는 대신 두 팔을 양옆으로 일자로 벌리고 있어 체스트 프레스가 아닌 팔 벌리기로 보임 → 두 손잡이를 가슴 앞으로 밀어 팔이 앞으로 펴진 모습으로 ; [신규] F1·F2: 손이 어깨 옆에 있고 팔꿈치가 아래로 내려간 숄더 프레스 준비 자세이며 두 장이 거의 같음 → F1은 손잡이가 가슴 옆에 있고 팔꿈치가 뒤로 간 모습, F2는 반쯤 민 모습으로 ; [신규] F1~F3: 기구 팔이 머리 위에서 오른쪽으로만 내려오고 왼쪽 손잡이는 어디에도 이어져 있지 않음 → 등받이 양옆에서 앞으로 나온 프레스 팔 두 개로 ; [신규] F1~F3: 빨강이 위팔 앞쪽(이두 자리)과 팔꿈치 아래에 칠해지고 옆구리와 배꼽 위에 빨간 선 얼룩이 있음 → 가슴·앞쪽 어깨·팔 뒤쪽(삼두)만 칠하고 얼룩 삭제 ; [신규] 애니 a11·a15 등 전환 구간: 팔과 손잡이가 둘로 겹치는 잔상 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 손잡이가 가슴 중앙 높이에 오도록 의자 높이를 맞추고 핀으로 무게를 고릅니다. 등받이에 등과 엉덩이를 붙이고 발바닥을 바닥에 댑니다. 손잡이를 잡고 팔꿈치를 어깨선보다 조금 아래에 둡니다. 숨을 내쉬며 팔꿈치가 다 펴지기 직전까지 손잡이를 앞으로 밉니다. 숨을 들이쉬며 가슴(대흉근)이 늘어나는 느낌이 들 때까지 천천히 되돌아옵니다. 어깨가 앞으로 말리며 등이 뜨기 쉬우니 날개뼈(견갑골)를 등받이에 붙여 둡니다. 어깨 앞쪽이 아프면 되돌아오는 깊이를 줄입니다. 쉽게: 무게를 낮추고 손잡이가 가슴 옆에 오기 전까지만 되돌아옵니다. 어렵게: 무게를 올리거나 3초에 걸쳐 되돌아옵니다.
- 설명(en): Set the seat so the handles sit at mid-chest height and choose the weight with the pin. Press your back and hips against the pad and plant your feet on the floor. Grip the handles with your elbows slightly below shoulder line. Breathe out and press the handles forward until your elbows are almost straight. Breathe in and return slowly until you feel your chest (pecs) stretch. Shoulders tend to roll forward and lift the back off the pad, so keep your shoulder blades against the pad. If the front of your shoulder hurts, do not come back as far. Easier: Use less weight and stop before the handles reach the sides of your chest. Harder: Add weight or take 3 seconds to return.

### m_bench_press
- 그림: 수정 — [기존] F1~F3: 세 장 모두 팔을 위로 편 자세라 바를 가슴으로 내렸다 미는 동작이 보이지 않고 바가 짧은 막대임 → F1 팔을 편 자세, F2 팔꿈치를 반쯤 굽힌 자세, F3 바가 가슴 아래쪽에 닿기 직전으로 그리고 원판 달린 긴 바벨과 거치대를 넣기 ; [신규] F1~F3: 두 손이 거의 붙은 좁은 그립임 → 어깨너비보다 조금 넓게 ; [신규] F1~F3: 가슴 빨강이 겨드랑이 옆에 부채꼴 조각으로 그려져 가슴 근육으로 읽히지 않음 → 가슴 위에 대흉근 모양으로 ; (참고) 빨간 수직선은 바 경로 표시로 맞고, 애니메이션은 움직임이 거의 없어 잔상은 보이지 않음 ; (참고) 기구 분류는 machine 인데 이름과 그림은 바벨임
- 자극 부위·난이도 수정: 없음
- 설명(ko): 벤치에 누워 눈이 바 아래에 오게 하고 두 발을 바닥에 단단히 댑니다. 날개뼈(견갑골)를 모아 벤치에 누르고 바를 어깨너비보다 조금 넓게 잡아 어깨 위로 들어냅니다. 숨을 들이쉬며 바를 가슴 아래쪽에 닿기 직전까지 천천히 내립니다. 숨을 내쉬며 바를 어깨 위쪽으로 밀어 올립니다. 팔꿈치가 어깨 높이로 벌어지기 쉬우니 팔꿈치를 몸통에서 비스듬히 아래로 둡니다. 어깨 앞쪽이 아프면 내리는 깊이를 줄이거나 멈춥니다. 무거운 무게는 보조자나 안전 바를 꼭 씁니다. 쉽게: 원판 없이 빈 바나 가벼운 무게로 합니다. 어렵게: 바를 가슴 위에서 1~2초 멈춘 뒤 밉니다.
- 설명(en): Lie on the bench with your eyes under the bar and plant both feet firmly on the floor. Squeeze your shoulder blades together into the bench, grip the bar a little wider than shoulder-width and lift it out over your shoulders. Breathe in and lower the bar slowly until it is just above your lower chest. Breathe out and press the bar back up over your shoulders. Elbows tend to flare out to shoulder height, so keep them angled down from your torso. If the front of your shoulder hurts, lower less or stop. Always use a spotter or safety bars with heavy weight. Easier: Use an empty bar or a light weight. Harder: Pause the bar for 1-2 seconds above your chest before pressing.

### m_pec_deck
- 그림: 수정 — [신규] F1~F3: 패드와 손잡이가 기계에 이어져 있지 않고 공중에 떠 있음 → 등받이 위나 옆에서 나온 회전 팔에 패드를 연결 ; [신규] F1~F3: 어깨 높이에 빨간 가로선이 그어져 있음(규칙은 수직선뿐이고 이 종목에는 선이 필요 없음) → 삭제 ; [신규] F1: 팔꿈치를 완전히 편 채 팔을 일자로 벌리고 있음 → 팔꿈치를 살짝 굽힌 모습으로 ; [신규] 애니 a3·a11·a15·a23: 패드와 팔이 둘로 겹치는 잔상 → 원화를 고친 뒤 다시 굽기 ; (참고) F3는 패드에 가려 가슴 빨강이 보이지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 손잡이가 가슴 높이에 오도록 의자 높이를 맞추고 핀으로 가벼운 무게를 고릅니다. 등받이에 등과 머리를 붙이고 발바닥을 바닥에 댑니다. 팔을 양옆으로 벌려 손잡이를 잡고 팔꿈치를 살짝 굽힙니다. 숨을 내쉬며 팔꿈치 각도를 그대로 둔 채 가슴(대흉근) 힘으로 두 손잡이를 가슴 앞에서 모읍니다. 숨을 들이쉬며 가슴이 늘어나는 느낌이 들 때까지만 천천히 벌립니다. 어깨가 앞으로 말리기 쉬우니 날개뼈(견갑골)를 등받이에 붙이고 가슴을 폅니다. 어깨 앞쪽이 아프면 팔이 뒤로 가는 범위를 줄입니다. 쉽게: 무게를 낮추고 팔을 어깨선 앞까지만 벌립니다. 어렵게: 손잡이를 모은 자리에서 2초 멈춥니다.
- 설명(en): Set the seat so the handles are at chest height and choose a light weight with the pin. Press your back and head against the pad and plant your feet on the floor. Open your arms to the sides, grip the handles and bend your elbows slightly. Breathe out and, keeping the same elbow angle, use your chest (pecs) to bring the handles together in front of your chest. Breathe in and open slowly only until you feel your chest stretch. Shoulders tend to roll forward, so keep your shoulder blades against the pad and your chest open. If the front of your shoulder hurts, do not let your arms go as far back. Easier: Use less weight and open your arms only to just in front of shoulder line. Harder: Pause for 2 seconds with the handles together.

### m_cable_crossover
- 그림: 수정 — [신규] F2: 두 손이 손잡이를 놓고 가슴 앞에서 깍지를 끼고 있고 케이블은 팔꿈치에 걸려 있음 → 두 손이 손잡이를 쥔 채 명치 앞으로 모이는 모습으로 ; [신규] F3: 도르래가 F1·F2의 기둥 꼭대기에서 어깨 높이로 옮겨져 케이블이 나오는 자리가 바뀜 → 세 장 모두 어깨보다 높은 같은 도르래에서 나오게 ; [신규] F2→F3: 손이 가슴 높이에서 한 번 모였다가 다시 허리 아래로 내려가 한 번에 아래·앞으로 모으는 길로 읽히지 않음 → F2는 벌린 팔이 반쯤 내려온 중간 자세, F3은 아랫배 앞에서 모인 자세로 ; [신규] F1~F3: 두 손 사이에 빨간 곡선과 빨간 점이 그려져 있음(규칙은 수직선뿐) → 삭제 ; [신규] F2·F3: 어깨 전체와 위팔 앞쪽까지 빨강 → 가슴 아래쪽·안쪽 위주로 ; [신규] 애니 a3·a11·a15·a23: 팔과 케이블이 둘로 겹치는 잔상 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 양쪽 도르래를 어깨보다 높게 맞추고 양쪽에 같은 무게로 핀을 꽂습니다. 손잡이를 하나씩 잡고 가운데에 서서 한 발을 앞으로 내고 상체를 살짝 숙입니다. 팔을 양옆으로 벌리고 팔꿈치를 살짝 굽힙니다. 숨을 내쉬며 큰 원을 그리듯 두 손을 아래 앞쪽으로 모아 아랫배 앞에서 만나게 합니다. 숨을 들이쉬며 가슴(대흉근)이 늘어나는 느낌이 들 때까지 천천히 벌립니다. 팔꿈치를 굽혔다 펴며 미는 동작이 되기 쉬우니 팔꿈치 각도를 그대로 둡니다. 어깨 앞쪽이 아프면 팔이 뒤로 가는 범위를 줄입니다. 쉽게: 무게를 낮추고 두 발을 더 넓게 벌려 섭니다. 어렵게: 두 손이 만난 자리에서 2초 멈춥니다.
- 설명(en): Set both pulleys above shoulder height and pin the same weight on each side. Take one handle in each hand, stand in the middle with one foot forward and lean your torso slightly forward. Open your arms to the sides with a slight elbow bend. Breathe out and sweep both hands down and forward in a wide arc until they meet in front of your lower belly. Breathe in and open slowly until you feel your chest (pecs) stretch. It easily turns into a press with the elbows bending and straightening, so keep the elbow angle fixed. If the front of your shoulder hurts, do not let your arms go as far back. Easier: Use less weight and take a wider stance. Harder: Pause for 2 seconds where your hands meet.

### m_incline_press
- 그림: 수정 — [신규] F1~F3: 머신이 없고 조절식 벤치에 앉아 어디에도 이어지지 않은 짧은 막대 두 개를 들고 있음 → 손잡이가 달린 인클라인 프레스 머신의 팔을 그리기 ; [신규] F3: 등받이가 거의 서 있고 팔을 머리 위로 수직으로 뻗어 숄더 프레스로 보임 → 등받이를 더 눕히고 윗가슴에서 위·앞으로 비스듬히 민 모습으로 ; [신규] F1~F3: 빨간 수직선이 몸통 가운데를 지나가 손잡이가 움직이는 길과 상관이 없음 → 삭제 ; (참고) 애니메이션(81프레임)은 잔상 없이 이어지지만 같은 숄더 프레스 동작임 ; 설명·그림 불일치: 설명은 30~45° 등받이의 머신 프레스인데 그림은 떠 있는 막대를 머리 위로 미는 동작 — 그림이 틀림
- 자극 부위·난이도 수정: 자극 부위: 그대로 / 난이도: 1 — [추정] 같은 기계 밀기인 체스트 프레스 머신(1)과 맞춤
- 설명(ko): 손잡이가 윗가슴 높이에 오도록 의자 높이를 맞추고 핀으로 무게를 고릅니다. 비스듬한 등받이에 등과 엉덩이를 붙이고 발바닥을 바닥에 댑니다. 손잡이를 잡고 팔꿈치를 어깨선보다 조금 아래에 둡니다. 숨을 내쉬며 손잡이를 위쪽 앞으로 팔꿈치가 다 펴지기 직전까지 밉니다. 숨을 들이쉬며 손잡이가 윗가슴(대흉근 위쪽) 옆에 올 때까지 천천히 내립니다. 허리를 크게 띄워 밀기 쉬우니 엉덩이와 등을 등받이에 붙여 둡니다. 어깨 앞쪽이 아프면 내리는 깊이를 줄입니다. 쉽게: 무게를 낮추고 내리는 깊이를 줄입니다. 어렵게: 무게를 올리거나 3초에 걸쳐 내립니다.
- 설명(en): Set the seat so the handles sit at upper-chest height and choose the weight with the pin. Press your back and hips against the inclined pad and plant your feet on the floor. Grip the handles with your elbows slightly below shoulder line. Breathe out and press the handles up and forward until your elbows are almost straight. Breathe in and lower slowly until the handles are beside your upper chest (upper pecs). It is easy to arch your lower back off the pad to push, so keep your hips and back against the pad. If the front of your shoulder hurts, lower less. Easier: Use less weight and a shorter range. Harder: Add weight or take 3 seconds to lower.

### m_lat_pulldown
- 그림: 수정 — [신규] F1~F3: 빨강이 위팔 뒤쪽·안쪽(삼두 자리)에 크게 칠해지고 주동근인 광배근은 옆구리의 작은 조각뿐임 → 겨드랑이 아래 등 바깥쪽(광배근)과 위팔 앞쪽(이두)을 칠하고, 등이 보이는 뒤쪽 비스듬한 시점 권장 ; [신규] F1~F3: 빨간 수직선이 두 줄(진한 선은 무릎 패드 기둥 위, 흐린 선은 몸 가운데) 있고 케이블과 어긋남 → 삭제하거나 케이블 위 한 줄로 ; [신규] 애니 a3·a11·a15·a23: 바와 팔이 둘로 겹치는 잔상 → 원화를 고친 뒤 다시 굽기 ; (참고) 자세·기구·프레임 순서(팔 폄 → 머리 높이 → 턱 아래)는 맞음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 앉았을 때 허벅지가 패드 아래에 꼭 끼도록 패드 높이를 맞추고 핀으로 무게를 고릅니다. 바를 어깨너비보다 넓게 위에서 잡고 앉아 팔을 폅니다. 가슴을 펴고 상체를 아주 조금만 뒤로 기울입니다. 숨을 내쉬며 팔꿈치를 옆구리 쪽으로 끌어내려 바를 쇄골 가까이까지 당깁니다. 숨을 들이쉬며 팔이 다 펴질 때까지 천천히 올려 보냅니다. 상체를 뒤로 크게 젖혀 반동으로 당기기 쉬우니 무게를 낮추고 날개뼈(견갑골)를 먼저 아래로 내립니다. 어깨가 아프면 당기는 범위를 줄이고 바를 목 뒤로는 당기지 않습니다. 쉽게: 무게를 낮추고 바를 턱 높이까지만 당깁니다. 어렵게: 무게를 올리거나 바를 3초에 걸쳐 올려 보냅니다.
- 설명(en): Set the thigh pad so your thighs fit snugly under it when seated and choose the weight with the pin. Grip the bar wider than shoulder-width with palms facing away, sit down and let your arms straighten. Lift your chest and lean back only slightly. Breathe out and drive your elbows down toward your sides to pull the bar close to your collarbone. Breathe in and let the bar rise slowly until your arms are straight. It is easy to lean far back and use momentum, so use less weight and pull your shoulder blades down first. If your shoulders hurt, pull through a smaller range and never pull the bar behind your neck. Easier: Use less weight and pull the bar only to chin height. Harder: Add weight or take 3 seconds to let the bar rise.

### m_seated_row
- 그림: 수정 — [신규] F1·F2: 손잡이에 케이블이 없어 손잡이가 공중에 떠 있음 → 발판 쪽 낮은 도르래에서 손잡이까지 케이블을 그리기 ; [신규] F3: 케이블이 기계가 아닌 화면 왼쪽 밖으로 뻗어 있고 무게 뭉치는 등 뒤에 있음 → 케이블이 발판 앞 도르래로 이어지게 ; [신규] F1~F3: 손잡이 모양이 장마다 다름(막대형 → 세로 손잡이 두 개 → D자형) → 한 가지로 통일 ; [신규] F2·F3: 옆구리에서 골반까지 빨간 세로선 얼룩이 있음 → 삭제 ; [신규] 애니 a3·a11·a15·a23: 팔과 손잡이가 둘로 겹치고 케이블이 나타났다 사라지는 잔상 → 원화를 고친 뒤 다시 굽기 ; (참고) [신규] 인물이 화면 높이의 절반에 못 미치고 아래 3분의 1이 비어 있어 작게 보임
- 자극 부위·난이도 수정: 없음
- 설명(ko): 핀으로 무게를 고른 뒤 발판에 두 발을 올리고 무릎을 살짝 굽혀 앉습니다. 손잡이를 두 손으로 잡고 허리를 세워 팔을 앞으로 폅니다. 숨을 내쉬며 날개뼈(견갑골)를 먼저 뒤로 모으고 손잡이를 배꼽 쪽으로 당깁니다. 팔꿈치가 몸통 옆을 스쳐 뒤로 지나가게 합니다. 숨을 들이쉬며 팔이 다 펴질 때까지 천천히 되돌립니다. 상체를 앞뒤로 흔들어 반동을 쓰기 쉬우니 상체를 세운 채 등과 팔로만 당깁니다. 허리가 둥글게 말리거나 아프면 무게를 낮추거나 멈춥니다. 쉽게: 무게를 낮추고 당긴 자리에서 멈추지 않고 이어서 합니다. 어렵게: 손잡이가 배에 닿은 자리에서 2초 멈춥니다.
- 설명(en): Choose the weight with the pin, then sit with both feet on the footplate and knees slightly bent. Grip the handle with both hands, sit tall and let your arms reach forward. Breathe out, squeeze your shoulder blades back first and pull the handle toward your navel. Let your elbows brush past your sides and travel behind your torso. Breathe in and return slowly until your arms are straight. It is easy to rock the torso back and forth for momentum, so stay upright and pull only with your back and arms. If your lower back rounds or hurts, use less weight or stop. Easier: Use less weight and keep moving without a pause at the end. Harder: Pause for 2 seconds with the handle at your stomach.

### m_assisted_pullup
- 그림: 수정 — [기존] F3: F1·F2(기둥 하나에 무릎 패드)와 전혀 다른 탑 모양 기구이고, 신발 신은 발이 패드 아래로 늘어져 무릎을 올린 모습도 다름 → F1·F2와 같은 기구·같은 무릎 자세로 F3 다시 그리기 ; [신규] F2·F3: 팔꿈치가 조금만 굽고 턱이 손잡이 높이에 못 미침(F3은 팔이 거의 펴져 F2보다 덜 올라간 모습) → F2 팔꿈치 직각, F3 팔꿈치가 옆구리까지 내려오고 턱이 손잡이 높이 ; [신규] F1~F3: 위팔 뒤쪽(삼두로 읽힘)이 빨갛고, 뒤에서 본 그림이라 이두는 보이지 않음 → 등 옆(광배근)과 날개뼈 아래 안쪽(승모근 하부)만 빨강, 위팔 뒤 빨강은 빼기 ; [신규] F3: 몸 가운데 긴 빨간 수직선이 F3에만 있고 F1·F2는 척추 위 짧은 선 → 빼거나 세 장 통일 ; (참고) 애니메이션은 F1·F2만 쓰여 잔상은 없으나 턱이 손잡이에 닿는 끝 자세가 없음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 핀으로 보조 무게를 정하고 손잡이를 어깨너비보다 조금 넓게 손등이 보이게 잡습니다. 무릎을 패드에 올리고 팔을 편 채 매달립니다. 숨을 내쉬며 팔꿈치를 옆구리 쪽으로 끌어내려 턱이 손잡이 높이에 올 때까지 몸을 올립니다. 숨을 들이쉬며 팔이 거의 펴질 때까지 천천히 내려옵니다. 어깨가 귀 쪽으로 솟기 쉬우니 당기기 전에 어깨를 내리고 날개뼈(견갑골)를 모읍니다. 패드가 튀어 오르니 내릴 때는 손잡이를 잡은 채 한 무릎씩 내려옵니다. 어깨가 아프면 오르내리는 범위를 줄입니다. 쉽게: 보조 무게를 늘립니다. 어렵게: 보조 무게를 줄이거나 3초에 걸쳐 내려옵니다.
- 설명(en): Set the assist weight with the pin and grip the handles slightly wider than shoulder-width, palms facing away. Kneel on the pad and hang with straight arms. Breathe out and drive your elbows down toward your ribs until your chin reaches handle height. Breathe in and lower slowly until your arms are almost straight. Shoulders tend to shrug up, so pull them down and squeeze your shoulder blades before each pull. The pad springs up, so keep hold of the handles and step off one knee at a time. If your shoulders hurt, shorten the range. Easier: Add more assist weight. Harder: Use less assist weight or take 3 seconds to lower.

### m_tbar_row
- 그림: 수정 — [신규] F1~F3: 기구가 바닥에 수직으로 선 기둥 끝의 T자 손잡이이고 장마다 기둥 길이가 늘어남(티바가 아님) → 바닥 받침에서 비스듬히 올라오는 긴 바에 원판과 손잡이를 달고, 바를 다리 사이에 두고 선 모습으로 ; [신규] F3: 손이 턱 밑까지 올라오고 팔꿈치가 갈비뼈 옆에서 아래를 향해 컬처럼 보임 → 손잡이를 배·아랫가슴으로, 팔꿈치가 몸통 뒤로 넘어가게 ; [신규] F1~F3: 위팔 전체(어깨·삼두)가 진하게 빨강 → 등 가운데(능형근·승모근)와 등 옆(광배근)을 주로, 이두는 옅게 ; [신규] 애니 a3·a11·a15·a23: 손잡이와 팔이 반투명하게 둘로 겹침 → 원화를 고친 뒤 다시 굽기 ; (참고) [신규] 등을 따라 비스듬한 빨간 선이 있음(허리 곧음 표시로는 쓸 만함), 인물이 화면 높이의 절반 이하로 작음 ; 설명·그림 불일치: 설명은 배 쪽으로 당기는데 그림은 턱 밑으로 당김 — 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바를 다리 사이에 두고 발을 어깨너비로 벌려 섭니다. 무릎을 살짝 굽히고 엉덩이를 뒤로 빼며 상체를 45도쯤 숙입니다. 허리를 편 채 손잡이를 잡고 팔을 폅니다. 숨을 내쉬며 팔꿈치를 뒤로 당겨 손잡이를 배 쪽으로 끌어올리고 날개뼈(견갑골)를 모읍니다. 숨을 들이쉬며 팔이 펴질 때까지 천천히 내립니다. 상체를 들썩여 반동으로 당기기 쉬우니 상체 각도를 고정하고 무게를 낮춥니다. 허리가 둥글게 말리면 바로 멈춥니다. 쉽게: 가슴 받침이 있는 로우 기구로 바꾸거나 무게를 줄입니다. 어렵게: 다 당긴 자세에서 1~2초 멈춥니다.
- 설명(en): Straddle the bar with feet shoulder-width apart. Bend your knees slightly and push your hips back until your torso leans to about 45 degrees. Keep your back flat, grip the handle and straighten your arms. Breathe out and drive your elbows back to row the handle toward your stomach, squeezing your shoulder blades. Breathe in and lower slowly until your arms are straight. The torso tends to bob up to swing the weight, so lock the torso angle and use less weight. If your lower back rounds, stop at once. Easier: Switch to a chest-supported row machine or use less weight. Harder: Pause for 1–2 seconds at the top of the pull.

### m_deadlift
- 그림: 수정 — [신규] F2: 바가 무릎 높이에 떠 있는데 두 손은 빈 주먹으로 정강이 쪽에 늘어져 있음 → 손이 무릎 높이의 바를 잡은 모습으로 ; [신규] F2: 팔 전체와 종아리까지 빨강, F1·F3과 칠한 곳이 다름 → 세 장 모두 햄스트링·엉덩이·허리(척추기립근)만 ; [신규] F1: 무릎이 거의 펴지고 엉덩이가 높아 스티프 레그 데드리프트처럼 보임 → 무릎을 더 굽히고 엉덩이를 낮춰 정강이가 바에 닿게 ; [신규] F3: 빨간 수직선이 토막 나고 두 줄로 겹쳐 있으며 바가 선 앞쪽에 있음 → 발 한가운데 위 한 줄로, 세 장 같은 자리에 ; [신규] 애니 a3·a11·a15·a23: 숙인 몸과 선 몸이 겹치고 바가 두 개로 보임 → F2와 F3 사이 중간 원화를 넣고 다시 굽기 ; (참고) [신규] 바에 원판이 없어 정강이 높이에 떠 있음 ; 설명·그림 불일치: 설명은 바를 정강이에 붙여 끌어올리는데 F2는 바와 손이 떨어져 있음 — 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌리고 바가 발 한가운데 위에 오도록 섭니다. 엉덩이를 뒤로 빼고 무릎을 굽혀 바를 어깨너비로 잡고 정강이를 바에 붙입니다. 가슴을 펴 허리를 곧게 만들고 숨을 들이쉬어 배에 힘을 줍니다. 바를 다리에 붙인 채 발바닥으로 바닥을 밀어 일어서고, 다 일어선 뒤 숨을 내쉽니다. 엉덩이를 뒤로 빼며 바를 허벅지와 정강이를 따라 천천히 내립니다. 등이 굽거나 바가 몸에서 멀어지기 쉬우니 그럴 때는 바로 무게를 낮춥니다. 일어선 자세에서 허리를 뒤로 젖히지 않습니다. 쉽게: 바를 받침대 위에 올려 무릎 높이에서 시작합니다. 어렵게: 바가 무릎 바로 아래에 왔을 때 1초 멈춥니다.
- 설명(en): Stand with feet hip-width apart and the bar over the middle of your feet. Push your hips back, bend your knees, grip the bar at shoulder width and bring your shins to the bar. Lift your chest to flatten your back, then breathe in and brace your stomach. Keep the bar against your legs, push the floor away to stand up, and breathe out once you are upright. Push your hips back and lower the bar slowly along your thighs and shins. The back tends to round or the bar drifts away from the body, so drop the weight right away when that happens. Do not lean back at the top. Easier: Start from knee height with the bar on blocks. Harder: Pause for 1 second with the bar just below the knees.

### m_shoulder_press
- 그림: 수정 — [신규] F1~F3: 어깨(삼각근)는 흰색이고 F1·F2는 위팔 앞(이두)·팔뚝, F3은 위팔 뒤(삼두)만 빨강 → 세 장 모두 앞·옆 어깨를 빨강으로, 삼두는 보조로 ; [신규] F1·F2: 손잡이 높이와 팔 모양이 거의 같아 중간 동작이 없음 → F2는 팔꿈치가 반쯤 펴진 모습으로 ; [신규] F3: 잡고 있던 손잡이가 사라지고 기구 위쪽 틀을 잡고 있음, 손잡이가 움직이는 팔에 이어져 있지 않음 → 손과 함께 올라가는 기구 팔을 그리기 ; [신규] F1·F2: 손 옆과 몸통 옆에 짧은 빨간 수직선이 여러 개 있음 → 빼기 ; [신규] 애니 a11·a15: 팔이 반투명하게 둘로 겹침 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 핀으로 무게를 정하고 손잡이가 어깨 높이에 오도록 의자 높이를 맞춥니다. 등과 엉덩이를 등받이에 붙이고 발바닥을 바닥에 댑니다. 손잡이를 잡고 팔꿈치가 손목 바로 아래에 오게 합니다. 숨을 내쉬며 팔이 거의 펴질 때까지 머리 위로 밀어 올립니다. 숨을 들이쉬며 손잡이가 귀 높이에 올 때까지 천천히 내립니다. 허리가 등받이에서 뜨며 젖혀지기 쉬우니 배에 힘을 주고 무게를 낮춥니다. 어깨가 집히듯 아프면 내리는 깊이를 줄입니다. 쉽게: 무게를 한두 칸 낮추고 올리는 범위를 줄입니다. 어렵게: 3초에 걸쳐 내리거나 한 팔씩 밉니다.
- 설명(en): Set the weight with the pin and adjust the seat so the handles sit at shoulder height. Keep your back and hips on the pad and your feet flat on the floor. Grip the handles with your elbows directly under your wrists. Breathe out and press overhead until your arms are almost straight. Breathe in and lower slowly until the handles reach ear height. The lower back tends to arch off the pad, so brace your stomach and use less weight. If your shoulders pinch, lower less deep. Easier: Drop the weight a plate or two and press through a shorter range. Harder: Take 3 seconds to lower or press one arm at a time.

### m_lateral_raise
- 그림: 수정 — [기존] F1~F3: 기구 종목인데 서서 덤벨을 들고 있음 → 기구에 앉아 팔 바깥쪽을 패드에 대고 들어 올리는 모습으로 다시 그리기 ; (참고) [신규] 어깨 높이의 빨간 가로선은 올리는 높이 표시로 쓸 만하고 세 장 위치가 같음, 동작 흐름·빨강(옆 어깨)·애니메이션은 문제없음 ; 설명·그림 불일치: 지금 설명은 기구 세팅이 없어 덤벨 그림과도 맞지만 목록의 기구 값은 머신 — 그림이 틀림(아래 설명은 기구 기준 [추정])
- 자극 부위·난이도 수정: 없음
- 설명(ko): 어깨 관절이 기구 회전축과 같은 높이에 오도록 의자 높이를 맞춥니다. 팔꿈치를 살짝 굽혀 팔 바깥쪽을 패드에 대고 손잡이를 가볍게 잡습니다. 숨을 내쉬며 팔꿈치로 패드를 밀어 팔을 어깨 높이까지 옆으로 들어 올립니다. 숨을 들이쉬며 2~3초에 걸쳐 천천히 내립니다. 어깨를 으쓱하면 목 옆(승모근)에 힘이 실리니 어깨를 내린 채 듭니다. 상체를 흔들어 반동을 쓰게 되면 무게를 낮춥니다. 어깨가 아프면 올리는 높이를 낮춥니다. 쉽게: 무게를 낮추거나 한 팔씩 합니다. 어렵게: 맨 위에서 1~2초 멈춥니다.
- 설명(en): Adjust the seat so your shoulder joints line up with the machine's pivots. Bend your elbows slightly, rest the outside of your arms against the pads and hold the handles lightly. Breathe out and push the pads with your elbows to raise your arms out to shoulder height. Breathe in and lower slowly over 2–3 seconds. Shrugging shifts the work to the side of the neck (traps), so keep your shoulders down as you lift. If you start swinging your torso, use less weight. If your shoulders hurt, raise less high. Easier: Use less weight or lift one arm at a time. Harder: Pause for 1–2 seconds at the top.

### m_rear_delt
- 그림: 수정 — [신규] F1~F3: 패드가 가슴 앞이 아니라 몸 오른쪽 옆에 서 있어 가슴이 패드에 닿지 않고, 다리는 옆모습인데 몸통은 뒷모습이라 허리가 비틀려 보임 → 기구를 마주 보고 앉아 가슴을 패드에 붙인 모습으로 ; [신규] F1~F3: 손잡이가 기구와 이어지지 않은 짧은 막대로 공중에 떠 있음 → 손잡이가 달린 기구 팔과 회전축을 그리기 ; [신규] 애니 a3·a11·a15·a23: 손과 손잡이가 반투명하게 둘로 겹침 → 원화를 고친 뒤 다시 굽기 ; (참고) [신규] 어깨 높이 빨간 가로선은 세 장 위치가 같음, 빨강(뒤쪽 어깨·등 상부)과 팔이 벌어지는 흐름은 맞음 ; 설명·그림 불일치: 설명은 가슴을 패드에 대는데 그림은 패드가 옆에 있음 — 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 손잡이가 어깨 높이에 오도록 의자 높이를 맞춥니다. 기구를 마주 보고 앉아 가슴을 패드에 붙이고 팔을 앞으로 뻗어 손잡이를 잡습니다. 숨을 내쉬며 팔꿈치를 살짝 굽힌 채 팔을 양옆으로 벌려 몸통 옆 선까지 보냅니다. 숨을 들이쉬며 천천히 처음 자리로 돌아옵니다. 어깨를 으쓱하면 목 옆(승모근)에 힘이 실리니 어깨를 내리고 어깨 뒤쪽(후면 삼각근)으로 벌립니다. 가슴이 패드에서 떨어지며 상체가 젖혀지면 무게를 낮춥니다. 어깨가 아프면 벌리는 범위를 줄입니다. 쉽게: 무게를 낮추고 편한 범위까지만 벌립니다. 어렵게: 다 벌린 자세에서 1~2초 멈춥니다.
- 설명(en): Adjust the seat so the handles sit at shoulder height. Sit facing the machine with your chest on the pad and reach forward to hold the handles. Breathe out and, with a slight elbow bend, sweep your arms out to the sides until they are in line with your torso. Breathe in and return slowly to the start. Shrugging shifts the work to the side of the neck (traps), so keep your shoulders down and open with the back of the shoulders (rear delts). If your chest lifts off the pad and you lean back, use less weight. If your shoulders hurt, open less far. Easier: Use less weight and open only as far as is comfortable. Harder: Pause for 1–2 seconds with the arms fully open.

### m_triceps_pushdown
- 그림: 수정 — [신규] 애니 a3·a11·a15·a23: 팔과 바가 반투명하게 둘로 겹침 → 중간 원화를 보태거나 다시 굽기 ; [신규] F1: 바가 턱·쇄골 높이까지 올라와 시작 자세가 너무 높음 → 바를 가슴 높이에, 팔뚝이 바닥과 나란한 높이보다 조금 위에 오게 ; [신규] F1~F3: 몸통 앞뒤로 빨간 수직선이 두 줄씩 있고 장마다 길이·자리가 다름(균형·바 경로 종목이 아님) → 빼기 ; (참고) 기구·그립·빨강(삼두)과 F2→F3 흐름은 맞음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 도르래를 머리 위 높이에 두고 바를 손등이 위로 오게 어깨너비로 잡습니다. 발을 골반 너비로 벌리고 상체를 살짝 숙여 팔꿈치를 옆구리에 붙입니다. 숨을 내쉬며 팔이 완전히 펴질 때까지 바를 허벅지 쪽으로 눌러 내립니다. 숨을 들이쉬며 바가 가슴 높이에 올 때까지 천천히 올립니다. 팔꿈치가 앞뒤로 흔들리기 쉬우니 위팔을 몸통에 고정합니다. 어깨와 상체로 누르게 되면 무게를 낮춥니다. 팔꿈치나 손목이 아프면 범위를 줄입니다. 쉽게: 무게를 낮추거나 줄(로프) 손잡이로 바꿉니다. 어렵게: 다 편 자세에서 1초 멈추고 3초에 걸쳐 올립니다.
- 설명(en): Set the pulley above head height and grip the bar at shoulder width, palms facing down. Stand with feet hip-width apart, lean forward slightly and pin your elbows to your sides. Breathe out and push the bar down toward your thighs until your arms are fully straight. Breathe in and let the bar rise slowly to chest height. Elbows tend to drift forward and back, so keep your upper arms fixed against your torso. If you start pushing with your shoulders and body, use less weight. If your elbows or wrists hurt, shorten the range. Easier: Use less weight or switch to a rope handle. Harder: Pause for 1 second at full extension and take 3 seconds to return.

### m_biceps_curl
- 그림: 수정 — [신규] F2·F3: 두 장 모두 바가 어깨 높이라 거의 같은 그림 → F2는 팔뚝이 바닥과 나란한 중간 자세로 ; [신규] F1~F3: 바닥 도르래는 있는데 줄이 바에 이어지지 않아 바가 공중에 떠 있음 → 도르래에서 바 가운데로 줄을 잇기 ; [신규] F1~F3: 몸 앞뒤의 빨간 수직선이 장마다 길이가 다름(균형·바 경로 종목이 아님) → 빼기 ; [신규] 애니 a3·a23: 팔과 바가 반투명하게 겹침 → 원화를 고친 뒤 다시 굽기 ; (참고) 빨강은 이두와 팔뚝까지 칠해져 있음(목록은 이두만)
- 자극 부위·난이도 수정: 없음
- 설명(ko): 도르래를 맨 아래에 두고 바를 손바닥이 위로 오게 어깨너비로 잡습니다. 기구 앞에 곧게 서서 팔을 펴고 팔꿈치를 옆구리에 붙입니다. 숨을 내쉬며 팔꿈치를 고정한 채 바를 어깨 앞까지 말아 올립니다. 숨을 들이쉬며 팔이 거의 펴질 때까지 2~3초에 걸쳐 내립니다. 팔꿈치가 앞으로 나가면 어깨가 대신 일하니 팔꿈치를 옆구리에 둡니다. 허리를 젖혀 반동을 쓰게 되면 무게를 낮춥니다. 손목이 아프면 굽은 바나 줄(로프) 손잡이로 바꿉니다. 쉽게: 무게를 낮추고 한 번씩 천천히 합니다. 어렵게: 맨 위에서 1초 멈추고 3초에 걸쳐 내립니다.
- 설명(en): Set the pulley at the bottom and grip the bar at shoulder width, palms facing up. Stand tall in front of the machine with arms straight and elbows at your sides. Breathe out and curl the bar up to the front of your shoulders with your elbows fixed. Breathe in and lower over 2–3 seconds until your arms are almost straight. If your elbows drift forward the shoulders take over, so keep them at your sides. If you lean back to swing the weight, use less weight. If your wrists hurt, switch to a curved bar or a rope handle. Easier: Use less weight and take each rep slowly. Harder: Pause for 1 second at the top and take 3 seconds to lower.

### m_dip_machine
- 그림: 수정 — [신규] F1~F3: 손잡이가 기구와 이어지지 않은 굽은 막대로 공중에 떠 있고 기구 팔·무게 뭉치가 없음 → 틀에서 나온 기구 팔 끝에 손잡이를 달기 ; [신규] F1: 손이 어깨 위·귀 옆까지 올라가 숄더 프레스 시작 자세처럼 보임 → 손을 가슴 옆 높이에, 팔꿈치는 직각으로 뒤를 향하게 ; [신규] 애니 a3·a11·a15·a23: 팔과 손잡이가 반투명하게 둘로 겹침 → 원화를 고친 뒤 다시 굽기 ; (참고) [신규] 등받이를 따라 가는 빨간 선이 있음, 빨강(삼두·가슴·앞 어깨)과 내려 누르는 흐름은 맞음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 앉았을 때 손잡이가 가슴 옆 높이에 오도록 의자 높이를 맞춥니다. 등과 엉덩이를 등받이에 붙이고 손바닥이 서로 마주 보게 손잡이를 잡습니다. 숨을 내쉬며 팔이 거의 펴질 때까지 손잡이를 엉덩이 옆으로 눌러 내립니다. 숨을 들이쉬며 팔꿈치가 직각이 될 때까지 천천히 올립니다. 어깨가 귀 쪽으로 솟기 쉬우니 어깨를 내리고 가슴을 폅니다. 엉덩이가 의자에서 뜨면 무게를 낮춥니다. 어깨 앞쪽이 아프면 올리는 높이를 줄입니다. 쉽게: 무게를 낮추고 편한 범위만 움직입니다. 어렵게: 다 편 자세에서 1초 멈추고 3초에 걸쳐 올립니다.
- 설명(en): Adjust the seat so the handles sit beside your chest when seated. Keep your back and hips on the pad and grip the handles with palms facing each other. Breathe out and push the handles down beside your hips until your arms are almost straight. Breathe in and let them rise slowly until your elbows reach 90 degrees. Shoulders tend to hike toward the ears, so keep them down and lift your chest. If your hips lift off the seat, use less weight. If the front of your shoulders hurts, let the handles rise less high. Easier: Use less weight and move only through a comfortable range. Harder: Pause for 1 second at full extension and take 3 seconds to return.

### m_preacher_curl
- 그림: 수정 — [신규] F1~F3: 머신 종목인데 프리처 벤치에서 육각 덤벨 모양의 짧은 바를 들고 있음 → 패드 앞에 손잡이 달린 기구 팔과 무게 뭉치가 있는 프리처 컬 머신으로(또는 목록의 이름·기구를 프리처 벤치 컬로 바꾸기) ; [신규] F2: 덤벨 머리가 세 개로 그려짐, F1·F3과 무게 모양도 다름 → 세 장 같은 기구로 통일 ; [신규] F2·F3: 두 장 모두 팔뚝이 거의 수직이라 같은 그림 → F2는 팔뚝이 절반쯤 올라온 자세로 ; [신규] F1~F3: 몸 앞뒤에 빨간 수직선이 두 줄씩 있음(균형·바 경로 종목이 아님) → 빼기 ; [신규] 애니 a3·a23: 팔과 무게가 반투명하게 겹침 → 원화를 고친 뒤 다시 굽기 ; 설명·그림 불일치: 이름·설명은 머신인데 그림은 벤치와 자유 무게 — 그림이 틀림 [추정]
- 자극 부위·난이도 수정: 자극 부위: 이두(상완이두근), 상완근 / 난이도: 1 — "이두 아래쪽"은 따로 떨어진 부위가 아니라 표현이 부정확함 [추정]
- 설명(ko): 앉았을 때 겨드랑이가 패드 위쪽 끝에 닿도록 의자 높이를 맞춥니다. 위팔 뒤쪽을 패드에 붙이고 손바닥이 위로 오게 손잡이를 잡습니다. 숨을 내쉬며 팔뚝이 수직에 가까워질 때까지 손잡이를 말아 올립니다. 숨을 들이쉬며 팔이 거의 펴질 때까지 2~3초에 걸쳐 내립니다. 위팔이나 엉덩이가 들리기 쉬우니 위팔을 패드에 붙이고 무게를 낮춥니다. 맨 아래에서 팔을 툭 떨어뜨리지 않고 끝까지 힘을 준 채 내립니다. 팔꿈치 안쪽이 아프면 내리는 범위를 줄입니다. 쉽게: 무게를 낮추고 팔이 다 펴지기 조금 전에 다시 올립니다. 어렵게: 맨 위에서 1초 멈추거나 한 팔씩 합니다.
- 설명(en): Adjust the seat so your armpits rest at the top edge of the pad. Keep the backs of your upper arms on the pad and grip the handles with palms facing up. Breathe out and curl the handles up until your forearms are close to vertical. Breathe in and lower over 2–3 seconds until your arms are almost straight. Upper arms or hips tend to lift, so keep your upper arms on the pad and use less weight. Do not let your arms drop at the bottom; stay tight all the way down. If the inside of your elbows hurts, lower less far. Easier: Use less weight and start the next curl just before your arms are fully straight. Harder: Pause for 1 second at the top or curl one arm at a time.

### m_leg_press
- 그림: 수정 — [신규] F2·F3: 두 장이 같은 그림(무릎을 깊이 접은 자세) → 다리 편 자세, 절반, 무릎 직각의 세 단계로 ; [신규] F1→F2: 무릎이 접히는데 발판과 의자가 제자리라 정강이 길이가 줄어 보임 → 무릎이 접힐수록 발판(또는 의자)이 몸 쪽으로 움직이게 ; [신규] F2·F3: 무릎이 직각보다 훨씬 깊이 가슴까지 접힘 → 무릎 직각쯤에서 멈춘 모습으로 ; (참고) 기구·빨강(허벅지 앞·엉덩이·허벅지 뒤)·인물 크기는 맞고 애니메이션 잔상은 눈에 띄지 않음 ; 설명·그림 불일치: 설명은 무릎 90도까지인데 그림은 더 깊음 — 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 등받이 각도를 맞추고 엉덩이와 등을 패드에 붙여 앉습니다. 발을 어깨너비로 발판 가운데에 올리고 발끝을 살짝 바깥으로 둡니다. 발판을 살짝 밀어 안전 걸쇠를 풀고 옆 손잡이를 잡습니다. 숨을 들이쉬며 무릎이 직각쯤 될 때까지 천천히 내립니다. 숨을 내쉬며 발바닥 전체로 밀어 다리가 거의 펴질 때까지 올립니다. 무릎이 안쪽으로 모이기 쉬우니 무릎을 발끝과 같은 방향으로 벌립니다. 엉덩이가 패드에서 말려 뜨면 허리에 부담이 가니 그 깊이에서 멈춥니다. 쉽게: 무게를 낮추고 내려가는 깊이를 줄입니다. 어렵게: 맨 아래에서 1~2초 멈추거나 한 다리씩 합니다.
- 설명(en): Set the backrest angle and sit with your hips and back against the pad. Place your feet shoulder-width apart in the middle of the platform, toes turned slightly out. Push the platform up a little to release the safety catches and hold the side handles. Breathe in and lower slowly until your knees reach about 90 degrees. Breathe out and push with your whole foot until your legs are almost straight. Knees tend to cave in, so press them out in line with your toes. If your hips curl up off the pad, your lower back takes the load, so stop at that depth. Easier: Use less weight and lower less deep. Harder: Pause for 1–2 seconds at the bottom or press one leg at a time.

### m_leg_extension
- 그림: 수정 — [신규] 애니 a3·a11·a15·a23: 정강이와 패드가 반투명하게 둘로 겹침 → 중간 원화를 보태거나 다시 굽기 ; [신규] F3: 패드를 잇는 기구 팔이 사라지고 무게 뭉치가 발 아래 상자 모양으로 바뀌어 F1·F2와 기구가 다름 → F1·F2와 같은 기구 팔·무게 뭉치로 ; [신규] F1~F3: 무릎에서 패드로 가는 비스듬한 가는 빨간 선이 있음 → 빼기 ; (참고) 자세·패드 위치·빨강(허벅지 앞)·세 장의 흐름은 맞음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 무릎 관절이 기구 회전축과 나란하도록 등받이를 앞뒤로 맞춥니다. 패드가 발목 바로 위 정강이에 오게 맞추고 옆 손잡이를 잡습니다. 숨을 내쉬며 다리가 곧게 펴질 때까지 들어 올립니다. 맨 위에서 허벅지 앞(대퇴사두근)에 힘을 준 채 1초 멈춥니다. 숨을 들이쉬며 2~3초에 걸쳐 내립니다. 다리를 차올리듯 반동을 쓰면 엉덩이가 뜨니 엉덩이를 의자에 붙이고 무게를 낮춥니다. 무릎이 아프면 펴는 범위를 줄입니다. 쉽게: 무게를 낮추고 아프지 않은 범위만 폅니다. 어렵게: 한 다리씩 하거나 4초에 걸쳐 내립니다.
- 설명(en): Slide the backrest so your knee joints line up with the machine's pivot. Set the pad on your shins just above the ankles and hold the side handles. Breathe out and lift until your legs are straight. Hold for 1 second at the top with the front of your thighs (quads) tight. Breathe in and lower over 2–3 seconds. Kicking the weight up lifts your hips, so keep your hips on the seat and use less weight. If your knees hurt, extend through a shorter range. Easier: Use less weight and extend only as far as is pain-free. Harder: Do one leg at a time or take 4 seconds to lower.

### m_leg_curl
- 그림: 수정 — [신규] F1·F3: 빨강이 틀림 — F1은 정강이·종아리만, F3은 허벅지 위쪽(대퇴사두)과 종아리가 빨강이고 허벅지 뒤(햄스트링)는 F2에만 조금 → 세 장 모두 허벅지 뒤만 빨강 ; [신규] F1~F3: 둥근 패드가 정강이 앞·발목 위에 얹혀 레그 익스텐션 자리이고 F3에서는 정강이 앞에 있음, 허벅지 누름 패드도 없음 → 패드를 발목 위 종아리 뒤쪽에 대고 무릎 위에 허벅지 패드를 그리기 ; [신규] F1·F2: 다리 각도가 거의 같아 중간 동작이 없음 → F2는 무릎이 절반쯤 접힌 자세로 ; [신규] F3: 뒷머리에 묶은 머리가 생겨 F1·F2와 인물이 다름 → 같은 머리 모양으로 ; [신규] F2: 허벅지에서 패드로 가는 비스듬한 빨간 선 → 빼기 ; [신규] 애니 a11·a15·a23: 다리와 패드가 반투명하게 겹침 → 원화를 고친 뒤 다시 굽기 ; 설명·그림 불일치: 설명의 "발목 위쪽"은 종아리 뒤쪽을 말하는데 그림은 정강이 앞쪽 — 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 무릎 관절이 기구 회전축과 나란하도록 등받이를 맞춥니다. 아래 패드를 발목 바로 위 종아리 뒤쪽에 대고 허벅지 패드를 무릎 위쪽에 내려 고정합니다. 옆 손잡이를 잡고 등을 등받이에 붙입니다. 숨을 내쉬며 무릎을 접어 발뒤꿈치를 의자 아래로 끝까지 당깁니다. 숨을 들이쉬며 다리가 거의 펴질 때까지 2~3초에 걸쳐 돌아옵니다. 엉덩이가 들리거나 허리가 젖혀지기 쉬우니 엉덩이를 의자에 붙이고 무게를 낮춥니다. 허벅지 뒤나 무릎 뒤가 날카롭게 당기면 멈추고 범위를 줄입니다. 쉽게: 무게를 낮추고 편한 범위만 접습니다. 어렵게: 다 접은 자세에서 1초 멈추거나 한 다리씩 합니다.
- 설명(en): Set the backrest so your knee joints line up with the machine's pivot. Place the lower pad behind your calves just above the ankles and lock the thigh pad down just above your knees. Hold the side handles and keep your back on the backrest. Breathe out and bend your knees to pull your heels under the seat as far as they go. Breathe in and return over 2–3 seconds until your legs are almost straight. Hips tend to lift or the lower back arches, so keep your hips on the seat and use less weight. If you feel a sharp pull behind the thigh or knee, stop and shorten the range. Easier: Use less weight and curl only through a comfortable range. Harder: Pause for 1 second fully curled or do one leg at a time.

### m_smith_squat
- 그림: 수정 — [신규] 애니 a3·a23: 선 몸과 앉은 몸이 겹쳐 두 사람처럼 보이고 빨간 선이 구불거림 → F1과 F2 사이 중간 원화를 넣고 다시 굽기 ; [신규] F1~F3: 기둥이 하나뿐이고 바가 양쪽 레일에 끼워져 있지 않음, F2·F3에서는 바가 비스듬히 놓여 오른손이 쇄골 앞에서 잡고 있음 [추정] → 양쪽 레일에 걸린 바를 목 뒤 어깨 근육(승모근) 위에 올린 모습으로 ; [신규] F2: 이미 허벅지가 바닥과 나란해 F3과 거의 같고 종아리가 빨강 → F2는 절반 깊이로, 종아리 빨강 빼기 ; [신규] F1~F3: 빨간 수직선이 바가 아니라 발끝 앞에 서 있음 → 바가 오르내리는 레일 선 위로 옮기기 ; (참고) 빨강(허벅지 앞·엉덩이)과 발을 조금 앞에 둔 자세는 맞음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바를 어깨보다 조금 낮은 높이에 걸어 두고 그 아래로 들어가 목 뒤 어깨 근육(승모근) 위에 올립니다. 발을 어깨너비로 벌려 바보다 반 걸음 앞에 둡니다. 바를 살짝 들어 손목을 돌려 걸쇠를 풉니다. 숨을 들이쉬며 엉덩이를 뒤로 빼고 허벅지가 바닥과 나란해질 때까지 앉습니다. 숨을 내쉬며 발바닥 전체로 바닥을 밀어 일어납니다. 무릎이 안쪽으로 모이기 쉬우니 무릎을 발끝과 같은 방향으로 벌립니다. 허리가 둥글게 말리면 그 깊이에서 멈춥니다. 쉽게: 무게 없이 바만 메고 절반 깊이까지 앉습니다. 어렵게: 앉은 자세에서 2초 멈추거나 무게를 올립니다.
- 설명(en): Rack the bar a little below shoulder height, step under it and rest it on the muscle at the base of your neck (upper traps). Set your feet shoulder-width apart, half a step in front of the bar. Lift the bar slightly and rotate your wrists to unhook it. Breathe in, sit your hips back and lower until your thighs are parallel to the floor. Breathe out and push the floor away with your whole foot to stand. Knees tend to cave in, so press them out in line with your toes. If your lower back starts to round, stop at that depth. Easier: Use the empty bar and squat to half depth. Harder: Pause for 2 seconds at the bottom or add weight.

### m_hip_thrust
- 그림: 수정 — [신규] F1~F3: 날개뼈가 아니라 머리(모자)만 벤치에 얹혀 있고 어깨와 등은 공중에 떠 있어 목으로 버티는 모습 → 날개뼈 아래쪽을 벤치 모서리에 걸치고 머리는 벤치 위로 나오게 ; [신규] F1~F3: 두 손은 바닥을 짚고 작은 덤벨 하나가 골반 위에 잡는 손 없이 얹혀 있음 → 골반 접히는 곳에 올린 바(또는 덤벨)를 두 손으로 잡은 모습으로 ; [신규] F1: 엉덩이가 이미 높이 떠 있어 F3까지 움직임이 작음 → F1은 엉덩이가 바닥 가까이 내려간 자세로 ; [신규] F2·F3: 허벅지 빨강이 뒤쪽(햄스트링)보다 위·바깥쪽에 칠해진 것으로 보임 [추정] → 엉덩이와 허벅지 뒤쪽에 ; [신규] 애니 a11·a15: 골반과 허벅지가 반투명하게 겹침 → 원화를 고친 뒤 다시 굽기 ; (참고) [신규] 발뒤꿈치의 짧은 빨간 수직선과 F3의 가로선은 정렬 표시로 쓸 만함 ; 설명·그림 불일치: 설명은 견갑골을 벤치에 걸치는데 그림은 머리를 얹음 — 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 벤치 앞에 앉아 날개뼈(견갑골) 아래쪽을 벤치 모서리에 걸칩니다. 무게를 골반이 접히는 곳에 올리고 두 손으로 잡습니다. 발은 어깨너비로 벌려, 다 올렸을 때 정강이가 바닥과 수직이 되는 자리에 둡니다. 숨을 내쉬며 발뒤꿈치로 바닥을 밀어 어깨에서 무릎까지 일직선이 될 때까지 골반을 올립니다. 맨 위에서 엉덩이(대둔근)를 1초 조인 뒤 숨을 들이쉬며 천천히 내립니다. 허리를 젖혀 높이를 채우기 쉬우니 턱을 당기고 갈비뼈를 내린 채 엉덩이 힘으로만 올립니다. 머리와 목이 아니라 등 위쪽으로 벤치를 누릅니다. 쉽게: 무게 없이 하거나 바닥에 누워서 합니다. 어렵게: 무게를 올리거나 한 다리로 합니다.
- 설명(en): Sit in front of the bench and hook the bottom of your shoulder blades over its edge. Place the weight in the crease of your hips and hold it with both hands. Set your feet shoulder-width apart where your shins will be vertical at the top. Breathe out and drive through your heels to lift your hips until shoulders to knees form a straight line. Squeeze your glutes for 1 second at the top, then breathe in and lower slowly. It is easy to arch the lower back to gain height, so tuck your chin, keep your ribs down and lift with your glutes only. Press into the bench with your upper back, not your head and neck. Easier: Do it without weight or lying on the floor. Harder: Add weight or use one leg.

### m_calf_raise
- 그림: 수정 — [신규] F1~F3: 발바닥 전체가 발판 위에 있고 뒤꿈치가 발판 아래로 내려가는 장면이 없음 → 앞꿈치만 발판 끝에 올리고 F1은 뒤꿈치가 발판보다 낮게 ; [신규] F3: 뒤꿈치가 F2보다 다시 내려와 순서가 평평→올림→내림 → F3이 가장 높이 든 자세가 되게 ; [신규] F1~F3: 종아리와 함께 허벅지까지 빨강 → 종아리(비복근·가자미근)만 ; [신규] F1~F3: 머신 종목인데 기구 없이 목에 건 말굽 모양 패드만 있고 손은 허리에 있음 → 어깨 패드가 기구 팔에 이어지고 손잡이를 잡은 모습으로 ; (참고) 앞쪽 빨간 수직선은 세 장 위치가 같고 애니메이션 잔상은 눈에 띄지 않음 ; 설명·그림 불일치: 설명은 앞꿈치만 올리고 뒤꿈치를 충분히 내리는데 그림은 발 전체를 올림 — 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 어깨 패드가 어깨 바로 위에 오도록 높이를 맞춥니다. 발 앞꿈치만 발판 끝에 골반 너비로 올리고 손잡이를 잡습니다. 무릎을 살짝만 굽힌 채 숨을 내쉬며 뒤꿈치를 최대한 높이 들어 1초 멈춥니다. 숨을 들이쉬며 뒤꿈치가 발판보다 아래로 내려갈 때까지 천천히 내립니다. 통통 튀기듯 빠르게 하기 쉬우니 맨 아래에서 잠깐 멈춥니다. 발목이 바깥으로 꺾이기 쉬우니 엄지발가락 아래쪽으로 발판을 누릅니다. 발뒤꿈치 위 힘줄(아킬레스건)이 아프면 내리는 깊이를 줄입니다. 쉽게: 무게 없이 바닥이나 계단 끝에서 벽을 잡고 합니다. 어렵게: 맨 위에서 2초 멈추거나 한 발씩 합니다.
- 설명(en): Set the shoulder pads so they sit just above your shoulders. Place only the balls of your feet on the edge of the platform, hip-width apart, and hold the handles. With knees only slightly bent, breathe out and raise your heels as high as you can, then hold for 1 second. Breathe in and lower slowly until your heels drop below the platform. It is easy to bounce quickly, so pause briefly at the bottom. Ankles tend to roll outward, so press into the platform under your big toes. If the tendon above your heel (Achilles) hurts, lower less deep. Easier: Do it without weight on the floor or a step edge while holding a wall. Harder: Hold for 2 seconds at the top or do one leg at a time.

### m_hack_squat
- 그림: 수정 — [기존] F1~F3: 뒤로 기대앉아 발판을 미는 레그 프레스 모양 → 비스듬한 썰매 패드에 등을 대고 어깨 패드 아래에 서서, 아래쪽 고정 발판을 딛고 몸이 오르내리는 핵 스쿼트 기구로 ; [신규] F2·F3: 두 장이 같은 그림 → 선 자세, 절반, 허벅지가 발판과 나란한 자세의 세 단계로 ; [신규] F1~F3: m_leg_press 그림에 어깨 패드만 더한 것과 같고 무릎이 접혀도 발판·의자가 제자리 → 기구를 새로 그리면서 썰매가 내려오게 ; (참고) 빨강(허벅지 앞·엉덩이)은 맞고 애니메이션 잔상은 눈에 띄지 않음 ; 설명·그림 불일치: 설명은 등을 패드에 붙이고 앉았다 일어서는데 그림은 발판을 밀어 냄 — 그림이 틀림
- 자극 부위·난이도 수정: 자극 부위: 그대로 / 난이도: 2 — 궤도가 고정된 기구라 같은 묶음의 스미스 머신 스쿼트(2)와 비슷한 수준 [추정]
- 설명(ko): 등과 머리를 패드에 붙이고 어깨를 어깨 패드 아래에 넣습니다. 발을 어깨너비로 발판 가운데에 두고 발끝을 살짝 바깥으로 둡니다. 다리를 펴서 옆의 안전 손잡이를 풉니다. 숨을 들이쉬며 허벅지가 발판과 나란해질 때까지 천천히 앉습니다. 숨을 내쉬며 발바닥 전체로 밀어 다리가 거의 펴질 때까지 올라옵니다. 무릎이 안쪽으로 모이기 쉬우니 무릎을 발끝과 같은 방향으로 벌립니다. 뒤꿈치가 뜨거나 무릎이 아프면 발을 조금 앞에 두고 깊이를 줄입니다. 쉽게: 무게를 달지 않고 절반 깊이까지만 앉습니다. 어렵게: 앉은 자세에서 2초 멈추거나 3초에 걸쳐 내려갑니다.
- 설명(en): Press your back and head against the pad and tuck your shoulders under the shoulder pads. Place your feet shoulder-width apart in the middle of the platform, toes turned slightly out. Straighten your legs and release the safety handles at your sides. Breathe in and lower slowly until your thighs are parallel to the platform. Breathe out and push with your whole foot until your legs are almost straight. Knees tend to cave in, so press them out in line with your toes. If your heels lift or your knees hurt, move your feet a little forward and squat less deep. Easier: Use no added weight and squat to half depth. Harder: Pause for 2 seconds at the bottom or take 3 seconds to lower.

### m_abductor
- 그림: 수정 — [신규] F3: F1·F2의 작은 원통 패드 기구가 F3에서 큰 네모 패드와 다른 손잡이가 달린 다른 기구로 바뀜 → 세 장 모두 같은 기구(무릎 바깥에 패드)로 다시 그리기 ; [신규] F1·F2: 두 장이 거의 같고 다리가 조금밖에 벌어지지 않으며 원통 패드가 무릎 안쪽·바깥쪽에 뒤섞여 있음 → F1 모은 자세, F2 절반, F3 끝까지 벌린 자세로 나누고 패드는 무릎 바깥에만 ; [신규] F1~F3: 빨강이 F1·F2는 한쪽 엉덩이 옆에만, F3은 양쪽 허벅지 위쪽에 칠해져 장마다 다름 → 세 장 모두 양쪽 엉덩이 옆(중둔근)으로 통일 ; [신규] 애니 a26~a49: 큰 패드가 갑자기 생겼다가 a49에서 녹아 사라지고, a9·a60·a66은 엉덩이 빨강이 유난히 진하게 번쩍임 → 원화를 맞춘 뒤 다시 굽기 ; 설명·그림 불일치: 설명은 벌리기와 모으기 둘 다인데 그림은 벌리기만 있음(그림이 한 가지만 다루며 자극 부위의 내전근은 그림에 없음)
- 자극 부위·난이도 수정: 없음
- 설명(ko): 등받이에 등과 엉덩이를 붙이고 앉아 패드가 무릎 바깥쪽에 닿게 맞춥니다. 무게 핀을 가볍게 꽂고 양손으로 옆 손잡이를 잡습니다. 숨을 내쉬며 무릎으로 패드를 밀어 다리를 벌리고 끝에서 1초 멈춥니다. 숨을 들이쉬며 무게판이 닿기 직전까지 천천히 모읍니다. 반동으로 튕기기 쉬우니 등을 등받이에 붙인 채 느리게 움직입니다. 엉덩이 관절(고관절)이 집히듯 아프면 벌리는 범위를 줄입니다. 모으기(허벅지 안쪽, 내전근)는 패드를 무릎 안쪽에 두고 같은 요령으로 다리를 모읍니다. 쉽게: 무게를 한 칸 낮추고 벌리는 범위를 줄입니다. 어렵게: 벌린 끝에서 2~3초 버티거나 돌아오는 길을 3초로 늦춥니다.
- 설명(en): Sit with your back and hips against the pad and set the leg pads against the outside of your knees. Pick a light pin setting and hold the side handles. Breathe out and push the pads apart with your knees, then pause for 1 second at the end. Breathe in and bring the legs back slowly until the plates almost touch. It is easy to bounce, so keep your back on the pad and move slowly. If your hip joint pinches or hurts, open less wide. For the closing version (inner thighs, adductors), set the pads inside your knees and squeeze the legs together the same way. Easier: Drop the weight one step and open less wide. Harder: Hold the open position for 2-3 seconds or take 3 seconds on the way back.

### m_rdl
- 그림: 수정 — [신규] F1~F3: 옆모습인데 바가 몸 앞뒤 방향으로 놓인 짧은 막대로 그려져 한 손으로 가운데를 쥔 것처럼 보임 → 바 끝 단면과 원판이 보이게, 두 손으로 잡은 모습으로 ; [신규] F2·F3: 뒤통수에서 등으로, 턱에서 허벅지로 엉뚱한 빨간 사선이 그어져 있음 → 지우기 ; [신규] F1~F3: 빨간 수직선이 발끝 앞 허공에 있고 F3은 바가 정강이에서 떨어져 있음 → 수직선은 발 가운데 위, 바는 다리에 붙이기 ; [신규] F3: 인물이 화면 아래쪽 절반에 몰려 작게 보임 → 인물을 키우기 ; [신규] F1~F3: 배경이 단색이 아니라 거친 벽 무늬 → 밝은 회색 단색으로 ; [신규] 애니 a2~a23: 프레임 사이를 겹쳐 녹이는 방식이라 상체와 바가 둘로 겹친 유령이 계속 보임 → 중간 동작을 그려 다시 굽기 ; (참고) 기구 분류는 machine 인데 그림과 설명은 원판 없는 맨 바임
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌리고 서서 바를 어깨너비로 위에서 잡아 허벅지 앞에 둡니다. 무릎을 살짝 굽힌 채 고정하고 가슴을 폅니다. 숨을 들이쉬며 엉덩이를 뒤로 밀고 바를 허벅지와 정강이에 스치듯 내립니다. 허벅지 뒤(햄스트링)가 팽팽하게 당기는 곳, 보통 무릎 바로 아래에서 멈춥니다. 숨을 내쉬며 엉덩이(대둔근)를 앞으로 밀어 똑바로 섭니다. 허리가 둥글게 말리거나 바가 몸에서 멀어지기 쉬우니 등을 곧게 펴고 바를 다리에 붙입니다. 허리가 아프면 멈추고 내려가는 깊이를 줄입니다. 쉽게: 빈 바나 가벼운 덤벨로 무릎 높이까지만 내립니다. 어렵게: 내려가는 길을 3초로 늦추거나 무게를 올립니다.
- 설명(en): Stand with feet hip-width apart and hold the bar overhand at shoulder width in front of your thighs. Keep a slight, fixed bend in your knees and lift your chest. Breathe in, push your hips back and slide the bar down your thighs and shins. Stop where the back of your thighs (hamstrings) feels tight, usually just below the knees. Breathe out and drive your hips (glutes) forward to stand tall. The lower back tends to round and the bar drifts away, so keep your back flat and the bar against your legs. If your lower back hurts, stop and lower less far. Easier: Use an empty bar or light dumbbells and lower only to knee height. Harder: Take 3 seconds on the way down or add weight.

### m_ab_crunch
- 그림: 통과 — (참고) [신규] F1~F3: 균형·바 경로 종목이 아닌데 배에서 의자 아래로 빨간 수직선이 있음(애니메이션에서는 보이지 않음) ; (참고) [신규] F1·F2 차이가 작고 F3은 등을 말기보다 엉덩이 관절에서 숙인 모습에 가까움
- 자극 부위·난이도 수정: 없음
- 설명(ko): 의자 높이를 손잡이가 가슴 앞에 오도록 맞추고 무게 핀을 가볍게 꽂습니다. 정강이를 아래 롤러 뒤에 대고 양손으로 가슴 앞 손잡이를 잡습니다. 숨을 내쉬며 배(복직근)를 조여 명치를 골반 쪽으로 당기듯 등을 둥글게 맙니다. 팔꿈치가 허벅지 쪽으로 내려온 곳에서 1초 멈춥니다. 숨을 들이쉬며 무게판이 닿기 직전까지 천천히 돌아옵니다. 팔로 손잡이를 끌어내리거나 엉덩이 관절만 접어 숙이기 쉬우니 팔은 고정하고 배를 접는다는 느낌으로 움직입니다. 허리나 목이 아프면 멈추고 무게와 범위를 줄입니다. 쉽게: 무게를 낮추고 절반만 말아 내립니다. 어렵게: 말아 내린 자세에서 2초 버티고 3초에 걸쳐 돌아옵니다.
- 설명(en): Set the seat so the handles sit in front of your chest and pick a light pin setting. Hook your shins behind the lower rollers and hold the handles at your chest. Breathe out, tighten your abs and round your back as if pulling your ribs toward your hips. Pause for 1 second where your elbows have come down toward your thighs. Breathe in and return slowly until the plates almost touch. It is easy to pull with the arms or just fold at the hips, so keep the arms fixed and think of folding your belly. If your lower back or neck hurts, stop and reduce the weight and range. Easier: Lower the weight and curl only halfway down. Harder: Hold the curled position for 2 seconds and take 3 seconds to return.

### m_back_extension
- 그림: 수정 — [신규] F1~F3: 인물이 기구에 거꾸로 올라가 있음 — 골반 패드가 엉덩이와 허벅지 뒤에 있고 몸 앞에는 받침이 없어 실제로는 앞으로 쓰러지는 자세 → 허벅지 앞을 패드에 대고 발뒤꿈치를 롤러 아래에 건 엎드린 방향으로 다시 그리기 ; [신규] F1·F2: 무릎이 깊게 굽어 있고 두 장이 거의 같으며 상체가 충분히 내려가지 않음 → 다리는 편 채 F1은 엉덩이에서 깊이 숙인 자세, F2는 절반 올라온 자세로 ; [신규] F3: 등과 엉덩이를 따라 빨간 곡선과 사선이 그어져 있음(F1·F2에는 없음) → 지우기 ; [신규] 애니 a11·a15: 상체와 다리가 둘로 겹친 유령 → 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 골반 패드의 윗선이 골반뼈 바로 아래에 오도록 패드 높이를 맞춥니다. 허벅지 앞을 패드에 대고 발뒤꿈치를 롤러 아래에 건 뒤 팔을 가슴 앞에 포갭니다. 숨을 들이쉬며 등을 편 채 엉덩이 관절을 접어 상체를 천천히 숙입니다. 숨을 내쉬며 엉덩이(대둔근)와 허리(척추기립근)에 힘을 주어 머리부터 발끝까지 일직선이 될 때까지만 올립니다. 끝에서 허리를 뒤로 꺾어 젖히기 쉬우니 일직선에서 멈춥니다. 반동으로 튕겨 올리지 않고 2초에 걸쳐 올립니다. 허리가 아프거나 다리가 저리면 멈추고 숙이는 범위를 줄입니다. 쉽게: 숙이는 범위를 절반으로 줄입니다. 어렵게: 가슴 앞에 원판을 안거나 위에서 2초 멈춥니다.
- 설명(en): Set the hip pad so its top edge sits just below your hip bones. Rest the front of your thighs on the pad, hook your heels under the rollers and cross your arms on your chest. Breathe in and, with a flat back, fold at the hips to lower your torso slowly. Breathe out, squeeze your glutes and lower back (erectors) and rise only until your body is a straight line from head to heels. It is easy to arch backward at the top, so stop at the straight line. Do not bounce up; take 2 seconds to rise. If your lower back hurts or your legs tingle, stop and lower less far. Easier: Cut the lowering range in half. Harder: Hug a weight plate to your chest or pause for 2 seconds at the top.

### m_cable_woodchop
- 그림: 수정 — [신규] F3: 끝 자세가 아님 — 손잡이를 다시 도르래 높이로 들고 있어 F1과 거의 같고, 손과 상관없는 케이블이 무릎까지 따로 내려와 있음 → 손잡이가 반대쪽 골반 옆까지 내려오고 몸통이 돌아간 자세로, 케이블은 손잡이에만 ; [신규] F1~F3: 얼굴을 가로지르는 긴 빨간 사선(F1), 케이블 위 빨간 선(F2), 무릎 쪽 빨간 선(F3)이 있음 → 지우기 ; [신규] F1: 손잡이 케이블 말고 머리 뒤로 내려오는 케이블이 하나 더 있음 → 케이블 한 줄만 ; [신규] F1~F3: 빨강이 배 가운데(복직근)에 가장 진함 → 옆구리(복사근)를 주로 ; [신규] F1~F3: 배경이 거친 벽 무늬 → 밝은 회색 단색으로 ; [신규] 애니 a3·a11·a15·a23: 팔과 상체가 겹친 유령 → 다시 굽기 ; 설명·그림 불일치: 설명은 대각선으로 끝까지 당겨 몸통을 돌리는데 그림은 가슴 높이까지만 내렸다가 다시 올림(그림이 틀림)
- 자극 부위·난이도 수정: 없음
- 설명(ko): 도르래를 머리 위 높이에 맞추고 무게 핀을 가볍게 꽂습니다. 기구를 옆에 두고 발을 어깨너비보다 조금 넓게 벌려 서서 양손으로 손잡이를 잡습니다. 숨을 내쉬며 팔을 거의 편 채 몸통을 돌려 손잡이를 반대쪽 골반 옆까지 대각선으로 당깁니다. 숨을 들이쉬며 같은 길로 천천히 돌아옵니다. 팔만 당기거나 허리만 비틀기 쉬우니 기구 쪽 발뒤꿈치를 들어 골반과 가슴이 함께 돌게 합니다. 허리가 아프면 멈추고 무게와 도는 범위를 줄입니다. 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 쉽게: 무게를 낮추고 손잡이를 배꼽 높이까지만 당깁니다. 어렵게: 끝에서 1초 멈추고 3초에 걸쳐 돌아옵니다.
- 설명(en): Set the pulley above head height and pick a light pin setting. Stand side-on to the machine with feet a little wider than shoulder-width and hold the handle with both hands. Breathe out and, with arms almost straight, rotate your torso to pull the handle diagonally down to the outside of the opposite hip. Breathe in and return slowly along the same path. It is easy to pull with the arms or twist only the lower back, so lift the heel nearest the machine and let hips and chest turn together. If your lower back hurts, stop and reduce the weight and rotation. Finish one side, then do the same number on the other side. Easier: Lower the weight and pull only to navel height. Harder: Pause for 1 second at the end and take 3 seconds to return.

### m_treadmill
- 그림: 수정 — [신규] F1·F3: 팔과 다리 모양이 같은 걸음이라 좌우를 번갈아 딛는 동작으로 이어지지 않음 → F3은 팔과 다리를 반대로 ; [신규] F1·F3: 뒤로 뻗은 다리와 같은 쪽 팔이 함께 뒤에 있어 팔다리가 엇갈리지 않음 [추정: 옆모습이라 좌우 구분이 확실하지 않음] → 앞으로 나간 다리의 반대쪽 팔이 앞으로 ; [신규] F3: 트레드밀이 다른 각도로 더 크게 그려지고 인물도 F1·F2보다 큼 → 같은 각도와 크기로 ; [신규] 애니 a3·a11·a15·a23: 다리가 겹친 유령 → 다시 굽기 ; (참고) F2는 걷는 자세, F1·F3은 달리는 자세로 섞여 있고 종아리는 빨갛지 않음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 벨트 양옆 발판에 서서 안전 클립을 옷에 끼우고 느린 속도로 시작합니다. 벨트 가운데에서 시선을 정면에 두고 가슴을 편 채 걷거나 가볍게 뜁니다. 팔꿈치를 굽혀 팔을 앞뒤로 흔들고 발은 몸 바로 아래에 가볍게 딛습니다. 숨은 참지 않고 고르게 쉬며 말은 할 수 있지만 노래는 어려운 정도의 속도를 유지합니다. 손잡이를 꽉 잡고 기대거나 아래를 내려다보기 쉬우니 손은 가볍게만 대고 고개를 듭니다. 어지럽거나 무릎·발목이 아프면 속도를 낮추고 멈춥니다. 끝낼 때는 2~3분 천천히 걸은 뒤 벨트가 멈추면 내려옵니다. 쉽게: 경사 없이 편한 걷기 속도로 10분부터 시작합니다. 어렵게: 경사를 올리거나 빠르게 1분, 천천히 2분을 번갈아 합니다.
- 설명(en): Stand on the side rails, clip the safety key to your clothes and start at a slow speed. Stay in the middle of the belt, look straight ahead and walk or jog lightly with your chest up. Bend your elbows, swing your arms back and forth and land softly with your feet under your body. Do not hold your breath; keep a steady pace where you can talk but not sing. It is easy to grip the rails and lean or to look down, so touch the rails only lightly and keep your head up. If you feel dizzy or your knees or ankles hurt, slow down and stop. To finish, walk slowly for 2-3 minutes and step off after the belt stops. Easier: Start with 10 minutes of comfortable walking with no incline. Harder: Raise the incline or alternate 1 minute fast with 2 minutes slow.

### m_rowing
- 그림: 수정 — [신규] F1~F3: 세 장 모두 좌석이 같은 자리에 있고 무릎이 굽은 채라 다리로 미는 동작이 없음(F3도 무릎이 굽어 있음) → F1은 좌석이 앞으로 가고 정강이가 수직, F2는 다리를 반쯤 펴고 팔은 편 채, F3은 좌석이 뒤로 가고 다리를 다 편 자세로 ; [신규] F1·F2: 두 장이 거의 같음 → 위처럼 구분 ; [신규] F1~F3: 기구 앞부분(바람개비 통)이 화면 왼쪽에서 잘리고 인물이 화면 높이의 1/3 정도로 작음 → 기구 전체가 보이게 하고 인물을 키우기 ; [신규] F1: 배경 질감이 F2·F3과 다름 → 통일 ; [신규] 애니 a11·a15: 팔과 상체가 겹친 유령 → 다시 굽기 ; 설명·그림 불일치: 설명은 다리→몸통→팔 순서인데 그림은 다리는 그대로 두고 팔만 당김(그림이 틀림)
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 발판에 올려 끈을 발볼 위에서 조이고 손잡이를 위에서 어깨너비로 잡습니다. 무릎을 굽혀 좌석을 앞으로 당기고 팔을 편 채 상체를 살짝 앞으로 기울여 시작합니다. 숨을 내쉬며 먼저 다리로 발판을 밀고, 이어서 상체를 조금 뒤로 젖히고, 마지막에 손잡이를 갈비뼈 아래로 당깁니다. 숨을 들이쉬며 팔을 펴고, 상체를 앞으로 기울이고, 무릎을 굽히는 순서로 돌아옵니다. 팔부터 당기거나 등을 둥글게 말기 쉬우니 다리로 먼저 밀고 가슴을 편 채 움직입니다. 숨은 참지 않고 동작에 맞춰 고르게 쉽니다. 허리가 아프면 멈추고 뒤로 젖히는 각도와 세기를 줄입니다. 쉽게: 저항 단계를 낮추고 다리로 미는 동작만 따로 연습합니다. 어렵게: 30초 세게, 30초 가볍게를 번갈아 합니다.
- 설명(en): Put your feet on the footplates, tighten the straps over the balls of your feet and hold the handle overhand at shoulder width. Bend your knees to slide the seat forward and start with arms straight and torso leaning slightly forward. Breathe out and push with the legs first, then lean back a little, then pull the handle to just below your ribs. Breathe in and return in reverse: straighten the arms, lean forward, then bend the knees. It is easy to pull with the arms first or round the back, so drive with the legs first and keep your chest up. Do not hold your breath; breathe evenly with each stroke. If your lower back hurts, stop and reduce the lean-back and the effort. Easier: Lower the resistance and practise the leg drive on its own. Harder: Alternate 30 seconds hard with 30 seconds easy.

### m_bike
- 그림: 수정 — [신규] F1·F2: 위팔과 등 옆(광배근 자리)까지 빨갛게 칠해져 있음(자극 부위는 심폐·허벅지 앞) → 팔과 등의 빨강을 지우고 F3처럼 다리만 ; [신규] F2: 자전거 몸통에 "BIKE FRAME 2" 글자가 찍혀 있음 → 지우기 ; [신규] F3: 자전거 모양과 보는 각도, 인물 크기가 F1·F2와 다름 → 같은 기구와 구도로 ; [신규] F1~F3: 가까운 쪽 발이 세 장 모두 아래에 있어 페달이 도는 것으로 이어지지 않음 → 페달 위치를 위·앞·아래로 나누기 ; [신규] 애니 a3·a11·a15·a23: 다리와 몸이 겹쳐 흐려지는 유령 → 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 자전거 옆에 섰을 때 안장이 골반뼈 높이에 오도록 맞춥니다. 앉아서 페달이 가장 낮을 때 무릎이 살짝 굽는지 확인하고 발볼을 페달 가운데에 올려 끈을 조입니다. 손잡이를 가볍게 잡고 가슴을 편 채 상체를 조금만 앞으로 기울입니다. 무릎이 발끝과 같은 방향을 향하게 하며 일정한 빠르기로 페달을 둥글게 돌립니다. 숨은 참지 않고 고르게 쉬며 말은 할 수 있는 정도의 세기를 유지합니다. 안장이 너무 낮으면 무릎이 깊이 굽고 너무 높으면 엉덩이가 좌우로 흔들리니 높이를 다시 맞춥니다. 무릎이 아프면 저항을 낮추고 멈춥니다. 쉽게: 저항을 가장 낮게 두고 10분부터 시작합니다. 어렵게: 저항을 올리거나 30초 빠르게, 1분 천천히를 번갈아 합니다.
- 설명(en): Standing beside the bike, set the saddle level with your hip bone. Sit and check that your knee is slightly bent at the bottom of the stroke, then place the ball of each foot on the pedal and tighten the straps. Hold the handlebars lightly and lean forward only a little with your chest up. Pedal in smooth circles at a steady speed with your knees pointing the same way as your toes. Do not hold your breath; keep an effort where you can still talk. A saddle that is too low bends the knees deeply and one that is too high rocks the hips, so reset the height. If your knees hurt, lower the resistance and stop. Easier: Use the lowest resistance and start with 10 minutes. Harder: Raise the resistance or alternate 30 seconds fast with 1 minute slow.

### m_smith_bench
- 그림: 수정 — [신규] F1·F2: 두 장이 거의 같음(둘 다 팔을 편 자세) → F2는 팔꿈치가 직각쯤 굽은 중간 높이로 ; [신규] F1~F3: 바가 기둥 레일에 물려 있지 않은 짧은 맨 막대이고 기둥 두 개가 머리 쪽에 붙어 서 있어 스미스 머신이 아니라 간이 거치대처럼 보임 → 바 양끝을 좌우 기둥 레일에 연결하고 원판을 그리기 ; [신규] 애니 a11·a15: 바와 팔이 위아래 둘로 겹친 유령 → 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 벤치를 스미스 머신 가운데에 놓고 누웠을 때 바가 가슴 가운데 위에 오도록 위치를 맞춥니다. 안전 멈춤 장치를 바가 가슴에 닿기 직전 높이에 맞춥니다. 바를 어깨너비보다 조금 넓게 잡고 날개뼈(견갑골)를 모아 등에 붙인 뒤 손목을 돌려 바를 걸쇠에서 풉니다. 숨을 들이쉬며 팔꿈치를 몸통에서 45도쯤 벌린 채 바를 가슴 가운데까지 천천히 내립니다. 숨을 내쉬며 발로 바닥을 누르고 팔이 펴질 때까지 밀어 올립니다. 어깨가 앞으로 말리거나 엉덩이가 벤치에서 뜨기 쉬우니 가슴을 편 채 엉덩이를 붙입니다. 어깨 앞쪽이 아프면 멈추고 내리는 깊이를 줄입니다. 쉽게: 빈 바로 가슴 위 한 뼘 높이까지만 내립니다. 어렵게: 가슴 위에서 1초 멈추거나 무게를 올립니다.
- 설명(en): Place the bench in the middle of the Smith machine so the bar sits over mid-chest when you lie down. Set the safety stops just above the height where the bar would touch your chest. Grip the bar a little wider than shoulder-width, pull your shoulder blades together against the bench and rotate your wrists to unhook the bar. Breathe in and lower the bar slowly to mid-chest with elbows about 45 degrees from your torso. Breathe out, press your feet into the floor and push until your arms are straight. Shoulders tend to roll forward and hips lift off the bench, so keep your chest open and hips down. If the front of your shoulder hurts, stop and lower less deep. Easier: Use an empty bar and lower only to a hand's width above the chest. Harder: Pause for 1 second above the chest or add weight.

### m_smith_incline_press
- 그림: 수정 — [신규] F3: 바가 눈높이에서 얼굴을 가린 채 멈춰 있어 가슴 위쪽까지 내려오지 않음 → 바는 쇄골 바로 위, 팔꿈치는 어깨보다 아래로 ; [신규] F1~F3: 등받이가 60도 넘게 서 있어 어깨 프레스에 가까움 [추정: 비스듬한 구도라 각도는 어림] → 30~45도로 눕히기 ; [신규] F1과 F2·F3: F1은 위팔이 빨갛고 어깨는 회색, F2·F3은 어깨가 빨갛고 위팔은 회색 → 세 장 모두 가슴 위쪽·앞쪽 어깨·삼두로 통일 ; [신규] F3: 등받이를 따라 빨간 사선이 하나 더 있고 원판에 "smith"와 깨진 글자가 있음 → 지우기 ; [신규] F1~F3: 배경이 거친 벽 무늬 → 밝은 회색 단색으로 ; [신규] 애니 a3·a11·a15·a23: 바와 팔이 겹친 유령 → 다시 굽기 ; 설명·그림 불일치: 설명은 벤치 30~45도에 바가 쇄골 위인데 그림은 더 세운 벤치에 바가 얼굴 높이에서 멈춤(그림이 틀림)
- 자극 부위·난이도 수정: 없음
- 설명(ko): 벤치 등받이를 30~45도로 세우고 앉았을 때 바가 쇄골 바로 위에 오도록 벤치를 놓습니다. 바를 어깨너비보다 조금 넓게 잡고 날개뼈(견갑골)를 모아 등받이에 붙입니다. 손목을 돌려 걸쇠를 풀고 팔을 편 자세에서 시작합니다. 숨을 들이쉬며 팔꿈치를 몸통에서 45도쯤 벌린 채 바를 가슴 위쪽 가까이까지 내립니다. 숨을 내쉬며 팔이 펴질 때까지 밀어 올립니다. 허리를 크게 꺾거나 어깨가 귀 쪽으로 솟기 쉬우니 엉덩이와 등을 등받이에 붙이고 어깨를 내립니다. 어깨 앞쪽이 아프면 멈추고 내리는 깊이를 줄입니다. 쉽게: 빈 바로 하고 등받이를 30도로 낮춥니다. 어렵게: 가슴 위에서 1초 멈추거나 무게를 올립니다.
- 설명(en): Set the bench back to 30-45 degrees and place it so the bar sits just above your collarbone when seated. Grip the bar a little wider than shoulder-width and pull your shoulder blades together against the pad. Rotate your wrists to unhook the bar and start with arms straight. Breathe in and lower the bar close to your upper chest with elbows about 45 degrees from your torso. Breathe out and press until your arms are straight. It is easy to arch the lower back hard or shrug the shoulders, so keep hips and back on the pad and shoulders down. If the front of your shoulder hurts, stop and lower less deep. Easier: Use an empty bar and drop the bench to 30 degrees. Harder: Pause for 1 second above the upper chest or add weight.

### m_decline_press
- 그림: 수정 — [신규] F1~F3: 기구가 없음 — 뒤로 기운 일반 조절 벤치에 앉아 어디에도 연결되지 않은 짧은 손잡이 두 개를 허공에서 밀고 있음 → 디클라인 프레스 머신(좌석·등받이·무게판과 손잡이가 달린 레버)을 그려 넣기 ; [신규] F1~F3: 미는 방향이 수평이라 가슴 아래쪽으로 미는 동작으로 읽히지 않음 → 손잡이가 가슴 아래 높이에서 앞·아래로 나가게 ; [신규] F1~F3: 앉아서 미는 기구 종목인데 빨간 수직선이 있음 → 지우기 ; [신규] F1~F3: 배경이 거친 벽 무늬 → 밝은 회색 단색으로 ; [신규] 애니 a3·a11·a15·a23: 팔과 손잡이가 겹친 유령 → 다시 굽기 ; 설명·그림 불일치: 설명은 시트와 손잡이 높이를 맞추는 기구인데 그림은 기구 없는 벤치(그림이 틀림)
- 자극 부위·난이도 수정: 없음
- 설명(ko): 손잡이가 가슴 아래쪽 높이에 오도록 좌석 높이를 맞추고 무게 핀을 꽂습니다. 등과 엉덩이를 등받이에 붙이고 발을 바닥에 단단히 딛습니다. 손잡이를 잡고 날개뼈(견갑골)를 모아 가슴을 폅니다. 숨을 내쉬며 손잡이를 앞·아래 방향으로 팔이 거의 펴질 때까지 밉니다. 숨을 들이쉬며 가슴이 늘어나는 곳까지 천천히 돌아옵니다. 어깨가 앞으로 말리거나 등이 등받이에서 뜨기 쉬우니 가슴을 편 채 등을 붙입니다. 어깨 앞쪽이 아프면 멈추고 돌아오는 범위를 줄입니다. 쉽게: 무게를 낮추고 돌아오는 범위를 줄입니다. 어렵게: 다 민 자세에서 1초 조이고 3초에 걸쳐 돌아옵니다.
- 설명(en): Set the seat so the handles sit at lower-chest height and choose the weight with the pin. Keep your back and hips against the pad and plant your feet on the floor. Hold the handles, pull your shoulder blades together and open your chest. Breathe out and press the handles forward and down until your arms are almost straight. Breathe in and return slowly until your chest feels stretched. Shoulders tend to roll forward and the back lifts off the pad, so keep your chest open and your back on the pad. If the front of your shoulder hurts, stop and shorten the return. Easier: Lower the weight and shorten the return. Harder: Squeeze for 1 second at full press and take 3 seconds to return.

### m_high_row
- 그림: 수정 — [기존] F1~F3: 머리 위 긴 바를 아래로 당기는 랫 풀다운 기구와 동작으로 그려짐 → 가슴 패드에 기대어 위·앞쪽 손잡이를 아래·뒤로 당기는 하이 로우 머신으로 ; [신규] F3: 케이블 고리가 모자에 걸려 있고 바는 가슴 앞에 따로 떠 있음 → 케이블을 손잡이에 연결 ; [신규] F1~F3: 빨강이 장마다 다름(F1 위팔 뒤, F2 어깨, F3 위팔과 아래팔) → 광배근·등 위쪽·이두로 통일 ; [신규] F1·F2: 빨간 수직선 위치가 장마다 다르고 F3에는 없어 애니메이션에서 깜박임 → 지우기 ; [신규] F1~F3: 배경이 거친 벽 무늬 → 밝은 회색 단색으로 ; [신규] 애니 a26·a43: 얼굴과 목에 검은 얼룩이 보임 [추정] → 원화를 고친 뒤 다시 굽기 ; 설명·그림 불일치: 설명은 가슴 패드와 위쪽 손잡이인데 그림은 랫 풀다운(그림이 틀림)
- 자극 부위·난이도 수정: 난이도: 1 [추정] (가슴 패드로 몸을 고정하는 같은 계열 m_seated_row_machine 이 1이라 맞춤)
- 설명(ko): 팔을 뻗었을 때 손잡이가 눈높이보다 조금 위에 오도록 좌석 높이를 맞춥니다. 가슴을 패드에 붙이고 발을 바닥에 단단히 딛습니다. 위쪽 손잡이를 잡고 팔을 편 채 어깨를 귀에서 멀리 내립니다. 숨을 내쉬며 팔꿈치를 아래·뒤로 당겨 손잡이를 가슴 옆까지 가져옵니다. 숨을 들이쉬며 팔이 펴지고 등이 늘어날 때까지 천천히 돌아옵니다. 어깨가 솟거나 상체를 뒤로 젖혀 당기기 쉬우니 날개뼈(견갑골)를 먼저 내리고 가슴을 패드에서 떼지 않습니다. 어깨가 아프면 멈추고 당기는 범위를 줄입니다. 쉽게: 무게를 낮추고 한 번마다 팔을 다 편 뒤 다시 당깁니다. 어렵게: 한 팔씩 하거나 당긴 끝에서 2초 멈춥니다.
- 설명(en): Set the seat so the handles sit a little above eye level when your arms are extended. Keep your chest on the pad and plant your feet on the floor. Grab the high handles with arms straight and draw your shoulders down away from your ears. Breathe out and pull your elbows down and back until the handles reach the sides of your chest. Breathe in and return slowly until your arms are straight and your back is stretched. It is easy to shrug or lean back to pull, so lower your shoulder blades first and keep your chest on the pad. If your shoulder hurts, stop and shorten the pull. Easier: Lower the weight and fully straighten the arms before each pull. Harder: Pull one arm at a time or pause for 2 seconds at the end.

### m_low_row
- 그림: 수정 — [신규] F1~F3: 손잡이 두 개와 가슴 패드가 기구에 연결되지 않고 허공에 떠 있음(케이블은 바닥으로만 지나감) → 손잡이는 레버나 케이블에, 가슴 패드는 기둥에 연결 ; [신규] F1~F3: 무게 더미가 인물 등 뒤에 있어 당기는 방향과 맞지 않음 → 기구 본체를 인물 앞에 ; [신규] F1·F2: 손에서 팔과 어깨로 이어지는 빨간 선이 있음 → 지우기 ; [신규] F1~F3: 인물이 화면 높이의 1/3 정도로 작음 → 키우기 ; [신규] 애니 a11·a15·a23: 팔과 손잡이가 겹친 유령 → 다시 굽기 ; 설명·그림 불일치: 설명은 가슴을 패드에 붙이는 기구인데 그림은 발판에 다리를 뻗고 앉은 케이블 로우 모양에 패드만 떠 있음(그림이 틀림)
- 자극 부위·난이도 수정: 난이도: 1 [추정] (가슴 패드로 몸을 고정하는 같은 계열 m_seated_row_machine 이 1이라 맞춤)
- 설명(ko): 가슴 패드가 가슴 가운데에 닿도록 좌석 높이를 맞추고 무게를 정합니다. 가슴을 패드에 붙이고 발을 발판이나 바닥에 단단히 딛습니다. 낮은 손잡이를 잡고 팔을 편 채 가슴을 폅니다. 숨을 내쉬며 팔꿈치가 옆구리를 스치게 뒤로 당겨 손잡이를 배꼽 옆까지 가져옵니다. 숨을 들이쉬며 팔이 펴질 때까지 천천히 돌아옵니다. 상체를 뒤로 젖히거나 어깨가 솟기 쉬우니 가슴을 패드에 붙인 채 어깨를 내리고 당깁니다. 허리나 어깨가 아프면 멈추고 무게를 줄입니다. 쉽게: 무게를 낮추고 당기는 범위를 조금 줄입니다. 어렵게: 당긴 끝에서 2초 멈추거나 한 팔씩 합니다.
- 설명(en): Set the seat so the chest pad sits on mid-chest and choose the weight. Keep your chest on the pad and plant your feet on the footplate or floor. Hold the low handles with arms straight and chest up. Breathe out and pull your elbows back, brushing your sides, until the handles reach beside your navel. Breathe in and return slowly until your arms are straight. It is easy to lean back or shrug, so keep your chest on the pad and your shoulders down as you pull. If your lower back or shoulder hurts, stop and reduce the weight. Easier: Lower the weight and shorten the pull a little. Harder: Pause for 2 seconds at the end or pull one arm at a time.

### m_seated_row_machine
- 그림: 수정 — [신규] F1~F3: 기구 구조가 맞지 않음 — 원판을 끼운 봉 하나가 앞 원판에서 가슴 패드와 몸통을 지나 등 뒤 원판까지 이어지고 손잡이가 그 봉 위에 있음 → 앞쪽 기둥에 가슴 패드, 좌우 레버 끝에 손잡이, 레버에 원판이 걸린 플레이트 로우 머신으로 ; [신규] F1~F3: 등받이에 등을 기대고 있고 가슴 패드는 허공에 떠 있음 → 등받이를 없애고 가슴을 패드에 기댄 자세로 ; [신규] F1~F3: 손에서 가슴 쪽으로 빨간 가로선이 있음 → 지우기 ; [신규] 애니 a3·a11·a15·a23: 팔과 손잡이가 겹친 유령 → 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 가슴 패드가 가슴 가운데에 닿고 손잡이가 명치 높이에 오도록 좌석 높이를 맞춥니다. 양쪽 레버에 같은 무게의 원판을 끼웁니다. 가슴을 패드에 붙이고 발을 발판에 딛은 뒤 팔을 뻗어 손잡이를 잡습니다. 숨을 내쉬며 팔꿈치를 뒤로 당기고 날개뼈(견갑골)를 등 가운데로 모읍니다. 숨을 들이쉬며 날개뼈가 앞으로 벌어질 때까지 천천히 팔을 폅니다. 상체를 뒤로 젖히거나 어깨를 으쓱하며 당기기 쉬우니 가슴을 패드에 붙이고 어깨를 내립니다. 어깨나 허리가 아프면 멈추고 무게를 줄입니다. 쉽게: 원판 없이 레버만으로 동작을 익힙니다. 어렵게: 당긴 끝에서 2초 멈추거나 한 팔씩 합니다.
- 설명(en): Set the seat so the chest pad sits on mid-chest and the handles are level with the bottom of your breastbone. Load the same weight plate on each lever. Keep your chest on the pad, put your feet on the footrests and reach forward to hold the handles. Breathe out, pull your elbows back and squeeze your shoulder blades toward the middle of your back. Breathe in and straighten your arms slowly until your shoulder blades spread forward. It is easy to lean back or shrug as you pull, so keep your chest on the pad and your shoulders down. If your shoulder or lower back hurts, stop and reduce the weight. Easier: Learn the movement with the empty levers. Harder: Pause for 2 seconds at the end or pull one arm at a time.

### m_smith_row
- 그림: 수정 — [신규] F1~F3: 빨간 선이 여러 개 있음 — 양쪽 기둥을 따라 수직선 2~3개와 모자에서 등 위로 지나가는 사선 → 바 경로 수직선 하나만 남기고 지우기 ; [신규] F1: 상체 각도는 F2와 같은데 편 팔이 정강이까지 닿을 만큼 길게 그려짐 → 바 시작 높이를 무릎 바로 아래로 올리거나 팔 길이를 맞추기 ; [신규] 애니 a3·a11·a15·a23: 바와 팔이 둘로 겹친 유령 → 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바를 무릎 아래 높이에 걸어 두고 발을 골반 너비로 벌려 바 가까이 섭니다. 무릎을 살짝 굽히고 엉덩이를 뒤로 빼며 등을 편 채 상체를 45도쯤 숙입니다. 바를 어깨너비보다 조금 넓게 위에서 잡고 손목을 돌려 걸쇠를 풉니다. 숨을 내쉬며 팔꿈치를 뒤로 당겨 바를 배꼽 쪽으로 끌어올립니다. 숨을 들이쉬며 팔이 펴질 때까지 천천히 내립니다. 상체를 들썩여 반동을 쓰거나 허리가 둥글게 말리기 쉬우니 배에 힘을 주고 상체 각도를 고정합니다. 허리가 아프면 멈추고 무게를 줄이거나 상체를 덜 숙입니다. 쉽게: 빈 바로 하고 상체를 조금 더 세웁니다. 어렵게: 당긴 끝에서 1초 멈추고 3초에 걸쳐 내립니다.
- 설명(en): Hook the bar below knee height and stand close to it with feet hip-width apart. Bend your knees slightly, push your hips back and lean your torso to about 45 degrees with a flat back. Grip the bar overhand a little wider than shoulder-width and rotate your wrists to unhook it. Breathe out and pull your elbows back to row the bar toward your navel. Breathe in and lower slowly until your arms are straight. It is easy to heave the torso or round the lower back, so brace your belly and keep the torso angle fixed. If your lower back hurts, stop and reduce the weight or lean forward less. Easier: Use an empty bar and stand a little more upright. Harder: Pause for 1 second at the top and take 3 seconds to lower.

### m_smith_deadlift
- 그림: 수정 — [기존] F3: 바를 잡지 않고 빈손으로 서 있고 바는 무릎 높이에 그대로 있음 → 바를 허벅지 앞에 잡고 선 자세로 ; [기존] F1·F2: 데드리프트 자세가 아님 — 메모는 허리가 둥글다고 했는데, 내 눈에는 허리는 대체로 펴져 있고 윗등만 조금 둥글며 상체가 수평 아래까지 떨어지고 무릎이 거의 펴진 점이 더 큼 → 엉덩이를 뒤로 빼고 무릎을 굽혀 등을 편 시작 자세로 ; [신규] F2: 손이 바 아래에서 빈 주먹을 쥐고 있어 바를 잡고 있지 않음 → 손을 바에 ; [신규] F1~F3: 빨강이 장마다 늘어나 F2는 팔과 다리 전체, F3은 팔·배·종아리까지 거의 온몸이 빨감 → 햄스트링·엉덩이·허리·광배근만 ; [신규] F1~F3: 배경이 거친 벽 무늬 → 밝은 회색 단색으로 ; [신규] 애니 a9~a15: 바가 손과 상관없이 정강이 높이에서 무릎 높이로 튀고 기둥이 옆으로 밀리며, a26부터는 빈손으로 일어섬 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바를 정강이 가운데 높이에 걸어 두고 발을 골반 너비로 벌려 바가 발 가운데 위에 오게 섭니다. 엉덩이를 뒤로 빼고 무릎을 굽혀 바를 어깨너비로 잡은 뒤 등을 곧게 폅니다. 숨을 들이쉬어 배에 힘을 주고 손목을 돌려 걸쇠를 풉니다. 숨을 내쉬며 발로 바닥을 밀고 엉덩이(대둔근)를 앞으로 밀어 바를 다리에 붙인 채 똑바로 섭니다. 숨을 들이쉬며 엉덩이를 먼저 뒤로 빼고 바가 무릎을 지나면 무릎을 굽혀 내립니다. 허리가 둥글게 말리거나 위에서 허리를 뒤로 젖히기 쉬우니 가슴을 펴고 몸이 일직선인 곳에서 멈춥니다. 허리가 아프면 바로 멈추고 무게를 줄입니다. 쉽게: 바를 무릎 높이에서 시작해 움직이는 범위를 줄입니다. 어렵게: 무릎을 거의 편 채(스티프 레그) 천천히 내려 허벅지 뒤를 더 늘립니다.
- 설명(en): Hook the bar at mid-shin height and stand with feet hip-width apart so the bar is over the middle of your feet. Push your hips back, bend your knees, grip the bar at shoulder width and flatten your back. Breathe in, brace your belly and rotate your wrists to unhook the bar. Breathe out, push the floor away and drive your hips (glutes) forward to stand tall with the bar against your legs. Breathe in, push your hips back first and bend your knees once the bar passes them to lower. It is easy to round the lower back or lean back at the top, so keep your chest up and stop where your body is a straight line. If your lower back hurts, stop at once and reduce the weight. Easier: Start with the bar at knee height to shorten the range. Harder: Keep the knees almost straight (stiff-leg) and lower slowly to stretch the back of the thighs more.

### m_smith_overhead_press
- 그림: 수정 — [신규] F1~F3: 빨강이 위팔과 아래팔에 칠해져 있고 어깨(삼각근)는 회색 → 앞쪽·옆쪽 어깨를 주로, 삼두는 보조로 ; [신규] F1~F3: 배경이 거친 벽 무늬 → 밝은 회색 단색으로 ; [신규] 애니 a11·a15: 바·원판·팔이 둘로 겹친 유령 → 다시 굽기 ; (참고) F1의 바가 입과 턱을 가로질러 얼굴을 가리고, 빨간 수직선은 바 가운데가 아니라 오른쪽 기둥 옆에 있음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 등받이를 거의 수직으로 세운 벤치를 바 아래에 놓고 앉았을 때 바가 턱 앞에 오도록 맞춥니다. 바를 어깨너비보다 조금 넓게 잡고 팔꿈치를 바 바로 아래에 둡니다. 엉덩이와 등을 등받이에 붙이고 손목을 돌려 걸쇠를 풉니다. 숨을 내쉬며 머리를 살짝 뒤로 빼 바가 얼굴 앞을 지나게 하고 팔이 펴질 때까지 밀어 올립니다. 숨을 들이쉬며 바를 턱 높이까지 천천히 내립니다. 허리를 꺾거나 어깨를 으쓱하기 쉬우니 배에 힘을 주고 갈비뼈를 내립니다. 목 뒤로 내리는 방식은 피하고 어깨가 아프면 내리는 범위를 줄입니다. 쉽게: 빈 바로 하고 눈높이까지만 내립니다. 어렵게: 위에서 1초 멈추거나 등받이에 기대지 않고 앉아서 합니다.
- 설명(en): Place a bench with the back set almost upright under the bar so the bar sits in front of your chin when seated. Grip the bar a little wider than shoulder-width with your elbows directly under it. Keep your hips and back on the pad and rotate your wrists to unhook the bar. Breathe out, tuck your head back slightly so the bar passes your face and press until your arms are straight. Breathe in and lower the bar slowly to chin height. It is easy to arch the lower back or shrug, so brace your belly and keep your ribs down. Avoid lowering behind the neck, and if your shoulder hurts, lower less far. Easier: Use an empty bar and lower only to eye level. Harder: Pause for 1 second at the top or sit without leaning on the back pad.

### m_smith_shrug
- 그림: 수정 — [신규] F2: 팔꿈치를 굽혀 바를 쇄골 높이까지 끌어올려 업라이트 로우처럼 보임(슈러그는 팔을 편 채 어깨만 올림) → 팔을 편 채 바는 허벅지 앞에 두고 어깨만 귀 쪽으로 올라간 모습으로 다시 그림 ; [신규] F2: 바가 기둥의 걸쇠(슬라이더)에서 떨어져 기둥 앞 허공에 떠 있음(F1에서는 걸쇠 높이에 걸려 있음) → 바가 기둥 레일을 따라 조금만 올라간 모습으로 ; [신규] F1·F2: 어깨 높이에 빨간 가로선이 있고 F2에서는 바와 겹침(규칙은 수직선, 균형·바 경로 종목만) → 가로선 삭제 ; [신규] 애니 a4·a10: 바가 허벅지와 어깨 두 곳에 겹쳐 보이는 잔상 → 원화를 고친 뒤 다시 굽기 ; 설명·그림 불일치: 설명은 팔을 편 채 어깨만 올리는데 그림 F2는 팔을 굽혀 바를 어깨까지 당김, 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바를 허벅지 중간 높이에 걸어 두고 그 앞에 발을 골반 너비로 벌려 섭니다. 손등이 앞을 보게 어깨너비보다 조금 넓게 바를 잡고, 바를 돌려 고리를 푼 뒤 팔을 펴고 섭니다. 숨을 내쉬며 어깨를 귀 쪽으로 곧게 끌어올리고(승모근 상부) 위에서 1초 멈춥니다. 숨을 들이쉬며 어깨를 끝까지 천천히 내립니다. 어깨를 앞뒤로 돌리기 쉬우니 위아래로만 움직입니다. 팔꿈치를 굽혀 팔로 당기면 다른 운동이 되니 팔은 편 채 둡니다. 턱을 앞으로 내밀지 않고, 목이나 어깨가 아프면 무게를 줄입니다. 쉽게: 원판 없이 빈 바로 하고 움직이는 범위를 줄입니다. 어렵게: 위에서 2~3초 멈추거나 무게를 조금씩 올립니다.
- 설명(en): Set the bar at mid-thigh height and stand in front of it with feet hip-width apart. Grip the bar overhand, slightly wider than your shoulders, rotate it to unhook, and stand with arms straight. Breathe out and shrug your shoulders straight up toward your ears (upper traps), then pause for 1 second. Breathe in and lower your shoulders slowly all the way down. Shoulders tend to roll forward or back, so move them only up and down. Bending the elbows turns this into a different exercise, so keep your arms straight. Do not push your chin forward, and reduce the weight if your neck or shoulders hurt. Easier: Use the empty bar and a smaller range. Harder: Pause 2–3 seconds at the top or add weight little by little.

### m_triceps_extension
- 그림: 수정 — [신규] F1~F3: 기구가 팔 받침대만 있는 컬 벤치(프리처 벤치)이고 지렛대·손잡이가 없어 삼두 머신으로 읽히지 않음 → 위팔 패드와 회전축에 연결된 손잡이가 있는 트라이셉스 익스텐션 머신으로 다시 그림 ; [신규] F1·F2는 짧은 바, F3는 덤벨 하나를 두 손으로 잡아 장마다 기구가 바뀜 → 세 장 모두 같은 머신 손잡이 ; [신규] F1~F3: 빨강이 위팔 앞쪽(이두 자리)에 칠해짐 → 위팔 뒤쪽 삼두로 ; [신규] F1→F2: 두 장이 거의 같아 중간 동작이 없음 → F2는 팔꿈치가 반쯤 펴진 모습 ; [신규] F1~F3: 무릎·허리 옆에 빨간 수직선이 있음(균형·바 경로 종목이 아님) → 삭제 ; [신규] 애니 a11·a15: 굽힌 팔이 반투명으로 겹쳐 보이는 잔상 → 원화를 고친 뒤 다시 굽기 ; 설명·그림 불일치: 설명은 머신 손잡이를 아래로 밀어 팔을 펴는데 그림은 컬 벤치에서 바·덤벨을 내리는 모습, 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 의자 높이를 맞춰 위팔 전체가 패드에 닿고 팔꿈치가 기구의 회전축 옆에 오게 앉습니다. 핀으로 가벼운 무게를 고르고 팔꿈치를 굽힌 채 손잡이를 잡습니다. 숨을 내쉬며 손잡이를 앞·아래로 밀어 팔을 끝까지 폅니다(삼두). 숨을 들이쉬며 팔꿈치가 직각보다 조금 더 굽을 때까지 천천히 돌아옵니다. 팔꿈치가 패드에서 뜨기 쉬우니 위팔을 패드에 눌러 붙입니다. 상체를 숙여 체중으로 누르지 않고 가슴을 세웁니다. 끝에서 팔꿈치를 세게 튕기지 않고, 팔꿈치가 아프면 무게를 줄입니다. 쉽게: 핀을 한두 칸 가볍게 하고 편한 범위에서만 움직입니다. 어렵게: 다 편 자세에서 1~2초 멈추고 3초에 걸쳐 돌아옵니다.
- 설명(en): Adjust the seat so your whole upper arms rest on the pad and your elbows line up with the machine's pivot. Pick a light weight with the pin and hold the handles with your elbows bent. Breathe out and push the handles forward and down until your arms are fully straight (triceps). Breathe in and return slowly until your elbows are bent a little past a right angle. Elbows tend to lift off the pad, so press your upper arms into it. Do not lean your body weight onto the handles; keep your chest up. Do not snap your elbows at the end, and reduce the weight if they hurt. Easier: Go one or two pin holes lighter and move only through a comfortable range. Harder: Pause 1–2 seconds at full extension and take 3 seconds to return.

### m_assisted_dip
- 그림: 수정 — [신규] F2·F3: 두 장의 자세가 같고(색만 다름) 팔꿈치가 거의 펴져 있어 내려간 자세가 없음 → F2는 팔꿈치 반쯤 굽힘, F3는 팔꿈치 직각으로 어깨가 손잡이 가까이 내려온 모습 ; [신규] F1~F3: 몸은 낮아지는데 무릎 받침대 높이가 그대로라 보조 패드가 함께 움직이지 않음 → 내려간 장에서는 받침대도 같이 내려간 높이로 ; [신규] F1~F3: 빨강이 장마다 다름(F1 가슴+삼두, F2 삼두만, F3 어깨·위팔·아래팔 전체) → 세 장 모두 삼두·가슴 아래쪽·앞쪽 어깨로 통일하고 아래팔 빨강은 뺌 ; [신규] F2: 무릎에 검은 보호대 같은 띠가 생겼다가 F3에서 사라짐 → 세 장 같은 무릎 패드로
- 자극 부위·난이도 수정: 없음
- 설명(ko): 보조 무게 핀을 꽂습니다(보조 무게가 클수록 쉽습니다). 손잡이를 잡고 무릎을 받침대에 올린 뒤 팔을 펴고 가슴을 세웁니다. 숨을 들이쉬며 팔꿈치를 뒤로 굽혀 팔꿈치가 직각이 될 때까지 천천히 내려갑니다. 숨을 내쉬며 손바닥으로 손잡이를 눌러 팔이 펴질 때까지 올라갑니다(삼두·가슴 아래쪽). 어깨가 귀 쪽으로 솟기 쉬우니 어깨를 아래로 내린 채 움직입니다. 어깨 앞쪽이 당기거나 아프면 그 깊이에서 멈춥니다. 내릴 때는 받침대가 튀어 오르지 않게 한 발씩 디딤판을 밟고 내려옵니다. 쉽게: 보조 무게를 늘리고 내려가는 깊이를 줄입니다. 어렵게: 보조 무게를 줄이거나 3초에 걸쳐 내려갑니다.
- 설명(en): Set the assist weight with the pin (more assist weight makes it easier). Grip the handles, place your knees on the pad, straighten your arms and lift your chest. Breathe in and bend your elbows back, lowering slowly until they reach a right angle. Breathe out and press down through your palms until your arms are straight (triceps, lower chest). Shoulders tend to shrug up toward the ears, so keep them pulled down as you move. If the front of your shoulders pulls or hurts, stop at that depth. When you finish, step onto the foot pegs one foot at a time so the pad does not spring up. Easier: Add assist weight and lower less deep. Harder: Reduce the assist weight or take 3 seconds to lower.

### m_smith_lunge
- 그림: 수정 — [신규] F2·F3: 앞다리 정강이 앞쪽이 빨갛게 칠해짐(자극 부위가 아님) → 정강이 빨강을 빼고 앞 허벅지·엉덩이·뒤 허벅지만 ; [신규] F1~F3: 빨강이 장마다 다름(F1·F2는 앞 허벅지와 뒷다리 뒤 허벅지, F3에만 엉덩이) → 세 장 같은 부위로 통일 ; [신규] F1~F3: 앞발 발끝 앞에 짧은 빨간 선이 따로 있고 오른쪽 기둥의 수직선은 F2에서 빠짐 → 바 경로 수직선만 남기고 장마다 같은 위치로 ; [신규] 애니 a3·a23: 뒷다리가 옅게 겹쳐 보이는 잔상 → 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바를 어깨보다 조금 낮게 걸고 그 밑으로 들어가 목 아래 어깨 살(승모근) 위에 얹습니다. 한 발을 앞에, 다른 발을 뒤에 크게 벌려 서고 바를 돌려 고리를 풉니다. 숨을 들이쉬며 두 무릎을 굽혀 뒤 무릎이 바닥에 닿기 직전까지 곧게 내려갑니다. 숨을 내쉬며 앞발 발바닥 전체로 바닥을 밀어 올라옵니다(대퇴사두·대둔근). 앞 무릎이 안쪽으로 모이기 쉬우니 무릎을 발끝과 같은 방향으로 둡니다. 상체가 앞으로 쏠리면 가슴을 세우고 발 앞뒤 간격을 다시 맞춥니다. 무릎이 아프면 깊이를 줄이고, 한쪽을 마치면 발을 바꿔 같은 횟수로 합니다. 쉽게: 빈 바로 절반 깊이까지만 내려갑니다. 어렵게: 뒷발을 벤치에 올려 불가리안 스플릿 스쿼트로 합니다.
- 설명(en): Set the bar slightly below shoulder height, step under it and rest it on the muscle below your neck (traps). Take a long split stance with one foot forward and one back, then rotate the bar to unhook. Breathe in and bend both knees, lowering straight down until the back knee is just above the floor. Breathe out and push the floor away with your whole front foot to rise (quads, glutes). The front knee tends to cave in, so keep it pointing the same way as your toes. If your torso tips forward, lift your chest and reset your stance length. If your knees hurt, lower less deep; when one side is done, switch feet and do the same number. Easier: Use the empty bar and go only halfway down. Harder: Put the rear foot on a bench for a Bulgarian split squat.

### m_seated_calf
- 그림: 수정 — [신규] F1·F2: 맨발이고 발이 발판에 닿지 않은 채 공중에 떠 있음 → 운동화를 신고 앞꿈치를 발판 끝에 올린 모습으로 ; [신규] F3: 갑자기 운동화를 신고 발 전체가 발판에 평평히 놓여 뒤꿈치를 올린 끝 자세가 아님 → 뒤꿈치를 최대로 든 모습 ; [신규] F1~F3: 뒤꿈치 내림 → 수평 → 최대로 올림 순서로 이어지지 않음 → F1 뒤꿈치 내림, F2 수평, F3 올림으로 다시 그림 ; [신규] F1~F3: 허벅지 패드가 기구와 연결되지 않은 채 무릎에 얹혀 있고 목에 목베개 같은 패드가 걸려 있음 → 패드를 지렛대에 연결하고 목의 패드는 삭제 ; [신규] 애니 a29·a40: 맨발이 운동화로 바뀌었다가 되돌아감 → 원화를 고친 뒤 다시 굽기 ; 설명·그림 불일치: 설명은 앞꿈치만 발판에 두고 뒤꿈치를 오르내리는데 그림은 발이 떠 있거나 발 전체를 올림, 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 앉아서 앞꿈치(발 앞쪽 볼)만 발판 끝에 올리고 뒤꿈치는 발판 밖에 둡니다. 패드가 무릎 바로 위 허벅지에 꼭 닿게 높이를 맞추고 안전 고리를 풉니다. 숨을 들이쉬며 종아리가 늘어나는 곳까지 뒤꿈치를 천천히 내립니다. 숨을 내쉬며 앞꿈치로 발판을 눌러 뒤꿈치를 최대한 높이 올리고 1초 멈춥니다(가자미근). 튕기듯 반동을 쓰기 쉬우니 올리고 내리는 속도를 일정하게 합니다. 발목이 바깥으로 꺾이지 않게 엄지발가락 쪽으로 눌러 올립니다. 발뒤꿈치 위 힘줄(아킬레스건)이나 발바닥이 아프면 내리는 깊이를 줄입니다. 쉽게: 가벼운 무게로 움직이는 범위를 줄여서 합니다. 어렵게: 맨 아래에서 2초 멈추거나 무게를 올립니다.
- 설명(en): Sit with only the balls of your feet on the edge of the platform and your heels hanging off. Set the pad snug on your thighs just above the knees and release the safety catch. Breathe in and lower your heels slowly until your calves stretch. Breathe out, press through the balls of your feet to raise your heels as high as you can, and pause for 1 second (soleus). It is easy to bounce, so keep the same speed going up and down. Press through the big-toe side so your ankles do not roll outward. If the tendon above your heel (Achilles) or the sole of your foot hurts, lower less deep. Easier: Use a light weight and a smaller range. Harder: Pause 2 seconds at the bottom or add weight.

### m_glute_kickback
- 그림: 수정 — [신규] F2·F3: 차는 발이 발판이나 지렛대에 닿지 않고 허공으로 뻗음(저항이 없는 그림) → 발바닥이 지렛대 발판을 미는 모습으로 ; [신규] F1: 한 발이 바닥에 있어 기구에 올라서는 중처럼 보임 → 디딤 발은 디딤판, 차는 발은 지렛대 발판에 올린 시작 자세로 ; [신규] F1~F3: 패드 높이·기울기와 발판 연결 모양이 장마다 달라짐 → 세 장 같은 기구로 ; [신규] F1·F3: 디딤 다리 뒤 허벅지까지 빨강 → 차는 다리의 엉덩이·뒤 허벅지만 ; [신규] F1~F3: 패드 위 빨간 세로선과 손 옆 빨간 획이 남아 있음 → 삭제 ; [신규] 애니 a3·a11·a15·a23: 다리와 상체가 둘로 겹쳐 보이는 잔상 → 원화를 고친 뒤 다시 굽기 ; (참고) [신규] 배경에 종이 결이 없어 같은 묶음의 다른 종목과 다름 ; 설명·그림 불일치: 설명은 발로 발판을 뒤·위로 미는데 그림에는 미는 발판이 없음, 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 가슴 패드 높이를 명치쯤에 맞추고 가슴을 붙인 채 손잡이를 잡습니다. 핀으로 가벼운 무게를 고르고 한 발은 디딤판에, 다른 발바닥은 지렛대 발판에 댑니다. 숨을 내쉬며 발판을 뒤·위로 밀어 다리가 거의 펴질 때까지 뻗고 1초 조입니다(대둔근). 숨을 들이쉬며 무릎을 굽혀 천천히 처음 자리로 돌아옵니다. 허리를 젖혀 다리를 더 높이 올리기 쉬우니 배에 힘을 주고 골반을 정면에 둡니다. 디딤 다리 무릎은 살짝 굽혀 잠그지 않습니다. 허리가 아프면 올리는 높이를 줄이고, 한쪽을 마치면 반대쪽도 같은 횟수로 합니다. 쉽게: 가장 가벼운 무게로 올리는 높이를 줄입니다. 어렵게: 위에서 2초 멈추고 3초에 걸쳐 돌아옵니다.
- 설명(en): Set the chest pad at about breastbone height, press your chest into it and hold the handles. Pick a light weight with the pin, stand on the platform with one foot and place the sole of the other foot on the lever plate. Breathe out and push the plate back and up until the leg is almost straight, then squeeze for 1 second (glutes). Breathe in, bend the knee and return slowly to the start. It is easy to arch the lower back to lift higher, so tighten your abs and keep your hips square. Keep the standing knee slightly bent, not locked. If your lower back hurts, lift less high; when one side is done, do the same number on the other side. Easier: Use the lightest weight and a lower lift. Harder: Pause 2 seconds at the top and take 3 seconds to return.

### m_reverse_hyper
- 그림: 수정 — [신규] F3: 인물과 기구가 F1·F2보다 작게 그려지고 기구 다리 모양도 달라 화면이 튐 → F1·F2와 같은 크기·같은 기구로 ; [신규] F2: 무릎 아래가 화면 밖으로 잘림 → 발끝까지 화면 안에 들어오게 ; [신규] F3: 몸을 가로지르는 빨간 가로선이 있음(규칙은 수직선) → 삭제 ; [신규] F1~F3: 손잡이가 기구에 붙지 않은 덤벨 한 쌍처럼 그려지고 F3의 발목 띠는 어디에도 연결되지 않음 → 기구에 달린 손잡이로, 발목 띠는 진자 팔에 연결하거나 삭제 ; [신규] 애니 a3·a11·a15·a23: 다리와 기구가 둘로 겹쳐 보이는 잔상 → 원화를 고친 뒤 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 골반 앞쪽이 패드 끝에 걸리게 엎드리고 다리는 패드 밖으로 내립니다. 손잡이를 단단히 잡고 발목을 띠나 롤러에 겁니다. 숨을 내쉬며 엉덩이에 힘을 주어 두 다리를 모아 뒤로 들어 올립니다(대둔근·햄스트링). 다리가 몸통과 일직선이 되면 1초 멈춥니다. 숨을 들이쉬며 다리를 천천히 내립니다. 반동으로 차올리기 쉬우니 내려올 때 속도를 줄여 흔들림을 없앱니다. 다리를 몸통보다 높이 올리면 허리가 꺾이니 일직선에서 멈추고, 허리가 아프면 중단합니다. 쉽게: 무게 없이 하거나 무릎을 굽혀서 올립니다. 어렵게: 원판을 더하거나 위에서 2초 멈춥니다.
- 설명(en): Lie face down with the front of your hips at the edge of the pad and your legs hanging off. Grip the handles firmly and hook your ankles into the strap or roller. Breathe out, squeeze your glutes and raise both legs together behind you (glutes, hamstrings). Pause for 1 second when your legs line up with your torso. Breathe in and lower your legs slowly. It is easy to swing, so slow the way down to kill the momentum. Lifting higher than your torso arches the lower back, so stop at a straight line, and stop the exercise if your lower back hurts. Easier: Use no weight or lift with your knees bent. Harder: Add plates or pause 2 seconds at the top.

### m_elliptical
- 그림: 수정 — [신규] F1~F3: 상체를 앞으로 숙이고 엉덩이를 뒤로 뺀 채 손잡이에 기댄 자세(설명의 "상체를 세우고"와 반대) → 상체를 세우고 손잡이는 가볍게 잡은 모습으로 ; [신규] F1~F3: 두 손이 세 장 모두 같은 자리에 멈춰 있어 손잡이를 밀고 당기는 움직임이 없음 → 다리와 엇갈려 한 손은 밀고 한 손은 당긴 모습으로 ; (참고) [신규] F1만 배경이 더 어두운 회색이라 애니 첫 구간에서 배경이 바뀌어 보임 ; (참고) [신규] 빨강은 허벅지 앞뒤·종아리뿐이고 엉덩이·팔은 칠해지지 않음 ; 설명·그림 불일치: 설명은 손잡이를 밀고 당기며 상체를 세우는데 그림은 손이 멈춰 있고 상체를 숙임, 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발판 가운데에 발 전체를 올리고 움직이는 손잡이를 가볍게 잡습니다. 저항 단계를 낮게 맞추고 상체를 세워 정면을 봅니다. 두 다리로 발판을 번갈아 밀면서 손잡이도 번갈아 밀고 당깁니다. 숨을 참지 않고 짧은 말을 할 수 있을 만큼 고르게 쉽니다. 손잡이에 기대어 상체를 숙이기 쉬우니 가슴을 펴고 체중을 다리에 싣습니다. 발뒤꿈치가 뜨면 발 전체로 발판을 누릅니다. 무릎이나 발목이 아프면 저항을 낮추고, 내릴 때는 발판이 완전히 멈춘 뒤 내려옵니다. 쉽게: 저항을 가장 낮게 두고 5~10분부터 시작합니다. 어렵게: 저항이나 경사를 올리거나 1분 빠르게·2분 천천히를 되풀이합니다.
- 설명(en): Place your whole feet in the middle of the pedals and hold the moving handles lightly. Set a low resistance, stand tall and look straight ahead. Drive the pedals with alternating legs while you push and pull the handles in turn. Do not hold your breath; breathe steadily at a pace where you can still say a few words. It is easy to lean on the handles and bend forward, so open your chest and keep your weight on your legs. If your heels lift, press the pedals with your whole foot. If your knees or ankles hurt, lower the resistance, and step off only after the pedals have fully stopped. Easier: Use the lowest resistance and start with 5–10 minutes. Harder: Raise the resistance or incline, or repeat 1 minute fast and 2 minutes easy.

### m_stepper
- 그림: 수정 — [신규] F1~F3: 세 장이 거의 같고 뒷발 뒤꿈치만 조금 들려 발을 번갈아 밟는 동작으로 읽히지 않음 → F2는 두 발판이 엇갈리는 중간, F3는 반대 발이 위로 올라온 모습으로 ; [신규] F1~F3: 기구가 움직이는 발판이 아니라 고정된 계단 두 단처럼 그려짐 → 번갈아 오르내리는 발판(또는 돌아가는 계단)으로 ; [신규] F1~F3: 상체를 깊이 숙여 손잡이에 기댄 자세 → 상체를 세우고 손은 가볍게 올린 모습으로 ; [신규] F1~F3: 엉덩이(자극 부위의 첫 근육)가 빨갛지 않고 허벅지·종아리만 빨강 → 엉덩이도 빨강으로 ; (참고) [신규] F1만 배경이 더 어두워 애니 첫 구간에서 배경이 바뀌어 보임 ; 설명·그림 불일치: 설명은 손잡이에 기대지 말고 상체를 세우라는데 그림은 숙여서 기댐, 그림이 틀림
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발판에 발 전체를 올리고 손잡이를 가볍게 잡습니다. 속도 단계를 낮게 맞추고 상체를 세워 정면을 봅니다. 계단을 오르듯 한 발씩 번갈아 발 전체로 발판을 밟습니다. 밟는 다리의 엉덩이(대둔근)와 허벅지 힘으로 몸을 밀어 올립니다. 숨을 참지 않고 일정한 박자로 고르게 쉽니다. 손잡이에 체중을 싣고 상체를 숙이기 쉬우니 손은 균형만 잡고 가슴을 폅니다. 무릎은 발끝과 같은 방향으로 두고, 무릎이 아프면 속도를 낮춥니다. 쉽게: 가장 느린 단계로 5분부터 시작합니다. 어렵게: 단계를 올리거나 1분 빠르게·2분 천천히를 되풀이합니다.
- 설명(en): Place your whole feet on the pedals and hold the rails lightly. Set a low speed level, stand tall and look straight ahead. Step with alternating feet as if climbing stairs, pressing with the whole foot. Push your body up with the glute and thigh of the stepping leg. Do not hold your breath; breathe steadily in rhythm. It is easy to hang your weight on the rails and bend forward, so use your hands only for balance and keep your chest open. Keep your knees pointing the same way as your toes, and slow down if they hurt. Easier: Start with 5 minutes at the slowest level. Harder: Raise the level, or repeat 1 minute fast and 2 minutes easy.

### m_face_pull
- 그림: 수정 — [신규] F2: 빨강이 정면에서 보이는 어깨 앞·옆쪽에 칠해져 앞쪽 어깨로 읽힘(자극 부위는 뒤쪽 어깨·등 중앙) → F1처럼 어깨 뒤쪽과 날개뼈 사이가 보이게 그리고 그쪽을 빨강으로 ; [신규] 애니 a4·a10(옅게는 a2·a12): 뻗은 팔과 당긴 팔이 함께 겹쳐 보이는 잔상 → 중간 원화를 한 장 더하거나 다시 굽기 ; (참고) 설명·그림 불일치: 설명은 로프를 얼굴 높이에 거는데 그림은 도르래가 기구 맨 위(머리 위)에 있음, 그림의 도르래를 얼굴 높이로 내리는 쪽이 맞음
- 자극 부위·난이도 수정: 없음
- 설명(ko): 도르래를 얼굴 높이에 맞추고 로프를 답니다. 두 손으로 로프 양 끝을 잡고 한두 걸음 물러나 팔을 펴고 섭니다. 숨을 내쉬며 팔꿈치를 어깨높이로 든 채 로프를 얼굴 쪽으로 당깁니다. 끝에서 로프를 양옆으로 벌려 손이 귀 옆에 오게 하고 날개뼈(견갑골)를 모읍니다(뒤쪽 어깨). 숨을 들이쉬며 팔을 천천히 폅니다. 상체를 뒤로 젖혀 당기기 쉬우니 무게를 낮추고 몸통을 세워 둡니다. 어깨가 귀 쪽으로 솟지 않게 하고, 어깨가 집히듯 아프면 당기는 높이를 낮춥니다. 쉽게: 가장 가벼운 무게로 하거나 고무 밴드를 기둥에 걸어 합니다. 어렵게: 끝에서 2초 멈추고 3초에 걸쳐 돌아갑니다.
- 설명(en): Set the pulley at face height and attach the rope. Hold both ends of the rope, step back one or two steps and stand with arms straight. Breathe out and pull the rope toward your face with elbows at shoulder height. At the end, spread the rope apart so your hands finish beside your ears and squeeze your shoulder blades together (rear delts). Breathe in and straighten your arms slowly. It is easy to lean back to pull, so lower the weight and keep your torso upright. Do not let your shoulders shrug toward your ears, and pull lower if your shoulder pinches. Easier: Use the lightest weight or a resistance band tied to a post. Harder: Pause 2 seconds at the end and take 3 seconds to return.

### m_straight_arm_pulldown
- 그림: 수정 — [신규] 애니 a4·a10(옅게는 a2·a12): 위쪽 바와 아래쪽 바, 팔이 함께 겹쳐 보이는 잔상 → 중간 원화(바가 배 높이)를 한 장 더하거나 다시 굽기 ; 원화 F1·F2는 문제없음(자세·기구·광배근 빨강이 맞음) ; (참고) [신규] F1의 시작 높이가 어깨 높이라 조금 낮음, 눈높이쯤에서 시작하면 움직이는 범위가 더 잘 보임
- 자극 부위·난이도 수정: 없음
- 설명(ko): 도르래를 맨 위에 맞추고 짧은 일자 바를 답니다. 손등이 위를 보게 바를 어깨너비로 잡고 한 걸음 물러나 엉덩이를 살짝 뒤로 빼며 상체를 조금 숙입니다. 팔꿈치는 아주 살짝만 굽혀 그 각도로 고정합니다. 숨을 내쉬며 팔을 편 채 바를 큰 원을 그리듯 허벅지 앞까지 끌어내립니다(광배근). 숨을 들이쉬며 바를 어깨 높이 위까지 천천히 돌려보냅니다. 팔꿈치를 굽혀 팔 힘으로 누르기 쉬우니 팔꿈치 각도를 처음 그대로 둡니다. 허리를 젖히거나 상체를 흔들지 않고, 어깨가 아프면 올리는 높이를 줄입니다. 쉽게: 가벼운 무게로 바를 배 높이까지만 내립니다. 어렵게: 허벅지 앞에서 2초 멈추고 3초에 걸쳐 올립니다.
- 설명(en): Set the pulley at the top and attach a short straight bar. Grip the bar overhand at shoulder width, step back one step, push your hips back slightly and lean your torso a little forward. Bend your elbows only very slightly and lock that angle. Breathe out and sweep the bar down in a wide arc to the front of your thighs with straight arms (lats). Breathe in and let the bar return slowly to just above shoulder height. It is easy to bend the elbows and push with the arms, so keep the elbow angle as it started. Do not arch your back or rock your torso, and raise the bar less high if your shoulders hurt. Easier: Use a light weight and bring the bar only to belly height. Harder: Pause 2 seconds at the thighs and take 3 seconds to raise.

### m_cable_crunch
- 그림: 수정 — [신규] 애니 a4·a6·a8·a10: 머리와 팔이 둘로 겹쳐 보이는 잔상 → 중간 원화를 한 장 더하거나 다시 굽기 ; 원화 F1·F2는 문제없음(무릎 꿇은 자세·로프·복근 빨강이 맞음) ; (참고) [신규] F2에서 말아 내린 범위가 작아 팔꿈치가 허벅지 가까이 오지 않음, 등을 더 둥글게 만 모습이면 동작이 더 잘 읽힘
- 자극 부위·난이도 수정: 없음
- 설명(ko): 도르래를 맨 위에 맞추고 로프를 단 뒤 기구를 보고 무릎을 꿇습니다. 로프 양 끝을 잡아 머리 옆에 고정하고 엉덩이는 발뒤꿈치에서 띄웁니다. 숨을 내쉬며 등을 둥글게 말아 팔꿈치를 허벅지 쪽으로 내립니다(복근). 배가 가장 많이 조여지는 곳에서 1초 멈춥니다. 숨을 들이쉬며 등을 천천히 펴 처음 자세로 돌아옵니다. 엉덩이를 뒤로 빼거나 팔로 로프를 당기기 쉬우니 엉덩이와 손 위치는 그대로 두고 몸통만 맙니다. 목을 손으로 세게 당기지 않고, 허리가 아프면 무게를 줄입니다. 쉽게: 가벼운 무게로 절반만 말아 내립니다. 어렵게: 무게를 올리거나 아래에서 2초 멈춥니다.
- 설명(en): Set the pulley at the top, attach the rope and kneel facing the machine. Hold both ends of the rope fixed beside your head and keep your hips lifted off your heels. Breathe out and round your back, bringing your elbows down toward your thighs (abs). Pause for 1 second where your abs are tightest. Breathe in and uncurl slowly back to the start. It is easy to sit the hips back or pull the rope with the arms, so keep hips and hands where they are and curl only the torso. Do not yank on your neck, and reduce the weight if your lower back hurts. Easier: Use a light weight and curl only halfway. Harder: Add weight or pause 2 seconds at the bottom.

### m_barbell_row
- 그림: 수정 — [신규] 애니 a4·a10: 바벨과 팔이 위아래 두 곳에 겹쳐 보이는 잔상 → 중간 원화를 한 장 더하거나 다시 굽기 ; 원화 F1·F2는 문제없음(숙인 자세·당긴 자세·등 빨강이 맞음) ; (참고) [신규] 인물이 화면 높이의 60%쯤으로 같은 묶음의 선 자세 종목보다 작고 위아래 여백이 큼 ; (참고) 지금 설명은 당기는 곳이 한국어 "아랫배 쪽", 영어 "lower ribs"로 서로 다름, 그림은 아래 갈비뼈와 배꼽 사이
- 자극 부위·난이도 수정: 자극 부위: 광배근, 등 중앙(능형근·승모근 중부), 이두, 허리(기립근) / 난이도: 3 그대로 — 숙인 자세를 버티는 허리를 보조근으로 더하기를 제안
- 설명(ko): 발을 골반 너비로 벌리고 손등이 앞을 보게 바벨을 어깨너비보다 조금 넓게 잡습니다. 무릎을 살짝 굽히고 엉덩이를 뒤로 빼며 등을 편 채 상체를 깊이 숙여 바를 무릎 아래에 늘어뜨립니다. 숨을 내쉬며 팔꿈치를 몸 뒤로 끌어 바를 아래 갈비뼈와 배꼽 사이로 당깁니다. 끝에서 날개뼈(견갑골)를 모읍니다(광배근·등 중앙). 숨을 들이쉬며 팔이 펴질 때까지 바를 천천히 내립니다. 상체를 세웠다 숙였다 하며 반동을 쓰기 쉬우니 상체 각도를 처음 그대로 둡니다. 등이 둥글게 말리거나 허리가 아프면 멈추고 무게를 줄입니다. 쉽게: 가벼운 바로 하거나 상체를 덜 숙입니다. 어렵게: 위에서 1초 멈추고 3초에 걸쳐 내립니다.
- 설명(en): Stand with feet hip-width apart and grip the barbell overhand, slightly wider than your shoulders. Bend your knees slightly, push your hips back and lean far forward with a flat back so the bar hangs below your knees. Breathe out and drive your elbows back, pulling the bar to between your lower ribs and navel. Squeeze your shoulder blades together at the top (lats, mid back). Breathe in and lower the bar slowly until your arms are straight. It is easy to rock the torso up and down for momentum, so keep the torso angle as it started. If your back rounds or your lower back hurts, stop and reduce the weight. Easier: Use a light bar or lean forward less. Harder: Pause 1 second at the top and take 3 seconds to lower.

### m_barbell_curl
- 그림: 수정 — [신규] F1: 손등이 앞을 보는 오버핸드로 바를 잡음(바벨 컬은 손바닥이 앞을 보는 언더핸드) → 손바닥이 앞을 보게 잡은 모습으로 다시 그림 ; [신규] 애니 a4·a10: 바벨이 허벅지와 어깨 두 곳에 겹쳐 보이는 잔상 → 중간 원화(팔꿈치 직각)를 한 장 더하거나 다시 굽기 ; (참고) [신규] 전완은 칠해지지 않음(보조근)
- 자극 부위·난이도 수정: 없음
- 설명(ko): 발을 골반 너비로 벌리고 서서 손바닥이 앞을 보게 바벨을 어깨너비로 잡습니다. 팔을 펴 바를 허벅지 앞에 두고 팔꿈치를 옆구리에 붙입니다. 숨을 내쉬며 팔꿈치를 굽혀 바를 어깨 앞까지 감아 올립니다(이두). 숨을 들이쉬며 팔이 거의 펴질 때까지 바를 천천히 내립니다. 허리를 젖혀 반동으로 올리기 쉬우니 배에 힘을 주고 몸통을 세워 둡니다. 팔꿈치가 앞으로 나가면 어깨 힘을 쓰게 되니 팔꿈치를 옆구리에 둡니다. 손목이 뒤로 꺾이지 않게 하고, 손목이나 팔꿈치가 아프면 무게를 줄입니다. 쉽게: 빈 바나 가벼운 덤벨로 합니다. 어렵게: 3초에 걸쳐 내리거나 무게를 조금씩 올립니다.
- 설명(en): Stand with feet hip-width apart and grip the barbell underhand (palms forward) at shoulder width. Let the bar rest in front of your thighs with arms straight and tuck your elbows to your sides. Breathe out and bend your elbows to curl the bar up to the front of your shoulders (biceps). Breathe in and lower the bar slowly until your arms are almost straight. It is easy to lean back and swing the bar up, so tighten your abs and keep your torso upright. If the elbows drift forward the shoulders take over, so keep them at your sides. Do not let your wrists bend back, and reduce the weight if your wrists or elbows hurt. Easier: Use an empty bar or light dumbbells. Harder: Take 3 seconds to lower or add weight little by little.

### m_barbell_squat
- 그림: 통과 — (참고) [신규] 허리(기립근)는 칠해지지 않고 허벅지 앞·엉덩이만 빨강(보조근이라 참고) ; 애니메이션은 잔상 없이 이어짐
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바를 가슴 높이 거치대에 걸고 그 밑으로 들어가 목 아래 어깨 살(승모근) 위에 얹습니다. 바를 들어 두세 걸음 물러나 발을 어깨너비로 벌리고 발끝을 살짝 바깥으로 둡니다. 숨을 크게 들이쉬어 배에 힘을 주고 엉덩이를 뒤로 빼며 허벅지가 바닥과 나란해질 때까지 앉습니다. 숨을 내쉬며 발바닥 전체로 바닥을 밀어 일어섭니다(대퇴사두·대둔근). 무릎이 안쪽으로 모이기 쉬우니 무릎을 발끝과 같은 방향으로 벌립니다. 상체가 앞으로 무너지면 가슴을 세워 바가 발 가운데 위에 오게 합니다. 허리가 둥글게 말리거나 아프면 그 깊이에서 멈추고 무게를 줄입니다. 쉽게: 빈 바로 하거나 뒤에 벤치를 두고 엉덩이가 닿으면 일어섭니다. 어렵게: 아래에서 2초 멈추거나 무게를 조금씩 올립니다.
- 설명(en): Set the bar on a rack at chest height, step under it and rest it on the muscle below your neck (traps). Lift the bar, take two or three steps back, and stand with feet shoulder-width apart, toes turned slightly out. Take a big breath in, tighten your abs, and sit your hips back until your thighs are parallel to the floor. Breathe out and push the floor away with your whole foot to stand (quads, glutes). Knees tend to cave in, so press them out in line with your toes. If your torso collapses forward, lift your chest so the bar stays over the middle of your feet. If your lower back rounds or hurts, stop at that depth and reduce the weight. Easier: Use the empty bar or put a bench behind you and stand up when your hips touch it. Harder: Pause 2 seconds at the bottom or add weight little by little.

### m_overhead_press
- 그림: 수정 — [신규] F2: 어깨(삼각근) 빨강이 거의 빠지고 위팔만 빨강 → F1처럼 어깨를 빨강으로 칠하고 삼두는 위팔 뒤쪽에 ; [신규] F1: 위팔 빨강이 앞·바깥쪽(이두 자리)에 칠해져 삼두로 읽히지 않음 [추정] → 위팔 뒤쪽 삼두로 ; [신규] F2: 오른쪽 원판 위쪽이 화면 밖으로 조금 잘림 → 바벨 전체가 화면 안에 들어오게 ; [신규] 애니 a4·a10: 바벨과 팔이 어깨 앞과 머리 위 두 곳에 겹쳐 보이는 잔상 → 중간 원화(바가 이마 높이)를 한 장 더하거나 다시 굽기
- 자극 부위·난이도 수정: 없음
- 설명(ko): 바를 어깨너비보다 조금 넓게 잡아 어깨 앞쪽(쇄골 위)에 얹고 발을 골반 너비로 벌려 섭니다. 팔꿈치를 바 바로 아래에 두고 손목을 곧게 세웁니다. 숨을 들이쉬어 배와 엉덩이에 힘을 줍니다. 숨을 내쉬며 턱을 살짝 당겨 바가 얼굴 앞을 곧게 지나가도록 머리 위로 밀어 올립니다(삼각근·삼두). 팔이 다 펴지면 바가 귀 옆 위쪽에 오게 합니다. 숨을 들이쉬며 바를 쇄골까지 천천히 내립니다. 허리를 뒤로 젖혀 밀기 쉬우니 갈비뼈를 내리고 엉덩이에 힘을 주며, 어깨나 허리가 아프면 무게를 줄입니다. 쉽게: 빈 바로 하거나 앉아서 덤벨로 합니다. 어렵게: 3초에 걸쳐 내리거나 무게를 조금씩 올립니다.
- 설명(en): Grip the bar slightly wider than your shoulders, rest it on the front of your shoulders (on the collarbones) and stand with feet hip-width apart. Keep your elbows directly under the bar and your wrists straight. Breathe in and tighten your abs and glutes. Breathe out, tuck your chin slightly and press the bar straight up past your face to overhead (delts, triceps). At lockout the bar should sit above your ears. Breathe in and lower the bar slowly to your collarbones. It is easy to lean back to press, so keep your ribs down and glutes tight, and reduce the weight if your shoulders or lower back hurt. Easier: Use the empty bar or press dumbbells seated. Harder: Take 3 seconds to lower or add weight little by little.

### m_front_squat
- 그림: 수정 — [신규] F1·F2: 팔꿈치가 아래를 향한 채 손으로 바를 쥐고 있어 프레스 시작 자세처럼 보임 → 팔꿈치를 앞으로 높이 들어 위팔이 바닥과 거의 나란하고 바가 어깨 앞쪽에 얹힌 모습으로 다시 그림 ; [신규] 애니 a4·a10: 선 몸과 앉은 몸이 둘로 겹쳐 보이는 잔상 → 중간 원화(반쯤 앉은 자세)를 한 장 더하거나 다시 굽기 ; (참고) [신규] 바에 원판이 없고 조임쇠가 한쪽에만 그려짐, 복근은 칠해지지 않음(보조근) ; 설명·그림 불일치: 설명은 팔꿈치를 높이 드는데 그림은 팔꿈치가 낮음, 그림이 틀림
- 자극 부위·난이도 수정: 난이도: 4 [추정] — 바를 어깨 앞에 얹는 자세에 손목·어깨 유연성과 상체 버팀이 더 필요해 바벨 스쿼트(3)보다 한 단계 위로 제안, 자극 부위는 그대로
- 설명(ko): 바를 가슴 위쪽 높이 거치대에 걸고 어깨너비로 잡은 뒤 팔꿈치를 앞으로 높이 들어 바를 어깨 앞쪽(쇄골 위)에 얹습니다. 손은 바를 꽉 쥐지 않고 손가락으로 받치기만 합니다. 뒤로 물러나 발을 어깨너비로 벌리고 발끝을 살짝 바깥으로 둡니다. 숨을 들이쉬어 배에 힘을 주고 상체를 세운 채 허벅지가 바닥과 나란해질 때까지 앉습니다. 숨을 내쉬며 발바닥 전체로 바닥을 밀어 일어섭니다(대퇴사두·대둔근). 팔꿈치가 떨어지면 바가 앞으로 굴러가니 일어설 때 팔꿈치부터 들어 올립니다. 손목이나 허리가 아프면 무게와 깊이를 줄입니다. 쉽게: 빈 바로 하거나 두 팔을 가슴 앞에서 엇갈려 바를 받칩니다. 어렵게: 아래에서 2초 멈추거나 무게를 조금씩 올립니다.
- 설명(en): Set the bar on a rack at upper-chest height, grip it at shoulder width, then lift your elbows high in front so the bar rests on the front of your shoulders (on the collarbones). Do not squeeze the bar; just support it with your fingers. Step back and stand with feet shoulder-width apart, toes turned slightly out. Breathe in, tighten your abs and, keeping your torso upright, squat until your thighs are parallel to the floor. Breathe out and push the floor away with your whole foot to stand (quads, glutes). If your elbows drop the bar rolls forward, so lead with your elbows as you rise. If your wrists or lower back hurt, reduce the weight and the depth. Easier: Use the empty bar or cross your arms in front of your chest to hold the bar. Harder: Pause 2 seconds at the bottom or add weight little by little.
