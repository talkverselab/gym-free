#!/usr/bin/env python3
"""Regenerate the bundled thumbnails (``assets/exercises/<id>/thumb-N.jpg``,
360 px high) from the plates in ``art/plates``, with the red guide line
painted out for exercises not in ``interpolate.KEEP_LINE`` — the same
treatment the loops get, so the still and the animation match.

    python tools/art/thumbs.py            # every exercise in rasterFrames
    python tools/art/thumbs.py squat      # just these
"""

from __future__ import annotations

import os
import sys

import cv2

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import interpolate as interp  # noqa: E402

HEIGHT = 360
ASSETS = os.path.join(interp.REPO, 'assets', 'exercises')


def main() -> int:
    raster = interp.read_raster_frames()
    ids = sys.argv[1:] or sorted(raster)
    total = 0
    for ex in ids:
        os.makedirs(os.path.join(ASSETS, ex), exist_ok=True)
        for n in range(1, raster[ex] + 1):
            im = interp.load_plate(ex, n)
            h, w = im.shape[:2]
            im = cv2.resize(im, (round(w * HEIGHT / h), HEIGHT), interpolation=cv2.INTER_AREA)
            out = os.path.join(ASSETS, ex, f'thumb-{n}.jpg')
            cv2.imwrite(out, im, [cv2.IMWRITE_JPEG_QUALITY, 82, cv2.IMWRITE_JPEG_OPTIMIZE, 1])
            total += os.path.getsize(out)
    print(f'{len(ids)} exercises, thumbs {total / 1024 / 1024:.1f} MB')
    return 0


if __name__ == '__main__':
    sys.exit(main())
