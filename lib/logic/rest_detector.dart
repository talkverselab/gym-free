import 'dart:math' as math;

import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// Detects rest vs. work by measuring landmark motion energy between frames.
/// Low motion for [restAfter] seconds → resting; sustained motion → working.
class RestDetector {
  static const _tracked = [
    PoseLandmarkType.leftWrist,
    PoseLandmarkType.rightWrist,
    PoseLandmarkType.leftKnee,
    PoseLandmarkType.rightKnee,
    PoseLandmarkType.leftHip,
    PoseLandmarkType.rightHip,
    PoseLandmarkType.leftShoulder,
    PoseLandmarkType.rightShoulder,
  ];

  /// Normalized motion (fraction of body height per second) below which the
  /// user counts as still.
  final double stillThreshold;
  final Duration restAfter;
  final Duration workAfter;

  RestDetector({
    this.stillThreshold = 0.06,
    this.restAfter = const Duration(seconds: 3),
    this.workAfter = const Duration(milliseconds: 800),
  });

  Map<PoseLandmarkType, (double, double)>? _prev;
  DateTime? _prevTime;
  DateTime? _stillSince;
  DateTime? _movingSince;
  bool resting = false;
  DateTime? restStartedAt;

  /// Current rest duration in seconds (0 while working).
  double get restSec => resting && restStartedAt != null
      ? DateTime.now().difference(restStartedAt!).inMilliseconds / 1000.0
      : 0;

  /// Feed a pose (or null when nobody is visible). Returns true if the
  /// resting state flipped on this update.
  bool update(Pose? pose) {
    final now = DateTime.now();
    final wasResting = resting;

    if (pose == null) {
      // Nobody in frame: treat as rest (user walked away / sat down off-frame).
      _stillSince ??= now;
      _movingSince = null;
      _prev = null;
      _prevTime = null;
      _maybeFlip(now);
      return resting != wasResting;
    }

    // body height for normalization
    final nose = pose.landmarks[PoseLandmarkType.nose];
    final lAnkle = pose.landmarks[PoseLandmarkType.leftAnkle];
    final rAnkle = pose.landmarks[PoseLandmarkType.rightAnkle];
    double bodyH = 300;
    if (nose != null && (lAnkle != null || rAnkle != null)) {
      final ay = ((lAnkle?.y ?? rAnkle!.y) + (rAnkle?.y ?? lAnkle!.y)) / 2;
      final h = (ay - nose.y).abs();
      if (h > 50) bodyH = h;
    }

    final cur = <PoseLandmarkType, (double, double)>{};
    for (final t in _tracked) {
      final l = pose.landmarks[t];
      if (l != null && l.likelihood > 0.5) cur[t] = (l.x, l.y);
    }

    if (_prev != null && _prevTime != null && cur.isNotEmpty) {
      final dt = now.difference(_prevTime!).inMilliseconds / 1000.0;
      if (dt > 0 && dt < 1.0) {
        double sum = 0;
        int n = 0;
        cur.forEach((t, p) {
          final q = _prev![t];
          if (q != null) {
            final dx = p.$1 - q.$1, dy = p.$2 - q.$2;
            sum += (dx * dx + dy * dy);
            n++;
          }
        });
        if (n > 0) {
          final avgDisp = math.sqrt(sum / n); // px per frame
          final speedNorm = (avgDisp / dt) / bodyH;
          if (speedNorm < stillThreshold) {
            _stillSince ??= now;
            _movingSince = null;
          } else {
            _movingSince ??= now;
            _stillSince = null;
          }
        }
      }
    }
    _prev = cur;
    _prevTime = now;
    _maybeFlip(now);
    return resting != wasResting;
  }

  void _maybeFlip(DateTime now) {
    if (!resting &&
        _stillSince != null &&
        now.difference(_stillSince!) >= restAfter) {
      resting = true;
      restStartedAt = _stillSince;
    } else if (resting &&
        _movingSince != null &&
        now.difference(_movingSince!) >= workAfter) {
      resting = false;
      restStartedAt = null;
    }
  }

  void reset() {
    _prev = null;
    _prevTime = null;
    _stillSince = null;
    _movingSince = null;
    resting = false;
    restStartedAt = null;
  }
}
