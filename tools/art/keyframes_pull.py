#!/usr/bin/env python3
"""Fetch the M4 Grok key-frame batch and align every candidate (2026-11-22).

  keyframes_pull.py [ids...]          # all finished exercises when no ids are given

1. rsync M4 ~/gym-free-grok/batch/out/  ->  build/grok-plates/
2. for each exercise and target plate: align every candidate to the base plate
   (align_keyframe.py), keep the best usable one (lowest residual)
3. write build/grok-plates/<id>/keyframes.jpg — row 1: the new set (base + chosen
   aligned candidates), row 2: the old plates — and summary.json, for the key-frame
   review gate (docs/ltx-animation.md, step 0).
Nothing in art/plates is touched; a reviewed set is installed with --install-set later.
"""
import glob, json, os, subprocess, sys
import cv2
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import interpolate as interp  # noqa: E402
from align_keyframe import align, static_mask, bottom_band, fix_guide_line, lower_part, HANGING  # noqa: E402

DST = os.path.join(interp.REPO, 'build', 'grok-plates')


def pull():
    os.makedirs(DST, exist_ok=True)
    subprocess.run(['rsync', '-a', 'macmini4:gym-free-grok/batch/out/', DST + '/'], check=True)


def process(ex):
    d = os.path.join(DST, ex)
    metas = sorted(glob.glob(os.path.join(d, 'f*.json')))
    # only this batch's results (older one-off img_edit runs share the folder)
    metas = [m for m in metas if os.path.basename(m)[1:-5].isdigit() and 'job' in json.load(open(m))]
    if not metas:
        return None
    job0 = json.load(open(metas[0]))['job']
    b = job0.get('base_n', 1)
    base = interp.load_plate(ex, b)
    chosen, report = {b: base}, {}
    for m in metas:
        t = int(os.path.basename(m)[1:-5])
        old = interp.load_plate(ex, t)
        best = None
        for p in sorted(glob.glob(os.path.join(d, f'f{t}-[0-9].jpg'))):
            cand = interp.clean_frame(cv2.imread(p), ex)
            anchor = static_mask(base, old)
            if ex not in HANGING:
                anchor = anchor * lower_part(base)
            r = align(base, cand, anchor)
            if r is None or not r.get('ok'):
                r2 = align(base, cand, bottom_band(base))
                if r2 is not None and (r is None or r2.get('ok')):
                    r = r2
            if r is None or 'warped' not in r:
                continue
            row = {k: r[k] for k in ('inliers', 'scale', 'rot', 'resid', 'ok', 'why')}
            row['file'] = os.path.basename(p)
            report.setdefault(t, []).append(row)
            if r['ok'] and (best is None or r['resid'] < best[0]):
                warped = interp.clean_frame(r['warped'], ex)
                if ex in interp.KEEP_LINE:
                    warped = fix_guide_line(base, warped)
                best = (r['resid'], warped, row['file'])
        if best:
            cv2.imwrite(os.path.join(d, f'f{t}-best.jpg'), best[1], [cv2.IMWRITE_JPEG_QUALITY, 95])
            chosen[t] = best[1]
            report[t] = {'chosen': best[2], 'candidates': report.get(t, [])}
        else:
            report[t] = {'chosen': None, 'candidates': report.get(t, [])}
    n = max(chosen) if chosen else 0
    n = max(n, len(glob.glob(os.path.join(interp.PLATES, ex, 'frame-*.jpg'))))
    small = lambda im: cv2.resize(im, (240, 360), interpolation=cv2.INTER_AREA)
    blank = np.full((360, 240, 3), 255, np.uint8)
    new_row = [small(chosen[i]) if i in chosen else blank for i in range(1, n + 1)]
    old_row = [small(interp.load_plate(ex, i)) for i in range(1, n + 1)]
    for i, im in enumerate(new_row):
        cv2.putText(im, f'new {i + 1}' + (' (base)' if i + 1 == b else ''), (6, 20), 0, 0.55, (0, 0, 200), 2)
    for i, im in enumerate(old_row):
        cv2.putText(im, f'old {i + 1}', (6, 20), 0, 0.55, (120, 120, 120), 2)
    cv2.imwrite(os.path.join(d, 'keyframes.jpg'), np.vstack([np.hstack(new_row), np.hstack(old_row)]),
                [cv2.IMWRITE_JPEG_QUALITY, 88])
    json.dump({'base': b, 'targets': report}, open(os.path.join(d, 'summary.json'), 'w'), indent=1)
    ok = sum(1 for t, v in report.items() if v['chosen'])
    return f'{ex}: {ok}/{len(report)} targets usable'


def main():
    pull()
    ids = sys.argv[1:] or sorted(x for x in os.listdir(DST) if os.path.isdir(os.path.join(DST, x)))
    for ex in ids:
        r = process(ex)
        if r:
            print(r)


if __name__ == '__main__':
    main()
