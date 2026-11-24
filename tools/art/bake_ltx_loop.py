#!/usr/bin/env python3
"""Bake a looping clip from the local video model (PC 3090, LTX-2.5 via ComfyUI)
into the app's animation format — art/anim/<id>/anim.webp (2026-11-22).

The clip already loops (start and end pinned to the same key frame), so unlike
ai_animate.py there is no ping-pong and no plate insertion. What this does:
  * clean every frame like a plate (flat paper, guide-line rule)
  * cut the long still parts at both ends down to a short hold
  * stamp the pose badge (nearest of the given key plates)
  * 360 px wide, 12 fps, WebP q45

  bake_ltx_loop.py <exercise> <clip.mp4> --keys 3,1 [--hold 0.3] [--install]
--keys: plate numbers at the clip's start and middle (bottom = 3, top = 1 for a push-up).
"""
import argparse, json, os, shutil, sys
import cv2
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import interpolate as interp  # noqa: E402

WIDTH, QUALITY, METHOD = 360, 45, interp.METHOD   # same as ai_animate.py


def fit(frame, width, height, exercise=None):
    """Clean like a plate, resize to the plate width, centre-crop or pad to its height."""
    if exercise is not None:
        frame = interp.clean_frame(frame, exercise)
    h, w = frame.shape[:2]
    fr = cv2.resize(frame, (width, round(h * width / w)), interpolation=cv2.INTER_AREA)
    h2 = fr.shape[0]
    if h2 > height:
        top = (h2 - height) // 2
        return fr[top:top + height]
    if h2 < height:
        pad = height - h2
        paper = np.median(fr[:8], axis=(0, 1)).astype(np.uint8)
        return cv2.copyMakeBorder(fr, pad // 2, pad - pad // 2, 0, 0, cv2.BORDER_CONSTANT, value=paper.tolist())
    return fr

FPS_OUT = 12
SHARPEN = 0.3     # light unsharp mask: the model's frames are a little softer than the plates


def plate_crop(frames, pad_top=0.21, pad_left=0.21, plate=(720, 1080)):
    """ltx_animate.py adds paper above and left of the plate so a head never leaves the picture.
    Take that margin back off, so the figure fills the frame like the other animations; keep
    any part of the drawing that did move into the margin (the crop grows to include it)."""
    H, W = frames[0].shape[:2]
    pw, ph = plate[0] * (1 + pad_left), plate[1] * (1 + pad_top)
    s = max(W / pw, H / ph)
    ox, oy = (pw * s - W) / 2, (ph * s - H) / 2
    x0, y0 = plate[0] * pad_left * s - ox, plate[1] * pad_top * s - oy
    x1, y1 = W, H
    ink = np.zeros((H, W), bool)
    for f in frames[::3]:
        ink |= cv2.cvtColor(f, cv2.COLOR_BGR2GRAY) < 170
    ys, xs = np.where(ink)
    if len(xs):
        x0 = min(x0, xs.min() - 10); y0 = min(y0, ys.min() - 10)
    x0, y0 = max(0, int(x0)), max(0, int(y0))
    # keep the plate's aspect ratio
    want = plate[0] / plate[1]
    w, h = x1 - x0, y1 - y0
    if w / h > want:
        h = int(w / want); y0 = max(0, y1 - h)
    else:
        w = int(h * want); x0 = max(0, x1 - w)
    return [f[y0:y1, x0:x1] for f in frames]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument('exercise')
    ap.add_argument('clip')
    ap.add_argument('--keys', default='3,1')
    ap.add_argument('--hold', type=float, default=0.3, help='seconds kept still at the turn-around')
    ap.add_argument('--install', action='store_true')
    ap.add_argument('--width', type=int, default=None, help='output width (default 360); the clip itself is ~580 px wide after the crop')
    ap.add_argument('--quality', type=int, default=None, help='WebP quality (default 45)')
    ap.add_argument('--fps', type=int, default=None, help='output frame rate (default 12; the clip is 24)')
    a = ap.parse_args()
    global WIDTH, QUALITY, FPS_OUT
    WIDTH, QUALITY, FPS_OUT = a.width or WIDTH, a.quality or QUALITY, a.fps or FPS_OUT
    ka, kb = (int(x) for x in a.keys.split(','))

    cap = cv2.VideoCapture(a.clip)
    fps = cap.get(cv2.CAP_PROP_FPS) or 24
    raw = []
    while True:
        ok, f = cap.read()
        if not ok:
            break
        raw.append(f)
    plate = interp.load(a.exercise, 1, WIDTH)
    h = plate.shape[0]
    raw = plate_crop(raw[::max(1, round(fps / FPS_OUT))])
    if SHARPEN:
        raw = [cv2.addWeighted(f, 1 + SHARPEN, cv2.GaussianBlur(f, (0, 0), 1.2), -SHARPEN, 0) for f in raw]
    frames = [fit(f, WIDTH, h, a.exercise) for f in raw]
    n = len(frames)

    g = [cv2.GaussianBlur(cv2.cvtColor(f, cv2.COLOR_BGR2GRAY), (0, 0), 1.5).astype(np.int16) for f in frames]
    # frame-to-frame speed; the turn-around holds are the slow runs at both ends.
    # The clip loops, so the two end holds play back to back: keep half the hold at each end.
    v = np.array([0.0] + [np.mean(np.abs(g[i] - g[i - 1])) for i in range(1, n)])
    v = np.convolve(v, np.ones(3) / 3, mode='same')
    fast = np.where(v > 0.35 * v.max())[0]
    hold = max(1, round(a.hold * FPS_OUT / 2))
    lo, hi = max(0, fast[0] - hold), min(n - 1, fast[-1] + hold)
    seq = frames[lo:hi + 1]
    gs = g[lo:hi + 1]

    # badge: start pose ka, far pose kb, between = 2
    far = int(np.argmax([np.mean(np.abs(x - gs[0])) for x in gs]))
    out = []
    for i, (f, x) in enumerate(zip(seq, gs)):
        da, db = np.mean(np.abs(x - gs[0])), np.mean(np.abs(x - gs[far]))
        t = da / max(da + db, 1e-6)
        k = ka if t < 0.33 else kb if t > 0.67 else 2
        out.append((interp.stamp(f, k), False))

    dst = os.path.dirname(os.path.abspath(a.clip))
    os.makedirs(dst, exist_ok=True)
    interp.TWEEN_MS = round(1000 / FPS_OUT)
    webp = os.path.join(dst, 'anim.webp')
    size = interp.encode(out, webp, QUALITY, METHOD)
    print(f'{a.exercise}: {n} frames -> kept {len(out)} ({lo}..{hi}), {size // 1024} KB -> {webp}')
    if a.install:
        adir = os.path.join(interp.ANIM, a.exercise)
        shutil.copy(webp, os.path.join(adir, 'anim.webp'))
        with open(os.path.join(adir, 'ai.json'), 'w') as fh:
            json.dump({'backend': 'ltx-2.5-local', 'machine': 'PC RTX 3090 ComfyUI',
                       'keys_pinned': [ka, kb, ka], 'fps': FPS_OUT, 'width': WIDTH, 'quality': QUALITY,
                       'date': '2026-11-22'}, fh, indent=1)
        print('installed', adir)
    return 0


if __name__ == '__main__':
    sys.exit(main())
