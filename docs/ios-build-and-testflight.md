# Gym Free — iOS 빌드 → TestFlight (맥 없이, GitHub Actions만으로)

> 태국어 앱(`talkverselab/talkverse-th`)에서 검증된 경로를 그대로 옮긴 것. 원본 안내서:
> `C:\Users\Johnjeon\talkverse\th\docs\ios-build-and-testflight.md`.
>
> **결과**: `main` 푸시 → GitHub macOS 러너가 Xcode로 빌드·서명 → TestFlight 업로드 → 아이폰 TestFlight 앱에서 받음.
> 안드로이드의 「푸시 → 릴리스 APK → 앱 내 업데이트」에 해당하는 iOS 경로다.

---

## 0. 이 저장소에서 다른 점 (태국어 앱과 비교)

| 항목 | 태국어 앱 | Gym Free |
|---|---|---|
| 저장소 | public → macOS 러너 무료 | **private → macOS 분당 요금이 리눅스의 10배** (Free 플랜 월 2,000분 = macOS 200분 ≈ 빌드 15~20회). 그래서 `ios-build.yml`은 수동/iOS 파일 변경 때만, `ios-testflight.yml`은 `IOS_TESTFLIGHT_ENABLED` 변수로 켜고 끈다. 자주 쓰려면 저장소를 public으로 돌리거나 GitHub 유료 플랜. |
| 브랜치 | master | **main** |
| 번들 ID | com.talkverse.thaiUniverse | **com.gymfree.gymfree** |
| iOS 최소 버전 | 13 | **15.5** — ML Kit 포즈 인식(`google_mlkit_pose_detection` 0.15)이 요구. `ios/Podfile`과 pbxproj에 반영함 |
| 권한 문구 | 마이크·음성인식 | **카메라**(NSCameraUsageDescription)·**모션**(NSMotionUsageDescription, 주머니 모드 가속도계). 둘 다 `Info.plist`에 넣음. `ITSAppUsesNonExemptEncryption=false`로 TestFlight 수출규정 질문 생략 |
| 앱 내 업데이트 | 안드로이드 APK 설치 | iOS에서는 프로필의 "앱 업데이트" 항목이 TestFlight 안내로 바뀜(`Platform.isIOS`) |
| Flutter | stable 최신 | **3.41.7 고정** (안드로이드 CI와 같게) |

## 1. 이미 해 둔 것 (2026-09-12)

- [x] `.github/workflows/ios-build.yml` — 무서명 빌드, 수동 실행(Actions 탭 → Run workflow) 또는 `ios/**` 변경 푸시
- [x] `.github/workflows/ios-testflight.yml` — 서명 + TestFlight 업로드, `IOS_TESTFLIGHT_ENABLED=true`일 때만 실행
- [x] `release.yml` `paths-ignore`에 `ios/**`, `.github/workflows/ios-*.yml`, `tools/**`, `docs/**` — iOS·문서 커밋이 안드로이드 릴리스를 만들지 않게
- [x] `ios/Podfile` (platform 15.5), pbxproj `IPHONEOS_DEPLOYMENT_TARGET = 15.5`
- [x] `Info.plist` 권한 문구·암호화 면제
- [x] `tools/ios/make_ios_cert.py` — 번들 ID 등록·배포 인증서·.p12·시크릿 파일 생성 도구
- [x] `.gitignore`에 `ios_secrets/`, `*.p12`, `*.p8`, `*.mobileprovision`
- [x] 앱: iOS에서 업데이트 항목이 TestFlight 안내로 표시

## 2. 사용자가 할 일 (순서대로)

### 2-1. Apple Developer Program
developer.apple.com/account → Membership 에서 **유료 멤버십(연 99달러) 활성** 확인. 태국어 앱과 같은 계정이면 이미 돼 있음.

### 2-2. 무서명 빌드 먼저 확인 (계정 없이 됨)
GitHub → gym-free → Actions → **iOS Build (unsigned)** → Run workflow. 6~8분 뒤 성공하면 iOS 프로젝트가 러너에서 컴파일되는 것.
실패하면 로그를 나에게 주면 됨(대개 Podfile/최소 버전/플러그인 문제).

### 2-3. 번들 ID 등록 + 인증서 (Windows에서, 맥 불필요)
태국어 앱에서 만든 **팀 공용 배포 인증서(`dist.p12`)를 재사용**한다(배포 인증서는 계정당 2~3개 한도). 번들 ID만 새로 등록:

```bash
python -m pip install PyJWT cryptography requests
python -X utf8 tools/ios/make_ios_cert.py --key-id <KEY_ID> --issuer-id <ISSUER_ID> --p8 AuthKey_<KEY_ID>.p8 \
    --bundle-id com.gymfree.gymfree --app-name "Gym Free" --out ./ios_secrets
```
- API 키(`KEY_ID`·`ISSUER_ID`·`.p8`)는 태국어 앱 때 만든 `github-ci` 키 그대로.
- 도구가 새 인증서를 만들려다 "maximum number of certificates"가 나오면 정상 — 그때는 `ios_secrets/secrets.txt`의 `IOS_DIST_P12_BASE64`·`IOS_DIST_P12_PASSWORD` 두 줄을 **태국어 앱 시크릿 값으로 바꿔** 쓴다(같은 팀이라 같은 인증서로 서명 가능).
- `ios_secrets/`는 커밋되지 않는다(.gitignore). 쓰고 나면 OneDrive 등에 옮기고 지울 것.

### 2-4. App Store Connect 앱 레코드 (API로 못 만듦)
appstoreconnect.apple.com → Apps → ⊕ → iOS · 이름 **Gym Free** · 기본 언어 한국어 · 번들 ID `com.gymfree.gymfree`(2-3 뒤 목록에 뜸) · SKU `gymfree`.

### 2-5. GitHub 시크릿 6개 + 변수 1개
```bash
while IFS='=' read -r k v; do gh secret set "$k" -R talkverselab/gym-free --body "$v"; done < ios_secrets/secrets.txt
gh variable set IOS_TESTFLIGHT_ENABLED -R talkverselab/gym-free --body true
```
| 시크릿 | 값 |
|---|---|
| `ASC_KEY_ID` | API 키 ID |
| `ASC_ISSUER_ID` | Issuer ID |
| `ASC_KEY_P8_BASE64` | `.p8` base64 |
| `IOS_DIST_P12_BASE64` | `dist.p12` base64 (태국어 앱과 공용) |
| `IOS_DIST_P12_PASSWORD` | p12 비밀번호 |
| `APPLE_TEAM_ID` | 팀 ID 10자 |

변수를 켜면 다음 `main` 푸시(lib/ios/assets/pubspec 변경)부터 TestFlight 업로드가 돈다. 비용을 아끼려면 평소엔 `false`로 두고
올릴 때만 `true` → Actions에서 Run workflow → 다시 `false`.

### 2-6. 아이폰에서 받기
App Store Connect → Gym Free → TestFlight → Internal Testing 그룹 → 본인 Apple ID 추가 → 아이폰에 TestFlight 앱 설치 → 초대 수락.
이후 업로드마다 TestFlight 알림. 내부 테스터는 심사 없음.

## 3. iOS에서 확인해야 할 앱 동작

| 기능 | 상태 | 비고 |
|---|---|---|
| 카메라 세션(ML Kit 포즈) | 코드 준비됨 | `session_screen.dart`가 iOS는 `bgra8888` 포맷·센서 회전을 따로 처리. 실기기에서 첫 확인 필요 |
| 주머니 모드(가속도계) | 준비됨 | `sensors_plus`는 iOS에서 추가 권한 없음(문구는 넣어 둠) |
| 진동 | 준비됨 | `HapticFeedback`은 iOS에서 Taptic으로 동작. `vibrate()`는 iOS에서 무시될 수 있어 `heavyImpact`가 주 신호 |
| 화면 켜짐 유지 | 준비됨 | `wakelock_plus` iOS 지원 |
| 로그인·동기화(Worker `gymfree-api`, 2026-10-26 Supabase 에서 이관) | 준비됨 | 개발용 자동 로그인(`devAutoLogin`)은 iOS 빌드에도 들어감 — 외부 배포 전 끌 것 |
| 앱 내 업데이트 | iOS 비활성 | TestFlight 안내로 대체 |
| 배경음악 유지 | 확인 필요 | `camera` `enableAudio:false`는 넣었지만 iOS 오디오 세션은 별도 — TestFlight 빌드에서 확인 |

## 4. 자주 걸리는 곳 (태국어 앱 경험 + 이 앱 특유)

| 증상 | 원인 |
|---|---|
| 러너에서 `pod install` 실패, "requires a higher minimum deployment target" | `ios/Podfile` platform 15.5 확인. Flutter가 Podfile을 새로 만들었으면 덮어씀 |
| macOS 러너가 안 돎 / 분 초과 | private 저장소 macOS 10배 과금. 변수 끄기 또는 public 전환 |
| 앱이 카메라 켤 때 종료 | `NSCameraUsageDescription` 누락 |
| "Your Apple Account isn't enabled for App Store Connect" | 유료 멤버십 미활성 또는 다른 Apple ID |
| 인증서 발급 "maximum number of certificates" | 태국어 앱 `.p12` 재사용 (2-3) |
| altool "no suitable application records" | 앱 레코드 미생성 (2-4) |
| 같은 빌드 번호 거부 | `github.run_number`는 워크플로별 카운터라 iOS는 1부터 시작 — 안드로이드 번호와 무관, 정상 |
