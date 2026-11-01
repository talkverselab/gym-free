"""Data for the art gallery + plate review page at talkverse.uk/gym-free-gallery.

Writes ``~/talkverse-uk/public/gym-free-gallery/data.json`` and copies the
bundled thumbnails into its ``img/``. The page (index.html, kept in the
talkverse-uk repo) shows every exercise's plates, plays its animation from the
``gym-free-releases`` ``latest`` release (``anim-<id>.webp``, same as the app),
and saves review verdicts through ``/api/gymfree-review`` (talkverse-uk Worker →
D1 ``gymfree-db`` table ``gymfree_review``, insert-only). Verdict kind is
``clip`` for Kling-animated exercises (``art/anim/<id>/ai.json``), else ``plates``.
The old /gym-free-review/ page was merged into this one on 2026-11-02.

Run: ~/.venvs/gymart/bin/python tools/art/build_gallery_page.py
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

OUT = os.path.expanduser('~/talkverse-uk/public/gym-free-gallery')
EQUIP_ORDER = ['none', 'mat', 'bar', 'band', 'dumbbell', 'kettlebell', 'machine']


def catalog() -> dict[str, dict]:
    """id -> nameKo / equipment / musclesKo, read from the two Dart catalogs."""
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


def main() -> int:
    raster = read_raster_frames()
    cat = catalog()
    img = os.path.join(OUT, 'img')
    shutil.rmtree(img, ignore_errors=True)
    os.makedirs(img)
    items = []
    for ex, n in raster.items():
        thumbs = []
        for k in range(1, n + 1):
            dst = f'{ex}-{k}.jpg'
            shutil.copyfile(os.path.join(REPO, 'assets', 'exercises', ex, f'thumb-{k}.jpg'), os.path.join(img, dst))
            thumbs.append(dst)
        c, mo = cat.get(ex, {}), MOTIONS.get(ex, {})
        items.append({'id': ex, 'name': c.get('name', ex), 'equip': c.get('equip', ''),
                      'musclesKo': c.get('musclesKo', []), 'thumbs': thumbs,
                      'ai': os.path.exists(os.path.join(REPO, 'art', 'anim', ex, 'ai.json')),
                      'muscles': mo.get('muscles', ''), 'pairs': mo.get('pairs', [])})
    rank = {e: i for i, e in enumerate(EQUIP_ORDER)}
    items.sort(key=lambda x: (rank.get(x['equip'], 99), x['name']))
    data = {'generated': date.today().isoformat(),
            'anim': 'https://github.com/talkverselab/gym-free-releases/releases/download/latest/anim-{id}.webp',
            'items': items}
    with open(os.path.join(OUT, 'data.json'), 'w', encoding='utf-8') as f:
        json.dump(data, f, ensure_ascii=False)
    print(len(items), 'exercises,', sum(x['ai'] for x in items), 'AI ->', OUT)
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
