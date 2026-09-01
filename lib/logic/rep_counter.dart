import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../models/models.dart';
import 'pose_math.dart';

/// Angle-driven rep state machine: a rep is one full top→bottom→top cycle.
/// Hysteresis between downAngle/upAngle filters jitter.
class RepCounter {
  final RepSpec spec;
  int reps = 0;
  bool _atBottom = false;
  double? lastAngle;

  RepCounter(this.spec);

  /// Feed a pose; returns true when a new rep was just counted.
  bool update(Pose pose) {
    final angle = jointAngle(pose, spec.joint);
    if (angle == null) return false;
    lastAngle = angle;

    if (!_atBottom && angle <= spec.downAngle) {
      _atBottom = true;
    } else if (_atBottom && angle >= spec.upAngle) {
      _atBottom = false;
      reps++;
      return true;
    }
    return false;
  }

  void reset() {
    reps = 0;
    _atBottom = false;
    lastAngle = null;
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
