# 틀린 운동 그림 다시 받기 (리뷰 7절, 요청 정리 14번)

사용자 결정(2026-12-13): **지금 그림체 그대로**(밝은 종이, 회색 연필 선, 대상 근육만 빨강) 틀린 그림만 다시 받습니다.
어두운 배경·라임 재작업은 나중이고 `art/dark/` 자리입니다.

`current-sheet.jpg` 는 지금 그림을 종목별로 모은 확인용입니다.

## 목록 (21종목)

| 분류 | 종목 |
|---|---|
| 자세가 틀림 | pullup · chin_up · muscle_up · m_hack_squat · m_high_row · m_lateral_raise · underhand_row · inverted_row · m_bench_press · m_smith_deadlift · m_assisted_pullup · band_pullapart · situp · l_sit · fire_hydrant · plank |
| 빨간 근육이 운동과 안 맞음 | db_shrug · band_pullapart · inverted_row · db_curl |
| 장마다 인물 크기가 바뀜 | bird_dog · side_plank · jump_squat |

종목마다 `art/fix/<id>/note.md` 에 문제와 장별로 그릴 자세를 적었습니다.

## 규격 (지금 `art/plates/` 와 같게)

- `art/fix/<id>/frame-N.jpg`, 720×1080 JPG(세로 2:3), 보통 3장(시작·중간·끝).
- 같은 인물(캡을 쓴 여성, 운동복), 밝은 종이 바탕, 회색 연필 선화. 빨강은 note.md 의 대상 근육에만.
- 세 장 모두 카메라 위치·인물 크기·발(또는 받친 손·무릎) 위치를 같게. 몸만 움직입니다.
- 기구 종목은 세 장 모두 같은 기구 모양.
- 가는 빨간 기준선이 있는 종목은 지금과 같은 자리에. 순서 숫자·배지는 넣지 않습니다.

## 상태

- **그림은 아직 없습니다.** 이 저장소 작업 환경에서는 그림 생성 도구에 닿지 않아 목록과 규격만 만들었습니다.
- 받은 뒤 흐름: 이 폴더에 `frame-N.jpg` → 리뷰 심사(자세·크기·빨강, `tools/art/motions.py` 와 대조) → `tools/art/grok/install_plates.py` 로 `art/plates/` 반영 → 애니메이션 다시 굽기.
- 참고: `HANDOFF.md` 기록상 FLUX.2 klein(로컬·LoRA)은 화풍은 지키지만 자세를 바꾸지 못했습니다(11-25 시험 28장 중 0, LoRA 0/9). 자세를 고치는 일이라 이번에도 같은 한계가 있을 수 있습니다.
