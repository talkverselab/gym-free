import 'dart:math' as math;

/// Rep counter for a phone in a pocket, driven by the accelerometer.
///
/// A rep of almost any strength movement moves the pocket up and down once:
/// hips for squats and lunges, torso for push-ups, pull-ups and rows. Along
/// the vertical, that shows up in acceleration as a distinctive
/// down-then-up excursion — a dip below zero as the body drops and rises
/// back above zero as it pushes up (or the reverse, which counts just the
/// same). So:
///
/// 1. The gravity direction is tracked with a slow low-pass of the raw
///    accelerometer, so "vertical" stays right however the phone sits.
/// 2. Raw acceleration projected onto that direction, minus gravity, gives
///    the vertical push; a fast low-pass removes the buzz.
/// 3. A cycle counts once the signal has swung past a threshold in one
///    direction and then the other, and the swing is big enough to be a body
///    moving rather than a pocket jiggling.
/// 4. Reps are at least ~0.9 s apart, which keeps the two impulses of one
///    rep (brake at the bottom, brake at the top) from counting twice.
///
/// The threshold adapts to the person: gentle movers and forceful movers
/// both get counted, and a walk to the fridge mostly does not.
class MotionRepCounter {
  int reps = 0;

  /// Vertical acceleration after filtering, for a debug readout.
  double vertical = 0;

  // gravity estimate (m/s^2 vector)
  double _gx = 0, _gy = 0, _gz = 9.81;
  bool _gravityReady = false;

  double _filtered = 0;
  double _peakAmp = 2.0; // recent swing size, for the adaptive threshold
  _Phase _phase = _Phase.idle;
  DateTime? _swingStartedAt;
  DateTime? _lastCountAt;

  /// Below this (m/s^2) nothing counts, however the threshold adapts.
  static const minThreshold = 0.7;

  /// Fraction of the recent swing amplitude a new swing must reach.
  static const relativeThreshold = 0.4;

  static const refractory = Duration(milliseconds: 900);

  /// A single swing longer than this is a change of posture, not a rep.
  static const maxSwing = Duration(seconds: 6);

  double get threshold =>
      math.max(minThreshold, _peakAmp * relativeThreshold);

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

    // vertical push = projection onto gravity, minus gravity itself
    final v = (x * _gx + y * _gy + z * _gz) / gmag - gmag;
    _filtered += (v - _filtered) * 0.35;
    vertical = _filtered;

    final t = threshold;
    // One rep of a squat or push-up reads: accelerate down (negative),
    // brake at the bottom and push up (positive), settle at the top
    // (negative again). Counting every direction change would give two
    // per rep, so only the down->up swing counts, and the signal has to
    // come back near zero before a new swing can start.
    switch (_phase) {
      case _Phase.idle:
        if (_filtered <= -t) {
          _phase = _Phase.wentDown;
          _swingStartedAt = now;
          _peakAmp = _peakAmp * 0.8 + _filtered.abs() * 0.2;
        }
      case _Phase.wentDown:
        if (_swingStartedAt != null &&
            now.difference(_swingStartedAt!) > maxSwing) {
          _phase = _Phase.idle; // posture change, not a rep
          return false;
        }
        if (_filtered < t) return false;
        _peakAmp = _peakAmp * 0.8 + _filtered.abs() * 0.2;
        _phase = _Phase.settling;
        if (_lastCountAt != null &&
            now.difference(_lastCountAt!) < refractory) {
          return false;
        }
        _lastCountAt = now;
        reps++;
        return true;
      case _Phase.settling:
        if (_filtered.abs() < t * 0.5) _phase = _Phase.idle;
    }
    return false;
  }

  void reset() {
    reps = 0;
    _phase = _Phase.idle;
    _swingStartedAt = null;
    _lastCountAt = null;
    _filtered = 0;
    _peakAmp = 2.0;
  }
}

enum _Phase { idle, wentDown, settling }
