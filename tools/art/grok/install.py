"""Install reviewed Grok loops: build/ai-anim/<id>/anim.grok.webp -> art/anim/<id>/anim.webp + ai.json.

ai.json keeps interpolate.py from overwriting the loop. Then run publish_anims.py.
Usage: install.py <id> [<id> ...]"""
import json, os, shutil, sys, datetime
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
for ex in sys.argv[1:]:
    src = os.path.join(REPO, 'build', 'ai-anim', ex, 'anim.grok.webp')
    dst = os.path.join(REPO, 'art', 'anim', ex)
    os.makedirs(dst, exist_ok=True)
    shutil.copyfile(src, os.path.join(dst, 'anim.webp'))
    with open(os.path.join(dst, 'ai.json'), 'w') as fh:
        json.dump({'backend': 'grok', 'model': 'grok-imagine 720p 6s, start frame only',
                   'seconds': 6, 'steps': 48, 'date': datetime.date.today().isoformat()}, fh, indent=1)
    print(ex, os.path.getsize(src) // 1024, 'KB')
