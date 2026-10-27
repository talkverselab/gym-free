"""Install reviewed Grok loops: build/ai-anim/<id>/anim.grok.webp -> art/anim/<id>/anim.webp + ai.json.

ai.json keeps interpolate.py from overwriting the loop. Then run publish_anims.py.
Usage: install.py [--backend kling] <id> [<id> ...]   (kling = tools/art/kling_rep.py clips)"""
import json, os, shutil, sys, datetime
REPO = os.path.dirname(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))))
args = sys.argv[1:]
backend = 'grok'
if args[:1] == ['--backend']: backend, args = args[1], args[2:]
MODEL = {'grok': 'grok-imagine 720p 6s, start frame only', 'kling': 'kling-3.0 720p 6s, plate 1 -> plate 1 (kling_rep.py)'}
for ex in args:
    src = os.path.join(REPO, 'build', 'ai-anim', ex, 'anim.grok.webp')
    dst = os.path.join(REPO, 'art', 'anim', ex)
    os.makedirs(dst, exist_ok=True)
    shutil.copyfile(src, os.path.join(dst, 'anim.webp'))
    with open(os.path.join(dst, 'ai.json'), 'w') as fh:
        json.dump({'backend': backend, 'model': MODEL[backend],
                   'seconds': 6, 'steps': 48, 'date': datetime.date.today().isoformat()}, fh, indent=1)
    print(ex, os.path.getsize(src) // 1024, 'KB')
