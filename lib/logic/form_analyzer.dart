import 'dart:math' as math;

import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../models/coach_card.dart';
import '../models/models.dart';
import 'pose_math.dart';

/// Watches the joints while a set is under way and notes where form slips.
///
/// Two kinds of checks:
/// * **per rep** — judged when the rep counter reports a rep: how deep it
///   went, whether it locked out, how fast it was, whether the knees caved
///   or the trunk tipped during it.
/// * **sustained** — a posture that stays wrong for most of a second: hips
///   sagging in a plank, shoulders creeping to the ears, the trunk rocking.
///
/// Only the checks a move's coach card lists are run, so a bent-over row is
/// never told off for leaning. What a single camera cannot see (a rounded
/// lower back, grip, foot pressure, breathing) is not guessed at.
class FormAnalyzer {
  FormAnalyzer({
    required Set<FormCheck> checks,
    this.spec,
    this.hold = false,
    this.kneeNeutral,
  }) : checks = Set.of(checks);

  final Set<FormCheck> checks;
  final RepSpec? spec;

  /// The member's own standing knee gap over ankle gap, from the body check.
  /// Knees that already sit close together are not judged as caving in.
  final double? kneeNeutral;

  /// A timed hold: there are no reps, only sustained checks.
  final bool hold;

  /// How many times each fault was seen in this exercise (all sets).
  final Map<FormCheck, int> counts = {};

  /// Reps judged so far, and how many of the latest were clean in a row.
  int reps = 0;
  int cleanStreak = 0;

  final List<FormCheck> _pending = [];

  // ---- thresholds (degrees, seconds, body-relative lengths)
  static const shallowBy = 12.0;
  static const lockoutBy = 8.0;
  static const fastRepSec = 1.2;
  static const fadeRatio = 0.75;
  static const asymDeg = 20.0;
  static const valgusRatio = 0.72;
  static const leanDeg = 55.0;
  static const swingDeg = 18.0;
  static const armDriftDeg = 35.0;
  static const sagBy = 0.07;
  static const pikeBy = 0.10;
  static const shrugRatio = 0.6;
  static const headDeg = 140.0;
  static const holdTorsoDeg = 12.0;
  static const holdLineBy = 0.06;
  static const _sustain = Duration(milliseconds: 700);
  static const _rearm = Duration(seconds: 4);
  static const _window = Duration(milliseconds: 2500);
  static const _settle = Duration(milliseconds: 1500);

  // ---- rep window
  double? _repMin, _repMax;
  DateTime? _repStart;
  int _repFrames = 0, _valgusFrames = 0, _leanFrames = 0, _asymFrames = 0;
  final List<double> _roms = [];
  int _fastStreak = 0;
  bool _fadeTold = false;

  // ---- sustained state
  final Map<FormCheck, DateTime> _since = {};
  final Map<FormCheck, DateTime> _firedAt = {};
  final List<(DateTime, double, double?)> _recent = [];
  DateTime? _setStart;
  double? _shrugBase;
  double? _holdTorso, _holdLine;

  /// Call when a set starts (also after a rest).
  void startSet(DateTime now) {
    _setStart = now;
    _repStart = now;
    _repMin = _repMax = null;
    _repFrames = _valgusFrames = _leanFrames = _asymFrames = 0;
    _roms.clear();
    _fastStreak = 0;
    _fadeTold = false;
    _since.clear();
    _recent.clear();
    _shrugBase = null;
    _holdTorso = _holdLine = null;
    _pending.clear();
    cleanStreak = 0;
  }

  /// Faults noticed since the last call, most recent last.
  List<FormCheck> take() {
    final out = List.of(_pending);
    _pending.clear();
    return out;
  }

  /// The faults seen most often, most frequent first.
  List<MapEntry<FormCheck, int>> get ranked =>
      counts.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

  Map<String, int> get countsByKey => {
    for (final e in counts.entries) e.key.key: e.value,
  };

  void _hit(FormCheck c) {
    counts[c] = (counts[c] ?? 0) + 1;
    _pending.add(c);
  }

  /// A posture check: [bad] must hold for [_sustain] to count, and the same
  /// fault is not counted again until it has been gone or [_rearm] passed.
  void _sustained(FormCheck c, bool bad, DateTime now) {
    if (!checks.contains(c)) return;
    if (!bad) {
      _since.remove(c);
      return;
    }
    final since = _since.putIfAbsent(c, () => now);
    if (now.difference(since) < _sustain) return;
    final last = _firedAt[c];
    if (last != null && now.difference(last) < _rearm) return;
    _firedAt[c] = now;
    _hit(c);
  }

  static PoseLandmark? _p(Pose pose, PoseLandmarkType t, [double min = 0.5]) {
    final l = pose.landmarks[t];
    return (l == null || l.likelihood < min) ? null : l;
  }

  static double _angle2(PoseLandmark a, PoseLandmark b, PoseLandmark c) {
    final v1x = a.x - b.x, v1y = a.y - b.y, v2x = c.x - b.x, v2y = c.y - b.y;
    final m1 = math.sqrt(v1x * v1x + v1y * v1y);
    final m2 = math.sqrt(v2x * v2x + v2y * v2y);
    if (m1 == 0 || m2 == 0) return 180;
    final cos = ((v1x * v2x + v1y * v2y) / (m1 * m2)).clamp(-1.0, 1.0);
    return math.acos(cos) * 180 / math.pi;
  }

  /// Feed every pose of a working set.
  void onFrame(Pose pose, DateTime now) {
    _setStart ??= now;
    _repStart ??= now;
    final settled = now.difference(_setStart!) >= _settle;

    final ls = _p(pose, PoseLandmarkType.leftShoulder);
    final rs = _p(pose, PoseLandmarkType.rightShoulder);
    final lh = _p(pose, PoseLandmarkType.leftHip);
    final rh = _p(pose, PoseLandmarkType.rightHip);

    // ---- tracked joint: range of this rep, left/right difference
    final s = spec;
    double? angle;
    if (s != null) {
      angle = jointAngle(pose, s.joint);
      if (angle != null) {
        _repMin = _repMin == null ? angle : math.min(_repMin!, angle);
        _repMax = _repMax == null ? angle : math.max(_repMax!, angle);
        _repFrames++;
      }
    }

    double? torsoLen, torsoSigned;
    var frontal = false;
    if (ls != null && rs != null && lh != null && rh != null) {
      final sx = (ls.x + rs.x) / 2, sy = (ls.y + rs.y) / 2;
      final hx = (lh.x + rh.x) / 2, hy = (lh.y + rh.y) / 2;
      torsoLen = math.sqrt(math.pow(sx - hx, 2) + math.pow(sy - hy, 2));
      if (torsoLen > 1) {
        // 0 = upright, + leaning toward +x
        torsoSigned = math.atan2(sx - hx, hy - sy) * 180 / math.pi;
        frontal = (ls.x - rs.x).abs() / torsoLen > 0.45;
      }
    }

    if (s != null && frontal && checks.contains(FormCheck.asymmetry)) {
      final t = jointTriples(s.joint);
      final l = [
        for (final x in [t[0].$1, t[0].$2, t[0].$3]) _p(pose, x, 0.6),
      ];
      final r = [
        for (final x in [t[1].$1, t[1].$2, t[1].$3]) _p(pose, x, 0.6),
      ];
      if (!l.contains(null) && !r.contains(null)) {
        final d =
            (angleDeg(l[0]!, l[1]!, l[2]!) - angleDeg(r[0]!, r[1]!, r[2]!))
                .abs();
        if (d >= asymDeg) _asymFrames++;
      }
    }

    // ---- knees caving in (front view, near the bottom)
    if (frontal && torsoLen != null && checks.contains(FormCheck.kneeValgus)) {
      final lk = _p(pose, PoseLandmarkType.leftKnee);
      final rk = _p(pose, PoseLandmarkType.rightKnee);
      final la = _p(pose, PoseLandmarkType.leftAnkle);
      final ra = _p(pose, PoseLandmarkType.rightAnkle);
      if (lk != null && rk != null && la != null && ra != null) {
        final ankles = (la.x - ra.x).abs();
        final bent = angle == null || s == null || angle < s.downAngle + 25;
        if (bent &&
            ankles > 0.15 * torsoLen &&
            (lk.x - rk.x).abs() / ankles <
                valgusRatio * (kneeNeutral ?? 1).clamp(0.7, 1.0)) {
          _valgusFrames++;
        }
      }
    }

    // ---- trunk: lean, swing, hold drift
    if (torsoSigned != null) {
      if (!frontal &&
          torsoSigned.abs() > leanDeg &&
          checks.contains(FormCheck.torsoLean)) {
        _leanFrames++;
      }
      double? arm;
      if (checks.contains(FormCheck.elbowDrift)) {
        final left = (ls?.likelihood ?? 0) >= (rs?.likelihood ?? 0);
        final sh = left ? ls : rs, hip = left ? lh : rh;
        final el = _p(
          pose,
          left ? PoseLandmarkType.leftElbow : PoseLandmarkType.rightElbow,
        );
        if (sh != null && hip != null && el != null) arm = _angle2(hip, sh, el);
      }
      _recent.add((now, torsoSigned, arm));
      while (_recent.isNotEmpty && now.difference(_recent.first.$1) > _window) {
        _recent.removeAt(0);
      }
      if (settled && _recent.length >= 6) {
        var tMin = 1e9, tMax = -1e9, aMin = 1e9, aMax = -1e9;
        for (final (_, t, a) in _recent) {
          tMin = math.min(tMin, t);
          tMax = math.max(tMax, t);
          if (a != null) {
            aMin = math.min(aMin, a);
            aMax = math.max(aMax, a);
          }
        }
        _sustained(FormCheck.torsoSwing, tMax - tMin > swingDeg, now);
        _sustained(FormCheck.elbowDrift, aMax - aMin > armDriftDeg, now);
      }
    }

    // ---- body line: hips against the shoulder–ankle line (plank, push-up)
    double? line;
    {
      final left =
          (ls?.likelihood ?? 0) + (lh?.likelihood ?? 0) >=
          (rs?.likelihood ?? 0) + (rh?.likelihood ?? 0);
      final sh = left ? ls : rs, hip = left ? lh : rh;
      final an = _p(
        pose,
        left ? PoseLandmarkType.leftAnkle : PoseLandmarkType.rightAnkle,
      );
      if (sh != null && hip != null && an != null) {
        final dx = an.x - sh.x, dy = an.y - sh.y;
        final len = math.sqrt(dx * dx + dy * dy);
        if (len > 1 && dx.abs() > dy.abs()) {
          final t = (hip.x - sh.x) / dx;
          // image y grows downward: + = hips below the line
          line = (hip.y - (sh.y + dy * t)) / len;
          _sustained(FormCheck.hipSag, line > sagBy, now);
          _sustained(FormCheck.hipPike, line < -pikeBy, now);
        }
      }
    }

    // ---- shoulders toward the ears (upright positions)
    if (checks.contains(FormCheck.shrug) &&
        torsoLen != null &&
        torsoSigned != null &&
        torsoSigned.abs() < 30) {
      final le = _p(pose, PoseLandmarkType.leftEar),
          re = _p(pose, PoseLandmarkType.rightEar);
      final gaps = [
        if (le != null && ls != null) (ls.y - le.y) / torsoLen,
        if (re != null && rs != null) (rs.y - re.y) / torsoLen,
      ];
      if (gaps.isNotEmpty) {
        final gap = gaps.reduce((a, b) => a + b) / gaps.length;
        if (!settled) {
          _shrugBase = _shrugBase == null ? gap : math.max(_shrugBase!, gap);
        } else if (_shrugBase != null && _shrugBase! > 0.05) {
          _sustained(FormCheck.shrug, gap < _shrugBase! * shrugRatio, now);
        }
      }
    }

    // ---- head hanging forward of the trunk line
    if (checks.contains(FormCheck.headDrop)) {
      final left = (ls?.likelihood ?? 0) >= (rs?.likelihood ?? 0);
      final sh = left ? ls : rs, hip = left ? lh : rh;
      final ear = _p(
        pose,
        left ? PoseLandmarkType.leftEar : PoseLandmarkType.rightEar,
      );
      if (sh != null && hip != null && ear != null && !frontal) {
        _sustained(FormCheck.headDrop, _angle2(ear, sh, hip) < headDeg, now);
      }
    }

    // ---- a hold that drifts from where it settled
    if (hold && checks.contains(FormCheck.holdDrift) && torsoSigned != null) {
      if (!settled) {
        _holdTorso = torsoSigned;
        _holdLine = line;
      } else if (_holdTorso != null) {
        final moved =
            (torsoSigned - _holdTorso!).abs() > holdTorsoDeg ||
            (line != null &&
                _holdLine != null &&
                (line - _holdLine!).abs() > holdLineBy);
        _sustained(FormCheck.holdDrift, moved, now);
      }
    }
  }

  /// Call when the rep counter has just counted a rep.
  void onRep(DateTime now) {
    reps++;
    final before = _pending.length;
    final s = spec;
    void rep(FormCheck c, bool bad) {
      if (bad && checks.contains(c)) _hit(c);
    }

    if (s != null && _repMin != null && _repMax != null && _repFrames >= 4) {
      rep(FormCheck.depth, _repMin! > s.downAngle + shallowBy);
      rep(FormCheck.lockout, _repMax! < s.upAngle - lockoutBy);
      _roms.add(_repMax! - _repMin!);
      if (!_fadeTold && _roms.length >= 5) {
        final first = (_roms[0] + _roms[1]) / 2;
        final last = (_roms[_roms.length - 1] + _roms[_roms.length - 2]) / 2;
        if (first > 20 && last < first * fadeRatio) {
          _fadeTold = true;
          rep(FormCheck.rangeFade, true);
        }
      }
    }
    final start = _repStart;
    if (start != null) {
      final sec = now.difference(start).inMilliseconds / 1000.0;
      _fastStreak = sec < fastRepSec ? _fastStreak + 1 : 0;
      rep(FormCheck.tempoFast, _fastStreak >= 2 && _fastStreak.isEven);
    }
    rep(FormCheck.kneeValgus, _valgusFrames >= 3);
    rep(FormCheck.torsoLean, _leanFrames >= 3);
    rep(
      FormCheck.asymmetry,
      _asymFrames >= math.max(4, (_repFrames * 0.3).round()),
    );

    cleanStreak = _pending.length == before ? cleanStreak + 1 : 0;
    _repStart = now;
    _repMin = _repMax = null;
    _repFrames = _valgusFrames = _leanFrames = _asymFrames = 0;
  }
}
