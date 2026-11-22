#!/usr/bin/env python3
"""Re-bake optical-flow animations from aligned plates (2026-11-22).

  rebake_aligned.py <ids...>   -> build/aligned-anim/<id>/anim.webp + compare.jpg
  rebake_aligned.py --install <ids...>   copy the reviewed result into art/anim and art/plates

The plates come from build/aligned-plates/<id>/ (align_old_plates.py). compare.jpg shows
8 frames of the current animation over 8 frames of the new one, for review.
"""
import argparse, os, shutil, sys
import cv2
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import interpolate as interp  # noqa: E402

ALIGNED = os.path.join(interp.REPO, 'build', 'aligned-plates')
OUT = os.path.join(interp.REPO, 'build', 'aligned-anim')


def frames_of(webp, k=8):
    im = Image.open(webp); fr = []
    for i in range(im.n_frames):
        im.seek(i); fr.append(cv2.cvtColor(np.array(im.convert('RGB')), cv2.COLOR_RGB2BGR))
    half = fr[:len(fr) // 2 + 1]                     # ping-pong: the first half is one rep
    idx = np.linspace(0, len(half) - 1, k).round().astype(int)
    return [cv2.resize(half[i], (180, 270)) for i in idx]


def main():
    ap = argparse.ArgumentParser(); ap.add_argument('ids', nargs='+'); ap.add_argument('--install', action='store_true')
    a = ap.parse_args()
    raster = interp.read_raster_frames()
    for ex in a.ids:
        d = os.path.join(OUT, ex); os.makedirs(d, exist_ok=True)
        if a.install:
            for f in os.listdir(os.path.join(ALIGNED, ex)):
                if f.startswith('frame-'):
                    shutil.copy(os.path.join(ALIGNED, ex, f), os.path.join(interp.PLATES, ex, f))
            shutil.copy(os.path.join(d, 'anim.webp'), os.path.join(interp.ANIM, ex, 'anim.webp'))
            print('installed', ex); continue
        keys = raster[ex]
        plates_dir = interp.PLATES
        interp.PLATES = ALIGNED
        try:
            seq, report = interp.build(ex, keys, interp.WIDTH, interp.STEPS)
        finally:
            interp.PLATES = plates_dir
        frames = interp.pingpong(interp.numbered(seq))
        out = os.path.join(d, 'anim.webp')
        size = interp.encode(frames, out, interp.QUALITY, interp.METHOD)
        old = frames_of(os.path.join(interp.ANIM, ex, 'anim.webp')); new = frames_of(out)
        for im in old: cv2.putText(im, 'now', (6, 18), 0, 0.5, (120, 120, 120), 1)
        for im in new: cv2.putText(im, 'aligned', (6, 18), 0, 0.5, (0, 0, 200), 1)
        cv2.imwrite(os.path.join(d, 'compare.jpg'), np.vstack([np.hstack(old), np.hstack(new)]), [cv2.IMWRITE_JPEG_QUALITY, 85])
        print(f'{ex}: {size // 1024} KB  ' + ' '.join(f'{l} {r:.2f}' for l, r in report))


if __name__ == '__main__':
    main()
