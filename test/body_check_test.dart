import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:gym_free/logic/body_calibration.dart';
import 'package:gym_free/logic/body_map.dart';
import 'package:gym_free/logic/pose_stabilizer.dart';
import 'package:gym_free/models/body_profile.dart';

typedef T = PoseLandmarkType;

/// A person standing square to the camera, 1000 units from nose to ankle,
/// built from the given segment shares.
Map<T, Offset> standing(
  BodyProfile b, {
  double scale = 1000,
  Offset origin = const Offset(500, 100),
}) {
  final sw = b.of(Seg.shoulderW) * scale / 2, hw = b.of(Seg.hipW) * scale / 2;
  final sy = scale * 0.16;
  final hy = sy + b.of(Seg.torso) * scale;
  final ky = hy + b.of(Seg.thigh) * scale;
  final ay = scale;
  final ua = b.of(Seg.upperArm) * scale, fa = b.of(Seg.forearm) * scale;
  Offset o(double x, double y) => origin + Offset(x, y);
  return {
    T.nose: o(0, 0),
    T.leftEar: o(40, 0),
    T.rightEar: o(-40, 0),
    T.leftShoulder: o(sw, sy),
    T.rightShoulder: o(-sw, sy),
    T.leftElbow: o(sw + ua, sy),
    T.rightElbow: o(-sw - ua, sy),
    T.leftWrist: o(sw + ua + fa, sy),
    T.rightWrist: o(-sw - ua - fa, sy),
    T.leftHip: o(hw, hy),
    T.rightHip: o(-hw, hy),
    T.leftKnee: o(hw, ky),
    T.rightKnee: o(-hw, ky),
    T.leftAnkle: o(hw, ay),
    T.rightAnkle: o(-hw, ay),
  };
}

Pose toPose(Map<T, Offset> j, {Map<T, double> lik = const {}}) => Pose(
  landmarks: {
    for (final e in j.entries)
      e.key: PoseLandmark(
        type: e.key,
        x: e.value.dx,
        y: e.value.dy,
        z: 0,
        likelihood: lik[e.key] ?? 0.95,
      ),
  },
);

Offset at(Pose p, T t) => Offset(p.landmarks[t]!.x, p.landmarks[t]!.y);

void main() {
  final man = BodyProfile.standard('m'), woman = BodyProfile.standard('f');

  test('measures the member, not the average', () {
    final mine = BodyProfile(
      sex: 'f',
      seg: {...kDefaultSegs['f']!, Seg.thigh: 0.30, Seg.upperArm: 0.19},
    );
    final j = standing(mine, scale: 640, origin: const Offset(300, 80));
    final got = BodyCalibration.measure({
      BodyStep.front: j,
      BodyStep.arms: j,
    }, sex: 'f');
    expect(got.of(Seg.upperArm), closeTo(0.19, 0.005));
    expect(got.of(Seg.shoulderW), closeTo(0.225, 0.005));
    expect(got.of(Seg.thigh), closeTo(0.30, 0.02));
    expect(got.kneeRatio, closeTo(1.0, 0.01));
    expect(got.measured, isTrue);
    // survives saving
    final back = BodyProfile.fromJson(got.toJson());
    expect(back.of(Seg.upperArm), got.of(Seg.upperArm));
    expect(back.sex, 'f');
  });

  test('a segment far from the average is offered for checking', () {
    final odd = BodyProfile(sex: 'm', seg: {Seg.shin: 0.40, Seg.thigh: 0.28});
    expect(odd.doubtful, [Seg.shin]);
  });

  test('every body point is placed, and women get a narrower waist', () {
    final jm = standing(man), jf = standing(man); // same joints, shape differs
    final pm = BodyMap.place(jm, man), pf = BodyMap.place(jf, woman);
    expect(pm.length + kJointNames.length, BodyMap.total);
    expect(BodyMap.total, greaterThan(70));
    expect(pm.map((p) => p.id).toSet().length, pm.length);
    double x(List<BodyPoint> l, String id) =>
        l.firstWhere((p) => p.id == id).at.dx;
    // left side sits at larger x; a narrower waist is nearer the centre (500)
    expect(x(pf, 'waist_L'), lessThan(x(pm, 'waist_L')));
    expect(x(pf, 'troch_L'), greaterThan(x(pm, 'troch_L')));
    expect(x(pm, 'waist_R'), lessThan(500));
    expect(x(pm, 'waist_L'), greaterThan(500));
  });

  test('a point the member moved stays on the same spot of the body', () {
    final j = standing(man);
    final before = BodyMap.place(j, man).firstWhere((p) => p.id == 'waist_L');
    const drag = Offset(-12, 20);
    final fixed = man.copyWith(adjust: {'waist_L': before.dragToAdjust(drag)});
    final after = BodyMap.place(j, fixed).firstWhere((p) => p.id == 'waist_L');
    expect((after.at - before.at - drag).distance, lessThan(0.01));
    // further from the camera and elsewhere in the frame: same place on the body
    final far = standing(man, scale: 500, origin: const Offset(200, 300));
    final a = BodyMap.place(far, man).firstWhere((p) => p.id == 'waist_L');
    final b = BodyMap.place(far, fixed).firstWhere((p) => p.id == 'waist_L');
    expect((b.at - a.at - drag * 0.5).distance, lessThan(0.01));
  });

  group('different clothes', () {
    final t0 = DateTime(2026, 12, 24);
    DateTime t(int i) => t0.add(Duration(milliseconds: 66 * i));

    test('a clean frame is left alone', () {
      final s = PoseStabilizer(man);
      final j = standing(man);
      final out = s.apply(toPose(j), t(0));
      expect(s.repaired, 0);
      expect((at(out, T.leftKnee) - j[T.leftKnee]!).distance, lessThan(0.01));
    });

    test('wide trousers: a knee drawn too far down comes back on the bone', () {
      final s = PoseStabilizer(man, follow: 1);
      final j = standing(man);
      j[T.leftKnee] = j[T.leftKnee]! + const Offset(0, 110); // thigh 40 % long
      final out = s.apply(toPose(j), t(0));
      final thigh = (at(out, T.leftKnee) - at(out, T.leftHip)).distance;
      expect(thigh, closeTo(275, 12));
      expect(s.repaired, greaterThan(0));
    });

    test(
      'a skirt or hoodie: hips and shoulders drawn too wide are narrowed',
      () {
        final s = PoseStabilizer(man, follow: 1);
        final j = standing(man);
        j[T.leftHip] = j[T.leftHip]! + const Offset(60, 0);
        j[T.rightHip] = j[T.rightHip]! - const Offset(60, 0);
        final out = s.apply(toPose(j), t(0));
        final w = (at(out, T.leftHip) - at(out, T.rightHip)).distance;
        expect(w, closeTo(110, 2));
      },
    );

    test('a bone pointing at the camera looks short and is not stretched', () {
      final s = PoseStabilizer(man, follow: 1);
      final j = standing(man);
      j[T.leftWrist] = j[T.leftElbow]! + const Offset(30, 0);
      final out = s.apply(toPose(j), t(0));
      expect((at(out, T.leftWrist) - j[T.leftWrist]!).distance, lessThan(0.01));
    });

    test('a wrist lost under a sleeve is held on the forearm for a moment', () {
      final s = PoseStabilizer(man, follow: 1);
      final j = standing(man);
      s.apply(toPose(j), t(0));
      final lost = Map.of(j)..[T.leftWrist] = const Offset(0, 0);
      final out = s.apply(toPose(lost, lik: {T.leftWrist: 0.1}), t(1));
      expect((at(out, T.leftWrist) - j[T.leftWrist]!).distance, lessThan(8));
      // but not for ever
      final late = s.apply(toPose(lost, lik: {T.leftWrist: 0.1}), t(30));
      expect(
        (at(late, T.leftWrist) - j[T.leftWrist]!).distance,
        greaterThan(8),
      );
    });
  });
}
