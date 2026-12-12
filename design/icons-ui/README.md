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
| `eq-none.svg` | 기구 없음(맨몸) |
| `level-1.svg` · `level-2.svg` · `level-3.svg` | 난이도 막대 3개 (켜지지 않은 막대는 30% 투명) |
| `camera-countable.svg` | "카메라로 셀 수 있음" 작은 관절 점 마크 (앱 아이콘 시안 A 와 같은 모양) |

## 앱에 넣을 때

아직 화면에는 연결하지 않았습니다. 지금 탭은 Material 아이콘을 씁니다.
넣는 방법은 둘 중 하나를 고르면 됩니다.

- `flutter_svg` 패키지를 추가해 SVG 를 그대로 씀 (패키지 추가가 필요).
- 패키지 없이 같은 모양을 `CustomPainter` 로 옮김 (선·원·사각형뿐이라 짧음).

## 다시 만들기

`python3 design/tools/uiicons.py` (Pillow 필요). 모양 숫자는 그 파일 안에 있습니다.
