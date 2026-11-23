#!/usr/bin/env python3
"""Automatic checks on a generated exercise clip, to go with the review agent's look (2026-11-23).

  clip_check.py <clip.mp4> [...]      prints one JSON line per clip

Measures what a person notices but a 12-frame sheet can hide:
  size_var_pct   spread of the figure's height across frames (body growing/shrinking)
  floor_drift_px how far the lowest ink row (feet/floor contact) wanders
  loop_seam      mean pixel difference between the first and last frame (0 = seamless)
  max_jump       largest frame-to-frame difference relative to the median one (a pop or a cut)
  stray_red      frames with a red patch not touching the figure (floating fragments)
  stray_frames   which frames
"""
import json, sys
import cv2
import numpy as np


def frames(path):
    c = cv2.VideoCapture(path); out = []
    while True:
        ok, f = c.read()
        if not ok:
            break
        out.append(f)
    return out


def check(path):
    fr = frames(path)
    g = [cv2.cvtColor(f, cv2.COLOR_BGR2GRAY) for f in fr]
    heights, bottoms, stray = [], [], []
    for i, (f, gg) in enumerate(zip(fr, g)):
        ink = (gg < 150).astype(np.uint8)
        ys = np.where(ink.any(1))[0]
        if len(ys):
            heights.append(ys.max() - ys.min()); bottoms.append(ys.max())
        b, gch, r = cv2.split(f.astype(int))
        red = (((r - np.maximum(gch, b)) > 35) & (r > 110)).astype(np.uint8)
        body = cv2.dilate(((gg < 200).astype(np.uint8) | red), np.ones((3, 3), np.uint8))
        n, lab, st, _ = cv2.connectedComponentsWithStats(body)
        if n > 1:
            main = 1 + np.argmax(st[1:, cv2.CC_STAT_AREA])
            nr, labr, str_, _ = cv2.connectedComponentsWithStats(red)
            for k in range(1, nr):
                if str_[k, cv2.CC_STAT_AREA] < 40:
                    continue
                ys2, xs2 = np.where(labr == k)
                if not (lab[ys2, xs2] == main).any():
                    stray.append(i); break
    diffs = [float(np.mean(cv2.absdiff(g[i], g[i - 1]))) for i in range(1, len(g))]
    med = float(np.median(diffs)) or 1e-6
    h = np.array(heights, float)
    return {
        'clip': path,
        'frames': len(fr),
        'size_var_pct': round(float((np.percentile(h, 95) - np.percentile(h, 5)) / np.median(h) * 100), 1) if len(h) else None,
        'floor_drift_px': int(np.percentile(bottoms, 95) - np.percentile(bottoms, 5)) if bottoms else None,
        'loop_seam': round(float(np.mean(cv2.absdiff(g[0], g[-1]))), 2),
        'max_jump': round(max(diffs) / med, 1) if diffs else None,
        'stray_red': len(stray),
        'stray_frames': stray[:12],
    }


if __name__ == '__main__':
    for p in sys.argv[1:]:
        print(json.dumps(check(p), ensure_ascii=False))
