# Gemini(Veo) 이미지→영상 파일럿 — 원본 위치와 프롬프트

원본(720×1080 JPG)은 모두 `C:\Users\Johnjeon\gym-free\assets\exercises\<종목>\frame-N.jpg` 입니다.
클립 하나 = 인접한 원화 두 장(시작 프레임 = frame-N, 끝 프레임 = frame-N+1).
시작·끝 두 장을 모두 받는 모드(Veo 3.1 "첫 프레임 + 마지막 프레임")가 있으면 둘 다 넣고,
시작 한 장만 받으면 frame-N만 넣고 아래 문장으로 끝 자세를 설명합니다.

## 공통 스타일 문장 (모든 클립 앞에 붙임)

```
Hand-drawn fitness illustration, a woman wearing a cap, black-and-white muscle
line art on light grey paper, the working muscles shaded red, a thin red guide
line. Fixed camera, no zoom, no pan. The paper background, outfit, line style
and red shading stay identical in every frame. One slow, controlled movement,
about 3 seconds. Nothing moves except what is described below.
The red shading stays on exactly the same muscle groups in every frame: {근육 목록}.
```

`{근육 목록}`은 종목마다 아래 표의 것으로 바꿉니다. 원화끼리 빨간 부위가 다르면(버피가 그렇습니다)
영상도 중간에 색이 옮겨 다니므로, 원화를 다시 그릴 때도 같은 목록을 씁니다.

| 종목 | 빨간 근육 (영어 그대로 넣기) |
|---|---|
| 버피 | quadriceps, glutes, chest, front shoulders, triceps, abdominals |
| 스쿼트 | quadriceps, glutes, hamstrings |
| 풀업 | latissimus dorsi, rear shoulders (posterior deltoids), biceps, upper back (rhomboids, lower trapezius) |

## 버피 (`assets\exercises\burpee\`)

| 클립 | 시작 | 끝 | 동작 문장 |
|---|---|---|---|
| 1→2 | frame-1.jpg | frame-2.jpg | From standing upright, she bends her knees and hips and lowers into a deep crouch, placing both palms flat on the floor just in front of her feet. Her feet stay planted the whole time; no hop, no jump. She ends exactly in the crouch pose of the last frame. |
| 2→3 | frame-2.jpg | frame-3.jpg | From the crouch with palms on the floor, she jumps both feet straight back together and lands in a straight-arm plank, body in one straight line from head to heels. Her hands do not move. She ends exactly in the plank pose of the last frame. |

## 스쿼트 (`assets\exercises\squat\`)

| 클립 | 시작 | 끝 | 동작 문장 |
|---|---|---|---|
| 1→2 | frame-1.jpg | frame-2.jpg | Arms stay extended straight forward at shoulder height. She sits back: hips move down and back, knees bend to a quarter squat, heels stay flat on the floor, torso leans slightly forward. |
| 2→3 | frame-2.jpg | frame-3.jpg | Continuing the squat, she lowers further to a half squat, thighs approaching parallel, knees tracking over the toes, back straight, arms still extended forward. |
| 3→4 | frame-3.jpg | frame-4.jpg | She lowers to a full squat, thighs parallel to the floor, hips just below the knees, heels down, chest up, arms extended forward. |
| 4→5 | frame-4.jpg | frame-5.jpg | She settles into the deepest squat position of the last frame, hips low between the heels, balance steady, arms extended forward. |

## 풀업 (`assets\exercises\pullup\`) — 주의

원화 3장이 모두 사람을 화면 가운데 두고 그려서(철봉 높이가 장마다 다름) 어떤 프롬프트를 줘도
몸이 올라가는 대신 철봉이 내려오는 영상이 나옵니다. 또 frame-3은 frame-2와 거의 같습니다.
그래도 시험해 보려면:

| 클립 | 시작 | 끝 | 동작 문장 |
|---|---|---|---|
| 1→2 | frame-1.jpg | frame-2.jpg | Hanging from the bar with straight arms, she pulls her body straight up until her chin passes the bar, elbows driving down and back, shoulder blades squeezing together, legs hanging still. The bar stays fixed; her body rises. |

## 결과 확인 기준

1. 선이 녹거나 흔들리지 않는가, 종이 배경이 유지되는가.
2. 빨간 자극 부위가 엉뚱한 곳으로 번지지 않는가.
3. 설명한 동작 외에 딴 움직임(점프, 팔 흔들기)이 끼지 않는가.
4. 끝 자세가 끝 프레임과 같은가 (앱에서는 원화를 키프레임으로 쓰므로 끝이 맞아야 안 튄다).

mp4로 받으면 `python tools/art/ai_animate.py`가 읽는 위치
`build\ai-anim\<종목>\pair-N.<backend>.mp4` 에 넣어두면 같은 규격의 anim.webp로 굽습니다
(Gemini 결과는 `pair-1.gemini.mp4`처럼 이름 붙이면 됨 — 백엔드 이름만 스크립트에 한 줄 추가).
