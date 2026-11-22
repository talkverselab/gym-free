#!/usr/bin/env python3
"""Turn the hand-drawn key-frame plates into a smooth looping animation.

Every exercise has 2-5 key frames (``art/plates/<id>/frame-N.jpg``; only the
``thumb-N.jpg`` stills under ``assets/exercises`` are bundled with the app).
Crossfading them reads as a slideshow, so this tool synthesises in-between
frames with optical-flow morphing and bakes the whole ping-pong loop into one
animated WebP (``art/anim/<id>/anim.webp``) that the app downloads on demand
(``tools/art/publish_anims.py``) and plays natively.

Technique
---------
For a key-frame pair (A, B) we compute dense optical flow both ways with
OpenCV's DIS solver.  An in-between at time t is a two-way warp morph: A pulled
towards B's geometry with the B->A field scaled by t, B pulled back towards A
with the A->B field scaled by (1-t), then blended (1-t)/t.

The flow settings are picked per pair off a ladder, coarsest first.  Fine
settings track small limbs best but wobble on long thin props - at
``finestScale=1`` the pull-up bar melted into a squiggle - so we only reach for
them when the coarse field cannot explain the motion.  A pair is accepted at the
first rung whose warp residual falls under ``GOOD_RATIO`` of the plain frame
difference; if even the finest rung stays above ``DISSOLVE_RATIO`` the pair
falls back to a plain dissolve, which is soft but never smears.

Timing is eased by holding the key frames longer than the in-betweens.

Usage
-----
    python tools/art/interpolate.py                 # every exercise that changed
    python tools/art/interpolate.py squat pullup    # only these
    python tools/art/interpolate.py --force         # rebuild everything
    python tools/art/interpolate.py --preview squat pullup m_leg_press
                                                    # + contact strip & GIF in --out
"""

from __future__ import annotations

import argparse
import io
import os
import re
import sys
import time

import cv2
import numpy as np
from PIL import Image

REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
PLATES = os.path.join(REPO, 'art', 'plates')   # key frames, the source of truth (not bundled)
ANIM = os.path.join(REPO, 'art', 'anim')       # baked loops, shipped as a downloadable pack (not bundled)
ASSETS = PLATES  # compatibility alias
WIDGET = os.path.join(REPO, 'lib', 'widgets', 'exercise_illustration.dart')

# --- output profile -------------------------------------------------------
WIDTH = 480          # the guide shows the plate ~190 dp wide, so 480 px covers 2.5x
STEPS = 5            # in-betweens synthesised per key-frame pair
QUALITY = 60         # WebP quality; line art on paper stays clean here
METHOD = 4           # WebP effort; 6 only saves ~6% and is 10x slower
KEY_MS = 240         # key frames are held (the eased "pause" at each pose)
TWEEN_MS = 70        # in-betweens fly past at ~14 fps

# (finestScale, patchSize, field blur) - coarse first, see the module docstring
LADDER = [(3, 16, 8.0), (2, 12, 6.0), (1, 8, 3.0), (0, 8, 1.5)]
LADDER_NAMES = ['coarse', 'mid', 'fine', 'finest']
GOOD_RATIO = 0.85      # residual/difference at which a rung is good enough
DISSOLVE_RATIO = 0.95  # above this even the finest rung is giving up -> dissolve


def read_raster_frames() -> dict[str, int]:
    """The id -> key-frame-count map, read straight out of the widget."""
    src = open(WIDGET, encoding='utf-8').read()
    body = re.search(r'rasterFrames\s*=\s*<String,\s*int>\{(.*?)\n\s*\};', src, re.S)
    if not body:
        raise SystemExit('could not find rasterFrames in ' + WIDGET)
    return {m[1]: int(m[2]) for m in re.finditer(r"'([^']+)'\s*:\s*(\d+)", body.group(1))}


# The thin red plumb line the plates were drawn with only means something
# for standing movements where balance or the bar path matters. Everywhere
# else (seated, lying, hanging, machines, push-up and row families) it is
# noise, so it is painted out before the loops and thumbnails are made
# (user decision 2026-09-21). The source plates are left untouched.
KEEP_LINE = {
    'squat', 'lunge', 'good_morning_bw', 'calf_raise_bw', 'bulgarian_split_squat',
    'db_goblet_squat', 'm_deadlift', 'm_rdl', 'm_calf_raise',
    'm_smith_squat', 'm_smith_deadlift', 'm_smith_lunge',
    'kb_swing', 'kb_deadlift', 'kb_goblet_squat',
    # 2026-09-21 catalogue expansion, standing leg work
    'sumo_squat', 'jump_squat', 'pistol_squat', 'reverse_lunge', 'side_lunge', 'step_up',
    'band_squat', 'db_lunge', 'db_rdl', 'db_step_up', 'db_thruster',
    'squat_hold', 'box_jump', 'broad_jump', 'db_sumo_deadlift', 'db_goblet_lunge', 'db_snatch',
    'kb_clean', 'kb_snatch', 'band_pull_through', 'band_deadlift',
}


def strip_redline(img: np.ndarray) -> np.ndarray:
    """Paint out thin red vertical / horizontal guide lines, leaving the red
    muscle shading (large blobs) alone. Inpaints from the paper around it."""
    b, g, r = cv2.split(img.astype(int))
    red = ((r - np.maximum(g, b)) > 30) & (r > 110)
    m = red.astype(np.uint8) * 255
    vert = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((40, 1), np.uint8))
    horz = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((1, 40), np.uint8))
    lines = cv2.bitwise_or(vert, horz)
    # slanted guide lines (a push-up's head-to-heel line): thin, long and straight. They cross
    # the figure, so they get a narrow mask and a small radius — a wide inpaint smears the line art
    thin = cv2.bitwise_and(m, cv2.bitwise_not(cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))))
    segs = cv2.HoughLinesP(thin, 1, np.pi / 360, threshold=60, minLineLength=120, maxLineGap=12)
    slant_mask = None
    if segs is not None:
        slant = np.zeros_like(m)
        for x1, y1, x2, y2 in segs.reshape(-1, 4):
            cv2.line(slant, (int(x1), int(y1)), (int(x2), int(y2)), 255, 7)
        b0, g0, r0 = cv2.split(img.astype(int))
        reddish = ((((r0 - np.maximum(g0, b0)) > 18) & (r0 > 90)).astype(np.uint8)) * 255
        slant_mask = cv2.dilate(cv2.bitwise_and(slant, reddish), np.ones((2, 2), np.uint8))
    blobs = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((9, 9), np.uint8))
    blobs = cv2.dilate(blobs, np.ones((15, 15), np.uint8))
    mask = cv2.bitwise_and(lines, cv2.bitwise_not(blobs))
    if mask.any():
        img = cv2.inpaint(img, cv2.dilate(mask, np.ones((7, 7), np.uint8)), 4, cv2.INPAINT_TELEA)
    if slant_mask is not None and slant_mask.any():
        # not over the muscle shading itself (red there is wanted)
        core = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((9, 9), np.uint8))
        slant_mask = cv2.bitwise_and(slant_mask, cv2.bitwise_not(core))
        img = cv2.inpaint(img, slant_mask, 2, cv2.INPAINT_TELEA)
    return img


PAPER_BGR = (228, 231, 232)   # ExerciseIllustration.paper #E8E7E4


def normalize_paper(img: np.ndarray) -> np.ndarray:
    """Some Grok plates come out on a darker sheet than the reference. Scale
    each channel so the border (pure paper) lands on the app's paper colour;
    the figure keeps its contrast because the scale is per channel and mild."""
    h, w = img.shape[:2]
    b = max(4, int(min(h, w) * 0.03))
    border = np.concatenate([img[:b].reshape(-1, 3), img[-b:].reshape(-1, 3),
                             img[:, :b].reshape(-1, 3), img[:, -b:].reshape(-1, 3)])
    med = np.median(border, axis=0)
    if np.all(np.abs(med - np.array(PAPER_BGR)) < 6):
        return img
    gain = np.array(PAPER_BGR) / np.maximum(med, 1)
    gain = np.clip(gain, 0.8, 1.35)
    return np.clip(img.astype(np.float32) * gain, 0, 255).astype(np.uint8)


# Plates whose background is a drawn surface (a wall) rather than paper;
# flattening would eat the wall, so they keep their texture.
NO_FLATTEN = {'wall_sit'}


def flatten_paper(img: np.ndarray, feather: int = 3) -> np.ndarray:
    """Replace the paper texture with one flat colour (user decision
    2026-09-22: a solid, pattern-free background — steadier for the video
    model, smaller WebPs, identical across plates). Background = light pixels
    connected to the image border, so highlights enclosed by the figure's
    outline are left alone; the floor shadow (darker) stays too."""
    g = cv2.GaussianBlur(cv2.cvtColor(img, cv2.COLOR_BGR2GRAY), (5, 5), 0)
    h, w = g.shape
    b = max(4, int(min(h, w) * 0.03))
    med = float(np.median(np.concatenate(
        [g[:b].ravel(), g[-b:].ravel(), g[:, :b].ravel(), g[:, -b:].ravel()])))
    thresh = min(196.0, med - 10)   # darker sheets: still take the sheet, keep the figure
    light = (g > thresh).astype(np.uint8)
    _, lab = cv2.connectedComponents(light, connectivity=4)
    border = set(np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))) - {0}
    if not border:
        return img
    mask = np.isin(lab, list(border)).astype(np.uint8) * 255
    k = 2 * feather + 1
    a = cv2.GaussianBlur(mask, (k, k), 0).astype(np.float32)[..., None] / 255.0
    paper = np.empty_like(img)
    paper[:] = PAPER_BGR
    return (img.astype(np.float32) * (1 - a) + paper.astype(np.float32) * a).astype(np.uint8)


def clean_frame(img: np.ndarray, exercise: str) -> np.ndarray:
    """Everything a plate or a video frame goes through before it is baked:
    paper brightness, flat background, guide line."""
    img = normalize_paper(img)
    if exercise not in NO_FLATTEN:
        img = flatten_paper(img)
    return img if exercise in KEEP_LINE else strip_redline(img)


def load_plate(exercise: str, n: int) -> np.ndarray:
    """The full-size plate, cleaned (see [clean_frame])."""
    path = os.path.join(PLATES, exercise, f'frame-{n}.jpg')
    im = cv2.imread(path, cv2.IMREAD_COLOR)
    if im is None:
        raise SystemExit('missing plate ' + path)
    return clean_frame(im, exercise)


def load(exercise: str, n: int, width: int) -> np.ndarray:
    im = load_plate(exercise, n)
    return cv2.resize(im, (width, round(width * im.shape[0] / im.shape[1])),
                      interpolation=cv2.INTER_AREA)


def _gray(img: np.ndarray) -> np.ndarray:
    return cv2.GaussianBlur(cv2.cvtColor(img, cv2.COLOR_BGR2GRAY), (0, 0), 1.2)


def flow(a: np.ndarray, b: np.ndarray, rung: int) -> np.ndarray:
    """Dense flow from a to b at the given ladder rung (0 = coarsest)."""
    finest, patch, blur = LADDER[rung]
    d = cv2.DISOpticalFlow_create(cv2.DISOPTICAL_FLOW_PRESET_MEDIUM)
    d.setUseSpatialPropagation(True)
    d.setFinestScale(finest)
    d.setPatchSize(patch)
    return cv2.GaussianBlur(d.calc(_gray(a), _gray(b), None), (0, 0), blur)


def warp(img: np.ndarray, f: np.ndarray, scale: float) -> np.ndarray:
    h, w = img.shape[:2]
    gx, gy = np.meshgrid(np.arange(w, dtype=np.float32), np.arange(h, dtype=np.float32))
    return cv2.remap(img, gx + f[..., 0] * scale, gy + f[..., 1] * scale,
                     cv2.INTER_LINEAR, borderMode=cv2.BORDER_REPLICATE)


def tween(a: np.ndarray, b: np.ndarray, steps: int):
    """`steps` in-betweens for the pair, plus (rung name, residual ratio)."""
    base = float(np.mean(np.abs(a.astype(np.int16) - b.astype(np.int16))))
    best = None
    for rung in range(len(LADDER)):
        f_ab, f_ba = flow(a, b, rung), flow(b, a, rung)
        res = 0.5 * (np.mean(np.abs(warp(a, f_ba, 1.0).astype(np.int16) - b.astype(np.int16)))
                     + np.mean(np.abs(warp(b, f_ab, 1.0).astype(np.int16) - a.astype(np.int16))))
        ratio = float(res) / max(base, 1e-3)
        if best is None or ratio < best[0]:
            best = (ratio, rung, f_ab, f_ba)
        if ratio <= GOOD_RATIO:  # coarse enough is good enough - stop climbing
            break
    ratio, rung, f_ab, f_ba = best
    label = LADDER_NAMES[rung]
    if ratio > DISSOLVE_RATIO:  # flow failed everywhere - a soft dissolve beats a smear
        f_ab = f_ba = np.zeros((*a.shape[:2], 2), np.float32)
        label = 'dissolve'
    out = []
    for j in range(steps):
        t = (j + 1) / (steps + 1)
        out.append(cv2.addWeighted(warp(a, f_ba, t), 1 - t, warp(b, f_ab, 1 - t), t, 0))
    return out, (label, ratio)


def build(exercise: str, keys: int, width: int, steps: int):
    """The forward pose sequence: [(bgr, is_key), ...] plus the per-pair ratios."""
    plates = [load(exercise, i + 1, width) for i in range(keys)]
    seq: list[tuple[np.ndarray, bool]] = []
    report = []
    for i in range(keys - 1):
        mid, info = tween(plates[i], plates[i + 1], steps)
        report.append(info)
        seq.append((plates[i], True))
        seq.extend((m, False) for m in mid)
    seq.append((plates[-1], True))
    return seq, report


NEON_BGR = (74, 255, 198)   # GfColors.neon #C6FF4A


def stamp(img: np.ndarray, n: int) -> np.ndarray:
    """A lime badge with the pose number in the top-right corner (copy)."""
    out = img.copy()
    w = out.shape[1]
    r = max(12, round(w * 0.055))
    cx, cy = w - r - round(w * 0.03), r + round(w * 0.03)
    cv2.circle(out, (cx, cy), r, NEON_BGR, -1, cv2.LINE_AA)
    cv2.circle(out, (cx, cy), r, (30, 30, 30), max(1, r // 12), cv2.LINE_AA)
    text = str(n)
    scale = r / 22.0
    thick = max(1, round(r / 9))
    (tw, th), _ = cv2.getTextSize(text, cv2.FONT_HERSHEY_DUPLEX, scale, thick)
    cv2.putText(out, text, (cx - tw // 2, cy + th // 2), cv2.FONT_HERSHEY_DUPLEX, scale,
                (20, 20, 20), thick, cv2.LINE_AA)
    return out


def numbered(seq):
    """Stamp every frame with the number of its nearest key pose, so the badge
    reads correctly in both directions of the ping-pong."""
    keys = [i for i, (_, is_key) in enumerate(seq) if is_key]
    out = []
    for i, (img, is_key) in enumerate(seq):
        # nearest key index (ties go to the earlier pose)
        k = min(range(len(keys)), key=lambda j: (abs(keys[j] - i), j))
        out.append((stamp(img, k + 1), is_key))
    return out


def pingpong(seq):
    """1 -> N -> 1 so the rep reverses instead of snapping back to the start."""
    return seq + seq[-2:0:-1]


def encode(frames, out_path: str, quality: int, method: int) -> int:
    pil = [Image.fromarray(cv2.cvtColor(f, cv2.COLOR_BGR2RGB)) for f, _ in frames]
    durations = [KEY_MS if is_key else TWEEN_MS for _, is_key in frames]
    buf = io.BytesIO()
    # NOT minimize_size=True: it emits sub-frames Flutter's (Skia) WebP decoder
    # cannot getPixels for, so playback stops part-way (found 2026-09-14);
    # plain frames cost ~6% more and play to the end.
    pil[0].save(buf, 'WEBP', save_all=True, append_images=pil[1:], duration=durations,
                loop=0, quality=quality, method=method)
    data = buf.getvalue()
    with open(out_path, 'wb') as fh:
        fh.write(data)
    return len(data)


def up_to_date(exercise: str, keys: int) -> bool:
    out = os.path.join(ANIM, exercise, 'anim.webp')
    if not os.path.exists(out):
        return False
    stamp = os.path.getmtime(out)
    return all(os.path.getmtime(os.path.join(PLATES, exercise, f'frame-{i + 1}.jpg')) <= stamp
               for i in range(keys))


def write_preview(exercise: str, seq, out_dir: str):
    os.makedirs(out_dir, exist_ok=True)
    strip = np.hstack([f for f, _ in seq])
    scale = min(1.0, 4200 / strip.shape[1])
    cv2.imwrite(os.path.join(out_dir, f'{exercise}_strip.jpg'),
                cv2.resize(strip, None, fx=scale, fy=scale, interpolation=cv2.INTER_AREA),
                [cv2.IMWRITE_JPEG_QUALITY, 86])
    frames = pingpong(seq)
    pil = [Image.fromarray(cv2.cvtColor(f, cv2.COLOR_BGR2RGB)).resize(
        (300, round(300 * f.shape[0] / f.shape[1])), Image.LANCZOS) for f, _ in frames]
    pil[0].save(os.path.join(out_dir, f'{exercise}.gif'), save_all=True,
                append_images=pil[1:], loop=0, optimize=True,
                duration=[KEY_MS if k else TWEEN_MS for _, k in frames])


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__,
                                 formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument('ids', nargs='*', help='exercise ids (default: all that changed)')
    ap.add_argument('--force', action='store_true', help='rebuild even if up to date')
    ap.add_argument('--preview', action='store_true', help='also write a strip and GIF')
    ap.add_argument('--out', default=os.path.join(REPO, 'build', 'art-preview'))
    ap.add_argument('--width', type=int, default=WIDTH)
    ap.add_argument('--steps', type=int, default=STEPS)
    ap.add_argument('--quality', type=int, default=QUALITY)
    ap.add_argument('--method', type=int, default=METHOD)
    args = ap.parse_args()

    raster = read_raster_frames()
    todo = args.ids or sorted(raster)
    unknown = [i for i in todo if i not in raster]
    if unknown:
        raise SystemExit('not in rasterFrames: ' + ', '.join(unknown))

    total, built, dissolved = 0, 0, []
    t0 = time.time()
    for exercise in todo:
        keys = raster[exercise]
        out = os.path.join(ANIM, exercise, 'anim.webp')
        os.makedirs(os.path.dirname(out), exist_ok=True)
        # loops made by ai_animate.py --install carry an ai.json; keep them unless named explicitly
        if os.path.exists(os.path.join(ANIM, exercise, 'ai.json')) and not args.ids:
            total += os.path.getsize(out)
            continue
        if not args.force and not args.preview and up_to_date(exercise, keys):
            total += os.path.getsize(out)
            continue
        seq, report = build(exercise, keys, args.width, args.steps)
        seq = numbered(seq)
        frames = pingpong(seq)
        size = encode(frames, out, args.quality, args.method)
        total += size
        built += 1
        bad = [i + 1 for i, (label, _) in enumerate(report) if label == 'dissolve']
        if bad:
            dissolved.append(f'{exercise} (pair {"/".join(map(str, bad))})')
        print(f'{exercise:24s} {keys} keys -> {len(frames):3d} frames '
              f'{size / 1024:6.0f} KB  '
              + '  '.join(f'{label} {ratio:.2f}' for label, ratio in report), flush=True)
        if args.preview:
            write_preview(exercise, seq, args.out)

    print(f'\n{built} rebuilt, {len(todo)} total, {total / 1024 / 1024:.1f} MB of anim.webp, '
          f'{time.time() - t0:.0f}s')
    if dissolved:
        print('dissolve fallback: ' + ', '.join(dissolved))
    return 0


if __name__ == '__main__':
    sys.exit(main())
