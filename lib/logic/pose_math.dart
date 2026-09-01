import 'dart:math' as math;

import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../models/models.dart';

/// Angle at joint B (degrees) formed by points A-B-C.
double angleDeg(PoseLandmark a, PoseLandmark b, PoseLandmark c) {
  final abx = a.x - b.x, aby = a.y - b.y;
  final cbx = c.x - b.x, cby = c.y - b.y;
  final dot = abx * cbx + aby * cby;
  final magAb = math.sqrt(abx * abx + aby * aby);
  final magCb = math.sqrt(cbx * cbx + cby * cby);
  if (magAb == 0 || magCb == 0) return 180;
  final cos = (dot / (magAb * magCb)).clamp(-1.0, 1.0);
  return math.acos(cos) * 180 / math.pi;
}

/// Tracked joint angle for a pose, averaged over whichever sides are visible.
/// Returns null when the needed landmarks aren't confidently visible.
double? jointAngle(Pose pose, TrackJoint joint) {
  const minLikelihood = 0.5;

  double? sideAngle(
      PoseLandmarkType a, PoseLandmarkType b, PoseLandmarkType c) {
    final la = pose.landmarks[a], lb = pose.landmarks[b], lc = pose.landmarks[c];
    if (la == null || lb == null || lc == null) return null;
    if (la.likelihood < minLikelihood ||
        lb.likelihood < minLikelihood ||
        lc.likelihood < minLikelihood) {
      return null;
    }
    return angleDeg(la, lb, lc);
  }

  List<double?> sides;
  switch (joint) {
    case TrackJoint.knee:
      sides = [
        sideAngle(PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee,
            PoseLandmarkType.leftAnkle),
        sideAngle(PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee,
            PoseLandmarkType.rightAnkle),
      ];
    case TrackJoint.elbow:
      sides = [
        sideAngle(PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow,
            PoseLandmarkType.leftWrist),
        sideAngle(PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow,
            PoseLandmarkType.rightWrist),
      ];
    case TrackJoint.hip:
      sides = [
        sideAngle(PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip,
            PoseLandmarkType.leftKnee),
        sideAngle(PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip,
            PoseLandmarkType.rightKnee),
      ];
  }

  final valid = sides.whereType<double>().toList();
  if (valid.isEmpty) return null;
  return valid.reduce((a, b) => a + b) / valid.length;
}

/// Whether enough of the body is visible to start tracking.
bool bodyInFrame(Pose pose) {
  const needed = [
    PoseLandmarkType.leftShoulder,
    PoseLandmarkType.rightShoulder,
    PoseLandmarkType.leftHip,
    PoseLandmarkType.rightHip,
    PoseLandmarkType.leftKnee,
    PoseLandmarkType.rightKnee,
  ];
  var visible = 0;
  for (final t in needed) {
    final l = pose.landmarks[t];
    if (l != null && l.likelihood > 0.5) visible++;
  }
  return visible >= 4;
}
