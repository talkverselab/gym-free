#!/usr/bin/env python3
"""Fixed-size in-between poses for any exercise (2026-11-24), the general form of rig_puppet.py.

A pose detector (MediaPipe pose landmarker) reads the joints off plate 1 and off the far
plate. Plate 1 is cut into rigid parts by nearest bone (torso+head, upper arms, forearms
with whatever they hold, thighs, shins+feet). The parts are re-posed with plate 1's bone
lengths and bone angles that go from plate 1's to the far plate's, so the figure cannot
grow, shrink or change view. The rough pictures are pinned at low strength by rig_render.py.

  build/pose-venv/bin/python tools/art/rig_auto.py <id> [...]   -> build/rig-puppet/<id>/{start,guide-N,sheet}.jpg
Needs build/pose-venv (pip install mediapipe) and build/pose-venv/models/pose_heavy.task.
"""
import math, os, sys
import cv2
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import interpolate as interp  # noqa: E402
from rig_puppet import sim, elbow as _unused, layer, over, PAPER, FRAMES  # noqa: E402,F401

ROOT = os.path.join(interp.REPO, 'build', 'rig-puppet')
MODEL = os.path.join(interp.REPO, 'build', 'pose-venv', 'models', 'pose_heavy.task')
# view: 'side' = both sides drawn on top of each other (one chain), 'front' = left and right apart
# anchor: 'feet' = feet stay planted, 'hips' = torso stays (lying on the back)
# pin_hands: hands hold something fixed (bar, towel), elbows found by IK
# deltas: the far pose given as bone turns in degrees from plate 1 (used where the detector cannot
#   read the far plate). Clockwise on screen is positive: for a figure facing left, a negative turn
#   leans an upright bone forward, a positive turn swings a hanging arm forward and up.
# A: plate-1 joints read by hand where the detector fails on plate 1.
CFG = {
    'band_press': {'view': 'front'}, 'db_press': {'view': 'front'}, 'kb_press': {'view': 'front'},
    'db_front_raise': {'view': 'side', 'deltas': {'up': 85, 'fore': 85}},
    'db_goblet_squat': {'view': 'side', 'deltas': {'shin': -22, 'thigh': 72, 'torso': -22, 'up': -22, 'fore': -22}},
    'db_rdl': {'view': 'side', 'deltas': {'shin': 4, 'thigh': 20, 'torso': -68},
               'A': {'sh': (375, 315), 'el': (352, 440), 'wr': (340, 555), 'hip': (400, 490), 'kn': (400, 690),
                     'ank': (395, 860), 'toe': (320, 890), 'nose': (335, 235)}},
    'kb_clean': {'view': 'side', 'deltas': {'thigh': -16, 'torso': 50, 'up': 12, 'fore': 176},
                 'A': {'sh': (375, 352), 'el': (392, 490), 'wr': (405, 625), 'hip': (530, 480), 'kn': (470, 690),
                       'ank': (470, 860), 'toe': (385, 900), 'nose': (265, 300)}},
    'kb_deadlift': {'view': 'side', 'deltas': {'shin': 8, 'thigh': -37, 'torso': 88}},
    'inverted_row': {'view': 'side', 'pin_hands': True}, 'towel_row': {'view': 'side', 'pin_hands': True},
    'bicycle_hold': {'view': 'front', 'anchor': 'hips'},
    # 2026-11-24 night: Kling loops whose body size changed most (measured by limb length over the frames)
    'pushup': {'view': 'side', 'pin_hands': True}, 'diamond_pushup': {'view': 'side', 'pin_hands': True},
    'wide_pushup': {'view': 'side', 'pin_hands': True, 'far': 2},
    'good_morning_bw': {'view': 'side', 'deltas': {'shin': 4, 'thigh': 18, 'torso': -75, 'up': -75, 'fore': -75}},
    'kb_swing': {'view': 'side'}, 'glute_bridge': {'view': 'side'}, 'band_glute_bridge': {'view': 'side'},
    'db_bent_row': {'view': 'side', 'deltas': {'up': -65, 'fore': 15}},
}
IDX = {'sh': (11, 12), 'el': (13, 14), 'wr': (15, 16), 'hip': (23, 24), 'kn': (25, 26), 'ank': (27, 28), 'toe': (31, 32)}
_det = None


def detect(im):
    global _det
    import mediapipe as mp
    from mediapipe.tasks import python as mpp
    from mediapipe.tasks.python import vision
    if _det is None:
        _det = vision.PoseLandmarker.create_from_options(vision.PoseLandmarkerOptions(
            base_options=mpp.BaseOptions(model_asset_path=MODEL), min_pose_detection_confidence=0.3))
    r = _det.detect(mp.Image(image_format=mp.ImageFormat.SRGB, data=cv2.cvtColor(im, cv2.COLOR_BGR2RGB)))
    if not r.pose_landmarks:
        return None
    h, w = im.shape[:2]
    return [(l.x * w, l.y * h, l.visibility) for l in r.pose_landmarks[0]]


def joints(L, view, side=None):
    """{side: {joint: (x, y)}} plus 'nose'. In a side view the better-seen side stands for both."""
    if view == 'side':
        if side is None:
            vis = [sum(L[IDX[j][s]][2] for j in IDX) for s in (0, 1)]
            side = int(vis[1] > vis[0])
        J = {'M': {j: L[IDX[j][side]][:2] for j in IDX}}
    else:
        J = {s: {j: L[IDX[j][i]][:2] for j in IDX} for i, s in enumerate('LR')}
    J['nose'] = L[0][:2]
    return J, side


def ang(a, b):
    return math.atan2(b[1] - a[1], b[0] - a[0])


def step(a, length, th):
    return (a[0] + length * math.cos(th), a[1] + length * math.sin(th))


def mid(J, j):
    s = [k for k in J if k != 'nose']
    return (sum(J[k][j][0] for k in s) / len(s), sum(J[k][j][1] for k in s) / len(s))


def ik(s, w, lu, lf, near):
    dx, dy = w[0] - s[0], w[1] - s[1]
    d = max(min(math.hypot(dx, dy), lu + lf - 1e-3), abs(lu - lf) + 1e-3)
    a = (lu * lu - lf * lf + d * d) / (2 * d)
    h = math.sqrt(max(lu * lu - a * a, 0))
    mx, my = s[0] + a * dx / d, s[1] + a * dy / d
    c = [(mx + h * dy / d, my - h * dx / d), (mx - h * dy / d, my + h * dx / d)]
    return min(c, key=lambda p: math.dist(p, near))


def posed(A, B, k, cfg):
    """Joint positions at blend k: plate 1 bone lengths, angles from A (plate 1) toward B (far plate)."""
    dl = cfg.get('deltas')

    def th(a0, b0, a1, b1, bone):
        t0 = ang(a0, b0)
        if dl is not None:
            return t0 + k * math.radians(dl.get(bone, 0))
        d = (ang(a1, b1) - t0 + math.pi) % (2 * math.pi) - math.pi
        return t0 + (k * d if abs(d) > math.radians(9) else 0)
    sides = [s for s in A if s != 'nose']
    P = {s: {} for s in sides}
    hm0, sm0, hm1, sm1 = mid(A, 'hip'), mid(A, 'sh'), mid(B, 'hip'), mid(B, 'sh')
    if cfg.get('anchor', 'feet') == 'feet':
        for s in sides:
            a, b = A[s], B[s]
            P[s]['ank'] = a['ank']
            P[s]['kn'] = step(a['ank'], math.dist(a['ank'], a['kn']), th(a['ank'], a['kn'], b['ank'], b['kn'], 'shin'))
            P[s]['hip'] = step(P[s]['kn'], math.dist(a['kn'], a['hip']), th(a['kn'], a['hip'], b['kn'], b['hip'], 'thigh'))
        hm = (sum(P[s]['hip'][0] for s in sides) / len(sides), sum(P[s]['hip'][1] for s in sides) / len(sides))
    else:
        hm = hm0
        for s in sides:
            a, b = A[s], B[s]
            P[s]['hip'] = a['hip']
            P[s]['kn'] = step(a['hip'], math.dist(a['hip'], a['kn']), th(a['hip'], a['kn'], b['hip'], b['kn'], 'thigh'))
            P[s]['ank'] = step(P[s]['kn'], math.dist(a['kn'], a['ank']), th(a['kn'], a['ank'], b['kn'], b['ank'], 'shin'))
    sm = step(hm, math.dist(hm0, sm0), th(hm0, sm0, hm1, sm1, 'torso'))
    T = sim(hm0, sm0, hm, sm)
    for s in sides:
        a, b = A[s], B[s]
        P[s]['sh'] = tuple(T @ np.array([a['sh'][0], a['sh'][1], 1.0]))
        lu, lf = math.dist(a['sh'], a['el']), math.dist(a['el'], a['wr'])
        el = step(P[s]['sh'], lu, th(a['sh'], a['el'], b['sh'], b['el'], 'up'))
        if cfg.get('pin_hands'):
            P[s]['wr'] = a['wr']
            P[s]['el'] = ik(P[s]['sh'], a['wr'], lu, lf, el)
        else:
            P[s]['el'] = el
            P[s]['wr'] = step(el, lf, th(a['el'], a['wr'], b['el'], b['wr'], 'fore'))
    return P, T


def seg_dist(xx, yy, a, b):
    ax, ay, bx, by = a[0], a[1], b[0], b[1]
    vx, vy = bx - ax, by - ay
    t = np.clip(((xx - ax) * vx + (yy - ay) * vy) / max(vx * vx + vy * vy, 1e-6), 0, 1)
    return np.hypot(xx - (ax + t * vx), yy - (ay + t * vy))


def ext(a, b, f):
    return (b[0] + (b[0] - a[0]) * f, b[1] + (b[1] - a[1]) * f)


def build(ex):
    cfg = CFG.get(ex, {'view': 'side'})
    far = cfg.get('far', interp_count(ex))
    out = os.path.join(ROOT, ex)
    os.makedirs(out, exist_ok=True)
    P1, PF = (cv2.imread(os.path.join(interp.REPO, 'build', 'aligned-plates', ex, f'frame-{n}.jpg')) for n in (1, far))
    if 'A' in cfg:
        A = {'M': {j: v for j, v in cfg['A'].items() if j != 'nose'}, 'nose': cfg['A']['nose']}
        side = 0
    else:
        L1 = detect(P1)
        if L1 is None:
            raise SystemExit(f'{ex}: no pose found on plate 1')
        A, side = joints(L1, cfg['view'])
    if 'deltas' in cfg:
        B = A
    else:
        LF = detect(PF)
        if LF is None:
            raise SystemExit(f'{ex}: no pose found on the far plate')
        B, _ = joints(LF, cfg['view'], side)
    for s, v in cfg.get('fix', {}).items():      # hand-read joints where the detector is wrong: {'B.M.wr': (x, y)}
        pl, sd, j = s.split('.')
        (A if pl == 'A' else B)[sd][j] = v
    h, w = P1.shape[:2]
    yy, xx = np.mgrid[:h, :w].astype(np.float32)
    hm, sm = mid(A, 'hip'), mid(A, 'sh')
    lt = math.dist(hm, sm)
    sides = [s for s in A if s != 'nose']
    # parts: name -> (weight for the nearest-bone test, segments)
    parts = {'torso': (1.9, [(hm, sm), (sm, ext(sm, A['nose'], 0.7))])}
    for s in sides:
        a = A[s]
        parts[s + '.thigh'] = (1.35, [(a['hip'], a['kn'])])
        parts[s + '.shin'] = (1.0, [(a['kn'], a['ank']), (a['ank'], a['toe'])])
        parts[s + '.up'] = (1.0, [(a['sh'], a['el'])])
        parts[s + '.fore'] = (1.0, [(a['el'], a['wr'])])
        if not cfg.get('pin_hands'):   # the hand and what it holds go with the forearm
            parts[s + '.hand'] = (1.5, [(a['wr'], ext(a['el'], a['wr'], 0.7))])
    names = list(parts)
    D = np.stack([np.minimum.reduce([seg_dist(xx, yy, *sg) for sg in parts[n][1]]) / parts[n][0] for n in names])
    near = D.argmin(0)
    diff = np.abs(P1.astype(int) - np.array(PAPER)).max(2)
    fig = ((diff > 22) & (D.min(0) < 0.40 * lt)).astype(np.uint8) * 255
    raw = fig.copy()
    fig = cv2.morphologyEx(fig, cv2.MORPH_OPEN, np.ones((7, 7), np.uint8))   # drops band strings and the red line
    fig = cv2.morphologyEx(fig, cv2.MORPH_CLOSE, np.ones((9, 9), np.uint8))
    cs, _ = cv2.findContours(fig, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    cs = [c for c in cs if cv2.contourArea(c) > 400]
    fig[:] = 0
    cv2.drawContours(fig, cs, -1, 255, -1)
    mask = {n: ((near == i) & (fig > 0)).astype(np.uint8) * 255 for i, n in enumerate(names)}
    for s in sides:
        if s + '.hand' in mask:
            mask[s + '.fore'] |= mask.pop(s + '.hand')
        else:   # pinned hands: what lies past the hand (bar, towel) is not part of the figure
            e, wv = A[s]['el'], A[s]['wr']
            t = ((xx - e[0]) * (wv[0] - e[0]) + (yy - e[1]) * (wv[1] - e[1])) / max(math.dist(e, wv) ** 2, 1e-6)
            cut = (mask[s + '.fore'] > 0) & (t > 1.12)
            mask[s + '.fore'][cut] = 0
            fig[cut] = 0
    names = [n for n in names if n in mask]
    # the torso layer also covers what the arms hide, painted in
    arms = np.maximum.reduce([mask[n] for n in names if n.endswith(('.up', '.fore'))])
    core = ((seg_dist(xx, yy, hm, sm) < 0.24 * lt) & (arms > 0)).astype(np.uint8) * 255
    legs = {s: ((seg_dist(xx, yy, A[s]['hip'], A[s]['kn']) < 0.17 * lt) & (arms > 0) & (core == 0)).astype(np.uint8) * 255 for s in sides}
    hid = np.maximum.reduce([core] + list(legs.values()))
    torso_img = cv2.inpaint(P1, cv2.dilate(hid, np.ones((5, 5), np.uint8)), 7, cv2.INPAINT_TELEA) if hid.any() else P1
    mask['torso'] = cv2.bitwise_or(mask['torso'], core)
    for s in sides:
        mask[s + '.thigh'] = cv2.bitwise_or(mask[s + '.thigh'], legs[s])
    for n in names:
        mask[n] = cv2.dilate(mask[n], np.ones((5, 5), np.uint8)) & fig | mask[n]
    bg = P1.copy()
    # clear the whole figure from the background, thin strokes included, so no stray marks stay behind
    gone = cv2.dilate(fig, np.ones((9, 9), np.uint8)) | (cv2.dilate(raw, np.ones((5, 5), np.uint8)) & cv2.dilate(fig, np.ones((41, 41), np.uint8)))
    bg[gone > 0] = PAPER
    cv2.imwrite(os.path.join(out, 'start.jpg'), P1, [cv2.IMWRITE_JPEG_QUALITY, 95])

    dbg = P1.copy()
    for n in names:
        for a, b in parts[n][1]:
            cv2.line(dbg, tuple(map(int, a)), tuple(map(int, b)), (0, 160, 0), 3)
    dbf = PF.copy()
    for s in sides:
        for a, b in (('sh', 'el'), ('el', 'wr'), ('hip', 'kn'), ('kn', 'ank')):
            cv2.line(dbf, tuple(map(int, B[s][a])), tuple(map(int, B[s][b])), (200, 0, 0), 3)
    cells = [cv2.resize(dbg, (240, 360))]
    for f in FRAMES:
        k = (1 - math.cos(2 * math.pi * f / 96)) / 2
        P, T = posed(A, B, k, cfg)
        img = over(bg.copy(), *layer(torso_img, mask['torso'], T))
        for kind, j0, j1 in (('thigh', 'hip', 'kn'), ('shin', 'kn', 'ank'), ('up', 'sh', 'el'), ('fore', 'el', 'wr')):
            for s in sides:
                # legs hang from the far joint of the chain when the feet are the anchor
                a0, b0, a1, b1 = A[s][j0], A[s][j1], P[s][j0], P[s][j1]
                img = over(img, *layer(torso_img if kind == 'thigh' else P1, mask[f'{s}.{kind}'], sim(a0, b0, a1, b1)))
        cv2.imwrite(os.path.join(out, f'guide-{f}.jpg'), img, [cv2.IMWRITE_JPEG_QUALITY, 95])
        if f <= 48:
            cells.append(cv2.resize(img, (240, 360)))
    cells.append(cv2.resize(dbf, (240, 360)))
    cv2.imwrite(os.path.join(out, 'sheet.jpg'), np.hstack(cells))
    return os.path.join(out, 'sheet.jpg')


def interp_count(ex):
    d = os.path.join(interp.PLATES, ex)
    return len([f for f in os.listdir(d) if f.startswith('frame-') and f.endswith('.jpg')])


if __name__ == '__main__':
    for e in sys.argv[1:]:
        print(build(e))
