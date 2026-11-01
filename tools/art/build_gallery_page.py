"""Data for the read-only art gallery at talkverse.uk/gym-free-gallery.

Writes ``~/talkverse-uk/public/gym-free-gallery/data.json`` and copies the
bundled thumbnails into its ``img/``. The page (index.html, kept in the
talkverse-uk repo) shows every exercise's plates and plays its animation from
the ``gym-free-releases`` ``latest`` release (``anim-<id>.webp``, same as the app).

Run: ~/.venvs/gymart/bin/python tools/art/build_gallery_page.py
then deploy talkverse-uk (``npx wrangler deploy`` there).
"""
import json
import os
import shutil
import sys
from datetime import date

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.dirname(os.path.dirname(HERE))
sys.path.insert(0, HERE)
from build_review_page import catalog  # noqa: E402
from interpolate import read_raster_frames  # noqa: E402

OUT = os.path.expanduser('~/talkverse-uk/public/gym-free-gallery')
EQUIP_ORDER = ['none', 'mat', 'bar', 'band', 'dumbbell', 'kettlebell', 'machine']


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
        c = cat.get(ex, {})
        items.append({'id': ex, 'name': c.get('name', ex), 'equip': c.get('equip', ''),
                      'musclesKo': c.get('musclesKo', []), 'thumbs': thumbs,
                      'ai': os.path.exists(os.path.join(REPO, 'art', 'anim', ex, 'ai.json'))})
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
