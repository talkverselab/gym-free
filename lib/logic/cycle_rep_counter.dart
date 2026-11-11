import 'dart:math' as math;

/// Rep counter that needs no per-exercise rule — experimental (2026-11-11).
///
/// Dart port of `tools/research/cycle_count.py`. A rep is one out-and-back
/// trip of the body: whatever moves most, moves periodically. It is meant for
/// the exercises that have no `RepSpec`. **Not wired into the session screen
/// yet** — accuracy on real recordings has not been measured.
///
/// Feed every pose of one set with [add]; [reps] is the count so far. The
/// whole set is recounted a few times a second (a set is a couple of thousand
/// frames at most), and the count never goes down.
class CycleRepCounter {
  /// nose, shoulders, elbows, wrists, hips, knees, ankles (BlazePose indices).
  static const joints = [0, 11, 12, 13, 14, 15, 16, 23, 24, 25, 26, 27, 28];
  static const _lSh = 11, _rSh = 12, _lHip = 23, _rHip = 24;

  /// Below this likelihood (0–1) a joint is "not seen"; its last value is held.
  static const minLikelihood = 0.4;
  static const smoothS = 0.35; // low-pass window
  static const thrFrac = 0.30; // swing must pass this fraction of the half-range
  static const minPeriodS = 0.7; // two reps cannot be closer than this
  static const minRange = 0.10; // torso lengths; less is standing around
  static const minShare = 0.35; // main direction's share of all movement
  static const recountEveryS = 0.3;
  static const noiseFactor = 8.0; // swing ≥ this × the jitter's standard deviation

  /// Nothing is counted before the set has run this long. With only a second
  /// or two of frames, plain jitter looks like one strong direction (few
  /// samples, many joints) and would be counted as reps.
  static const minWindowS = 3.0;

  /// Keep at most this many seconds of the set (a 15-rep set is ~1 minute).
  static const maxWindowS = 180.0;

  int reps = 0;

  final List<double> _t = [];
  final List<List<double>> _pts = []; // per frame: x,y for [joints] + hip x,y (raw units)
  final List<double> _torso = [];
  final Map<int, List<double>> _last = {};
  double _lastCount = -1e9;

  /// [x], [y]: 33 joint positions in any one unit (pixels are fine);
  /// [likelihood]: 33 values 0–1. [t] in seconds, increasing.
  /// Returns true when the count just went up.
  bool add(double t, List<double> x, List<double> y, List<double> likelihood) {
    for (final i in const [0, 11, 12, 13, 14, 15, 16, 23, 24, 25, 26, 27, 28]) {
      if (likelihood[i] >= minLikelihood) _last[i] = [x[i], y[i]];
    }
    final ls = _last[_lSh], rs = _last[_rSh], lh = _last[_lHip], rh = _last[_rHip];
    if (ls == null || rs == null || lh == null || rh == null) return false;
    final hx = (lh[0] + rh[0]) / 2, hy = (lh[1] + rh[1]) / 2;
    final sx = (ls[0] + rs[0]) / 2, sy = (ls[1] + rs[1]) / 2;
    _torso.add(math.sqrt((sx - hx) * (sx - hx) + (sy - hy) * (sy - hy)));
    final row = <double>[];
    for (final i in joints) {
      final p = _last[i];
      row
        ..add((p?[0] ?? hx) - hx)
        ..add((p?[1] ?? hy) - hy);
    }
    row
      ..add(hx)
      ..add(hy);
    _t.add(t);
    _pts.add(row);
    while (_t.isNotEmpty && t - _t.first > maxWindowS) {
      _t.removeAt(0);
      _pts.removeAt(0);
      _torso.removeAt(0);
    }
    if (t - _lastCount < recountEveryS) return false;
    _lastCount = t;
    final n = _countNow();
    if (n > reps) {
      reps = n;
      return true;
    }
    return false;
  }

  /// Start a new set.
  void reset() {
    reps = 0;
    _t.clear();
    _pts.clear();
    _torso.clear();
    _last.clear();
    _lastCount = -1e9;
  }

  int _countNow() {
    final n = _t.length;
    if (n < 8 || _t.last - _t.first < minWindowS) return 0;
    final sorted = [..._torso]..sort();
    var scale = sorted[n ~/ 2];
    if (scale <= 0) scale = 1e-3;
    final dim = _pts.first.length;

    // smooth (centred moving average, time based) and scale
    final rows = List.generate(n, (_) => List<double>.filled(dim, 0));
    final acc = List<double>.filled(dim, 0);
    var lo = 0, hi = 0;
    for (var k = 0; k < n; k++) {
      final t = _t[k];
      while (hi < n && _t[hi] <= t + smoothS / 2) {
        for (var d = 0; d < dim; d++) {
          acc[d] += _pts[hi][d];
        }
        hi++;
      }
      while (_t[lo] < t - smoothS / 2) {
        for (var d = 0; d < dim; d++) {
          acc[d] -= _pts[lo][d];
        }
        lo++;
      }
      final m = (hi - lo) * scale;
      for (var d = 0; d < dim; d++) {
        rows[k][d] = acc[d] / m;
      }
    }

    // remove the mean, project on the direction of largest variance
    final mean = List<double>.filled(dim, 0);
    for (final r in rows) {
      for (var d = 0; d < dim; d++) {
        mean[d] += r[d] / n;
      }
    }
    var total = 0.0;
    for (final r in rows) {
      for (var d = 0; d < dim; d++) {
        r[d] -= mean[d];
        total += r[d] * r[d];
      }
    }
    if (total <= 0) return 0;
    var v = List<double>.filled(dim, 1 / math.sqrt(dim));
    final proj = List<double>.filled(n, 0);
    void project() {
      for (var k = 0; k < n; k++) {
        var s = 0.0;
        for (var d = 0; d < dim; d++) {
          s += rows[k][d] * v[d];
        }
        proj[k] = s;
      }
    }

    for (var it = 0; it < 40; it++) {
      project();
      final nv = List<double>.filled(dim, 0);
      for (var k = 0; k < n; k++) {
        for (var d = 0; d < dim; d++) {
          nv[d] += rows[k][d] * proj[k];
        }
      }
      var norm = 0.0;
      for (final a in nv) {
        norm += a * a;
      }
      norm = math.sqrt(norm);
      if (norm == 0) return 0;
      v = [for (final a in nv) a / norm];
    }
    project();
    var along = 0.0;
    for (final s in proj) {
      along += s * s;
    }
    final srt = [...proj]..sort();
    final low = srt[(n * 0.05).floor()], high = srt[(n * 0.95).floor()];
    if (high - low < minRange || along / total < minShare) return 0;

    // jitter guard (not in the research script, which sees whole sets): the
    // swing must stand well clear of the frame-to-frame noise in this direction
    var res = 0.0;
    for (var k = 0; k < n; k++) {
      var r = 0.0;
      for (var d = 0; d < dim; d++) {
        r += (_pts[k][d] / scale - mean[d] - rows[k][d]) * v[d];
      }
      res += r * r;
    }
    if (high - low < noiseFactor * math.sqrt(res / n)) return 0;

    // swings with hysteresis: leave the starting side and come back = one rep
    final mid = (high + low) / 2, thr = (high - low) / 2 * thrFrac;
    var count = 0, state = 0, first = 0;
    var lastT = -1e9;
    for (var k = 0; k < n; k++) {
      final x = proj[k];
      final side = x > mid + thr ? 1 : (x < mid - thr ? -1 : 0);
      if (side == 0 || side == state) continue;
      if (state == 0) {
        first = side;
      } else if (side == first && _t[k] - lastT >= minPeriodS) {
        count++;
        lastT = _t[k];
      }
      state = side;
    }
    return count;
  }
}
