import 'dart:math' as math;

import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../models/models.dart';

/// Angle at joint B (degrees) formed by points A-B-C, in 3D.
///
/// BlazePose gives a depth estimate (z) for every landmark. Using it makes
/// the angle much less dependent on where the phone is: seen from the front
/// a squatting knee barely moves in x/y — it comes toward the camera — so a
/// 2D angle hardly changes, while the 3D angle closes like it should.
double angleDeg(PoseLandmark a, PoseLandmark b, PoseLandmark c) {
  final abx = a.x - b.x, aby = a.y - b.y, abz = a.z - b.z;
  final cbx = c.x - b.x, cby = c.y - b.y, cbz = c.z - b.z;
  final dot = abx * cbx + aby * cby + abz * cbz;
  final magAb = math.sqrt(abx * abx + aby * aby + abz * abz);
  final magCb = math.sqrt(cbx * cbx + cby * cby + cbz * cbz);
  if (magAb == 0 || magCb == 0) return 180;
  final cos = (dot / (magAb * magCb)).clamp(-1.0, 1.0);
  return math.acos(cos) * 180 / math.pi;
}

/// The three landmarks that form each tracked joint, left and right.
List<(PoseLandmarkType, PoseLandmarkType, PoseLandmarkType)> jointTriples(
        TrackJoint joint) =>
    switch (joint) {
      TrackJoint.knee => const [
          (PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle),
          (PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle),
        ],
      TrackJoint.elbow => const [
          (PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist),
          (PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist),
        ],
      TrackJoint.hip => const [
          (PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee),
          (PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee),
        ],
    };

/// Tracked joint angle for a pose, weighted toward whichever side the camera
/// sees better. Seen from the side one leg hides behind the other and its
/// landmarks are guesses; weighting by likelihood keeps those guesses from
/// dragging the good side's angle around. Null when neither side is usable.
double? jointAngle(Pose pose, TrackJoint joint) {
  const minLikelihood = 0.4;
  var weighted = 0.0;
  var weightSum = 0.0;
  for (final (a, b, c) in jointTriples(joint)) {
    final la = pose.landmarks[a], lb = pose.landmarks[b], lc = pose.landmarks[c];
    if (la == null || lb == null || lc == null) continue;
    final w = math.min(la.likelihood, math.min(lb.likelihood, lc.likelihood));
    if (w < minLikelihood) continue;
    // square the weight so a clearly visible side dominates a doubtful one
    weighted += angleDeg(la, lb, lc) * w * w;
    weightSum += w * w;
  }
  if (weightSum == 0) return null;
  return weighted / weightSum;
}

/// The landmark whose up-and-down travel mirrors a rep of [joint]: the hips
/// for squats and lunges, the shoulders for push-ups and pull-ups, the
/// shoulders again for sit-ups (the torso rises). Vertical travel shows from
/// any side of the body, which is what makes it a good second opinion.
PoseLandmarkType motionLandmark(TrackJoint joint, {required bool left}) =>
    switch (joint) {
      TrackJoint.knee => left ? PoseLandmarkType.leftHip : PoseLandmarkType.rightHip,
      TrackJoint.elbow => left ? PoseLandmarkType.leftShoulder : PoseLandmarkType.rightShoulder,
      TrackJoint.hip => left ? PoseLandmarkType.leftShoulder : PoseLandmarkType.rightShoulder,
    };

/// Vertical position (image y) of the motion landmark, plus the torso length
/// in the same frame so the caller can turn it into a body-relative number.
/// Null when the body is not visible enough.
({double y, double torso})? motionSample(Pose pose, TrackJoint joint) {
  final ls = pose.landmarks[PoseLandmarkType.leftShoulder];
  final rs = pose.landmarks[PoseLandmarkType.rightShoulder];
  final lh = pose.landmarks[PoseLandmarkType.leftHip];
  final rh = pose.landmarks[PoseLandmarkType.rightHip];
  if (ls == null || rs == null || lh == null || rh == null) return null;
  final torso = math.sqrt(math.pow((ls.x + rs.x) / 2 - (lh.x + rh.x) / 2, 2) +
      math.pow((ls.y + rs.y) / 2 - (lh.y + rh.y) / 2, 2));
  if (torso < 1) return null;

  final l = pose.landmarks[motionLandmark(joint, left: true)];
  final r = pose.landmarks[motionLandmark(joint, left: false)];
  var y = 0.0, w = 0.0;
  for (final p in [l, r]) {
    if (p == null || p.likelihood < 0.4) continue;
    y += p.y * p.likelihood;
    w += p.likelihood;
  }
  if (w == 0) return null;
  return (y: y / w, torso: torso);
}

/// Whether enough of the body is visible to start tracking.
///
/// From the side of the body one whole side hides, so asking for both sides
/// would never let a side view start. One full side (shoulder + hip + knee)
/// is enough, as is four of the six from any mix.
bool bodyInFrame(Pose pose) {
  bool ok(PoseLandmarkType t) {
    final l = pose.landmarks[t];
    return l != null && l.likelihood > 0.5;
  }

  final left = ok(PoseLandmarkType.leftShoulder) &&
      ok(PoseLandmarkType.leftHip) &&
      ok(PoseLandmarkType.leftKnee);
  final right = ok(PoseLandmarkType.rightShoulder) &&
      ok(PoseLandmarkType.rightHip) &&
      ok(PoseLandmarkType.rightKnee);
  if (left || right) return true;

  const needed = [
    PoseLandmarkType.leftShoulder,
    PoseLandmarkType.rightShoulder,
    PoseLandmarkType.leftHip,
    PoseLandmarkType.rightHip,
    PoseLandmarkType.leftKnee,
    PoseLandmarkType.rightKnee,
  ];
  return needed.where(ok).length >= 4;
}
