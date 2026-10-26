"""Data for the plate review page at talkverse.uk/gym-free-review.

Writes ``~/talkverse-uk/public/gym-free-review/data.json`` and copies the
bundled thumbnails into its ``img/``. The page itself (index.html, kept in the
talkverse-uk repo) reads the data and saves verdicts through ``/api/gymfree-review``
(talkverse-uk Worker → D1 ``gymfree-db`` table ``gymfree_review``, insert-only,
one row per verdict; moved off Supabase 2026-10-26).

Groups:
- ``gate``  — plates integrated from Grok and not yet animated by Kling: the
  pre-Kling review gate (CLAUDE.md, "Kling 전 리뷰 게이트").
- ``grok``  — exercises waiting on the next Grok round (prompt shown on the page).
- ``flow``  — every other exercise still on optical flow (machines included).
- ``ai``    — Kling animation done (``art/anim/<id>/ai.json``).

Run: ~/.venvs/gymart/bin/python tools/art/build_review_page.py
then deploy talkverse-uk (``npx wrangler deploy`` there).
"""
import json
import os
import re
import shutil
import sys
from datetime import date

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
from interpolate import read_raster_frames  # noqa: E402
from motions import MOTIONS  # noqa: E402

OUT = os.path.expanduser('~/talkverse-uk/public/gym-free-review')
GROK_ROUND = 34

# Integrated from Grok rounds 29-33 (build/grok29_32_accept.txt, build/grok33_accept.txt).
GATE = [
    'crunch', 'fire_hydrant', 'handstand_hold', 'm_elliptical', 'm_stepper', 'nordic_curl',
    'reverse_crunch', 'reverse_lunge', 'side_lunge', 'sumo_squat', 'bird_dog_crunch', 'broad_jump',
    'hindu_pushup', 'kb_halo', 'kb_snatch', 'kb_turkish_getup', 'kb_windmill', 'l_sit',
    'side_plank_hip_dip', 'squat_hold', 'band_chest_press', 'band_deadlift', 'band_face_pull',
    'band_glute_bridge', 'band_lat_pulldown', 'band_upright_row', 'band_woodchop', 'db_floor_press',
    'db_goblet_lunge', 'db_renegade_row', 'db_shrug', 'db_snatch', 'db_step_up', 'db_sumo_deadlift',
    'db_thruster', 'skater_jump', 'crab_walk', 'band_pull_through', 'db_arnold_press',
    'db_fly_floor', 'db_front_raise',
]
# Waiting on Grok round 34 (docs/grok-prompt-round34.md).
GROK = [
    'archer_pushup', 'chin_up', 'glute_kickback_bw', 'high_knees', 'step_up', 'box_jump',
    'band_lateral_walk', 'band_triceps_ext', 'plank_shoulder_tap', 'db_triceps_kickback',
    'db_floor_press', 'db_step_up',
]
# Claude's own pre-review, pre-filled into the reason box (the reviewer edits it).
NOTES = {
    'broad_jump': '빨간 선이 장마다 다른 자리(①은 발끝, ②③은 오른쪽). 선을 지우거나 ① 자리로 맞춰야 Kling 클립에서 선이 튀지 않음.',
    'band_face_pull': '③ 33차 새 프레임(손이 귀 옆, 팔꿈치 높게) 반영. ①②와 이어지는지 확인.',
    'db_shrug': '③에 삼각근까지 빨강(승모근 상부만이어야 함). 어깨 높이 차이가 작아 동작이 거의 안 보일 수 있음.',
    'kb_turkish_getup': '③ 왼다리가 굽어 있음(요청은 곧게). 케틀벨 든 팔 수직은 OK.',
    'fire_hydrant': '①②의 차이가 작음(무릎이 거의 안 뜸). ③은 옆으로 든 허벅지 OK.',
    'band_pull_through': '기둥은 세 장 같은 자리 OK. 빨간 선이 ③에서만 길고 다른 자리.',
    'sumo_squat': '③이 ②보다 조금만 깊음 — 동작 차이가 작은지 확인.',
    'side_plank_hip_dip': '②(처짐)와 ③(올림)의 높이 차이가 작음. ①은 복사근만 빨강(②③은 중둔근도).',
    'band_woodchop': '③ 손이 왼무릎이 아니라 허벅지 가운데 — 회전이 덜 됨.',
    'db_renegade_row': '②와 ③의 당긴 높이 차이가 작음.',
    'db_snatch': '② 팔꿈치가 손보다 높은 하이풀이 아니라 컬 자세(요청과 다름). 빨강 범위는 개선.',
    'skater_jump': '세 장 정면, 왼쪽→가운데→오른쪽 이동 OK(33차).',
    'crab_walk': '세 장 모두 테이블탑, 엉덩이 높이 같음 OK(33차). ②③ 손발 차이가 작은지 확인.',
    'db_arnold_press': '정면 ①가슴 ②귀 높이 ③머리 위 OK(33차).',
    'db_floor_press': '③만 새 프레임. ②는 아직 ①과 비슷해 34차 재요청 중.',
    'db_step_up': '②만 새 프레임. ③은 상자 크기 문제로 34차 재요청 중.',
}


def catalog() -> dict[str, dict]:
    """id -> nameKo / equipment, read from the two Dart catalogs."""
    out = {}
    for f in ('exercise_catalog.dart', 'gym_catalog.dart'):
        src = open(os.path.join(REPO, 'lib', 'data', f), encoding='utf-8').read()
        for block in src.split('ExerciseDef(')[1:]:
            i, n = re.search(r"\bid:\s*'([^']+)'", block), re.search(r"nameKo:\s*'([^']+)'", block)
            if not (i and n):
                continue
            e = re.search(r'equipment:\s*Equipment\.(\w+)', block)
            mk = re.search(r'musclesKo:\s*\[([^\]]*)\]', block)
            out.setdefault(i[1], {'name': n[1], 'equip': e[1] if e else '',
                                  'musclesKo': re.findall(r"'([^']+)'", mk[1]) if mk else []})
    return out


def grok_prompt() -> str:
    md = open(os.path.join(REPO, 'docs', f'grok-prompt-round{GROK_ROUND}.md'), encoding='utf-8').read()
    m = re.search(r'```\n(.*?)\n```', md, re.S)
    return m.group(1) if m else ''


def main() -> int:
    raster = read_raster_frames()
    cat = catalog()
    img = os.path.join(OUT, 'img')
    os.makedirs(img, exist_ok=True)
    items = []
    for ex, n in raster.items():
        ai = os.path.exists(os.path.join(REPO, 'art', 'anim', ex, 'ai.json'))
        group = 'ai' if ai else 'grok' if ex in GROK else 'gate' if ex in GATE else 'flow'
        thumbs = []
        for k in range(1, n + 1):
            src = os.path.join(REPO, 'assets', 'exercises', ex, f'thumb-{k}.jpg')
            dst = f'{ex}-{k}.jpg'
            shutil.copyfile(src, os.path.join(img, dst))
            thumbs.append(dst)
        mo = MOTIONS.get(ex, {})
        items.append({
            'id': ex, 'name': cat.get(ex, {}).get('name', ex), 'equip': cat.get(ex, {}).get('equip', ''),
            'group': group, 'thumbs': thumbs, 'musclesKo': cat.get(ex, {}).get('musclesKo', []),
            'muscles': mo.get('muscles', ''), 'pairs': mo.get('pairs', []),
            'note': NOTES.get(ex, ''),
        })
    order = {'gate': 0, 'grok': 1, 'flow': 2, 'ai': 3}
    items.sort(key=lambda x: (order[x['group']], x['equip'], x['id']))
    data = {'generated': date.today().isoformat(), 'grokRound': GROK_ROUND, 'grokPrompt': grok_prompt(),
            'anim': 'https://github.com/talkverselab/gym-free-releases/releases/download/latest/anim-{id}.webp',
            'items': items}
    with open(os.path.join(OUT, 'data.json'), 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False)
    counts = {g: sum(1 for x in items if x['group'] == g) for g in order}
    print(len(items), 'exercises', counts, '->', OUT)
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
