import 'dart:ui';

import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../models/body_profile.dart';

typedef _T = PoseLandmarkType;

/// Repairs each camera frame with the member's own measurements.
///
/// Loose or different clothes move where the model puts a joint: a hoodie
/// widens the shoulders, wide trousers push the knee out, a sleeve hides the
/// wrist. Bone lengths do not change with clothes, so a joint that would
/// make a bone longer than the member's own is pulled back onto it, hips and
/// shoulders drawn wider than measured are narrowed, and a joint the model
/// lost for a moment is held where it last sat on its bone. A bone pointing
/// at the camera looks shorter and is left alone.
class PoseStabilizer {
  final BodyProfile profile;

  /// How much longer than measured a bone may look before it is repaired.
  final double slack;

  /// Share of the new frame in the smoothed result (1 = no smoothing).
  final double follow;

  PoseStabilizer(this.profile, {this.slack = 1.20, this.follow = 0.7});

  /// Joints moved in the last frame.
  int repaired = 0;

  /// Frames seen, and frames in which something was repaired.
  int frames = 0;
  int repairedFrames = 0;

  double? _scale;
  final Map<_T, Offset> _last = {};
  final Map<_T, (Offset, DateTime)> _hang = {};

  static const _chains = [
    (_T.leftShoulder, _T.leftElbow, Seg.upperArm),
    (_T.rightShoulder, _T.rightElbow, Seg.upperArm),
    (_T.leftElbow, _T.leftWrist, Seg.forearm),
    (_T.rightElbow, _T.rightWrist, Seg.forearm),
    (_T.leftHip, _T.leftKnee, Seg.thigh),
    (_T.rightHip, _T.rightKnee, Seg.thigh),
    (_T.leftKnee, _T.leftAnkle, Seg.shin),
    (_T.rightKnee, _T.rightAnkle, Seg.shin),
  ];

  /// Pixels per unit of nose-to-ankle height, read off the bones that are
  /// seen well. Bones turned toward the camera read low, so a high
  /// percentile is taken; the top is skipped in case clothes stretched one.
  double? _readScale(Map<_T, Offset> p, Map<_T, double> lik) {
    final s = <double>[];
    void add(_T a, _T b, Seg g) {
      if ((lik[a] ?? 0) < 0.6 || (lik[b] ?? 0) < 0.6) return;
      s.add((p[a]! - p[b]!).distance / profile.of(g));
    }

    for (final (a, b, g) in _chains) {
      add(a, b, g);
    }
    add(_T.leftShoulder, _T.leftHip, Seg.torso);
    add(_T.rightShoulder, _T.rightHip, Seg.torso);
    if (s.length < 4) return null;
    s.sort();
    return s[((s.length - 1) * 0.75).floor()];
  }

  Pose apply(Pose pose, DateTime now) {
    frames++;
    repaired = 0;
    final p = <_T, Offset>{};
    final lik = <_T, double>{};
    pose.landmarks.forEach((t, l) {
      p[t] = Offset(l.x, l.y);
      lik[t] = l.likelihood;
    });

    final read = _readScale(p, lik);
    if (read != null) {
      _scale = _scale == null ? read : _scale! * 0.8 + read * 0.2;
    }
    final s = _scale;
    if (s != null) {
      void narrow(_T a, _T b, Seg g, double tol) {
        final pa = p[a], pb = p[b];
        if (pa == null || pb == null) return;
        final want = s * profile.of(g);
        final d = (pa - pb).distance;
        if (d <= want * tol) return;
        final mid = (pa + pb) / 2;
        p[a] = mid + (pa - mid) * (want / d);
        p[b] = mid + (pb - mid) * (want / d);
        repaired += 2;
      }

      narrow(_T.leftShoulder, _T.rightShoulder, Seg.shoulderW, 1.25);
      narrow(_T.leftHip, _T.rightHip, Seg.hipW, 1.35);

      for (final (a, b, g) in _chains) {
        final pa = p[a], pb = p[b];
        if (pa == null || pb == null) continue;
        final want = s * profile.of(g);
        final held = _hang[b];
        if ((lik[b] ?? 0) < 0.3 &&
            held != null &&
            now.difference(held.$2).inMilliseconds < 600) {
          // lost for a moment: keep it where it last hung from its parent
          p[b] = pa + held.$1 * want;
          repaired++;
          continue;
        }
        final v = pb - pa;
        final d = v.distance;
        if (d > want * slack) {
          p[b] = pa + v * (want / d);
          repaired++;
        } else if ((lik[b] ?? 0) >= 0.6 && want > 0) {
          _hang[b] = (v / want, now);
        }
      }
    }
    if (repaired > 0) repairedFrames++;

    final out = <_T, PoseLandmark>{};
    pose.landmarks.forEach((t, l) {
      var q = p[t]!;
      final prev = _last[t];
      if (prev != null) q = prev + (q - prev) * follow;
      _last[t] = q;
      out[t] = PoseLandmark(
        type: t,
        x: q.dx,
        y: q.dy,
        z: l.z,
        likelihood: l.likelihood,
      );
    });
    return Pose(landmarks: out);
  }
}
