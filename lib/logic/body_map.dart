import 'dart:ui';

import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../models/body_profile.dart';

typedef _T = PoseLandmarkType; // short name used throughout this file

enum BodyLayer { joint, trunk, muscle }

/// One named place on the body, defined on a line between two anchors:
/// [t] of the way from [a] to [b], then [across] of that line's length out
/// to the side (plus = away from the body's midline). Because it is tied to
/// the skeleton and not to pixels, it lands on the same place in any pose.
class BodyPointDef {
  final String id;
  final String ko;
  final String en;
  final BodyLayer layer;
  final String a;
  final String b;
  final double t;
  final double across;

  /// Values for women where the shape differs (waist, pelvis, chest).
  final double? tF;
  final double? acrossF;

  const BodyPointDef(
    this.id,
    this.ko,
    this.en,
    this.layer,
    this.a,
    this.b,
    this.t, [
    this.across = 0,
    this.tF,
    this.acrossF,
  ]);
}

const _m = BodyLayer.muscle;
const _k = BodyLayer.trunk;

/// Centre-line points. Anchors: SM = between the shoulders, HM = between the
/// hips, EM = between the ears.
const List<BodyPointDef> _centre = [
  BodyPointDef('neck', '목', 'Neck', _k, 'SM', 'EM', 0.45),
  BodyPointDef(
    'c7',
    '목뼈 아래(경추 7번)',
    'Base of neck (C7)',
    _k,
    'SM',
    'HM',
    -0.06,
  ),
  BodyPointDef('sternum', '가슴뼈', 'Sternum', _k, 'SM', 'HM', 0.22),
  BodyPointDef('t6', '등 가운데(흉추)', 'Mid back (thoracic)', _k, 'SM', 'HM', 0.36),
  BodyPointDef('t12', '등허리 경계', 'Thoracolumbar junction', _k, 'SM', 'HM', 0.60),
  BodyPointDef('navel', '배꼽', 'Navel', _k, 'SM', 'HM', 0.79, 0, 0.77),
  BodyPointDef('l3', '허리(요추)', 'Lower back (lumbar)', _k, 'SM', 'HM', 0.82),
  BodyPointDef('sacrum', '엉치(천골)', 'Sacrum', _k, 'SM', 'HM', 1.04),
  BodyPointDef('abs', '복직근', 'Rectus abdominis', _m, 'SM', 'HM', 0.62),
];

/// Points that exist on both sides; `{s}` becomes L or R. Anchors `S`, `E`,
/// `W`, `H`, `K`, `A` are that side's shoulder, elbow, wrist, hip, knee,
/// ankle.
const List<BodyPointDef> _sided = [
  // trunk outline — where men and women differ most
  BodyPointDef('chest', '가슴', 'Chest', _k, 'S', 'H', 0.26, -0.14, 0.28, -0.13),
  BodyPointDef(
    'rib',
    '갈비 아래',
    'Lower ribs',
    _k,
    'S',
    'H',
    0.50,
    -0.02,
    0.48,
    -0.05,
  ),
  BodyPointDef(
    'waist',
    '허리 옆',
    'Waist',
    _k,
    'S',
    'H',
    0.70,
    -0.05,
    0.64,
    -0.11,
  ),
  BodyPointDef(
    'iliac',
    '골반 위(장골능)',
    'Top of pelvis',
    _k,
    'S',
    'H',
    0.88,
    0.03,
    0.87,
    0.07,
  ),
  BodyPointDef(
    'troch',
    '엉덩이 옆(대전자)',
    'Side of hip',
    _k,
    'S',
    'H',
    1.06,
    0.06,
    1.06,
    0.10,
  ),
  BodyPointDef('scapula', '날개뼈', 'Shoulder blade', _k, 'S', 'H', 0.20, -0.16),
  // muscles
  BodyPointDef('trap', '승모근 위', 'Upper trapezius', _m, 'S', 'NECK', 0.45),
  BodyPointDef('delt', '삼각근', 'Deltoid', _m, 'S', 'E', 0.14, 0.10),
  BodyPointDef('pec', '대흉근', 'Pectoralis major', _m, 'S', 'STERNUM', 0.45),
  BodyPointDef('biceps', '이두근', 'Biceps', _m, 'S', 'E', 0.55, -0.10),
  BodyPointDef('triceps', '삼두근', 'Triceps', _m, 'S', 'E', 0.50, 0.12),
  BodyPointDef('forearm', '전완근', 'Forearm', _m, 'E', 'W', 0.32),
  BodyPointDef('lat', '광배근', 'Latissimus dorsi', _m, 'S', 'H', 0.45, 0.04),
  BodyPointDef('erector', '척추기립근', 'Erector spinae', _m, 'S', 'H', 0.74, -0.24),
  BodyPointDef('oblique', '복사근', 'Obliques', _m, 'S', 'H', 0.70, -0.12),
  BodyPointDef('glutemed', '중둔근', 'Gluteus medius', _m, 'S', 'H', 0.93, 0.03),
  BodyPointDef('glutemax', '대둔근', 'Gluteus maximus', _m, 'H', 'K', 0.06, 0.02),
  BodyPointDef('hipflex', '장요근', 'Hip flexors', _m, 'H', 'K', 0.07, -0.12),
  BodyPointDef('adductor', '내전근', 'Adductors', _m, 'H', 'K', 0.32, -0.16),
  BodyPointDef('quad', '대퇴사두근', 'Quadriceps', _m, 'H', 'K', 0.52, 0.04),
  BodyPointDef('hamstring', '햄스트링', 'Hamstrings', _m, 'H', 'K', 0.56, -0.06),
  BodyPointDef('calf', '종아리', 'Calf', _m, 'K', 'A', 0.30, -0.06),
  BodyPointDef(
    'tibialis',
    '정강이 앞',
    'Tibialis anterior',
    _m,
    'K',
    'A',
    0.36,
    0.06,
  ),
];

/// The joints shown and editable at the body check (face and finger points
/// are left out: nothing in the analysis uses them).
const Map<PoseLandmarkType, (String, String)> kJointNames = {
  _T.nose: ('코', 'Nose'),
  _T.leftEar: ('왼쪽 귀', 'Left ear'),
  _T.rightEar: ('오른쪽 귀', 'Right ear'),
  _T.leftShoulder: ('왼쪽 어깨', 'Left shoulder'),
  _T.rightShoulder: ('오른쪽 어깨', 'Right shoulder'),
  _T.leftElbow: ('왼쪽 팔꿈치', 'Left elbow'),
  _T.rightElbow: ('오른쪽 팔꿈치', 'Right elbow'),
  _T.leftWrist: ('왼쪽 손목', 'Left wrist'),
  _T.rightWrist: ('오른쪽 손목', 'Right wrist'),
  _T.leftHip: ('왼쪽 고관절', 'Left hip'),
  _T.rightHip: ('오른쪽 고관절', 'Right hip'),
  _T.leftKnee: ('왼쪽 무릎', 'Left knee'),
  _T.rightKnee: ('오른쪽 무릎', 'Right knee'),
  _T.leftAnkle: ('왼쪽 발목', 'Left ankle'),
  _T.rightAnkle: ('오른쪽 발목', 'Right ankle'),
  _T.leftHeel: ('왼쪽 뒤꿈치', 'Left heel'),
  _T.rightHeel: ('오른쪽 뒤꿈치', 'Right heel'),
  _T.leftFootIndex: ('왼쪽 발끝', 'Left toes'),
  _T.rightFootIndex: ('오른쪽 발끝', 'Right toes'),
};

/// A body point placed on one frame.
class BodyPoint {
  final BodyPointDef def;

  /// Unique id: the def id, plus `_L` / `_R` for sided points.
  final String id;
  final Offset at;

  /// The frame it was placed in, for turning a drag into an adjustment.
  final Offset along;
  final Offset out;
  const BodyPoint(this.def, this.id, this.at, this.along, this.out);

  String name(bool ko) {
    final n = ko ? def.ko : def.en;
    if (id.endsWith('_L')) return ko ? '왼쪽 $n' : 'Left $n';
    if (id.endsWith('_R')) return ko ? '오른쪽 $n' : 'Right $n';
    return n;
  }

  /// The adjustment a drag by [delta] (same units as [at]) adds.
  (double, double) dragToAdjust(Offset delta) {
    final len = along.distance;
    if (len < 1e-6) return (0, 0);
    final dt = (delta.dx * along.dx + delta.dy * along.dy) / (len * len);
    final da = (delta.dx * out.dx + delta.dy * out.dy) / (len * len);
    return (dt, da);
  }
}

/// Places every trunk and muscle point on a set of joints.
class BodyMap {
  /// How many points one fully visible body carries: joints + derived.
  static int get total =>
      kJointNames.length + _centre.length + _sided.length * 2;

  /// [joints] maps landmark type to a position in any consistent unit
  /// (pixels or 0..1). Points whose anchors are missing are skipped.
  static List<BodyPoint> place(
    Map<PoseLandmarkType, Offset> joints,
    BodyProfile profile, {
    BodyLayer? layer,
  }) {
    final f = profile.sex == 'f';
    Offset? mid(_T a, _T b) {
      final pa = joints[a], pb = joints[b];
      return pa == null || pb == null ? null : (pa + pb) / 2;
    }

    final sm = mid(_T.leftShoulder, _T.rightShoulder);
    final hm = mid(_T.leftHip, _T.rightHip);
    final anchors = <String, Offset?>{
      'SM': sm,
      'HM': hm,
      'EM': mid(_T.leftEar, _T.rightEar) ?? joints[_T.nose],
    };
    final centre = sm == null || hm == null ? null : (sm + hm) / 2;
    final out = <BodyPoint>[];

    BodyPoint? make(BodyPointDef d, String id, Offset? a, Offset? b) {
      if (a == null || b == null) return null;
      final along = b - a;
      var side = Offset(-along.dy, along.dx);
      // plus = away from the midline; undecided when the body is side-on
      if (centre != null) {
        final away = a - centre;
        if (side.dx * away.dx + side.dy * away.dy < 0) side = -side;
      }
      final adj = profile.adjust[id] ?? (0.0, 0.0);
      final t = (f ? d.tF ?? d.t : d.t) + adj.$1;
      final ac = (f ? d.acrossF ?? d.across : d.across) + adj.$2;
      return BodyPoint(d, id, a + along * t + side * ac, along, side);
    }

    for (final d in _centre) {
      final p = make(d, d.id, anchors[d.a], anchors[d.b]);
      if (p == null) continue;
      anchors[d.id.toUpperCase()] = p.at;
      if (layer == null || d.layer == layer) out.add(p);
    }
    for (final left in [true, false]) {
      final s = <String, Offset?>{
        'S': joints[left ? _T.leftShoulder : _T.rightShoulder],
        'E': joints[left ? _T.leftElbow : _T.rightElbow],
        'W': joints[left ? _T.leftWrist : _T.rightWrist],
        'H': joints[left ? _T.leftHip : _T.rightHip],
        'K': joints[left ? _T.leftKnee : _T.rightKnee],
        'A': joints[left ? _T.leftAnkle : _T.rightAnkle],
        'NECK': anchors['NECK'],
        'STERNUM': anchors['STERNUM'],
      };
      for (final d in _sided) {
        if (layer != null && d.layer != layer) continue;
        final p = make(d, '${d.id}_${left ? 'L' : 'R'}', s[d.a], s[d.b]);
        if (p != null) out.add(p);
      }
    }
    return out;
  }
}
