import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Body segments measured at the body check. Every length is kept as a share
/// of the standing nose-to-ankle height, so it is the same number in any
/// frame, at any distance and in any clothes.
enum Seg { shoulderW, hipW, torso, upperArm, forearm, thigh, shin }

/// Starting proportions before a body check, by sex. Shares of nose-to-ankle
/// height, worked out from textbook segment tables (Drillis & Contini 1966,
/// de Leva 1996) for the joint centres the pose model reports. They are a
/// population average, not this member: the body check replaces them.
const Map<String, Map<Seg, double>> kDefaultSegs = {
  'm': {
    Seg.shoulderW: 0.245,
    Seg.hipW: 0.110,
    Seg.torso: 0.320,
    Seg.upperArm: 0.205,
    Seg.forearm: 0.165,
    Seg.thigh: 0.275,
    Seg.shin: 0.275,
  },
  'f': {
    Seg.shoulderW: 0.225,
    Seg.hipW: 0.120,
    Seg.torso: 0.315,
    Seg.upperArm: 0.200,
    Seg.forearm: 0.158,
    Seg.thigh: 0.280,
    Seg.shin: 0.270,
  },
};

/// What the body check learned about one member.
class BodyProfile {
  /// 'm' | 'f' — picks the starting proportions and the trunk shape.
  final String sex;
  final DateTime? capturedAt;

  /// Measured segment shares; missing ones fall back to the sex default.
  final Map<Seg, double> seg;

  /// Where the member moved a body point: id -> (along, across) in that
  /// point's own frame, so the fix follows the body in every pose.
  final Map<String, (double, double)> adjust;

  /// Standing knee gap over ankle gap. Knees that sit close together when
  /// standing are not caving in.
  final double? kneeRatio;

  /// Standing ear-shoulder-hip angle seen from the side (degrees).
  final double? headAngle;

  /// How many points the member corrected by hand.
  final int edited;

  const BodyProfile({
    required this.sex,
    this.capturedAt,
    this.seg = const {},
    this.adjust = const {},
    this.kneeRatio,
    this.headAngle,
    this.edited = 0,
  });

  factory BodyProfile.standard(String sex) =>
      BodyProfile(sex: sex == 'f' ? 'f' : 'm');

  bool get measured => capturedAt != null;

  double of(Seg s) => seg[s] ?? kDefaultSegs[sex]![s]!;

  /// Measured share over the average for this sex (1.0 = average).
  double versusAverage(Seg s) => of(s) / kDefaultSegs[sex]![s]!;

  /// Segments far enough from the average that a wrong point is more likely
  /// than an unusual body — shown to the member to check.
  List<Seg> get doubtful => [
    for (final s in seg.keys)
      if ((versusAverage(s) - 1).abs() > 0.30) s,
  ];

  /// Length in cm, from the member's height. Nose-to-ankle is about 89 % of
  /// standing height.
  double cm(Seg s, double heightCm) => of(s) * 0.89 * heightCm;

  BodyProfile copyWith({
    Map<Seg, double>? seg,
    Map<String, (double, double)>? adjust,
    int? edited,
  }) => BodyProfile(
    sex: sex,
    capturedAt: capturedAt,
    seg: seg ?? this.seg,
    adjust: adjust ?? this.adjust,
    kneeRatio: kneeRatio,
    headAngle: headAngle,
    edited: edited ?? this.edited,
  );

  Map<String, dynamic> toJson() => {
    'sex': sex,
    if (capturedAt != null) 'at': capturedAt!.toIso8601String(),
    'seg': {for (final e in seg.entries) e.key.name: e.value},
    'adjust': {
      for (final e in adjust.entries) e.key: [e.value.$1, e.value.$2],
    },
    if (kneeRatio != null) 'knee': kneeRatio,
    if (headAngle != null) 'head': headAngle,
    'edited': edited,
  };

  factory BodyProfile.fromJson(Map<String, dynamic> j) => BodyProfile(
    sex: j['sex'] == 'f' ? 'f' : 'm',
    capturedAt: DateTime.tryParse(j['at'] as String? ?? ''),
    seg: {
      for (final e in ((j['seg'] as Map?) ?? const {}).entries)
        for (final s in Seg.values)
          if (s.name == e.key) s: (e.value as num).toDouble(),
    },
    adjust: {
      for (final e in ((j['adjust'] as Map?) ?? const {}).entries)
        e.key as String: (
          ((e.value as List)[0] as num).toDouble(),
          ((e.value as List)[1] as num).toDouble(),
        ),
    },
    kneeRatio: (j['knee'] as num?)?.toDouble(),
    headAngle: (j['head'] as num?)?.toDouble(),
    edited: (j['edited'] as num?)?.toInt() ?? 0,
  );

  static const _key = 'body.profile';

  static Future<BodyProfile?> load() async {
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw == null) return null;
      return BodyProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  Future<void> save() async => (await SharedPreferences.getInstance())
      .setString(_key, jsonEncode(toJson()));

  static Future<void> clear() async =>
      (await SharedPreferences.getInstance()).remove(_key);
}
