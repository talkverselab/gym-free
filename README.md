# Gym Free 🏋️

**맨몸운동 코치 앱** — 카메라로 자세를 추적해 횟수·휴식시간을 자동 기록하고, 기록 데이터로 다음 운동계획을 만들어주는 Flutter 앱.

A bodyweight training coach app: the camera tracks your form, auto-counts reps and rest, and your records drive the next workout plan.

## 핵심 설계: 영상 대신 스켈레톤 기록

프라이버시와 저장공간을 위해 **동영상을 저장하지 않습니다**. Google ML Kit(BlazePose)로 온디바이스에서 33개 관절 좌표만 추출해 저장합니다.

- 색상 없음 · 얼굴 인식 없음 · 몸의 움직임만 기록
- 15fps로 양자화 + gzip 압축 → **약 2~4MB / 1시간** (1080p 영상 대비 약 1/1000)
- 휴식 중에는 프레임을 기록하지 않아 실제 파일은 더 작음
- 기록된 좌표로 스틱피겨 리플레이 재생 가능

## 기능 (MVP)

| 기능 | 설명 |
|---|---|
| 온보딩 | 신체정보 · 목표 · 주간 가능 시간 · 보유 장비 · 체력 테스트 |
| 운동계획 생성 | 규칙 기반 온디바이스 알고리즘. 최근 기록의 목표 달성률에 따라 자동 증량/디로드 |
| 운동 세션 | 카메라 포즈 추적, 관절 각도 기반 자동 횟수 카운팅, 움직임 감지 기반 자동 휴식 타이머 |
| 기록 확인/수정 | 자동 기록된 세트별 횟수·휴식시간을 유저가 검토하고 수정 |
| 운동 가이드 | 맨몸 8종 + 탄력밴드 · 덤벨 · 요가매트 · 철봉 운동 카탈로그 |
| 리플레이 | 저장된 관절 데이터를 스틱피겨 애니메이션으로 재생 |
| 다국어 | 한국어 / English |

## 기술 스택

- **Flutter** (Android 우선, iOS 확장 가능) · 패키지명 `com.gymfree.gymfree`
- **google_mlkit_pose_detection** — 온디바이스 BlazePose 33-landmark 추적
- **camera** — NV21 스트림 → ML Kit 입력
- 로컬 저장만 사용 (SharedPreferences + JSON/gzip 파일). 서버 없음.

## 구조

```
lib/
  core/        테마(다크+네온), ko/en 문자열
  models/      프로필 · 운동 · 계획 · 세션 기록
  data/        운동 카탈로그, 로컬 저장소
  logic/       횟수 카운터(관절 각도 상태머신), 휴식 감지(움직임 에너지),
               포즈 레코더(양자화+gzip), 계획 생성기(규칙 기반)
  screens/     온보딩 · 홈 · 계획 · 세션(카메라) · 리뷰 · 리플레이 · 가이드 · 기록
  widgets/     스켈레톤 페인터(네온 글로우)
```

## 실행

```bash
flutter pub get
flutter run          # 연결된 Android 기기
flutter build apk    # 릴리즈 APK
```

## 로드맵

- [ ] 유료 버전: 트레이너 매칭 — 스켈레톤 리플레이(수십 KB)를 트레이너에게 전송, 직접 조언·계획 작성
- [ ] 계획 생성기를 AI(Claude API)로 교체 가능한 구조 (현재 규칙 기반 모듈과 동일 인터페이스)
- [ ] iOS 빌드 (Mac 필요)
