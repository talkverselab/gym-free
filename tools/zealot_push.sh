#!/bin/zsh
# 가장 최근 release APK 를 Zealot(https://apps.talkverse.uk)에 올린다. 빌드는 하지 않는다.
# 사용: tools/zealot_push.sh ["변경 내용 한 줄"]   (없으면 최근 커밋 제목)
# 먼저: flutter build apk --release --build-number=<폰에 깔린 빌드보다 큰 수>
set -e
cd "$(dirname "$0")/.."

APP_NAME="Gym Free"
APK=$(ls -t build/app/outputs/flutter-apk/*release*.apk 2>/dev/null | head -1)
if [ -z "$APK" ]; then
  echo "release APK 가 없습니다: build/app/outputs/flutter-apk/ — 먼저 flutter build apk --release" >&2
  exit 1
fi
NOTE="${1:-$(git log -1 --pretty=%s)}"

echo "올리는 파일: $APK ($(date -r "$APK" '+%Y-%m-%d %H:%M'))"
~/bin/zealot-upload "$APK" "$APP_NAME" -c "$NOTE"
