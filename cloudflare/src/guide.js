// Public exercise manual: GET /guide, /guide/<id>, /guide/data.json (?lang=en for English).
// Data is bundled from the app's catalog and coach cards by tools/coach/build_web.py.
import { GUIDE } from './guide_data.js';

const ANIM = 'https://github.com/talkverselab/gym-free-releases/releases/download/latest/anim-';
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[c]);
const byId = new Map(GUIDE.exercises.map((e) => [e.id, e]));

const T = {
  ko: {
    title: '짐프리 운동 매뉴얼', lead: '짐프리 앱에 들어 있는 운동의 방법, 자극 부위, 체크리스트를 근거 자료와 함께 정리했습니다.',
    search: '운동 이름으로 찾기', all: '전체', back: '← 전체 운동', muscles: '자극 부위', primary: '주동근', secondary: '협력근', stabil: '안정근',
    how: '운동 방법', easier: '쉽게', harder: '어렵게', check: '체크리스트', checkSub: '시작 전에 읽고, 끝난 뒤 "신경 썼다 · 많이 못 썼다 · 모르겠다"로 돌아봅니다.',
    posture: '자세', force: '힘주는 곳', breath: '호흡', muscle: '자극 근육', cues: '코치가 짚어 주는 말', watch: '카메라가 살피는 것',
    watchSub: '앱이 관절 위치로 알아채고 말로 알려 주는 흐트러짐입니다. 허리 말림, 그립, 발바닥 압력, 호흡은 카메라로 볼 수 없습니다.',
    view: '폰 위치', front: '정면', side: '옆', any: '어디든', tempo: '속도', down: '내릴 때', up: '올릴 때', sec: '초', sources: '근거 자료',
    summary: '요약', level: '난이도', auto: '카메라 자동 카운트', updated: '갱신', note: '일반적인 운동 안내이며 의학적 조언이 아닙니다. 통증이 있으면 멈추고 전문가와 상의하세요.', lang: 'English', n: '개 운동',
    parts: { legs: '하체', core: '코어', back: '등', shoulders: '어깨', glutes: '엉덩이', chest: '가슴', triceps: '삼두', biceps: '이두', cardio: '유산소' },
    equip: { none: '맨몸', mat: '매트', band: '밴드', dumbbell: '덤벨', kettlebell: '케틀벨', bar: '철봉', machine: '기구' },
  },
  en: {
    title: 'Gym Free exercise manual', lead: 'How to do each exercise in the Gym Free app, the muscles it works and a checklist, with sources.',
    search: 'Search by name', all: 'All', back: '← All exercises', muscles: 'Muscles worked', primary: 'Prime movers', secondary: 'Helpers', stabil: 'Stabilizers',
    how: 'How to do it', easier: 'Easier', harder: 'Harder', check: 'Checklist', checkSub: 'Read it before you start; afterwards rate each point: minded it, missed it, not sure.',
    posture: 'Posture', force: 'Where to push', breath: 'Breathing', muscle: 'Target muscle', cues: 'What the coach says', watch: 'What the camera watches',
    watchSub: 'Slips the app notices from joint positions and says aloud. A rounded lower back, grip, foot pressure and breathing cannot be seen by the camera.',
    view: 'Phone position', front: 'front', side: 'side', any: 'anywhere', tempo: 'Tempo', down: 'lowering', up: 'lifting', sec: 's', sources: 'Sources',
    summary: 'Summary', level: 'Difficulty', auto: 'Counted by camera', updated: 'Updated', note: 'General exercise guidance, not medical advice. Stop if something hurts and ask a professional.', lang: '한국어', n: ' exercises',
    parts: { legs: 'Legs', core: 'Core', back: 'Back', shoulders: 'Shoulders', glutes: 'Glutes', chest: 'Chest', triceps: 'Triceps', biceps: 'Biceps', cardio: 'Cardio' },
    equip: { none: 'Bodyweight', mat: 'Mat', band: 'Band', dumbbell: 'Dumbbell', kettlebell: 'Kettlebell', bar: 'Bar', machine: 'Machine' },
  },
};

const CSS =
  ':root{--bg:#fbfbf9;--ink:#15181c;--dim:#5f6873;--line:#e4e4de;--card:#fff;--red:#c8362c;--acc:#2f6f1f}' +
  '@media(prefers-color-scheme:dark){:root{--bg:#0d0f12;--ink:#eef1f3;--dim:#98a2ae;--line:#262b33;--card:#161a20;--red:#ff7b6e;--acc:#c6ff4a}}' +
  '*{box-sizing:border-box}body{margin:0;background:var(--bg);color:var(--ink);font:16px/1.65 -apple-system,"Pretendard",system-ui,sans-serif;word-break:keep-all}' +
  'main{max-width:760px;margin:0 auto;padding:28px 18px 60px}a{color:inherit}h1{font-size:26px;line-height:1.25;margin:6px 0 8px}h2{font-size:17px;margin:30px 0 8px}' +
  '.dim{color:var(--dim);font-size:14px}.top{display:flex;justify-content:space-between;align-items:center;font-size:14px}' +
  'input{width:100%;font:inherit;padding:12px 14px;border:1px solid var(--line);border-radius:12px;background:var(--card);color:inherit;margin:16px 0 10px}' +
  '.chips{display:flex;flex-wrap:wrap;gap:6px;margin-bottom:14px}.chips button{font:inherit;font-size:14px;padding:5px 12px;border-radius:99px;border:1px solid var(--line);background:var(--card);color:inherit;cursor:pointer}' +
  '.chips button[aria-pressed=true]{background:var(--ink);color:var(--bg);border-color:var(--ink)}' +
  '.list{list-style:none;margin:0;padding:0;display:grid;gap:8px}.list a{display:block;text-decoration:none;padding:12px 14px;background:var(--card);border:1px solid var(--line);border-radius:12px}' +
  '.list b{display:block}.tag{display:inline-block;font-size:13px;padding:2px 9px;border-radius:99px;border:1px solid var(--line);margin:0 4px 4px 0;color:var(--dim)}' +
  '.m{color:var(--red);border-color:color-mix(in srgb,var(--red) 40%,transparent)}.fig{background:#e8e7e4;border-radius:14px;margin:14px 0;text-align:center}.fig img{max-width:100%;height:340px;object-fit:contain;display:block;margin:0 auto}' +
  'dl{margin:0}dt{font-size:13px;color:var(--dim);margin-top:10px}dd{margin:0}ol,ul.p{padding-left:20px;margin:0}li{margin:4px 0}' +
  '.box{background:var(--card);border:1px solid var(--line);border-radius:12px;padding:12px 14px;margin-top:8px}.src li{font-size:14px;color:var(--dim)}footer{margin-top:40px;font-size:13px;color:var(--dim)}';

const page = (lang, title, body) =>
  new Response(
    `<!doctype html><html lang="${lang}"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>${esc(title)}</title><style>${CSS}</style></head><body><main>${body}</main></body></html>`,
    { headers: { 'content-type': 'text/html; charset=utf-8', 'cache-control': 'public, max-age=600' } },
  );

const q = (lang) => (lang === 'en' ? '?lang=en' : '');
const name = (e, lang) => (lang === 'en' ? e.en : e.ko);
const bi = (o, lang) => (o ? (lang === 'en' ? o.en : o.ko) : '');
const musclesOf = (e, lang) => (e.card?.muscles?.primary?.length ? e.card.muscles.primary.map((m) => bi(m, lang)) : lang === 'en' ? e.musclesEn : e.musclesKo);

function index(lang) {
  const t = T[lang];
  const parts = [...new Set(GUIDE.exercises.map((e) => e.part))];
  const items = GUIDE.exercises
    .map((e) => `<li data-p="${e.part}" data-n="${esc((e.ko + ' ' + e.en).toLowerCase())}"><a href="/guide/${e.id}${q(lang)}"><b>${esc(name(e, lang))}</b><span class="dim">${esc(t.equip[e.equipment] ?? e.equipment)} · ${esc(musclesOf(e, lang).join(', '))}</span></a></li>`)
    .join('');
  const body =
    `<div class="top"><span class="dim">Gym Free</span><a href="/guide${lang === 'en' ? '' : '?lang=en'}">${t.lang}</a></div>` +
    `<h1>${t.title}</h1><p class="dim">${t.lead} ${GUIDE.exercises.length}${t.n} · ${t.updated} ${GUIDE.updated}</p>` +
    `<input id="s" type="search" placeholder="${t.search}" aria-label="${t.search}">` +
    `<div class="chips"><button data-p="" aria-pressed="true">${t.all}</button>${parts.map((p) => `<button data-p="${p}" aria-pressed="false">${esc(t.parts[p] ?? p)}</button>`).join('')}</div>` +
    `<ul class="list" id="l">${items}</ul><footer>${t.note}</footer>` +
    `<script>const s=document.getElementById('s'),l=[...document.querySelectorAll('#l li')],b=[...document.querySelectorAll('.chips button')];let p='';` +
    `const f=()=>{const v=s.value.trim().toLowerCase();l.forEach(x=>x.hidden=!((!p||x.dataset.p===p)&&(!v||x.dataset.n.includes(v))))};` +
    `s.oninput=f;b.forEach(x=>x.onclick=()=>{p=x.dataset.p;b.forEach(y=>y.setAttribute('aria-pressed',y===x));f()});</script>`;
  return page(lang, t.title, body);
}

function splitGuide(text, lang) {
  const [eK, hK] = lang === 'en' ? ['Easier:', 'Harder:'] : ['쉽게:', '어렵게:'];
  let main = text, easier = '', harder = '';
  const hi = main.indexOf(hK);
  if (hi >= 0) { harder = main.slice(hi + hK.length).trim(); main = main.slice(0, hi); }
  const ei = main.indexOf(eK);
  if (ei >= 0) { easier = main.slice(ei + eK.length).trim(); main = main.slice(0, ei); }
  const steps = main.split(/(?<=[.!?])\s+/).map((x) => x.trim()).filter(Boolean);
  return { steps, easier, harder };
}

function detail(e, lang) {
  const t = T[lang];
  const c = e.card;
  const g = splitGuide(lang === 'en' ? e.guideEn : e.guideKo, lang);
  const tags = (list, cls = '') => (list ?? []).map((m) => `<span class="tag ${cls}">${esc(bi(m, lang))}</span>`).join('');
  let h = `<div class="top"><a href="/guide${q(lang)}">${t.back}</a><a href="/guide/${e.id}${lang === 'en' ? '' : '?lang=en'}">${t.lang}</a></div>`;
  h += `<h1>${esc(name(e, lang))}</h1><p class="dim">${esc(t.parts[e.part] ?? e.part)} · ${esc(t.equip[e.equipment] ?? e.equipment)} · ${t.level} ${e.difficulty}/5${e.auto ? ' · ' + t.auto : ''}</p>`;
  if (e.frames > 0) h += `<div class="fig"><img src="${ANIM}${e.id}.webp" alt="${esc(name(e, lang))}" loading="lazy" onerror="this.parentNode.remove()"></div>`;
  if (c?.summary) h += `<p>${esc(bi(c.summary, lang))}</p>`;
  h += `<h2>${t.muscles}</h2>`;
  if (c?.muscles) {
    h += `<dl><dt>${t.primary}</dt><dd>${tags(c.muscles.primary, 'm')}</dd>`;
    if (c.muscles.secondary?.length) h += `<dt>${t.secondary}</dt><dd>${tags(c.muscles.secondary)}</dd>`;
    if (c.muscles.stabilizers?.length) h += `<dt>${t.stabil}</dt><dd>${tags(c.muscles.stabilizers)}</dd>`;
    h += '</dl>';
  } else h += (lang === 'en' ? e.musclesEn : e.musclesKo).map((m) => `<span class="tag m">${esc(m)}</span>`).join('');
  h += `<h2>${t.how}</h2><ol>${g.steps.map((s) => `<li>${esc(s)}</li>`).join('')}</ol>`;
  if (g.easier) h += `<div class="box"><b>${t.easier}</b> — ${esc(g.easier)}</div>`;
  if (g.harder) h += `<div class="box"><b>${t.harder}</b> — ${esc(g.harder)}</div>`;
  if (c?.check) {
    h += `<h2>${t.check}</h2><p class="dim">${t.checkSub}</p><div class="box"><dl>`;
    for (const k of ['posture', 'force', 'breath', 'muscle']) if (c.check[k]) h += `<dt>${t[k]}</dt><dd>${esc(bi(c.check[k], lang))}</dd>`;
    h += '</dl></div>';
  }
  if (c?.cues?.length) h += `<h2>${t.cues}</h2><p>${c.cues.map((x) => `<span class="tag">${esc(bi(x, lang))}</span>`).join('')}</p>`;
  if (c?.faults?.length) {
    h += `<h2>${t.watch}</h2><p class="dim">${t.watchSub}</p><ul class="p">${c.faults.map((f) => `<li>${esc(bi(f, lang))}</li>`).join('')}</ul>`;
    h += `<p class="dim">${t.view}: ${t[c.view] ?? c.view}${c.tempo ? ` · ${t.tempo}: ${t.down} ${c.tempo.down}${t.sec}, ${t.up} ${c.tempo.up}${t.sec}` : ''}</p>`;
  }
  const src = (c?.sources ?? []).map((k) => GUIDE.sources[k]).filter(Boolean);
  if (src.length) {
    h += `<h2>${t.sources}</h2><ul class="p src">${src
      .map((s) => `<li>${esc([s.authors, s.year ? `(${s.year})` : '', s.title].filter(Boolean).join(' '))}${s.where ? '. ' + esc(s.where) : ''}${/^https:\/\//.test(s.url ?? '') ? ` <a href="${esc(s.url)}" rel="noopener">link</a>` : ''}</li>`)
      .join('')}</ul>`;
  }
  h += `<footer>${t.note} ${t.updated} ${GUIDE.updated}</footer>`;
  return page(lang, `${name(e, lang)} — ${t.title}`, h);
}

export function guidePage(parts, url) {
  const lang = url.searchParams.get('lang') === 'en' ? 'en' : 'ko';
  if (!parts[1]) return index(lang);
  if (parts[1] === 'data.json') return new Response(JSON.stringify(GUIDE), { headers: { 'content-type': 'application/json; charset=utf-8', 'access-control-allow-origin': '*', 'cache-control': 'public, max-age=600' } });
  const e = byId.get(parts[1]);
  return e ? detail(e, lang) : new Response('Not found', { status: 404 });
}
