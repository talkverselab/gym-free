"""Bake one full-repetition Grok clip (starts and ends on plate 1) into anim.webp."""
import sys, os, cv2, numpy as np
sys.path.insert(0,os.path.dirname(os.path.dirname(os.path.abspath(__file__)))); import interpolate as interp, ai_animate as a
ex, mp4 = sys.argv[1], sys.argv[2]
n = int(sys.argv[3]) if len(sys.argv) > 3 else 48
ms = int(sys.argv[4]) if len(sys.argv) > 4 else 125
plate = interp.load(ex, 1, a.WIDTH); h = plate.shape[0]
cap = cv2.VideoCapture(mp4); fr = []
while True:
    ok, f = cap.read()
    if not ok: break
    fr.append(f)
idx = np.linspace(0, len(fr) - 1, n + 1)[1:-1]          # drop first/last: plate 1 stands in
mids = [a.fit(fr[int(round(k))], a.WIDTH, h, ex) for k in idx]
last = a.fit(fr[-1], a.WIDTH, h, ex)
d = float(np.mean(np.abs(last.astype(np.int16) - plate.astype(np.int16))))
print(f'{len(fr)} clip frames -> {len(mids)+1} anim frames, loop gap (mean abs diff last vs plate1) = {d:.1f}')
keys = int(sys.argv[5]) if len(sys.argv) > 5 else interp.read_raster_frames()[ex]
plates = [interp.load(ex, i + 1, a.WIDTH) for i in range(keys)]
small = lambda im: cv2.resize(cv2.cvtColor(im, cv2.COLOR_BGR2GRAY), (90, round(90 * h / a.WIDTH))).astype(np.int16)
ps = [small(p) for p in plates]
def nearest(im):
    s = small(im); return min(range(keys), key=lambda j: float(np.mean(np.abs(s - ps[j])))) + 1
badges = [1] + [nearest(m) for m in mids]
print('badges', ''.join(map(str, badges)))
seq = [(interp.stamp(plate, 1), True)] + [(interp.stamp(m, b), False) for m, b in zip(mids, badges[1:])]
interp.KEY_MS, interp.TWEEN_MS = ms, ms
out = os.path.join('build/ai-anim', ex, 'anim.grok.webp')
size = interp.encode(seq, out, a.QUALITY, a.METHOD)
print(out, size // 1024, 'KB')
