#!/usr/bin/env python3
"""Render the rig-puppet experiment: plate 1 at both ends, puppet poses pinned in between.
  rig_render.py --ex db_press --strength 0.35 --seed 23 --tag r1   (guides from rig_puppet.py or rig_auto.py)"""
import argparse, os, sys, tempfile
import cv2
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE); sys.path.insert(0, os.path.join(HERE, 'ltx'))
import ltx_animate as la  # noqa: E402
import rig_puppet as rp  # noqa: E402
from ltx_flf import render as ltx_render  # noqa: E402

ap = argparse.ArgumentParser()
ap.add_argument('--ex', default=rp.EX); ap.add_argument('--strength', type=float, default=0.35); ap.add_argument('--seed', type=int, default=11); ap.add_argument('--tag', default='g50')
a = ap.parse_args()
EX = a.ex; OUT = os.path.join(os.path.dirname(rp.OUT), EX)
if la.queue_len():
    raise SystemExit('ComfyUI is busy')
text = la.prompt(EX, 1, la.plate_count(EX))
with tempfile.TemporaryDirectory() as tmp:
    def pad(name):
        im = cv2.imread(os.path.join(OUT, name)); h, w = im.shape[:2]
        im = cv2.copyMakeBorder(im, round(h * la.PAD_TOP), 0, round(w * la.PAD_LEFT), 0, cv2.BORDER_REPLICATE)
        p = os.path.join(tmp, name); cv2.imwrite(p, im, [cv2.IMWRITE_JPEG_QUALITY, 95]); return p
    st = pad('start.jpg')
    mids = [(pad(f'guide-{f}.jpg'), f / 24, a.strength) for f in rp.FRAMES]
    mp4 = os.path.join(OUT, f'{a.tag}_s{a.seed}.mp4')
    ltx_render(st, st, text, la.W, la.H, la.SEC, mp4, seed=a.seed, strength=1.0, mids=mids)
    la.review_sheet(mp4, os.path.join(OUT, f'X_{a.tag}_s{a.seed}.jpg'))
    print(mp4)
