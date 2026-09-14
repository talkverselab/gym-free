#!/usr/bin/env python3
"""Contact sheet for reviewing AI clips: per exercise, one row per pair with 6
evenly spaced frames from ``build/ai-anim/<id>/pair-N.<backend>.mp4``.

    python tools/art/review_sheet.py plank lunge situp   # -> build/ai-anim/review-<first>.jpg
"""

from __future__ import annotations

import os
import sys

import cv2
import numpy as np

REPO = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..'))
OUT = os.path.join(REPO, 'build', 'ai-anim')
W, H, N = 150, 225, 6


def frames_of(mp4: str) -> list[np.ndarray]:
    cap = cv2.VideoCapture(mp4)
    out = []
    while True:
        ok, f = cap.read()
        if not ok:
            break
        out.append(f)
    cap.release()
    return out


def main() -> int:
    ids = sys.argv[1:]
    backend = 'kling'
    rows = []
    for ex in ids:
        d = os.path.join(OUT, ex)
        i = 1
        while os.path.exists(os.path.join(d, f'pair-{i}.{backend}.mp4')):
            fr = frames_of(os.path.join(d, f'pair-{i}.{backend}.mp4'))
            idx = np.linspace(0, len(fr) - 1, N).astype(int)
            row = np.hstack([cv2.resize(fr[k], (W, H)) for k in idx])
            cv2.putText(row, f'{ex} {i}->{i + 1}', (6, 20), cv2.FONT_HERSHEY_SIMPLEX, 0.6, (0, 0, 255), 2)
            rows.append(row)
            i += 1
    if not rows:
        raise SystemExit('no clips found')
    path = os.path.join(OUT, f'review-{ids[0]}.jpg')
    cv2.imwrite(path, np.vstack(rows), [cv2.IMWRITE_JPEG_QUALITY, 72])
    print(path)
    return 0


if __name__ == '__main__':
    sys.exit(main())
