# 아이콘 생성 스크립트

- `icons.py`: SVG 쓰기와 PNG 그리기(4배로 그린 뒤 줄임) 공용 함수.
- `appicon.py`: `design/icon/` 앱 아이콘 시안 A·B 와 확인 그림.
- `uiicons.py`: `design/icons-ui/` 화면 안 아이콘 세트와 확인 그림.

`python3 design/tools/<파일>` 로 실행합니다. Pillow 와 `assets/fonts/pretendard/` 가 필요합니다.
- `dart_icons.py`: 같은 모양으로 `lib/widgets/gf_icon_shapes.dart` 를 씁니다(앱 안 아이콘, 패키지 없이 `CustomPainter` 로 그림). 실행 뒤 `dart format lib/widgets/gf_icon_shapes.dart`.
