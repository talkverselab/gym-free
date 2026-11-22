#!/usr/bin/env python3
"""Align each exercise's existing plates to its plate 1 — no redrawing (2026-11-22).

The plates were drawn one by one, so the figure's position and size drift a little
between them; an animation turns that drift into feet creeping or hands sliding.
This measures the drift per plate and writes aligned copies for review:

  align_old_plates.py [ids...]   -> build/aligned-plates/<id>/frame-N.jpg, sheet.jpg
                                    build/aligned-plates/report.json  (drift per plate)
art/plates is not touched.
"""
import glob, json, math, os, sys
import cv2
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import interpolate as interp  # noqa: E402
from align_keyframe import align, static_mask, lower_part, bottom_band, fix_guide_line, HANGING  # noqa: E402

OUT = os.path.join(interp.REPO, 'build', 'aligned-plates')


def drift(M_scale, M_rot, shift):
    return {'scale': round(M_scale, 3), 'rot': round(M_rot, 1), 'shift_px': round(shift, 1)}


MARGIN = 0.18   # aligned plates are drawn on a larger sheet first, so nothing scaled up is cut off


def on_sheet(img, paper):
    h, w = img.shape[:2]
    mx, my = round(w * MARGIN), round(h * MARGIN)
    return cv2.copyMakeBorder(img, my, my, mx, mx, cv2.BORDER_CONSTANT, value=paper)


def fit_set(frames, size, paper):
    """One crop for the whole set (so they stay aligned with each other): the union of the ink
    plus a little paper, at the plate's aspect ratio, scaled back to plate size."""
    H, W = frames[0].shape[:2]
    ink = np.zeros((H, W), bool)
    for f in frames:
        ink |= cv2.cvtColor(f, cv2.COLOR_BGR2GRAY) < 200
    ys, xs = np.where(ink)
    w0, h0 = size
    cx, cy = (xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2
    need_w = (xs.max() - xs.min()) * 1.08; need_h = (ys.max() - ys.min()) * 1.08
    # never zoom in past the original plate scale; zoom out only as far as needed
    cw = max(w0, need_w, need_h * w0 / h0); ch = cw * h0 / w0
    x0, y0 = int(round(cx - cw / 2)), int(round(cy - ch / 2))
    out = []
    for f in frames:
        big = cv2.copyMakeBorder(f, H, H, W, W, cv2.BORDER_CONSTANT, value=paper)
        crop = big[y0 + H:y0 + H + int(round(ch)), x0 + W:x0 + W + int(round(cw))]
        out.append(cv2.resize(crop, (w0, h0), interpolation=cv2.INTER_AREA))
    return out, cw / w0


def process(ex, base_n=1):
    n = len(glob.glob(os.path.join(interp.PLATES, ex, 'frame-*.jpg')))
    base0 = interp.load_plate(ex, base_n)
    paper = np.median(base0[:30], axis=(0, 1)).tolist()
    base = on_sheet(base0, paper)
    d = os.path.join(OUT, ex); os.makedirs(d, exist_ok=True)
    sheet_frames = {base_n: base}
    rep = {}
    small = lambda im: cv2.resize(im, (200, 300), interpolation=cv2.INTER_AREA)
    top, bottom = [small(base)], [small(base)]
    for t in range(1, n + 1):
        if t == base_n:
            continue
        old = on_sheet(interp.load_plate(ex, t), paper)
        anchor = static_mask(base, old)
        if ex not in HANGING:
            anchor = anchor * lower_part(base)
        r = align(base, old, anchor)
        if r is None or not r.get('ok'):
            r2 = align(base, old, bottom_band(base))
            if r2 is not None and (r is None or r2.get('ok')):
                r = r2
        if r is None or 'warped' not in r:
            rep[t] = {'ok': False, 'why': (r or {}).get('why', 'no match')}
            top.append(small(old)); bottom.append(small(old)); continue
        # how far the plate's fixed points sat from the base's (mean, in px at plate size)
        shift = float(np.mean(np.linalg.norm(r['pts'] - r['src'], axis=1))) if len(r['pts']) else 0.0
        S = r['scale']
        warped = interp.clean_frame(r['warped'], ex)
        if ex in interp.KEEP_LINE:
            warped = fix_guide_line(base, warped)
        rep[t] = {'ok': r['ok'], 'why': r['why'], 'inliers': r['inliers'], 'resid': round(r['resid'], 2), **drift(S, r['rot'], shift)}
        if not r['ok']:
            top.append(small(old)); bottom.append(small(old)); continue
        sheet_frames[t] = warped
        top.append(small(old)); bottom.append(small(warped))
    keys = sorted(sheet_frames)
    fitted, zoom = fit_set([sheet_frames[k] for k in keys], (base0.shape[1], base0.shape[0]), paper)
    for k, im in zip(keys, fitted):
        cv2.imwrite(os.path.join(d, f'frame-{k}.jpg'), im, [cv2.IMWRITE_JPEG_QUALITY, 95])
    rep['_zoom_out'] = round(zoom, 3)
    top = [small(interp.load_plate(ex, i)) for i in range(1, n + 1)]
    bottom = [small(fitted[keys.index(i)]) if i in keys else small(interp.load_plate(ex, i)) for i in range(1, n + 1)]
    for i, im in enumerate(top):
        cv2.putText(im, f'old {i + 1}', (6, 20), 0, 0.55, (120, 120, 120), 2)
    for i, im in enumerate(bottom):
        cv2.putText(im, f'aligned {i + 1}', (6, 20), 0, 0.55, (0, 0, 200), 2)
    cv2.imwrite(os.path.join(d, 'sheet.jpg'), np.vstack([np.hstack(top), np.hstack(bottom)]), [cv2.IMWRITE_JPEG_QUALITY, 88])
    return rep


def main():
    ids = sys.argv[1:] or sorted(os.listdir(interp.PLATES))
    path = os.path.join(OUT, 'report.json')
    report = json.load(open(path)) if os.path.exists(path) else {}
    for ex in ids:
        report[ex] = process(ex)
        print(f"{ex}: " + ', '.join(f"{t}:{'ok' if v.get('ok') else 'x'} s{v.get('scale', '-')} {v.get('shift_px', '-')}px" for t, v in report[ex].items() if isinstance(v, dict)) + f"  zoom-out {report[ex].get('_zoom_out')}")
    os.makedirs(OUT, exist_ok=True)
    json.dump(report, open(path, 'w'), indent=1)


if __name__ == '__main__':
    main()
