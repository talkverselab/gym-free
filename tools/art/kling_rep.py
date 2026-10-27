"""One full repetition with Kling: first frame = last frame = plate 1, the rep described in
tools/art/grok/reps.json. For exercises whose in-between plates Grok cannot draw.

Usage: kling_rep.py [--seconds 6] <id> [<id> ...]
  -> build/ai-anim/<id>/full.kling.mp4 (+ .json, cached), then bake with
     tools/art/grok/bake_full.py <id> <mp4> and install with tools/art/grok/install.py --backend kling <id>."""
import argparse, json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import ai_animate as a, interpolate as interp
from motions import MOTIONS, STILL

REPS = json.load(open(os.path.join(HERE, 'grok', 'reps.json')))


def prompt(ex: str) -> str:
    line = ', a thin red vertical guide line that stays fixed' if ex in interp.KEEP_LINE else ''
    return (a.STYLE.replace('{line}', line)
            + f"The red shading stays on exactly the same muscle groups in every frame: {MOTIONS[ex]['muscles']}. "
            + REPS[ex] + ' ' + STILL + ' She ends exactly in the pose of the first frame.')


def submit(ex: str, model: str, seconds: int) -> dict:
    p = a.plate_path(ex, 1)
    body = {'contents': [{'type': 'prompt', 'text': prompt(ex)},
                         {'type': 'first_frame', 'url': a.raw_b64(p)},
                         {'type': 'last_frame', 'url': a.raw_b64(p)}],
            'settings': {'resolution': '720p', 'duration': seconds, 'audio': 'off', 'multi_shot': False},
            'options': {'watermark_info': {'enabled': False}}}
    headers = {'Authorization': 'Bearer ' + a.kling_token(), 'Content-Type': 'application/json'}
    r = a.http('post', a.KLING_BASE + f'/image-to-video/{model}', headers=headers, json=body, timeout=120)
    js = r.json()
    if r.status_code >= 300 or js.get('code') != 0:
        raise SystemExit(f'kling submit failed {r.status_code}: {r.text[:400]}')
    return js['data']


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument('ids', nargs='+')
    ap.add_argument('--seconds', type=int, default=6)
    ap.add_argument('--model', default='kling-3.0')
    args = ap.parse_args()
    for ex in args.ids:
        mp4 = os.path.join(a.OUT, ex, 'full.kling.mp4')
        if os.path.exists(mp4) and os.path.getsize(mp4) > 0:
            print(ex, 'cached', mp4); continue
        os.makedirs(os.path.dirname(mp4), exist_ok=True)
        print(f'  {ex} full rep via kling ', end='', flush=True)
        url = a.kling_wait(submit(ex, args.model, args.seconds))
        data = a.http('get', url, timeout=300).content
        open(mp4, 'wb').write(data)
        json.dump({'url': url, 'prompt': prompt(ex), 'backend': 'kling', 'model': args.model,
                   'seconds': args.seconds, 'frames': 'plate 1 -> plate 1'}, open(mp4 + '.json', 'w'), indent=1)
        print(f'{len(data) // 1024} KB -> {mp4}')


if __name__ == '__main__':
    main()
