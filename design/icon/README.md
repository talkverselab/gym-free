# 앱 아이콘 시안 (리뷰 5.5)

관절 점 마크 시안 두 가지입니다. **시안 A 로 정했습니다(사용자 2026-12-12).** `assets/icon/icon.png`·`icon_fg.png` 를 A 로 바꿨고, 폰 홈 화면 아이콘은 아래 2·3번을 거쳐야 바뀝니다.

| 파일 | 내용 |
|---|---|
| `mark-a.svg`, `mark-a-1024.png` | 시안 A: 스쿼트 자세의 관절 점(머리·어깨·엉덩이·무릎·발목·손)만 크게 |
| `mark-b.svg`, `mark-b-1024.png` | 시안 B: 같은 사람을 줄여 한 바퀴 링(횟수 세기) 안에 |
| `mark-*-foreground.svg`, `mark-*-foreground-1024.png` | 안드로이드 적응형 아이콘 앞면(투명 바탕) |
| `preview.png` | 원·둥근 사각 가림, 가운데 66% 안전 영역, 48px·29px 축소 확인 |
| `compare-small.png` | 지금 아이콘과 A·B를 같은 크기로 나란히 |

색: 바탕 `#0A0C10`, 마크 라임 `#C6FF4A`(design/tokens 의 행동 색).

## 축소 확인

- 48px: 둘 다 사람 모양이 보입니다.
- 29px(설정 화면·알림 크기): A 는 자세가 그대로 읽히고, B 는 링이 먼저 보이고 안의 사람은 점 덩어리로 보입니다.
- 지금 아이콘은 선이 가늘어 29px 에서 거의 사라집니다.

추천은 **A** 입니다. 작은 크기에서 가장 잘 읽히고, 앱 안의 "카메라로 셀 수 있음" 표시(`design/icons-ui/camera-countable.svg`)와 같은 모양이라 한 가족으로 보입니다.

## 교체 방법 (1번은 끝남)

1. 고른 시안의 `mark-?-1024.png` → `assets/icon/icon.png`, `mark-?-foreground-1024.png` → `assets/icon/icon_fg.png` 로 복사.
2. `dart run flutter_launcher_icons` (pubspec.yaml 설정 그대로).
3. 2번은 `android/`·`ios/` 아래 아이콘 파일을 새로 씁니다. 이 브랜치 규칙상 그 폴더는 건드리지 않으므로, 빌드하는 쪽(짐프리 세션)에서 하거나 따로 허락을 받고 합니다.

## 다시 만들기

`python3 design/tools/appicon.py` (Pillow 필요). 모양 숫자는 그 파일 안에 있습니다.
