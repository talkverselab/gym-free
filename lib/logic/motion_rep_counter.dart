import 'dart:math' as math;

/// What a phone in a trouser pocket can feel of an exercise.
enum MotionFit {
  /// Hips or torso travel up and down: squats, push-ups, pull-ups, deadlifts.
  body,

  /// The body stays put and the thigh with the pocket swings or slides:
  /// leg extension, leg curl, leg raise, leg press, hip abduction.
  limb,

  /// Only the arms move (presses, curls, pulldowns): nothing reaches the
  /// pocket, so nothing can be counted from it.
  still,
}

/// Rep counter for a phone in a pocket, driven by the motion sensors.
///
/// Three signals are watched, each through the same cycle detector:
///
/// * **vertical** — acceleration along gravity. A rep of almost any
///   strength movement moves the pocket up and down once, which reads as a
///   dip below zero as the body drops and a rise above zero as it pushes
///   up. Gravity is tracked with a slow low-pass so "vertical" stays right
///   however the phone sits.
/// * **sideways** — acceleration across gravity, along whichever horizontal
///   direction is moving most (a leg press sled, a hip abduction).
/// * **turn** — rotation rate from the gyroscope, around whichever axis is
///   turning most (the thigh in a leg extension or a leg raise).
///
/// Sideways and turn are only listened to for [MotionFit.limb] exercises:
/// for everything else the vertical signal alone is the least fooled by a
/// phone shifting in the pocket. When several are on, the strongest signal
/// is the one that counts, so one rep is never counted twice.
///
/// A cycle counts once the signal has swung past a threshold in one
/// direction and then the other. The threshold adapts to the person, and
/// reps are at least ~0.9 s apart.
class MotionRepCounter {
  MotionRepCounter({this.fit = MotionFit.body});

  /// Which signals to listen to. Change it between sets, then [reset].
  MotionFit fit;

  int reps = 0;

  /// Vertical acceleration after filtering, for a debug readout.
  double get vertical => _v.filtered;

  /// The signal reps are being counted from right now: 'vertical',
  /// 'sideways' or 'turn'.
  String get channel => const ['vertical', 'sideways', 'turn'][_active];

  // gravity estimate (m/s^2 vector)
  double _gx = 0, _gy = 0, _gz = 9.81;
  bool _gravityReady = false;

  /// Below this (m/s^2) nothing counts, however the threshold adapts.
  static const minThreshold = 0.7;

  /// Same floor for the gyroscope, in rad/s (about 34 degrees per second).
  static const minTurn = 0.6;

  /// Fraction of the recent swing amplitude a new swing must reach.
  static const relativeThreshold = 0.4;

  static const refractory = Duration(milliseconds: 900);

  /// A single swing longer than this is a change of posture, not a rep.
  static const maxSwing = Duration(seconds: 6);

  // vertical: only the down-then-up swing counts, as it always has
  final _Cycle _v = _Cycle(minThreshold, 2.0, firstSign: -1);
  final _Cycle _h = _Cycle(minThreshold, 2.0);
  final _Cycle _r = _Cycle(minTurn, 1.5);
  final _Axis _hAxis = _Axis();
  final _Axis _rAxis = _Axis();

  // how loud each signal has been lately, in units of its own floor
  final List<double> _energy = [0, 0, 0];
  int _active = 0;
  DateTime? _lastCountAt;

  double get threshold => _v.threshold;

  /// Feed one raw accelerometer sample (includes gravity, m/s^2).
  /// Returns true when a rep was just counted.
  bool add(double x, double y, double z, {DateTime? at}) {
    final now = at ?? DateTime.now();

    // slow low-pass -> gravity; the first samples seed it directly
    if (!_gravityReady) {
      _gx = x;
      _gy = y;
      _gz = z;
      _gravityReady = true;
      return false;
    }
    // ~2 s time constant at 50 Hz: slow enough that a slow rep does not
    // get absorbed into the gravity estimate
    const g = 0.01;
    _gx += (x - _gx) * g;
    _gy += (y - _gy) * g;
    _gz += (z - _gz) * g;
    final gmag = math.sqrt(_gx * _gx + _gy * _gy + _gz * _gz);
    if (gmag < 1) return false;
    final ux = _gx / gmag, uy = _gy / gmag, uz = _gz / gmag;

    // vertical push = projection onto gravity, minus gravity itself
    final v = x * ux + y * uy + z * uz - gmag;
    var hit = _feed(0, _v, v, now);

    if (fit == MotionFit.limb) {
      // what is left once gravity and the vertical push are taken out
      final hx = x - _gx - v * ux, hy = y - _gy - v * uy, hz = z - _gz - v * uz;
      hit = _feed(1, _h, _hAxis.project(hx, hy, hz), now) || hit;
    }
    return hit;
  }

  /// Feed one gyroscope sample (rad/s). Ignored unless [fit] is
  /// [MotionFit.limb]. Returns true when a rep was just counted.
  bool addGyro(double x, double y, double z, {DateTime? at}) {
    if (fit != MotionFit.limb) return false;
    return _feed(2, _r, _rAxis.project(x, y, z), at ?? DateTime.now());
  }

  bool _feed(int ch, _Cycle c, double value, DateTime now) {
    final fired = c.add(value, now);
    _energy[ch] += (c.filtered.abs() / c.floor - _energy[ch]) * 0.01;
    // the loudest signal counts; it has to be clearly louder to take over,
    // so two signals of similar size do not keep swapping mid-set
    if (ch != _active && _energy[ch] > _energy[_active] * 1.25) _active = ch;
    if (!fired || ch != _active) return false;
    if (_lastCountAt != null && now.difference(_lastCountAt!) < refractory) {
      return false;
    }
    _lastCountAt = now;
    reps++;
    return true;
  }

  void reset() {
    reps = 0;
    _lastCountAt = null;
    _v.reset();
    _h.reset();
    _r.reset();
    _hAxis.reset();
    _rAxis.reset();
    _energy.fillRange(0, 3, 0);
    _active = 0;
  }
}

enum _Phase { idle, went, settling }

/// One signal's swing detector: past the threshold one way, then the other.
class _Cycle {
  _Cycle(this.floor, this._startPeak, {this.firstSign = 0})
      : _peak = _startPeak,
        _sign = firstSign;

  /// Below this nothing counts, however the threshold adapts.
  final double floor;
  final double _startPeak;

  /// -1 or 1 fixes which way a rep starts; 0 learns it from the first swing
  /// after a quiet spell (the sign of a sideways or turning signal depends on
  /// how the phone happens to sit).
  final int firstSign;

  double filtered = 0;
  double _peak; // recent swing size, for the adaptive threshold
  int _sign;
  _Phase _phase = _Phase.idle;
  DateTime? _swingStartedAt;
  DateTime? _quietSince;

  double get threshold =>
      math.max(floor, _peak * MotionRepCounter.relativeThreshold);

  bool add(double v, DateTime now) {
    filtered += (v - filtered) * 0.35;
    final t = threshold;

    if (firstSign == 0) {
      // forget the learnt direction once the signal has been still a while
      if (filtered.abs() < t * 0.5) {
        _quietSince ??= now;
        if (_phase != _Phase.went &&
            now.difference(_quietSince!) > const Duration(seconds: 3)) {
          _sign = 0;
        }
      } else {
        _quietSince = null;
      }
    }

    // One rep reads: swing one way, then the other, then settle. Counting
    // every direction change would give two per rep, so only the swing
    // that starts a rep opens a count, and the signal has to come back
    // near zero before a new one can start.
    switch (_phase) {
      case _Phase.idle:
        if (filtered.abs() < t) return false;
        if (_sign == 0) _sign = filtered > 0 ? 1 : -1;
        if (filtered * _sign >= t) {
          _phase = _Phase.went;
          _swingStartedAt = now;
          _peak = _peak * 0.8 + filtered.abs() * 0.2;
        }
      case _Phase.went:
        if (_swingStartedAt != null &&
            now.difference(_swingStartedAt!) > MotionRepCounter.maxSwing) {
          _phase = _Phase.idle; // posture change, not a rep
          return false;
        }
        if (filtered * _sign > -t) return false;
        _peak = _peak * 0.8 + filtered.abs() * 0.2;
        _phase = _Phase.settling;
        return true;
      case _Phase.settling:
        if (filtered.abs() < t * 0.5) _phase = _Phase.idle;
    }
    return false;
  }

  void reset() {
    filtered = 0;
    _peak = _startPeak;
    _sign = firstSign;
    _phase = _Phase.idle;
    _swingStartedAt = null;
    _quietSince = null;
  }
}

/// Follows the direction a 3-D signal moves along most (the main axis of
/// its recent samples) and returns each sample's size along it.
class _Axis {
  double _xx = 0, _xy = 0, _xz = 0, _yy = 0, _yz = 0, _zz = 0;
  double _ax = 0, _ay = 0, _az = 0;
  bool _has = false;

  double project(double x, double y, double z) {
    // running spread of the samples, a few seconds long
    const k = 0.02;
    _xx += (x * x - _xx) * k;
    _xy += (x * y - _xy) * k;
    _xz += (x * z - _xz) * k;
    _yy += (y * y - _yy) * k;
    _yz += (y * z - _yz) * k;
    _zz += (z * z - _zz) * k;
    if (!_has) {
      final n = math.sqrt(x * x + y * y + z * z);
      if (n < 1e-6) return 0;
      _ax = x / n;
      _ay = y / n;
      _az = z / n;
      _has = true;
    }
    // one step toward the main axis; it never flips, so the sign of the
    // projection stays the same from sample to sample
    final nx = _xx * _ax + _xy * _ay + _xz * _az;
    final ny = _xy * _ax + _yy * _ay + _yz * _az;
    final nz = _xz * _ax + _yz * _ay + _zz * _az;
    final n = math.sqrt(nx * nx + ny * ny + nz * nz);
    if (n > 1e-9) {
      _ax = nx / n;
      _ay = ny / n;
      _az = nz / n;
    }
    return x * _ax + y * _ay + z * _az;
  }

  void reset() {
    _xx = _xy = _xz = _yy = _yz = _zz = 0;
    _ax = _ay = _az = 0;
    _has = false;
  }
}
