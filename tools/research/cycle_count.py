#!/usr/bin/env python3
"""Exercise-agnostic rep counting from joint recordings — research tool (2026-11-10).

Question: can reps be counted without a per-exercise joint-angle rule (`RepSpec`),
so the ~100 exercises that have none stop needing a manual "set done" tap?

Idea (the pocket-mode counter's idea, applied to joints instead of the accelerometer):
a rep is one out-and-back trip of the body. Whatever moves most, moves periodically.
  1. per frame: 13 big joints, centred on the hips, scaled by torso length  (x, y)
     + where the hips are in the frame (squats move the whole body, not the limbs)
  2. inside a set: smooth, remove the mean, take the direction of largest variance
     (first principal component, power iteration) -> one 1-D signal
     (if that direction carries little of the movement, it is jitter: count nothing)
  3. count swings with hysteresis: past +thr then past -thr = one rep,
     thr = a fraction of the set's own swing size; reps at least `MIN_PERIOD` apart
Sets are split on time gaps (the recorder drops rest frames).

Pure Python on purpose: no numpy on the build Mac, and it ports to Dart line by line.

  cycle_count.py <file.gfpose ...>                 count each file
  cycle_count.py --sessions sessions.json <dir>    compare with the reps the app saved
  cycle_count.py --selftest                        synthetic movers (sanity only)
"""
import gzip, json, math, os, random, sys

JOINTS = [0, 11, 12, 13, 14, 15, 16, 23, 24, 25, 26, 27, 28]  # nose, shoulders … ankles
L_SH, R_SH, L_HIP, R_HIP = 11, 12, 23, 24
MIN_LIKE = 40          # below this a joint is "not seen"; hold its last value
SET_GAP_S = 4.0        # a hole this long in the timestamps is a rest between sets
SMOOTH_S = 0.35        # low-pass window
THR_FRAC = 0.30        # swing must pass this fraction of the set's half-range
MIN_PERIOD_S = 0.7     # two reps cannot be closer than this
MIN_RANGE = 0.10       # in torso lengths: less movement than this is standing around
MIN_SHARE = 0.35       # the main direction must carry this share of all movement —
                       # jitter spreads evenly over the joints, a rep does not


def load(path):
    with gzip.open(path, 'rt', encoding='utf-8') as f:
        j = json.load(f)
    stride = 4 if j.get('v', 1) >= 2 else 3
    return j, stride


def features(j, stride):
    """-> list of (t_seconds, [floats]) ; hip-centred, torso-scaled joints + hip position."""
    w, h = j.get('w', 1), j.get('h', 1)
    aspect = h / w if w else 1.0
    rows, last, torsos = [], {}, []
    for fr in j['frames']:
        pts = {}
        for i in set(JOINTS) | {L_SH, R_SH, L_HIP, R_HIP}:
            b = 1 + i * stride
            like = fr[b + stride - 1]
            if like >= MIN_LIKE:
                last[i] = (fr[b] / 4095.0, fr[b + 1] / 4095.0 * aspect)
            if i in last:
                pts[i] = last[i]
        if not all(k in pts for k in (L_SH, R_SH, L_HIP, R_HIP)):
            continue
        hip = ((pts[L_HIP][0] + pts[R_HIP][0]) / 2, (pts[L_HIP][1] + pts[R_HIP][1]) / 2)
        sh = ((pts[L_SH][0] + pts[R_SH][0]) / 2, (pts[L_SH][1] + pts[R_SH][1]) / 2)
        torsos.append(math.hypot(sh[0] - hip[0], sh[1] - hip[1]))
        rows.append((fr[0] / 1000.0, pts, hip))
    if not rows:
        return []
    torso = sorted(torsos)[len(torsos) // 2] or 1e-3   # one scale for the file: median
    out = []
    for t, pts, hip in rows:
        v = []
        for i in JOINTS:
            p = pts.get(i, hip)
            v += [(p[0] - hip[0]) / torso, (p[1] - hip[1]) / torso]
        v += [hip[0] / torso, hip[1] / torso]
        out.append((t, v))
    return out


def split_sets(rows):
    sets, cur = [], []
    for r in rows:
        if cur and r[0] - cur[-1][0] > SET_GAP_S:
            sets.append(cur); cur = []
        cur.append(r)
    if cur:
        sets.append(cur)
    return sets


def smooth(rows):
    """centred moving average over SMOOTH_S (time-based, so 15 and 30 fps behave alike)."""
    out, lo, hi, n = [], 0, 0, len(rows)
    dim = len(rows[0][1])
    acc = [0.0] * dim
    for k in range(n):
        t = rows[k][0]
        while hi < n and rows[hi][0] <= t + SMOOTH_S / 2:
            for d in range(dim): acc[d] += rows[hi][1][d]
            hi += 1
        while rows[lo][0] < t - SMOOTH_S / 2:
            for d in range(dim): acc[d] -= rows[lo][1][d]
            lo += 1
        out.append((t, [a / (hi - lo) for a in acc]))
    return out


def principal(rows):
    """1-D signal along the direction of largest variance."""
    n, dim = len(rows), len(rows[0][1])
    mean = [sum(r[1][d] for r in rows) / n for d in range(dim)]
    X = [[r[1][d] - mean[d] for d in range(dim)] for r in rows]
    v = [1.0 / math.sqrt(dim)] * dim
    for _ in range(40):                       # power iteration on X^T X
        proj = [sum(x[d] * v[d] for d in range(dim)) for x in X]
        nv = [sum(X[k][d] * proj[k] for k in range(n)) for d in range(dim)]
        norm = math.sqrt(sum(a * a for a in nv)) or 1.0
        v = [a / norm for a in nv]
    s = [sum(x[d] * v[d] for d in range(dim)) for x in X]
    total = sum(a * a for x in X for a in x) or 1.0
    return s, sum(a * a for a in s) / total


def count_set(rows):
    if len(rows) < 8 or rows[-1][0] - rows[0][0] < 2 * MIN_PERIOD_S:
        return 0
    rows = smooth(rows)
    s, share = principal(rows)
    srt = sorted(s)
    lo, hi = srt[int(len(s) * 0.05)], srt[int(len(s) * 0.95)]
    if hi - lo < MIN_RANGE or share < MIN_SHARE:
        return 0
    mid, thr = (hi + lo) / 2, (hi - lo) / 2 * THR_FRAC
    reps, state, last_t, first = 0, 0, -1e9, 0
    for (t, _), x in zip(rows, s):
        side = 1 if x > mid + thr else -1 if x < mid - thr else 0
        if side == 0 or side == state:
            continue
        if state == 0:
            first = side                     # the side the set starts on = the rest pose
        elif side == first and t - last_t >= MIN_PERIOD_S:
            reps += 1; last_t = t            # back where we started: one full trip
        state = side
    return reps


def count_file(path):
    j, stride = load(path)
    sets = split_sets(features(j, stride))
    return j.get('exercise', '?'), [count_set(s) for s in sets]


# ----------------------------------------------------------------- self test

def synth(reps, period, fps=15, noise=0.004, kind='squat', pause=0.0, seed=1):
    """A stick person doing `reps` reps; returns a recording dict (v2)."""
    rnd = random.Random(seed)
    base = {0: (.5, .15), 11: (.44, .28), 12: (.56, .28), 13: (.40, .40), 14: (.60, .40),
            15: (.40, .52), 16: (.60, .52), 23: (.46, .52), 24: (.54, .52),
            25: (.46, .70), 26: (.54, .70), 27: (.46, .88), 28: (.54, .88)}
    frames, t = [], 0.0
    total = 1.5 + reps * (period + pause) + 1.5
    while t < total:
        u = t - 1.5
        k = u / (period + pause)
        ph = 0.0
        if 0 <= k < reps:
            f = (u % (period + pause)) / period
            ph = (1 - math.cos(2 * math.pi * min(f, 1.0))) / 2      # 0 → 1 → 0
        row = [int(t * 1000)]
        for i in range(33):
            x, y = base.get(i, (.5, .5))
            if kind == 'squat' and i not in (27, 28):               # everything above the ankles drops
                y += ph * (0.18 if i not in (25, 26) else 0.05)
            if kind == 'curl' and i in (15, 16):                    # only the wrists move
                y -= ph * 0.22
            if kind == 'idle':
                pass
            x += rnd.gauss(0, noise); y += rnd.gauss(0, noise)
            row += [round(min(max(x, 0), 1) * 4095), round(min(max(y, 0), 1) * 4095), 2048,
                    95 if i in base else 10]
        frames.append(row)
        t += 1.0 / fps
    return {'v': 2, 'exercise': kind, 'w': 720, 'h': 1280, 'fps': fps, 'frames': frames}


def selftest():
    cases = [('squat', 10, 2.5, 15, 0.004, 0.0), ('squat', 12, 1.2, 30, 0.004, 0.0),
             ('squat', 8, 4.0, 15, 0.008, 1.0), ('curl', 15, 2.0, 15, 0.004, 0.3),
             ('curl', 10, 3.0, 15, 0.012, 0.0), ('idle', 0, 2.0, 15, 0.006, 0.0)]
    bad = 0
    for kind, reps, period, fps, noise, pause in cases:
        j = synth(reps, period, fps, noise, kind, pause)
        got = sum(count_set(s) for s in split_sets(features(j, 4)))
        ok = got == reps
        bad += not ok
        print(f"{'ok ' if ok else 'BAD'} {kind:6} truth {reps:3} counted {got:3}  period {period}s fps {fps} noise {noise} pause {pause}")
    return bad


def main(argv):
    if '--selftest' in argv:
        sys.exit(1 if selftest() else 0)
    truth = {}
    if '--sessions' in argv:
        k = argv.index('--sessions')
        for s in json.load(open(argv[k + 1])):
            for e in s.get('exercises', []):
                if e.get('poseFile'):
                    truth[e['poseFile']] = [x['reps'] for x in e['sets']]
        argv = argv[:k] + argv[k + 2:]
    paths = []
    for a in argv:
        paths += sorted(os.path.join(a, f) for f in os.listdir(a) if f.endswith('.gfpose')) if os.path.isdir(a) else [a]
    exact = close = n = 0
    for p in paths:
        ex, sets = count_file(p)
        t = truth.get(os.path.basename(p))
        line = f"{ex:24} counted {sum(sets):4} {sets}"
        if t is not None:
            d = sum(sets) - sum(t)
            n += 1; exact += d == 0; close += abs(d) <= max(1, round(sum(t) * 0.1))
            line += f"   app {sum(t):4} {t}   diff {d:+d}"
        print(line)
    if n:
        print(f"\n{n} files with a saved count: exact {exact} ({exact * 100 // n}%), within ±10% {close} ({close * 100 // n}%)")


if __name__ == '__main__':
    main(sys.argv[1:])
