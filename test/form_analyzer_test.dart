import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:gym_free/logic/coach_script.dart';
import 'package:gym_free/logic/form_analyzer.dart';
import 'package:gym_free/models/coach_card.dart';
import 'package:gym_free/models/models.dart';

typedef T = PoseLandmarkType;

Pose pose(Map<T, (double, double)> pts) => Pose(landmarks: {
      for (final e in pts.entries)
        e.key: PoseLandmark(type: e.key, x: e.value.$1, y: e.value.$2, z: 0, likelihood: 0.95)
    });

/// Front view of a squat. [bend] 0 = standing, 1 = deep. [kneesIn] pulls the
/// knees toward each other.
Pose frontSquat(double bend, {double kneesIn = 0}) {
  final drop = bend * 110;
  // caving knees travel inward instead of out
  final kneeHalf = 50 + (kneesIn > 0 ? -kneesIn * 38 : bend * 40);
  return pose({
    T.leftShoulder: (250, 200 + drop), T.rightShoulder: (150, 200 + drop),
    T.leftHip: (235, 340 + drop), T.rightHip: (165, 340 + drop),
    // knees swing out sideways as they bend so the 2D knee angle closes
    T.leftKnee: (200 + kneeHalf, 440 + drop * 0.5),
    T.rightKnee: (200 - kneeHalf, 440 + drop * 0.5),
    T.leftAnkle: (250, 560), T.rightAnkle: (150, 560),
  });
}

/// Side view of a plank; [hip] moves the hips down (+) or up (-).
Pose sidePlank(double hip) => pose({
      T.leftShoulder: (100, 300), T.rightShoulder: (102, 300),
      T.leftHip: (300, 310 + hip), T.rightHip: (302, 310 + hip),
      T.leftAnkle: (520, 320), T.rightAnkle: (522, 320),
      T.leftEar: (60, 290),
    });

const squat = RepSpec(joint: TrackJoint.knee, downAngle: 110, upAngle: 160);

void main() {
  final t0 = DateTime(2026, 1, 1);
  DateTime at(int ms) => t0.add(Duration(milliseconds: ms));

  /// Runs [n] squats of [secPerRep] going down to [bend].
  FormAnalyzer run(Set<FormCheck> checks, {double bend = 1, double kneesIn = 0, int n = 3, double secPerRep = 2.4}) {
    final a = FormAnalyzer(checks: checks, spec: squat)..startSet(t0);
    var ms = 0;
    final step = (secPerRep * 1000 / 24).round();
    for (var r = 0; r < n; r++) {
      for (var i = 0; i <= 24; i++) {
        final b = bend * (1 - (i - 12).abs() / 12);
        a.onFrame(frontSquat(b, kneesIn: kneesIn * b), at(ms));
        ms += step;
      }
      a.onRep(at(ms));
    }
    return a;
  }

  test('clean squats raise nothing', () {
    final a = run({FormCheck.depth, FormCheck.kneeValgus, FormCheck.tempoFast, FormCheck.lockout});
    expect(a.counts, isEmpty);
    expect(a.cleanStreak, 3);
  });

  test('shallow squats are flagged as depth', () {
    final a = run({FormCheck.depth}, bend: 0.25);
    expect(a.counts[FormCheck.depth], 3);
  });

  test('knees caving in at the bottom', () {
    final a = run({FormCheck.kneeValgus}, kneesIn: 1);
    expect(a.counts[FormCheck.kneeValgus], greaterThanOrEqualTo(2));
  });

  test('rushed reps are flagged after two in a row', () {
    final a = run({FormCheck.tempoFast}, secPerRep: 0.8, n: 4);
    expect(a.counts[FormCheck.tempoFast], greaterThanOrEqualTo(1));
  });

  test('a check that is not listed is never raised', () {
    final a = run({FormCheck.lockout}, bend: 0.25, kneesIn: 1);
    expect(a.counts.containsKey(FormCheck.depth), isFalse);
    expect(a.counts.containsKey(FormCheck.kneeValgus), isFalse);
  });

  test('plank: sagging hips need to last, then count once', () {
    final a = FormAnalyzer(checks: {FormCheck.hipSag, FormCheck.hipPike}, hold: true)..startSet(t0);
    for (var ms = 0; ms < 2000; ms += 100) {
      a.onFrame(sidePlank(0), at(ms));
    }
    expect(a.counts, isEmpty);
    a.onFrame(sidePlank(50), at(2000));
    a.onFrame(sidePlank(50), at(2300)); // a blip
    a.onFrame(sidePlank(0), at(2400));
    expect(a.counts, isEmpty);
    for (var ms = 2500; ms < 4000; ms += 100) {
      a.onFrame(sidePlank(50), at(ms));
    }
    expect(a.counts[FormCheck.hipSag], 1);
    expect(a.take(), [FormCheck.hipSag]);
    expect(a.take(), isEmpty);
  });

  test('plank: hips too high is pike, not sag', () {
    final a = FormAnalyzer(checks: {FormCheck.hipSag, FormCheck.hipPike}, hold: true)..startSet(t0);
    for (var ms = 0; ms < 2000; ms += 100) {
      a.onFrame(sidePlank(-70), at(ms));
    }
    expect(a.counts.keys, [FormCheck.hipPike]);
  });

  group('coach script', () {
    final card = CoachCard.fromJson({
      'id': 'squat',
      'summary': {'ko': '엉덩이를 뒤로 빼며 앉았다 일어납니다.', 'en': 'Sit back and stand.'},
      'check': {
        'posture': {'ko': '무릎은 발끝 방향', 'en': 'Knees follow toes'},
        'breath': {'ko': '내려갈 때 들이쉬고 올라올 때 내쉽니다', 'en': 'In down, out up'},
      },
      'cues': [
        {'ko': '가슴 펴고', 'en': 'Chest up'},
        {'ko': '발바닥 전체로', 'en': 'Whole foot'},
      ],
      'faults': [
        {'check': 'knee_valgus', 'ko': '무릎이 모였어요. 벌리세요.', 'en': 'Knees out.'},
      ],
    });

    test('focus is what was missed last time, and the intro says so', () {
      final s = CoachScript(card: card, ko: true, lastSelf: {'posture': 0, 'breath': 1});
      expect(s.focus, CheckKey.breath);
      expect(s.intro('스쿼트'), contains('호흡'));
      expect(CoachScript(card: card, ko: true).focus, isNull);
    });

    test('a fault is corrected, but not nagged', () {
      final s = CoachScript(card: card, ko: true)..startSet();
      expect(s.onFaults([FormCheck.kneeValgus], at(0)), contains('무릎'));
      expect(s.onFaults([FormCheck.kneeValgus], at(3000)), isNull); // too soon
      expect(s.onFaults([FormCheck.kneeValgus], at(16000)), isNotNull);
      expect(s.onFaults([FormCheck.kneeValgus], at(40000)), isNull); // twice a set
      expect(s.onFaults([FormCheck.depth], at(60000)), isNull); // no text for it
    });

    test('cues rotate between reps and praise comes once', () {
      final s = CoachScript(card: card, ko: true)..startSet();
      expect(s.onRep(1, 1, at(0)), isNull);
      expect(s.onRep(2, 2, at(2000)), '가슴 펴고');
      expect(s.onRep(3, 3, at(4000)), isNull);
      expect(s.onRep(5, 5, at(12000)), contains('좋아요'));
      expect(s.onRep(6, 6, at(20000)), '발바닥 전체로');
    });

    test('set end names the most frequent fault', () {
      final s = CoachScript(card: card, ko: true);
      expect(s.setEnd({FormCheck.kneeValgus: 3}, lastSet: false), contains('무릎'));
      expect(s.setEnd({}, lastSet: true), contains('좋았어요'));
    });
  });
}
