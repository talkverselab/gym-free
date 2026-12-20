// Public privacy policy page (GET /privacy) — the URL given to the app stores.
// Keep it in step with what the app really sends (docs/store/APP_STORE_KO.md).
const ko = [
  ['카메라', '운동 횟수를 세기 위해 카메라 화면에서 33개 관절의 위치만 기기 안에서 계산합니다. 영상과 사진은 저장하거나 전송하지 않습니다. 관절 좌표 기록은 기기 안에 저장됩니다.'],
  ['로그인하지 않은 경우', '프로필·계획·운동 기록은 기기 안에만 저장되며, 개발자의 서버로 보내지 않습니다. 운동 애니메이션 파일은 GitHub 에서 내려받으며, 이때 통상적인 접속 정보(IP 주소)가 GitHub 에 전달될 수 있습니다.'],
  ['로그인한 경우', 'Apple 등 로그인 제공자가 주는 고유 사용자 번호만 저장합니다(이메일·이름은 저장하지 않음). 프로필(키·몸무게·목표 등), 운동 계획, 운동 기록을 기기 간 동기화를 위해 서버(Cloudflare)에 저장합니다. 관절 좌표 기록은 사용자가 설정에서 보내기를 직접 누를 때만 서버로 보내며, 횟수 세기 정확도를 높이는 데 씁니다.'],
  ['제3자 제공·광고·추적', '개인정보를 팔거나 광고·추적에 쓰지 않습니다. 서버 운영을 위해 Cloudflare 를 이용합니다.'],
  ['보관과 삭제', '서버의 기록은 계정이 있는 동안 보관합니다. 앱의 프로필·설정 → 계정 삭제를 누르면 서버에 저장된 계정과 모든 기록이 삭제됩니다. 기기 안의 기록은 앱을 지우면 함께 지워집니다.'],
  ['문의', 'talkverse.lab@gmail.com'],
];
const en = [
  ['Camera', 'To count reps, the app computes the positions of 33 body joints from the camera view, on the device. Video and photos are never stored or sent. Joint recordings are stored on the device.'],
  ['Without signing in', 'Your profile, plan and workout records stay on the device and are not sent to our server. Exercise animations are downloaded from GitHub, which may receive ordinary connection data such as your IP address.'],
  ['When you sign in', 'We store only the unique user number given by the sign-in provider, such as Apple (not your email or name). Your profile (height, weight, goal and so on), plan and workout records are stored on our server (Cloudflare) to sync your devices. Joint recordings are sent only when you choose to send them in settings, and are used to improve rep counting.'],
  ['Sharing, ads and tracking', 'We do not sell personal data or use it for ads or tracking. Cloudflare hosts our server.'],
  ['Retention and deletion', 'Server records are kept while your account exists. Profile & settings → Delete account removes the account and everything stored for it on the server. Records on the device are removed when you delete the app.'],
  ['Contact', 'talkverse.lab@gmail.com'],
];
const part = (lang, title, intro, rows, date) =>
  `<section lang="${lang}"><h1>${title}</h1><p>${intro}</p>` +
  rows.map(([h, t], i) => `<h2>${i + 1}. ${h}</h2><p>${t}</p>`).join('') +
  `<p class="d">${date}</p></section>`;

export const privacyPage = () =>
  new Response(
    '<!doctype html><html lang="ko"><head><meta charset="utf-8">' +
      '<meta name="viewport" content="width=device-width,initial-scale=1">' +
      '<title>Gym Free 개인정보 처리방침 · Privacy Policy</title><style>' +
      'body{font:16px/1.7 -apple-system,system-ui,sans-serif;max-width:680px;margin:0 auto;padding:32px 20px;color:#1a1d21;background:#fff}' +
      'h1{font-size:24px;line-height:1.3}h2{font-size:17px;margin:28px 0 4px}p{margin:0 0 8px}.d{margin-top:28px;color:#667}' +
      'section+section{margin-top:56px;padding-top:40px;border-top:1px solid #ddd}' +
      '@media(prefers-color-scheme:dark){body{color:#e8eaed;background:#0b0d10}.d{color:#99a}section+section{border-color:#333}}' +
      '</style></head><body>' +
      part('ko', '짐프리(Gym Free) 개인정보 처리방침', '짐프리 앱은 다음과 같이 개인정보를 처리합니다.', ko, '시행일: 2026-12-21') +
      part('en', 'Gym Free Privacy Policy', 'How the Gym Free app handles personal data.', en, 'Effective: 21 December 2026') +
      '</body></html>',
    { headers: { 'content-type': 'text/html; charset=utf-8', 'cache-control': 'public, max-age=3600' } });
