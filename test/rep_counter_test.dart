import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:gym_free/logic/pose_math.dart';
import 'package:gym_free/logic/rep_counter.dart';
import 'package:gym_free/models/models.dart';

/// A synthetic body the tests can squat from any camera angle.
///
/// Coordinates are image pixels, y down. `stand` in 0..1 is how upright the
/// body is: 1 = standing tall, 0 = at the bottom of a squat.
Pose body({
  required double stand,
  required String view, // 'front' | 'side' | 'back'
  double farLikelihood = 0.9,
}) {
  PoseLandmark lm(PoseLandmarkType t, double x, double y, double z,
          [double lk = 0.95]) =>
      PoseLandmark(type: t, x: x, y: y, z: z, likelihood: lk);

  // squat: hips drop and move back, knees bend forward
  final drop = (1 - stand) * 90;
  final shoulderY = 200 + drop;
  final hipY = 300 + drop;
  final kneeY = 400 + (1 - stand) * 10;
  final kneeZfwd = (1 - stand) * 90; // knee comes toward the camera (front)
  final hipZback = (1 - stand) * 60;

  final m = <PoseLandmarkType, PoseLandmark>{};
  void side(bool left, double sx) {
    // sx: horizontal offset of this side in the image; sz: depth offset
    final pre = left ? 'left' : 'right';
    final types = {
      'Shoulder': left ? PoseLandmarkType.leftShoulder : PoseLandmarkType.rightShoulder,
      'Hip': left ? PoseLandmarkType.leftHip : PoseLandmarkType.rightHip,
      'Knee': left ? PoseLandmarkType.leftKnee : PoseLandmarkType.rightKnee,
      'Ankle': left ? PoseLandmarkType.leftAnkle : PoseLandmarkType.rightAnkle,
    };
    switch (view) {
      case 'front':
      case 'back':
        // both sides visible, depth carries the bend
        m[types['Shoulder']!] = lm(types['Shoulder']!, 200 + sx, shoulderY, 0);
        m[types['Hip']!] = lm(types['Hip']!, 200 + sx, hipY, hipZback);
        m[types['Knee']!] = lm(types['Knee']!, 200 + sx, kneeY, -kneeZfwd);
        m[types['Ankle']!] = lm(types['Ankle']!, 200 + sx, 500, 0);
      case 'side':
        // the bend shows in x/y; the far side is a low-confidence guess
        final near = left;
        final lk = near ? 0.95 : farLikelihood;
        final jitter = near ? 0.0 : 25.0;
        m[types['Shoulder']!] = lm(types['Shoulder']!, 200 + jitter, shoulderY, 0, lk);
        m[types['Hip']!] = lm(types['Hip']!, 200 - hipZback + jitter, hipY, 0, lk);
        m[types['Knee']!] = lm(types['Knee']!, 200 + kneeZfwd + jitter, kneeY, 0, lk);
        m[types['Ankle']!] = lm(types['Ankle']!, 200 + jitter, 500, 0, lk);
    }
    assert(pre.isNotEmpty);
  }

  side(true, -30);
  side(false, 30);
  return Pose(landmarks: m);
}

void main() {
  const squat = RepSpec(joint: TrackJoint.knee, downAngle: 110, upAngle: 160);

  int countReps(String view, {int reps = 3}) {
    final c = RepCounter(squat);
    // sweep the counter's refractory: each rep spans many frames anyway
    for (var r = 0; r < reps; r++) {
      for (final s in [1.0, 0.8, 0.5, 0.2, 0.0, 0.2, 0.5, 0.8, 1.0]) {
        c.update(body(stand: s, view: view));
      }
      // real reps are seconds apart; the refractory is 450 ms
      final until = DateTime.now().add(const Duration(milliseconds: 470));
      while (DateTime.now().isBefore(until)) {}
    }
    return c.reps;
  }

  test('a 3D knee angle closes even when the knee only moves in depth', () {
    final up = jointAngle(body(stand: 1, view: 'front'), TrackJoint.knee)!;
    final down = jointAngle(body(stand: 0, view: 'front'), TrackJoint.knee)!;
    expect(up, greaterThan(160));
    expect(down, lessThan(110), reason: 'from the front the bend is in z');
  });

  test('counts squats from the front', () {
    expect(countReps('front'), 3);
  });

  test('counts squats from behind', () {
    expect(countReps('back'), 3);
  });

  test('counts squats from the side with one leg hidden', () {
    expect(countReps('side'), 3);
  });

  test('a hidden far side does not drag the visible side around', () {
    // far side barely visible: its jittered landmarks must not matter
    final a = jointAngle(body(stand: 0, view: 'side', farLikelihood: 0.2),
        TrackJoint.knee)!;
    final b = jointAngle(body(stand: 0, view: 'side', farLikelihood: 0.9),
        TrackJoint.knee)!;
    expect(a, lessThan(110));
    // with the far side weighted in, the angle is pulled but still counts
    expect(b, lessThan(130));
  });

  test('one visible side is enough to start tracking', () {
    expect(bodyInFrame(body(stand: 1, view: 'side', farLikelihood: 0.1)), isTrue);
  });

  test('travel alone counts when the joint angle is unavailable', () {
    // knees never confidently visible: only hips and shoulders
    Pose hipsOnly(double stand) {
      final p = body(stand: stand, view: 'front');
      final m = Map<PoseLandmarkType, PoseLandmark>.from(p.landmarks);
      for (final t in [
        PoseLandmarkType.leftKnee,
        PoseLandmarkType.rightKnee,
        PoseLandmarkType.leftAnkle,
        PoseLandmarkType.rightAnkle,
      ]) {
        final l = m[t]!;
        m[t] = PoseLandmark(type: t, x: l.x, y: l.y, z: l.z, likelihood: 0.1);
      }
      return Pose(landmarks: m);
    }

    final c = RepCounter(squat);
    // a real rep is dozens of frames; a few standing frames at the end let
    // the smoothed signal settle back to the top
    for (final s in [1.0, 1.0, 0.7, 0.3, 0.0, 0.0, 0.3, 0.7, 1.0, 1.0, 1.0]) {
      c.update(hipsOnly(s));
    }
    expect(c.reps, 1);
    expect(c.lastAngle, isNull, reason: 'angle detector had nothing to use');
  });

  test('a rep is never counted twice by the two detectors', () {
    expect(countReps('side', reps: 1), 1);
  });
}
