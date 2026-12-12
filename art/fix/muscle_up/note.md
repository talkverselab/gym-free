# muscle_up — 다시 그리기

- 분류: 자세 (리뷰 7절, 요청 정리 14번)
- 지금 그림: `art/plates/muscle_up/` (2장: frame-1.jpg, frame-2.jpg)
- 문제: 두 장 모두 매달린 자세라 바 위로 올라가는 동작이 없습니다.
- 빨간 근육(`tools/art/motions.py`): latissimus dorsi, chest, triceps

## 그릴 자세

1. `frame-1.jpg`: 옆모습을 권합니다. 팔을 다 편 매달림.
2. `frame-2.jpg`: 가슴이 바 높이까지 당겨지고 팔꿈치가 뒤로, 손목이 바 위로 넘어가기 직전.
3. `frame-3.jpg`: 바 위로 올라가 팔을 편 지지 자세. 바가 엉덩이 높이.

장 수가 2 → 3 로 바뀝니다. 넣을 때 `lib/widgets/exercise_illustration.dart` 의 장 수와 `tools/art/motions.py` 의 `pairs` 도 맞춰야 합니다.

규격은 `art/fix/README.md` 와 같습니다.
