#!/usr/bin/env python3
"""Bake LTX clips and make now-vs-new comparison sheets (2026-11-23).

  ltx_compare.py <id>... [--clip s11_hd] [--keys 1,3]
-> build/ltx-anim/<id>/anim.webp (not installed) + compare.jpg
"""
import argparse, os, subprocess, sys
import cv2
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
from rebake_aligned import frames_of  # noqa: E402
import interpolate as interp  # noqa: E402


def frames_loop(p, k=8):
    im = Image.open(p); fr = []
    for i in range(im.n_frames):
        im.seek(i); fr.append(cv2.cvtColor(np.array(im.convert('RGB')), cv2.COLOR_RGB2BGR))
    idx = np.linspace(0, len(fr) - 1, k).round().astype(int)
    return [cv2.resize(fr[i], (180, 270)) for i in idx]


def main():
    ap = argparse.ArgumentParser(); ap.add_argument('ids', nargs='+')
    ap.add_argument('--clip', default='s11_hd'); ap.add_argument('--keys', default=None)
    a = ap.parse_args()
    for ex in a.ids:
        d = os.path.join(interp.REPO, 'build', 'ltx-anim', ex)
        n = len([f for f in os.listdir(os.path.join(interp.PLATES, ex)) if f.startswith('frame-')])
        keys = a.keys or f'1,{n}'
        subprocess.run([sys.executable, os.path.join(HERE, 'bake_ltx_loop.py'), ex, os.path.join(d, a.clip + '.mp4'), '--keys', keys], check=True)
        old = frames_of(os.path.join(interp.ANIM, ex, 'anim.webp')); new = frames_loop(os.path.join(d, 'anim.webp'))
        for im in old: cv2.putText(im, 'now', (6, 18), 0, 0.5, (120, 120, 120), 1)
        for im in new: cv2.putText(im, 'new', (6, 18), 0, 0.5, (0, 0, 200), 1)
        cv2.imwrite(os.path.join(d, 'compare.jpg'), np.vstack([np.hstack(old), np.hstack(new)]), [cv2.IMWRITE_JPEG_QUALITY, 88])


if __name__ == '__main__':
    main()
