import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../models/models.dart';
import 'pose_math.dart';

/// Rep counter that works from any side of the body.
///
/// Two detectors run at once and a rep counts when either completes a
/// top → bottom → top cycle:
///
/// * **angle** — the tracked joint's 3D angle against the exercise's
///   down/up thresholds, with hysteresis. Most precise when the joint is in
///   view; the 3D angle keeps it usable from the front and back too.
/// * **travel** — the up-and-down movement of the hips (or shoulders),
///   measured in torso lengths. It does not care which way the person faces,
///   so it carries the count when the angle is unreliable — a leg hidden
///   behind the other, a camera low on the floor, a phone behind the person.
///
/// A short refractory period after each count stops the two from counting
/// the same rep twice.
class RepCounter {
  final RepSpec spec;
  int reps = 0;

  /// Smoothed 3D angle of the tracked joint, for the HUD.
  double? lastAngle;

  // angle detector
  bool _angleAtBottom = false;
  double? _angleEma;

  // travel detector
  bool _travelAtBottom = false;
  double? _heightEma;
  double? _top; // running baseline for the "up" position

  /// Body scale: the longest torso seen lately, in pixels. The instantaneous
  /// torso length shrinks whenever the person leans (it is a 2D projection),
  /// and dividing by that would turn a forward lean into a phantom rep. A
  /// slowly decaying maximum only tracks how big the person is in frame.
  double? _scale;

  DateTime? _lastCountAt;

  /// Rep length below this is noise, not a rep.
  static const refractory = Duration(milliseconds: 450);

  /// How far the motion landmark must drop, in torso lengths, to be the
  /// bottom of a rep. A squat drops the hips 0.4–0.7 torso lengths; a push-up
  /// drops the shoulders 0.3–0.5.
  static const travelDown = 0.22;

  /// Back within this much of the baseline counts as "up" again.
  static const travelUp = 0.1;

  RepCounter(this.spec);

  /// Feed a pose; returns true when a new rep was just counted.
  bool update(Pose pose) {
    var counted = false;
    if (_updateAngle(pose)) counted = true;
    if (_updateTravel(pose)) counted = true;
    if (!counted) return false;

    final now = DateTime.now();
    if (_lastCountAt != null && now.difference(_lastCountAt!) < refractory) {
      return false; // the other detector already counted this rep
    }
    _lastCountAt = now;
    reps++;
    return true;
  }

  bool _updateAngle(Pose pose) {
    final raw = jointAngle(pose, spec.joint);
    if (raw == null) return false;
    // light smoothing: depth estimates jitter frame to frame
    _angleEma = _angleEma == null ? raw : _angleEma! * 0.35 + raw * 0.65;
    final angle = _angleEma!;
    lastAngle = angle;

    if (!_angleAtBottom && angle <= spec.downAngle) {
      _angleAtBottom = true;
    } else if (_angleAtBottom && angle >= spec.upAngle) {
      _angleAtBottom = false;
      return true;
    }
    return false;
  }

  bool _updateTravel(Pose pose) {
    final sample = motionSample(pose, spec.joint);
    if (sample == null) return false;
    _scale = _scale == null
        ? sample.torso
        : (sample.torso > _scale! ? sample.torso : _scale! * 0.995);
    final raw = sample.y / _scale!;
    _heightEma = _heightEma == null ? raw : _heightEma! * 0.35 + raw * 0.65;
    final h = _heightEma!;

    // the baseline is the highest (smallest y) position seen while standing
    // tall; it drifts slowly so a step closer to the camera does not break it
    if (_top == null || h < _top!) {
      _top = h;
    } else if (!_travelAtBottom) {
      _top = _top! * 0.98 + h * 0.02;
    }
    final drop = h - _top!;

    if (!_travelAtBottom && drop >= travelDown) {
      _travelAtBottom = true;
    } else if (_travelAtBottom && drop <= travelUp) {
      _travelAtBottom = false;
      return true;
    }
    return false;
  }

  void reset() {
    reps = 0;
    lastAngle = null;
    _angleAtBottom = false;
    _angleEma = null;
    _travelAtBottom = false;
    _heightEma = null;
    _top = null;
    _scale = null;
    _lastCountAt = null;
  }
}

/// Hold-time counter for CountMode.time exercises (plank, superman):
/// accumulates seconds while a body is confidently in frame.
class HoldCounter {
  double heldSec = 0;
  DateTime? _lastTick;

  void update(Pose? pose) {
    final now = DateTime.now();
    if (pose != null && bodyInFrame(pose)) {
      if (_lastTick != null) {
        final dt = now.difference(_lastTick!).inMilliseconds / 1000.0;
        if (dt < 1.0) heldSec += dt; // ignore gaps (dropped frames, pauses)
      }
      _lastTick = now;
    } else {
      _lastTick = null;
    }
  }

  void reset() {
    heldSec = 0;
    _lastTick = null;
  }
}
