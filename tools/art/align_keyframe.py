#!/usr/bin/env python3
"""Align a redrawn key frame to its exercise's base plate (2026-11-22).

Grok keeps the composition roughly but not to the pixel: the figure comes back a
few percent bigger, shifted, the bench a little lower. A video model then turns
every such difference into motion (hands sliding, feet creeping). This puts the
candidate back on the base plate's coordinates before anything is animated.

How: SIFT features matched between base and candidate, then a RANSAC similarity
transform (move + uniform scale + small rotation). The parts that did not move
between the two poses (feet, floor, bench, machine) agree with each other and
win the vote; the limbs that moved are outliers. The candidate is warped with
that transform and the paper is refilled flat.

  align_keyframe.py <exercise> <candidate.jpg> --base N --target T [--out DIR]
prints: inliers, scale, rotation, residual px, and a verdict; writes
  <out>/f<T>-aligned.jpg and <out>/f<T>-overlay.jpg (base = cyan, candidate = red).
Exit code 0 = usable, 2 = rejected (transform implausible or too few static points).
"""
import argparse, math, os, sys
import cv2
import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import interpolate as interp  # noqa: E402

MAX_SCALE_DEV = 0.15     # Grok drift seen so far: up to ~10 %
MAX_ROT_DEG = 6.0
MIN_INLIERS = 12      # a pair of shoes alone gives ~15-30
MAX_RESID = 3.0          # px at plate size (720 x 1080)


def static_mask(base, old_target):
    """Where the drawing does not change between the two poses: ink present in both
    old plates at nearly the same place (feet, floor, bench, machine, a fixed hand).
    The old plates are only roughly aligned, so differences are judged loosely."""
    gb = cv2.GaussianBlur(cv2.cvtColor(base, cv2.COLOR_BGR2GRAY), (0, 0), 3)
    go = cv2.GaussianBlur(cv2.cvtColor(old_target, cv2.COLOR_BGR2GRAY), (0, 0), 3)
    ink = (gb < 200) & (go < 200)
    same = cv2.absdiff(gb, go) < 18
    m = (ink & same).astype(np.uint8)
    m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((5, 5), np.uint8))
    return cv2.dilate(m, np.ones((15, 15), np.uint8))


HANGING = {'pullup', 'chin_up', 'hanging_leg_raise', 'dead_hang', 'm_assisted_pullup'}


def lower_part(base, frac=0.45):
    """The lower part of the drawing, where whatever bears the weight usually is (feet, a
    bench, the floor). Static points found higher up — a head that barely moves — must not
    outvote the feet, or the floor creeps between frames."""
    g = cv2.cvtColor(base, cv2.COLOR_BGR2GRAY)
    ys = np.where((g < 150).any(1))[0]
    m = np.zeros(g.shape, np.uint8)
    top, bot = ys.min(), ys.max()
    m[int(bot - (bot - top) * frac):] = 1
    return m


def bottom_band(base, frac=0.18):
    """Fallback anchor: the lowest part of the drawing (feet and floor)."""
    g = cv2.cvtColor(base, cv2.COLOR_BGR2GRAY)
    ys = np.where((g < 150).any(1))[0]
    m = np.zeros(g.shape, np.uint8)
    top, bot = ys.min(), ys.max()
    m[int(bot - (bot - top) * frac):bot + 10] = 1
    return m


def align(base, cand, anchor=None):
    cand = cv2.resize(cand, (base.shape[1], base.shape[0]), interpolation=cv2.INTER_AREA)
    sift = cv2.SIFT_create(nfeatures=6000)
    gb, gc = (cv2.cvtColor(x, cv2.COLOR_BGR2GRAY) for x in (base, cand))
    kb, db = sift.detectAndCompute(gb, anchor)
    kc, dc = sift.detectAndCompute(gc, None)
    if db is None or dc is None:
        return None
    pairs = cv2.BFMatcher().knnMatch(dc, db, k=2)
    good = [m for m, n in (p for p in pairs if len(p) == 2) if m.distance < 0.75 * n.distance]
    if len(good) < MIN_INLIERS:
        return {'inliers': len(good), 'ok': False, 'why': 'too few matches'}
    src = np.float32([kc[m.queryIdx].pt for m in good])
    dst = np.float32([kb[m.trainIdx].pt for m in good])
    M, inl = cv2.estimateAffinePartial2D(src, dst, method=cv2.RANSAC, ransacReprojThreshold=2.5,
                                         maxIters=5000, confidence=0.995)
    if M is None:
        return {'inliers': 0, 'ok': False, 'why': 'no transform'}
    inl = inl.ravel().astype(bool)
    s = math.hypot(M[0, 0], M[1, 0]); rot = math.degrees(math.atan2(M[1, 0], M[0, 0]))
    proj = (src[inl] @ M[:, :2].T) + M[:, 2]
    resid = float(np.median(np.linalg.norm(proj - dst[inl], axis=1)))
    paper = np.median(base[:30], axis=(0, 1)).tolist()
    warped = cv2.warpAffine(cand, M, (base.shape[1], base.shape[0]), flags=cv2.INTER_CUBIC,
                            borderMode=cv2.BORDER_CONSTANT, borderValue=paper)
    why = []
    if not (s > 0) or abs(s - 1) > MAX_SCALE_DEV: why.append(f'scale {s:.2f}')
    if abs(rot) > MAX_ROT_DEG: why.append(f'rotation {rot:.1f}')
    if inl.sum() < MIN_INLIERS: why.append(f'{inl.sum()} static points')
    if resid > MAX_RESID: why.append(f'residual {resid:.1f}px')
    return {'inliers': int(inl.sum()), 'scale': s, 'rot': rot, 'resid': resid, 'warped': warped,
            'pts': dst[inl], 'src': src[inl], 'ok': not why, 'why': ', '.join(why)}


def fix_guide_line(base, warped):
    """Line-keeping exercises: the guide line belongs to the page, not the pose. Grok redraws
    it a few px off, so remove Grok's line (including short pieces left over where it crossed
    the figure) and put the base plate's line back exactly where it was."""
    b, g, r = cv2.split(warped.astype(int))
    red = (((r - np.maximum(g, b)) > 25) & (r > 100)).astype(np.uint8)
    col = int(np.argmax(cv2.morphologyEx(red, cv2.MORPH_OPEN, np.ones((25, 1), np.uint8)).sum(0)))
    out = interp.strip_redline(warped)
    band = np.zeros_like(red); band[:, max(col - 5, 0):col + 6] = 1
    n, lab, st, _ = cv2.connectedComponentsWithStats(red * band)
    small = np.isin(lab, [i for i in range(1, n) if st[i, cv2.CC_STAT_AREA] < 400])
    if small.any():
        out = cv2.inpaint(out, small.astype(np.uint8) * 255, 3, cv2.INPAINT_TELEA)
    line = np.abs(base.astype(np.int16) - interp.strip_redline(base).astype(np.int16)).max(2) > 12
    out[line] = base[line]
    return out


def overlay(base, other, pts=None):
    gb, go = (cv2.cvtColor(x, cv2.COLOR_BGR2GRAY) for x in (base, other))
    ov = cv2.merge([gb, gb, go])
    for x, y in (pts if pts is not None else []):
        cv2.circle(ov, (int(x), int(y)), 3, (0, 200, 0), -1)
    return ov


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('exercise'); ap.add_argument('candidate')
    ap.add_argument('--base', type=int, default=1); ap.add_argument('--target', type=int, required=True)
    ap.add_argument('--out', default=None)
    a = ap.parse_args()
    base = interp.load_plate(a.exercise, a.base)
    cand = interp.clean_frame(cv2.imread(a.candidate), a.exercise)
    anchor = static_mask(base, interp.load_plate(a.exercise, a.target))
    if a.exercise not in HANGING:
        anchor = anchor * lower_part(base)
    r = align(base, cand, anchor)
    if r is None or not r.get('ok'):
        r2 = align(base, cand, bottom_band(base))
        if r2 is not None and (r is None or r2.get('ok')):
            r = r2
    if r is None or 'warped' not in r:
        print(f'{a.exercise} f{a.target} {os.path.basename(a.candidate)}: REJECT {r and r.get("why")}'); return 2
    out = a.out or os.path.dirname(os.path.abspath(a.candidate))
    stem = os.path.splitext(os.path.basename(a.candidate))[0]
    warped = interp.clean_frame(r['warped'], a.exercise)
    if a.exercise in interp.KEEP_LINE:
        warped = fix_guide_line(base, warped)
    cv2.imwrite(os.path.join(out, f'{stem}-aligned.jpg'), warped, [cv2.IMWRITE_JPEG_QUALITY, 95])
    cv2.imwrite(os.path.join(out, f'{stem}-overlay.jpg'), overlay(base, warped, r['pts']), [cv2.IMWRITE_JPEG_QUALITY, 85])
    v = 'OK' if r['ok'] else 'REJECT ' + r['why']
    print(f"{a.exercise} f{a.target} {stem}: {v}  inliers {r['inliers']} scale {r['scale']:.3f} "
          f"rot {r['rot']:+.1f} resid {r['resid']:.1f}px")
    return 0 if r['ok'] else 2


if __name__ == '__main__':
    sys.exit(main())
