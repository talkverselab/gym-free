import 'dart:math' as math;
import 'dart:ui';

import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../models/body_profile.dart';

typedef _T = PoseLandmarkType;

/// The three poses of the body check.
enum BodyStep { front, arms, side }

/// The joints a step must show before it can be measured.
const Map<BodyStep, List<PoseLandmarkType>> kStepNeeds = {
  BodyStep.front: [
    _T.nose, _T.leftShoulder, _T.rightShoulder, _T.leftHip, _T.rightHip, //
    _T.leftKnee, _T.rightKnee, _T.leftAnkle, _T.rightAnkle,
  ],
  BodyStep.arms: [
    _T.nose, _T.leftShoulder, _T.rightShoulder, _T.leftElbow, _T.rightElbow, //
    _T.leftWrist, _T.rightWrist, _T.leftAnkle, _T.rightAnkle,
  ],
  BodyStep.side: [
    _T.nose, _T.leftShoulder, _T.leftHip, _T.leftKnee, _T.leftAnkle, //
    _T.rightShoulder, _T.rightHip,
  ],
};

/// Turns the joints of the three poses into a [BodyProfile].
class BodyCalibration {
  /// Joints missing from [joints] for [step], empty when it can be measured.
  static List<PoseLandmarkType> missing(
    BodyStep step,
    Map<PoseLandmarkType, Offset> joints,
  ) => [
    for (final t in kStepNeeds[step]!)
      if (!joints.containsKey(t)) t,
  ];

  /// Standing nose-to-ankle height in the frame's own units.
  static double? unit(Map<PoseLandmarkType, Offset> j) {
    final n = j[_T.nose], la = j[_T.leftAnkle], ra = j[_T.rightAnkle];
    if (n == null || (la == null && ra == null)) return null;
    final ankle = la != null && ra != null ? (la + ra) / 2 : (la ?? ra)!;
    final u = (ankle - n).distance;
    return u > 1e-6 ? u : null;
  }

  static double? _len(Map<_T, Offset> j, _T a, _T b) {
    final pa = j[a], pb = j[b];
    return pa == null || pb == null ? null : (pa - pb).distance;
  }

  static double? _avg(double? a, double? b) =>
      a != null && b != null ? (a + b) / 2 : a ?? b;

  static double? _angle(Offset? a, Offset? b, Offset? c) {
    if (a == null || b == null || c == null) return null;
    final v1 = a - b, v2 = c - b;
    final d = v1.distance * v2.distance;
    if (d < 1e-9) return null;
    final cos = ((v1.dx * v2.dx + v1.dy * v2.dy) / d).clamp(-1.0, 1.0);
    return math.acos(cos) * 180 / math.pi;
  }

  /// A limb seen at an angle only ever looks shorter, never longer, so of
  /// several looks at the same segment the longest one is the truest.
  static BodyProfile measure(
    Map<BodyStep, Map<PoseLandmarkType, Offset>> steps, {
    required String sex,
    Map<String, (double, double)> adjust = const {},
    int edited = 0,
    DateTime? now,
  }) {
    final seg = <Seg, double>{};
    void see(Seg s, double? len, double? u) {
      if (len == null || u == null) return;
      final v = len / u;
      if (v <= 0 || v.isNaN) return;
      if (v > (seg[s] ?? 0)) seg[s] = v;
    }

    double? knee, head;
    for (final e in steps.entries) {
      final j = e.value;
      final u = unit(j);
      if (u == null) continue;
      final sideOn = e.key == BodyStep.side;
      if (!sideOn) {
        see(Seg.shoulderW, _len(j, _T.leftShoulder, _T.rightShoulder), u);
        see(Seg.hipW, _len(j, _T.leftHip, _T.rightHip), u);
      }
      see(
        Seg.torso,
        _avg(
          _len(j, _T.leftShoulder, _T.leftHip),
          _len(j, _T.rightShoulder, _T.rightHip),
        ),
        u,
      );
      see(
        Seg.thigh,
        _avg(
          _len(j, _T.leftHip, _T.leftKnee),
          _len(j, _T.rightHip, _T.rightKnee),
        ),
        u,
      );
      see(
        Seg.shin,
        _avg(
          _len(j, _T.leftKnee, _T.leftAnkle),
          _len(j, _T.rightKnee, _T.rightAnkle),
        ),
        u,
      );
      if (!sideOn) {
        see(
          Seg.upperArm,
          _avg(
            _len(j, _T.leftShoulder, _T.leftElbow),
            _len(j, _T.rightShoulder, _T.rightElbow),
          ),
          u,
        );
        see(
          Seg.forearm,
          _avg(
            _len(j, _T.leftElbow, _T.leftWrist),
            _len(j, _T.rightElbow, _T.rightWrist),
          ),
          u,
        );
      }
      if (e.key == BodyStep.front) {
        final k = _len(j, _T.leftKnee, _T.rightKnee);
        final a = _len(j, _T.leftAnkle, _T.rightAnkle);
        if (k != null && a != null && a > u * 0.04) knee = k / a;
      }
      if (sideOn) {
        head = _avg(
          _angle(j[_T.leftEar], j[_T.leftShoulder], j[_T.leftHip]),
          _angle(j[_T.rightEar], j[_T.rightShoulder], j[_T.rightHip]),
        );
      }
    }
    return BodyProfile(
      sex: sex == 'f' ? 'f' : 'm',
      capturedAt: now ?? DateTime.now(),
      seg: seg,
      adjust: adjust,
      kneeRatio: knee,
      headAngle: head,
      edited: edited,
    );
  }
}
