#!/usr/bin/env python3
"""Experiment (2026-11-24): fixed-size in-between poses for the video model.

The plates of one exercise disagree on body size (incline push-up: the bottom plate's
body is ~20% shorter than the top plate's), and pinning them makes the figure grow and
shrink. Here one plate is cut into rigid parts (body, upper arm, forearm) and re-posed
by a skeleton with fixed bone lengths; the re-posed pictures are rough, but pinned at a
low strength they give the model the size and joint positions for every 2/3 second.

  rig_puppet.py            -> build/rig-puppet/incline_pushup/guide-<frame>.jpg, start.jpg, sheet.jpg
"""
import math, os, sys
import cv2
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import interpolate as interp  # noqa: E402

EX = 'incline_pushup'
OUT = os.path.join(interp.REPO, 'build', 'rig-puppet', EX)
PAPER = (228, 231, 232)  # BGR
# joints read off aligned plate 1 (720x1080)
TOE, S, E, Wr = (565, 845), (265, 372), (240, 495), (215, 592)
DEPTH_DEG = 14           # body rotation about the toes at the bottom
FRAMES = [16, 32, 48, 64, 80]   # of 96


def capsule(shape, a, b, r):
    m = np.zeros(shape[:2], np.uint8)
    cv2.line(m, a, b, 255, 2 * r, cv2.LINE_AA)
    return m


def rot_about(p, deg):
    # positive deg lowers the shoulders (they are up-left of the toes)
    return cv2.getRotationMatrix2D(p, deg, 1.0)


def sim(a0, b0, a1, b1):
    """Similarity (rotation + translation, bone length kept) taking a0->a1 with a0b0 turned onto a1b1."""
    ang = math.degrees(math.atan2(b0[1] - a0[1], b0[0] - a0[0]) - math.atan2(b1[1] - a1[1], b1[0] - a1[0]))
    M = cv2.getRotationMatrix2D(a0, ang, 1.0)
    M[:, 2] += (a1[0] - a0[0], a1[1] - a0[1])
    return M


def elbow(s, w, lu, lf):
    dx, dy = w[0] - s[0], w[1] - s[1]
    d = min(math.hypot(dx, dy), lu + lf - 1e-3)
    a = (lu * lu - lf * lf + d * d) / (2 * d)
    h = math.sqrt(max(lu * lu - a * a, 0))
    mx, my = s[0] + a * dx / d, s[1] + a * dy / d
    c = [(mx + h * dy / d, my - h * dx / d), (mx - h * dy / d, my + h * dx / d)]
    return max(c, key=lambda p: p[0])   # elbow points back toward the feet


def layer(img, mask, M):
    h, w = img.shape[:2]
    return (cv2.warpAffine(img, M, (w, h), flags=cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE),
            cv2.warpAffine(mask, M, (w, h), flags=cv2.INTER_LINEAR))


def over(dst, img, mask):
    a = (cv2.GaussianBlur(mask, (3, 3), 0).astype(np.float32) / 255)[..., None]
    return (dst * (1 - a) + img * a).astype(np.uint8)


def main():
    os.makedirs(OUT, exist_ok=True)
    P = cv2.imread(os.path.join(interp.REPO, 'build', 'aligned-plates', EX, 'frame-1.jpg'))
    h, w = P.shape[:2]
    # the abdomen is not a target muscle: turn its red to grey (chest and triceps stay red)
    hsv = cv2.cvtColor(P, cv2.COLOR_BGR2HSV)
    red = ((hsv[..., 0] < 12) | (hsv[..., 0] > 168)) & (hsv[..., 1] > 60)
    yy, xx = np.mgrid[:h, :w]
    abd = red & (xx > 274)
    grey = cv2.cvtColor(cv2.cvtColor(P, cv2.COLOR_BGR2GRAY), cv2.COLOR_GRAY2BGR)
    P[abd] = np.clip(grey[abd].astype(int) + 25, 0, 255)
    cv2.imwrite(os.path.join(OUT, 'start.jpg'), P, [cv2.IMWRITE_JPEG_QUALITY, 95])

    # figure = not paper, without the bench, the planted hand and the floor shadow
    diff = np.abs(P.astype(int) - np.array(PAPER)).max(2)
    fig = (diff > 22).astype(np.uint8) * 255
    fig[(yy > 586) & (xx < 262)] = 0
    fig[yy > 852] = 0
    fig[(yy > 832) & ((xx < 548) | (xx > 700))] = 0   # floor shadow beside the shoes
    fig = cv2.morphologyEx(fig, cv2.MORPH_CLOSE, np.ones((9, 9), np.uint8))
    n, lab, st, _ = cv2.connectedComponentsWithStats(fig)
    fig = ((lab == 1 + st[1:, 4].argmax()) * 255).astype(np.uint8)
    cs, _ = cv2.findContours(fig, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    cv2.drawContours(fig, cs, -1, 255, -1)

    up = cv2.bitwise_and(capsule(P.shape, S, E, 46), fig)
    fore = cv2.bitwise_and(capsule(P.shape, E, Wr, 31), fig)
    fore[yy > 586] = 0
    arm = cv2.bitwise_or(up, fore)
    # body layer: the arm is painted out (torso tone where it covered the torso, nothing where it hung in the air)
    torso = np.zeros((h, w), np.uint8)
    cv2.fillPoly(torso, [np.array([(232, 338), (300, 345), (390, 420), (450, 470), (330, 530), (262, 478), (236, 440), (222, 400)])], 255)
    body_img = cv2.inpaint(P, cv2.dilate(arm, np.ones((5, 5), np.uint8)), 7, cv2.INPAINT_TELEA)
    body = cv2.bitwise_and(fig, cv2.bitwise_or(cv2.bitwise_not(arm), torso))
    bg = P.copy()
    bg[cv2.dilate(fig, np.ones((7, 7), np.uint8)) > 0] = PAPER

    lu, lf = math.dist(S, E), math.dist(E, Wr)
    cells = [cv2.resize(P, (360, 540))]
    for f in FRAMES:
        k = (1 - math.cos(2 * math.pi * f / 96)) / 2
        Mb = rot_about(TOE, DEPTH_DEG * k)
        s1 = tuple(Mb @ np.array([S[0], S[1], 1.0]))
        e1 = elbow(s1, Wr, lu, lf)
        out = bg.copy()
        out = over(out, *layer(body_img, body, Mb))
        out = over(out, *layer(P, fore, sim(Wr, E, Wr, e1)))
        out = over(out, *layer(P, up, sim(S, E, s1, e1)))
        cv2.imwrite(os.path.join(OUT, f'guide-{f}.jpg'), out, [cv2.IMWRITE_JPEG_QUALITY, 95])
        if f <= 48:
            cells.append(cv2.resize(out, (360, 540)))
    cv2.imwrite(os.path.join(OUT, 'sheet.jpg'), np.hstack(cells))
    print(OUT)


if __name__ == '__main__':
    main()
