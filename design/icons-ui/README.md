# 화면 안 아이콘 세트 (리뷰 5.5)

24×24 격자, 선 두께 2, 둥근 끝·둥근 꺾임. 색은 `currentColor` 라서 쓰는 곳에서 색을 입힙니다.
`preview.png` 에 큰 그림, 3배, 실제 1배 크기가 함께 있습니다.

| 파일 | 쓰는 곳 |
|---|---|
| `tab-today.svg` | 탭 "오늘" (해) |
| `tab-plan.svg` | 탭 "계획" (목록) |
| `tab-workout.svg` | 탭 "운동" (덤벨) |
| `tab-records.svg` | 탭 "기록" (달력) |
| `eq-dumbbell.svg` · `eq-kettlebell.svg` · `eq-band.svg` · `eq-barbell.svg` · `eq-machine.svg` | 기구 고르기, 운동 목록의 기구 표시 |
| `eq-bar.svg` · `eq-mat.svg` | 철봉, 요가매트 |
| `eq-none.svg` | 기구 없음(맨몸) |
| `level-1.svg` · `level-2.svg` · `level-3.svg` | 난이도 막대 3개 (켜지지 않은 막대는 30% 투명) |
| `camera-countable.svg` | "카메라로 셀 수 있음" 작은 관절 점 마크 (앱 아이콘 시안 A 와 같은 모양) |

## 앱에서

`lib/widgets/gf_icon.dart` 의 `GfIconView(GfIcon.xxx)` 와 `GfDifficulty` 로 그립니다(패키지 없이 `CustomPainter`).
모양 데이터 `lib/widgets/gf_icon_shapes.dart` 는 `design/tools/dart_icons.py` 가 만들므로 SVG 와 앱 모양이 같습니다.
쓰는 곳: 아래 탭 4개, 어디서 운동(맨몸·집에서 기구·헬스장), 가진 도구 칩, 운동 상세의 기구·난이도, 운동 목록 카드의 난이도·카메라 표시.

## 다시 만들기

`python3 design/tools/uiicons.py` (Pillow 필요). 모양 숫자는 그 파일 안에 있습니다.
