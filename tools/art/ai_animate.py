#!/usr/bin/env python3
"""Animate the key-frame plates with an AI image-to-video model (start + end frame).

``interpolate.py`` morphs the plates with optical flow, which ghosts when two
plates differ a lot (burpee, bicycle crunch).  This tool instead asks a video
model to travel from plate N to plate N+1 in a short clip (3 s on Kling 3.0, 5 s on fal), samples that clip for
in-betweens and bakes the same ``anim.webp`` the app already plays.  Assets and
the widget do not change; only the in-betweens come from a different source.

Backends (pick with ``--backend``):
  fal-kling   fal.ai  Kling 2.1 Pro image-to-video   $0.49 / clip   env FAL_KEY
  fal-luma    fal.ai  Luma Ray 2 540p                $0.50 / clip   env FAL_KEY
  kling       Kling official API, Kling 3.0 720p    $0.084 / s ($0.25 for 3 s)  env KLING_API_KEY (or KLING_ACCESS_KEY + KLING_SECRET_KEY)

Keys live in environment variables only - never in the repo.

Usage
-----
    python tools/art/ai_animate.py --backend fal-kling squat pullup burpee   # pilot
    python tools/art/ai_animate.py --backend fal-kling --dry-run squat        # cost only
    python tools/art/ai_animate.py --backend fal-kling --install squat        # copy into assets/

Clips are cached in ``build/ai-anim/<id>/pair-N.<backend>.mp4`` so a re-run
never pays twice; delete a clip to regenerate that pair.  Previews
(``anim.webp`` + ``anim.gif``) land next to the clips; ``--install`` copies the
WebP over ``art/anim/<id>/anim.webp`` (then ``publish_anims.py`` uploads it).
"""

from __future__ import annotations

import argparse
import base64
import json
import os
import shutil
import sys
import time

import cv2
import numpy as np
import requests
from PIL import Image

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import interpolate as interp  # noqa: E402  (shares plate loading + WebP timing)
from motions import MOTIONS, STILL, check as check_motions  # noqa: E402

REPO = interp.REPO
PLATES = interp.PLATES
ANIM = interp.ANIM
OUT = os.path.join(REPO, 'build', 'ai-anim')

WIDTH = 360          # the guide plate is ~190 dp wide; 360 px is sharp on 2x screens and 45% lighter than 480
STEPS = 16           # in-betweens sampled per pair (optical-flow build uses 5)
KEY_MS = 400         # pause on each drawn pose
TWEEN_MS = 125       # a transition is then 16 x 125 ms = 2 s at 8 fps
QUALITY = 45         # line art on paper still looks clean here (measured: 369 KB for a 3-plate exercise)
METHOD = interp.METHOD

COST = {'fal-kling': 0.49, 'fal-luma': 0.50, 'kling': 0.084}  # kling: per second at 720p

STYLE = ('Hand-drawn fitness illustration: a woman wearing a cap, black-and-white muscle '
         'line art on light grey paper, the working muscles shaded red{line}. '
         'Fixed camera, no zoom, no pan. The paper background, outfit, line style and red shading '
         'stay identical in every frame. One slow, controlled movement. ')


def prompt_for(exercise: str, pair: int) -> str:
    """The prompt for plates pair -> pair+1 (1-based)."""
    m = MOTIONS.get(exercise)
    if m is None:
        raise SystemExit(f'{exercise}: no entry in tools/art/motions.py')
    if not 1 <= pair <= len(m['pairs']):
        raise SystemExit(f'{exercise}: pair {pair} out of range (has {len(m["pairs"])})')
    line = ', a thin red vertical guide line that stays fixed' if exercise in interp.KEEP_LINE else ''
    return (STYLE.replace('{line}', line)
            + f"The red shading stays on exactly the same muscle groups in every frame: {m['muscles']}. "
            + m['pairs'][pair - 1] + ' ' + STILL
            + ' She ends exactly in the pose of the last frame.')


KLING_BASE = 'https://api-singapore.klingai.com'

# ---------------------------------------------------------------- http with retries

def http(method: str, url: str, *, tries: int = 6, **kw):
    """requests.<method> with retries on connection/SSL hiccups (the link here
    drops mid-batch); waits 5, 10, 20... s between attempts."""
    delay = 5
    for attempt in range(1, tries + 1):
        try:
            return getattr(requests, method)(url, **kw)
        except (requests.ConnectionError, requests.Timeout, requests.exceptions.SSLError,
                requests.exceptions.ChunkedEncodingError) as e:
            if attempt == tries:
                raise
            print(f' [net {type(e).__name__}, retry {attempt}/{tries - 1} in {delay}s]', end='', flush=True)
            time.sleep(delay)
            delay = min(delay * 2, 60)


# ---------------------------------------------------------------- image helpers

def plate_path(exercise: str, n: int) -> str:
    """The plate as the video model should see it: guide line painted out
    unless the exercise keeps it. Written once under build/ai-anim/<id>/."""
    out_dir = os.path.join(OUT, exercise)
    os.makedirs(out_dir, exist_ok=True)
    out = os.path.join(out_dir, f'plate-{n}.jpg')
    src = os.path.join(PLATES, exercise, f'frame-{n}.jpg')
    if not os.path.exists(out) or os.path.getmtime(out) < os.path.getmtime(src):
        cv2.imwrite(out, interp.load_plate(exercise, n), [cv2.IMWRITE_JPEG_QUALITY, 92])
    return out


def data_uri(path: str) -> str:
    with open(path, 'rb') as fh:
        return 'data:image/jpeg;base64,' + base64.b64encode(fh.read()).decode()


def raw_b64(path: str) -> str:
    with open(path, 'rb') as fh:
        return base64.b64encode(fh.read()).decode()


# ---------------------------------------------------------------- fal.ai queue

FAL_MODELS = {
    'fal-kling': 'fal-ai/kling-video/v2.1/pro/image-to-video',
    'fal-luma': 'fal-ai/luma-dream-machine/ray-2/image-to-video',
}


def fal_key() -> str:
    key = os.environ.get('FAL_KEY')
    if not key:
        raise SystemExit('FAL_KEY is not set (get one at fal.ai/dashboard/keys)')
    return key


def fal_submit(backend: str, exercise: str, pair: int, a: str, b: str) -> dict:
    model = FAL_MODELS[backend]
    if backend == 'fal-kling':
        body = {
            'prompt': prompt_for(exercise, pair),
            'image_url': data_uri(a),
            'tail_image_url': data_uri(b),
            'duration': '5',
            'cfg_scale': 0.5,
        }
    else:
        body = {
            'prompt': prompt_for(exercise, pair),
            'image_url': data_uri(a),
            'end_image_url': data_uri(b),
            'duration': '5s',
            'resolution': '540p',
            'aspect_ratio': '3:4',
            'loop': False,
        }
    headers = {'Authorization': 'Key ' + fal_key(), 'Content-Type': 'application/json'}
    r = http('post', f'https://queue.fal.run/{model}', headers=headers, json=body, timeout=120)
    if r.status_code >= 300:
        raise SystemExit(f'fal submit failed {r.status_code}: {r.text[:400]}')
    return r.json()


def fal_wait(job: dict) -> str:
    headers = {'Authorization': 'Key ' + fal_key()}
    t0 = time.time()
    while True:
        s = requests.get(job['status_url'], headers=headers, timeout=60).json()
        st = s.get('status')
        if st == 'COMPLETED':
            break
        if st not in ('IN_QUEUE', 'IN_PROGRESS'):
            raise SystemExit('fal job failed: ' + json.dumps(s)[:400])
        if time.time() - t0 > 900:
            raise SystemExit('fal job timed out after 15 min')
        print('.', end='', flush=True)
        time.sleep(6)
    res = requests.get(job['response_url'], headers=headers, timeout=60).json()
    print()
    return res['video']['url']


# ---------------------------------------------------------------- Kling official



APIS_DIR = os.environ.get('APIS_DIR', os.path.expanduser('~/OneDrive/APIs'))
KEYS_ENV = os.path.join(APIS_DIR, '_KEYS.env')
# paid keys (Kling, fal) were split out of _KEYS.env on 2026-09-23
KEYS_PAID = os.path.join(APIS_DIR, '_KEYS_paid.env')


def _key_lines() -> list[str]:
    """KEY=value lines of the paid key file, then the general one."""
    lines = []
    for path in (KEYS_PAID, KEYS_ENV):
        try:
            with open(path, encoding='utf-8') as fh:
                lines += [ln.strip() for ln in fh if '=' in ln and not ln.lstrip().startswith('#')]
        except OSError:
            pass
    return lines


def _from_keys_env(name: str) -> str | None:
    """The user's single source of API keys (OneDrive/APIs/_KEYS_paid.env and _KEYS.env, KEY=value lines)."""
    lines = _key_lines()
    if not lines:
        return None
    # exact name first, then any 'kling…_API_KEY' style line (the file names
    # keys by account, e.g. kling_<mail>_API_KEY)
    stem = name.split('_')[0].lower()
    for pick in (lambda k: k == name, lambda k: k.lower().startswith(stem) and k.upper().endswith('API_KEY')):
        for ln in lines:
            k, v = ln.split('=', 1)
            if pick(k.strip()):
                return v.strip().strip('"').strip("'")
    return None


_KLING_TOKEN: str | None = None


def _kling_candidates() -> list[tuple[str, str]]:
    """All (name, key) pairs: env var first, then every kling…_API_KEY line in the key files."""
    out = []
    if os.environ.get('KLING_API_KEY'):
        out.append(('env', os.environ['KLING_API_KEY']))
    for ln in _key_lines():
        k, v = ln.split('=', 1)
        if k.strip().lower().startswith('kling') and k.strip().upper().endswith('API_KEY'):
            out.append((k.strip(), v.strip().strip('"').strip("'")))
    return out


def kling_units(key: str) -> float:
    """Units left on this key's online resource packs (0 on any error)."""
    try:
        now = int(time.time() * 1000)
        r = http('get', KLING_BASE + '/account/costs',
                 params={'start_time': now - 30 * 86400000, 'end_time': now},
                 headers={'Authorization': 'Bearer ' + key}, timeout=30, tries=2).json()
        return sum(float(p.get('remaining_quantity', 0))
                   for p in r.get('data', {}).get('resource_pack_subscribe_infos', [])
                   if p.get('status') == 'online')
    except Exception:
        return 0.0


def kling_token() -> str:
    """The key with the most units left among the accounts on file (the user
    buys trial packs on several accounts), chosen once per run."""
    global _KLING_TOKEN
    if _KLING_TOKEN:
        return _KLING_TOKEN
    cands = _kling_candidates()
    if cands:
        if len(cands) == 1:
            _KLING_TOKEN = cands[0][1]
            return _KLING_TOKEN
        scored = [(kling_units(k), name, k) for name, k in cands]
        scored.sort(reverse=True)
        units, name, key = scored[0]
        print(f'  [kling account {name}: {units:.1f} units]', flush=True)
        _KLING_TOKEN = key
        return key
    try:
        import jwt  # PyJWT
    except ImportError as e:  # pragma: no cover
        raise SystemExit('pip install pyjwt') from e
    ak, sk = os.environ.get('KLING_ACCESS_KEY'), os.environ.get('KLING_SECRET_KEY')
    if not ak or not sk:
        raise SystemExit(f'KLING_API_KEY not set — put KLING_API_KEY=... in {KEYS_PAID} or the environment')
    now = int(time.time())
    return jwt.encode({'iss': ak, 'exp': now + 1800, 'nbf': now - 5}, sk,
                      algorithm='HS256', headers={'alg': 'HS256', 'typ': 'JWT'})


def kling_submit(exercise: str, pair: int, a: str, b: str, model: str, seconds: int) -> dict:
    """Kling 3.0 API: first_frame + last_frame, billed per second (720p 0.6 unit/s)."""
    body = {
        'contents': [
            {'type': 'prompt', 'text': prompt_for(exercise, pair)},
            {'type': 'first_frame', 'url': raw_b64(a)},
            {'type': 'last_frame', 'url': raw_b64(b)},
        ],
        'settings': {'resolution': '720p', 'duration': seconds, 'audio': 'off', 'multi_shot': False},
        'options': {'watermark_info': {'enabled': False}},
    }
    headers = {'Authorization': 'Bearer ' + kling_token(), 'Content-Type': 'application/json'}
    r = http('post', KLING_BASE + f'/image-to-video/{model}', headers=headers, json=body, timeout=120)
    js = r.json()
    if r.status_code >= 300 or js.get('code') != 0:
        raise SystemExit(f'kling submit failed {r.status_code}: {r.text[:400]}')
    return js['data']


def kling_wait(task: dict) -> str:
    t0 = time.time()
    while True:
        headers = {'Authorization': 'Bearer ' + kling_token()}
        try:
            js = http('get', KLING_BASE + '/tasks', params={'task_ids': task['id']},
                      headers=headers, timeout=60).json()
        except (requests.RequestException, ValueError):
            # keep polling: the task id is ours, a lost poll must not re-submit
            time.sleep(8)
            continue
        rows = js.get('data') or []
        d = rows[0] if rows else {}
        st = d.get('status')
        if st == 'succeeded':
            print()
            vids = [o for o in d.get('outputs', []) if o.get('type') == 'video']
            return vids[0]['url']
        if st == 'failed':
            raise SystemExit('kling task failed: ' + str(d.get('message')))
        if time.time() - t0 > 900:
            raise SystemExit('kling task timed out after 15 min')
        print('.', end='', flush=True)
        time.sleep(8)


# ---------------------------------------------------------------- pipeline

def fetch_clip(backend: str, exercise: str, i: int, model: str, seconds: int) -> str:
    """Return the cached mp4 for pair i (plates i, i+1), generating it if needed."""
    out_dir = os.path.join(OUT, exercise)
    os.makedirs(out_dir, exist_ok=True)
    mp4 = os.path.join(out_dir, f'pair-{i}.{backend}.mp4')
    if os.path.exists(mp4) and os.path.getsize(mp4) > 0:
        return mp4
    a, b = plate_path(exercise, i), plate_path(exercise, i + 1)
    print(f'  {exercise} {i}->{i + 1} via {backend} ', end='', flush=True)
    if backend.startswith('fal-'):
        url = fal_wait(fal_submit(backend, exercise, i, a, b))
    else:
        url = kling_wait(kling_submit(exercise, i, a, b, model, seconds))
    data = http('get', url, timeout=300).content
    with open(mp4, 'wb') as fh:
        fh.write(data)
    with open(mp4 + '.json', 'w') as fh:
        json.dump({'url': url, 'prompt': prompt_for(exercise, i), 'backend': backend,
                   'model': model if backend == 'kling' else FAL_MODELS[backend]}, fh, indent=1)
    print(f'{len(data) // 1024} KB')
    return mp4


def fit(frame: np.ndarray, width: int, height: int, exercise: str | None = None) -> np.ndarray:
    """Resize to the plate's width, then centre-crop or pad to the plate's height.
    With [exercise] the frame is first cleaned like a plate (flat paper, guide line)."""
    if exercise is not None:
        frame = interp.clean_frame(frame, exercise)
    h, w = frame.shape[:2]
    scale = width / w
    fr = cv2.resize(frame, (width, round(h * scale)), interpolation=cv2.INTER_AREA)
    h2 = fr.shape[0]
    if h2 > height:
        top = (h2 - height) // 2
        return fr[top:top + height]
    if h2 < height:
        pad = height - h2
        paper = np.median(fr[:8], axis=(0, 1)).astype(np.uint8)
        return cv2.copyMakeBorder(fr, pad // 2, pad - pad // 2, 0, 0,
                                  cv2.BORDER_CONSTANT, value=paper.tolist())
    return fr


def sample(mp4: str, steps: int, width: int, height: int, exercise: str | None = None) -> list[np.ndarray]:
    cap = cv2.VideoCapture(mp4)
    frames = []
    while True:
        ok, fr = cap.read()
        if not ok:
            break
        frames.append(fr)
    cap.release()
    if len(frames) < steps + 2:
        raise SystemExit(f'clip too short: {mp4} ({len(frames)} frames)')
    # evenly spaced, excluding the first and last frame (the plates stand in for those)
    idx = np.linspace(0, len(frames) - 1, steps + 2)[1:-1]
    return [fit(frames[int(round(k))], width, height, exercise) for k in idx]


def build(backend: str, exercise: str, keys: int, model: str, seconds: int, steps: int = STEPS):
    plates = [interp.load(exercise, i + 1, WIDTH) for i in range(keys)]
    h = plates[0].shape[0]
    seq: list[tuple[np.ndarray, bool]] = []
    drift = []
    for i in range(1, keys):
        mp4 = fetch_clip(backend, exercise, i, model, seconds)
        mids = sample(mp4, steps, WIDTH, h, exercise)
        # how far the clip's last frame wandered from plate i+1 (0 = perfect landing)
        cap = cv2.VideoCapture(mp4)
        n = int(cap.get(cv2.CAP_PROP_FRAME_COUNT))
        cap.set(cv2.CAP_PROP_POS_FRAMES, max(n - 1, 0))
        ok, tail = cap.read()
        cap.release()
        if not ok:
            raise SystemExit('could not read last frame of ' + mp4)
        last = fit(tail, WIDTH, h, exercise)
        d = float(np.mean(np.abs(last.astype(np.int16) - plates[i].astype(np.int16))))
        d0 = float(np.mean(np.abs(plates[i - 1].astype(np.int16) - plates[i].astype(np.int16))))
        drift.append(d / max(d0, 1e-6))
        seq.append((plates[i - 1], True))
        seq.extend((m, False) for m in mids)
    seq.append((plates[-1], True))
    return interp.numbered(seq), drift


def write_outputs(exercise: str, seq) -> tuple[str, int]:
    out_dir = os.path.join(OUT, exercise)
    # interpolate.encode reads its timing from module globals; slow them down for AI clips
    interp.KEY_MS, interp.TWEEN_MS = KEY_MS, TWEEN_MS
    frames = interp.pingpong(seq)
    webp = os.path.join(out_dir, 'anim.webp')
    size = interp.encode(frames, webp, QUALITY, METHOD)
    pil = [Image.fromarray(cv2.cvtColor(f, cv2.COLOR_BGR2RGB)) for f, _ in frames]
    pil[0].save(os.path.join(out_dir, 'anim.gif'), save_all=True, append_images=pil[1:],
                loop=0, duration=[interp.KEY_MS if k else interp.TWEEN_MS for _, k in frames])
    return webp, size


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('exercises', nargs='+')
    ap.add_argument('--backend', choices=sorted(COST), default='fal-kling')
    ap.add_argument('--model', default='kling-3.0', help='official Kling model path (kling backend only)')
    ap.add_argument('--steps', type=int, default=STEPS, help=f'in-betweens per pair baked into the WebP (default {STEPS})')
    ap.add_argument('--seconds', type=int, default=3, help='clip length for the kling backend (3-15; fal clips are 5)')
    ap.add_argument('--dry-run', action='store_true', help='print the clip count and cost, do nothing')
    ap.add_argument('--install', action='store_true', help='copy the WebP into art/anim/<id>/')
    args = ap.parse_args()

    raster = interp.read_raster_frames()
    bad = check_motions(raster)
    if bad:
        raise SystemExit('motions.py pair count does not match rasterFrames: ' + ', '.join(bad))
    unknown = [e for e in args.exercises if e not in raster]
    if unknown:
        raise SystemExit('not in rasterFrames: ' + ', '.join(unknown))

    todo = []
    for e in args.exercises:
        for i in range(1, raster[e]):
            cached = os.path.join(OUT, e, f'pair-{i}.{args.backend}.mp4')
            if not os.path.exists(cached):
                todo.append((e, i))
    per = COST[args.backend] * (args.seconds if args.backend == 'kling' else 1)
    cost = len(todo) * per
    pairs = sum(raster[e] - 1 for e in args.exercises)
    print(f'{len(args.exercises)} exercises, {pairs} pairs, {len(todo)} clips to generate '
          f'via {args.backend} = ~${cost:.2f}')
    if args.dry_run:
        return 0

    for e in args.exercises:
        t0 = time.time()
        seq, drift = build(args.backend, e, raster[e], args.model, args.seconds, args.steps)
        webp, size = write_outputs(e, seq)
        drift_txt = ' '.join(f'{d:.2f}' for d in drift)
        print(f'{e}: {len(interp.pingpong(seq))} frames {size // 1024} KB, landing drift [{drift_txt}] '
              f'({time.time() - t0:.0f}s) -> {webp}')
        if args.install:
            os.makedirs(os.path.join(ANIM, e), exist_ok=True)
            shutil.copyfile(webp, os.path.join(ANIM, e, 'anim.webp'))
            with open(os.path.join(ANIM, e, 'ai.json'), 'w') as fh:
                json.dump({'backend': args.backend, 'model': args.model if args.backend == 'kling' else FAL_MODELS[args.backend],
                           'seconds': args.seconds, 'steps': args.steps, 'date': time.strftime('%Y-%m-%d')}, fh, indent=1)
            print(f'  installed into art/anim/{e}/anim.webp (+ ai.json so interpolate.py leaves it alone)')
    print('previews: build/ai-anim/<id>/anim.gif  (landing drift ~0 = clip ends on the next plate; '
          '>0.5 = it wandered, consider regenerating)')
    return 0


if __name__ == '__main__':
    sys.exit(main())
