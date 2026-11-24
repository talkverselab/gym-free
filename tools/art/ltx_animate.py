#!/usr/bin/env python3
"""Exercise loops from the local video model — PC RTX 3090, ComfyUI, LTX-2.5 (2026-11-22).

Replaces Kling for new animations: sharper frames, no per-clip cost. The model
fills in motion between key frames we pin, so posture quality depends on what
is pinned. Lessons from the incline push-up trial (docs/ltx-animation.md):
  * one clip that starts and ends on the SAME plate loops seamlessly
  * pin the far pose in the middle at strength ~0.8 — left to itself the model
    invents a wrong path (piked hips, lunging over the bench)
  * start from the plate whose drawing is most correct; faults in the start
    plate (wrong red, bent hips) are carried through the whole clip
  * the plates must agree with each other (same size, same red muscles)

Pipeline per exercise (each step is a separate command so a person or a review
agent can stop it):
  1. render    ltx_animate.py render <id> [--seeds 11,23]      -> build/ltx-anim/<id>/<variant>.mp4
  2. sheets    (done by render)                                -> build/ltx-anim/<id>/X_<variant>.jpg
  3. review    a fresh review agent reads the X_ sheets (criteria in docs/ltx-animation.md);
               record the verdict in build/ltx-anim/<id>/review.md
  4. bake      bake_ltx_loop.py <id> build/ltx-anim/<id>/<variant>.mp4 --keys S,F --install
  5. publish   publish_anims.py
  6. free      ltx_animate.py free      (unload the model; tell the next 3090 user)

Needs the SSH tunnel to the PC's ComfyUI on localhost:8188 (see the doc).
"""
import argparse, json, os, sys, tempfile, urllib.request

import cv2
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.path.insert(0, os.path.join(HERE, 'ltx'))
import interpolate as interp  # noqa: E402
from motions import MOTIONS  # noqa: E402

COMFY = os.environ.get('COMFY_URL', 'http://127.0.0.1:8188')
OUT = os.path.join(interp.REPO, 'build', 'ltx-anim')
W, H, SEC = 704, 1088, 4         # 32-multiples ~ the plate size (720x1080); 480x736 came out ~40% softer than Kling
# 4 s = 97 frames at 24 fps
TAG = ''
PAD_TOP, PAD_LEFT = 0.21, 0.21   # extra paper around the plate so heads and feet stay in frame

# Per-exercise choices that differ from the default (start = plate 1, far = last plate).
RECIPES = {
    # top plate had abdomen red and bent hips; starting from the bottom kept the body straight
    'incline_pushup': {'start': 3, 'far': 1},
    # retries after the 2026-11-23 review: what went wrong is said in the prompt, and the
    # drawn poses are pinned harder so the model has less room to invent
    # plate 1 was a forearm plank (wrong start); redrawn by Grok on M4 2026-11-23 as lying flat, arms forward
    'superman': {'extra': 'She stays lying face down on her stomach the whole time; she never rolls over or turns onto her back.', 'via_strength': 0.8},
    'l_sit': {'extra': 'Her arms stay straight and locked, shoulders pushed down away from the ears; the torso never collapses or hunches.', 'via_strength': 0.8},
    'm_assisted_dip': {'extra': 'At the bottom her torso leans only slightly forward, exactly as in the drawing, and her head stays behind the machine handles.', 'far_strength': 1.0, 'via_strength': 0.9},
    # plate 3 draws every limb low (wrong); plate 2 is the correct reach, so loop 1 -> 2 -> 1
    'dead_bug': {'far': 2, 'via': False, 'extra': 'Lying on her back, one arm reaches overhead while the opposite leg extends; the other arm stays pointing straight up and the other knee stays bent above the hip. The lower back stays on the floor.', 'via_strength': 0.8},
    'db_thruster': {'extra': 'The red shading stays on the muscles; no loose red marks appear anywhere around her.'},
}

# plates pre-screened 2026-11-25: which plate pairs agree in size/view/equipment (far, via) + what to stress
_SCREEN = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'ltx_screen.json')
if os.path.exists(_SCREEN):
    for _k, _v in json.load(open(_SCREEN)).items():
        RECIPES.setdefault(_k, _v)

FORM = ('The whole body moves as one controlled unit with good form: joints stay aligned, no sagging, '
        'no arching, the head stays in line with the spine. Hands and feet that touch the floor, a bench '
        'or a machine never slide, and no part of the body passes through any object. ')

TEMPLATE = ('A hand-drawn black-and-white pencil anatomy illustration on a plain flat light-grey paper '
            'background. Only these muscles are shaded red: {muscles}; that red stays on exactly those '
            'muscles in every frame and nowhere else. The drawing style, line weight, the woman in a '
            'baseball cap, her clothes, the equipment and the background stay exactly the same in every '
            'frame; nothing new appears. Seen from the same side throughout. '
            'Movement, one full repetition: {moves} Then she returns the same way to exactly the starting '
            'position. {form}Smooth, steady gym tempo, about one and a half seconds each way, no long '
            'pauses. Fixed camera, no camera movement, no zoom. Audio: silence.')


def plate_count(ex):
    d = os.path.join(interp.PLATES, ex)
    return len([f for f in os.listdir(d) if f.startswith('frame-') and f.endswith('.jpg')])


ALIGNED = os.path.join(interp.REPO, 'build', 'aligned-plates')


def padded_plate(ex, n, tmp):
    """Cleaned plate with extra paper on top and left, as a temp jpg. Uses the aligned copy
    (align_old_plates.py) when there is one, so the pinned frames agree on feet and size."""
    a = os.path.join(ALIGNED, ex, f'frame-{n}.jpg')
    im = cv2.imread(a) if os.path.exists(a) else interp.load_plate(ex, n)
    h, w = im.shape[:2]
    im = cv2.copyMakeBorder(im, round(h * PAD_TOP), 0, round(w * PAD_LEFT), 0, cv2.BORDER_REPLICATE)
    p = os.path.join(tmp, f'{ex}-{n}.jpg')
    cv2.imwrite(p, im, [cv2.IMWRITE_JPEG_QUALITY, 95])
    return p


def prompt(ex, start, far):
    extra = RECIPES.get(ex, {}).get('extra', '')
    m = MOTIONS.get(ex)
    if not m:
        raise SystemExit(f'no motion sentences for {ex} in motions.py')
    # only the sentences between the pinned plates (a recipe may stop short of the last plate)
    pairs = m['pairs'][start - 1:far - 1] if start <= far else list(reversed(m['pairs'][far - 1:start - 1]))
    if start > far:
        pairs = [f'(Reverse of: {p})' for p in pairs]
    return TEMPLATE.format(muscles=m['muscles'], moves=' '.join(pairs), form=FORM + (extra + ' ' if extra else ''))


def gpu_free_gb():
    d = json.load(urllib.request.urlopen(COMFY + '/system_stats', timeout=10))
    return d['devices'][0]['vram_free'] / 1e9


def queue_len():
    d = json.load(urllib.request.urlopen(COMFY + '/queue', timeout=10))
    return len(d['queue_running']) + len(d['queue_pending'])


def review_sheet(mp4, out):
    """12 numbered frames, cropped to the figure and enlarged, for the reviewer."""
    cap = cv2.VideoCapture(mp4)
    fps = cap.get(cv2.CAP_PROP_FPS) or 24
    fr = []
    while True:
        ok, f = cap.read()
        if not ok:
            break
        fr.append(f)
    dark = np.zeros(fr[0].shape[:2], bool)
    for f in fr[::4]:
        dark |= cv2.cvtColor(f, cv2.COLOR_BGR2GRAY) < 190
    ys, xs = np.where(dark)
    x0, x1, y0, y1 = max(xs.min() - 12, 0), xs.max() + 12, max(ys.min() - 12, 0), ys.max() + 12
    idx = np.linspace(0, len(fr) - 1, 12).round().astype(int)
    cells = []
    for k, i in enumerate(idx):
        im = fr[i][y0:y1, x0:x1]
        im = cv2.resize(im, None, fx=620 / im.shape[1], fy=620 / im.shape[1], interpolation=cv2.INTER_CUBIC)
        cv2.putText(im, '%d  %.1fs' % (k + 1, i / fps), (8, 26), cv2.FONT_HERSHEY_SIMPLEX, 0.8, (0, 0, 200), 2)
        cells.append(im)
    cv2.imwrite(out, np.vstack([np.hstack(cells[r * 3:r * 3 + 3]) for r in range(4)]), [cv2.IMWRITE_JPEG_QUALITY, 90])


def render(ex, seeds, strength_far):
    from ltx_flf import render as ltx_render
    n = plate_count(ex)
    r = RECIPES.get(ex, {})
    start, far = r.get('start', 1), r.get('far', n)
    if queue_len():
        raise SystemExit('ComfyUI is busy (someone else is rendering) — wait or coordinate first')
    if gpu_free_gb() < 6:
        print('note: the model is already loaded on the 3090 (fine if it is our own previous run)')
    out_dir = os.path.join(OUT, ex)
    os.makedirs(out_dir, exist_ok=True)
    text = prompt(ex, start, far)
    with open(os.path.join(out_dir, 'prompt.txt'), 'w') as fh:
        fh.write(text)
    with tempfile.TemporaryDirectory() as tmp:
        ps, pf = padded_plate(ex, start, tmp), padded_plate(ex, far, tmp)
        strength_far = r.get('far_strength', strength_far)
        vs = r.get('via_strength', 0.5)
        mids = [(pf, SEC / 2, strength_far)]
        # a 3-plate exercise also pins the in-between plate on the way down and up
        if n >= 3 and r.get('via', True):
            via = r['via'] if isinstance(r.get('via'), int) and r.get('via') is not True else (
                sorted({start, far} ^ set(range(1, n + 1)))[0] if n > 2 else None)
            if via:
                pv = padded_plate(ex, via, tmp)
                mids = [(pv, SEC / 4, vs), (pf, SEC / 2, strength_far), (pv, 3 * SEC / 4, vs)]
        for seed in seeds:
            name = f's{seed}{TAG}'
            mp4 = os.path.join(out_dir, name + '.mp4')
            ltx_render(ps, ps, text, W, H, SEC, mp4, seed=seed, strength=1.0, mids=mids)
            review_sheet(mp4, os.path.join(out_dir, f'X_{name}.jpg'))
            print(f'{ex} {name}: {mp4}')
    print(f'next: review build/ltx-anim/{ex}/X_*.jpg, then bake with --keys {start},{far}')


def main():
    ap = argparse.ArgumentParser()
    sub = ap.add_subparsers(dest='cmd', required=True)
    r = sub.add_parser('render')
    r.add_argument('exercises', nargs='+')
    r.add_argument('--seeds', default='11,23')
    r.add_argument('--far-strength', type=float, default=0.8)
    r.add_argument('--size', default=None, help='WxH, e.g. 480x736 for a quick look')
    r.add_argument('--tag', default='', help='suffix for the output names')
    sub.add_parser('free', help='unload the model from the 3090')
    sub.add_parser('prompt').add_argument('exercise')
    a = ap.parse_args()
    if a.cmd == 'free':
        urllib.request.urlopen(urllib.request.Request(COMFY + '/free', data=b'{"unload_models": true, "free_memory": true}',
                                                      headers={'Content-Type': 'application/json'}), timeout=30)
        print('freed; vram free now %.1f GB' % gpu_free_gb())
    elif a.cmd == 'prompt':
        n = plate_count(a.exercise)
        rr = RECIPES.get(a.exercise, {})
        print(prompt(a.exercise, rr.get('start', 1), rr.get('far', n)))
    else:
        global W, H, TAG
        if a.size:
            W, H = (int(v) for v in a.size.split('x'))
        TAG = a.tag
        seeds = [int(s) for s in a.seeds.split(',')]
        for ex in a.exercises:
            render(ex, seeds, a.far_strength)


if __name__ == '__main__':
    main()
