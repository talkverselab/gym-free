/// Things you do outside the gym that still count as training.
///
/// These sit next to the split rather than inside it: they get their own day
/// in the week, and their minutes count toward the ACSM weekly aerobic target
/// (150 min moderate, more when the goal is weight loss).
library;

import 'package:flutter/material.dart';

/// Roughly how hard the activity is, which is what decides whether its minutes
/// count fully toward the aerobic target.
enum SideIntensity {
  /// Light — walking pace. Counts at half value.
  light,

  /// Moderate — you can talk but not sing. The ACSM reference intensity.
  moderate,

  /// Vigorous — talking is hard. ACSM counts one minute as two.
  vigorous,
}

class SideActivityDef {
  final String id;
  final String nameKo;
  final String nameEn;
  final String descKo;
  final String descEn;

  /// Typical session length in minutes, used as the default.
  final int defaultMinutes;

  final SideIntensity intensity;

  /// Must be a constant icon: release builds tree-shake the icon font and
  /// refuse icons built from a runtime codepoint.
  final IconData icon;

  const SideActivityDef({
    required this.id,
    required this.nameKo,
    required this.nameEn,
    required this.descKo,
    required this.descEn,
    required this.defaultMinutes,
    required this.intensity,
    required this.icon,
  });

  String name(bool ko) => ko ? nameKo : nameEn;

  String desc(bool ko) => ko ? descKo : descEn;

  /// ACSM counts vigorous minutes double and light minutes half.
  double get aerobicWeight => switch (intensity) {
        SideIntensity.light => 0.5,
        SideIntensity.moderate => 1.0,
        SideIntensity.vigorous => 2.0,
      };
}

const List<SideActivityDef> kSideActivities = [
  SideActivityDef(
    id: 'hiking',
    nameKo: '등산',
    nameEn: 'Hiking',
    descKo: '오르막이 하체와 심폐를 같이 씁니다. 내리막에서 무릎이 부담을 받으니 보폭을 줄이세요.',
    descEn: 'Climbing works the legs and the heart together. Shorten your stride on the way down to spare the knees.',
    defaultMinutes: 180,
    intensity: SideIntensity.vigorous,
    icon: Icons.terrain,
  ),
  SideActivityDef(
    id: 'climbing_indoor',
    nameKo: '실내 클라이밍',
    nameEn: 'Indoor climbing',
    descKo: '볼더링·리드 등 암장 운동. 등·팔·악력과 코어를 씁니다. 당기기 운동과 겹치니 등 운동일과 붙이지 않는 편이 낫습니다.',
    descEn: 'Bouldering or lead at the gym. Back, arms, grip and core; it overlaps with pulling work, so keep it off your back day.',
    defaultMinutes: 90,
    intensity: SideIntensity.vigorous,
    icon: Icons.hiking,
  ),
  SideActivityDef(
    id: 'climbing_outdoor',
    nameKo: '야외 클라이밍',
    nameEn: 'Outdoor climbing',
    descKo: '자연 암벽. 접근 산행까지 더해져 하루가 길고 강도가 높습니다. 다음 날은 등·팔을 쉬게 하세요.',
    descEn: 'Real rock. With the approach hike it is a long, hard day; rest the back and arms the day after.',
    defaultMinutes: 240,
    intensity: SideIntensity.vigorous,
    icon: Icons.landscape,
  ),
  SideActivityDef(
    id: 'running',
    nameKo: '야외 러닝',
    nameEn: 'Outdoor running',
    descKo: '대화는 되지만 노래는 힘든 속도가 중강도입니다. 하체 운동 다음 날은 짧게 가세요.',
    descEn: 'Moderate means you can talk but not sing. Keep it short the day after leg training.',
    defaultMinutes: 40,
    intensity: SideIntensity.vigorous,
    icon: Icons.directions_run,
  ),
  SideActivityDef(
    id: 'walking',
    nameKo: '빠르게 걷기',
    nameEn: 'Brisk walking',
    descKo: '회복에 가장 무난합니다. 운동한 다음 날 가볍게 걸으면 근육통이 덜합니다.',
    descEn: 'The gentlest option. An easy walk the day after training eases soreness.',
    defaultMinutes: 40,
    intensity: SideIntensity.moderate,
    icon: Icons.directions_walk,
  ),
  SideActivityDef(
    id: 'cycling',
    nameKo: '자전거',
    nameEn: 'Cycling',
    descKo: '무릎 부담이 적어 러닝 대신 쓰기 좋습니다. 안장이 낮으면 무릎이 아픕니다.',
    descEn: 'Easier on the knees than running. A saddle set too low is what makes knees ache.',
    defaultMinutes: 60,
    intensity: SideIntensity.moderate,
    icon: Icons.directions_bike,
  ),
  SideActivityDef(
    id: 'swimming',
    nameKo: '수영',
    nameEn: 'Swimming',
    descKo: '관절 부담이 거의 없는 전신 운동입니다. 어깨를 많이 쓰니 어깨 운동일과 겹치지 않게 하세요.',
    descEn: 'Full body with almost no joint load. It leans on the shoulders, so keep it off your shoulder day.',
    defaultMinutes: 50,
    intensity: SideIntensity.vigorous,
    icon: Icons.pool,
  ),
  SideActivityDef(
    id: 'badminton',
    nameKo: '배드민턴 · 테니스',
    nameEn: 'Badminton / tennis',
    descKo: '방향 전환이 많아 발목과 무릎을 씁니다. 시작 전 준비운동을 꼭 하세요.',
    descEn: 'Lots of direction changes load the ankles and knees. Warm up before you start.',
    defaultMinutes: 60,
    intensity: SideIntensity.vigorous,
    icon: Icons.sports_tennis,
  ),
  SideActivityDef(
    id: 'ballgame',
    nameKo: '축구 · 농구',
    nameEn: 'Football / basketball',
    descKo: '강도가 들쭉날쭉해 피로가 큽니다. 다음 날 하체 운동은 피하는 게 좋습니다.',
    descEn: 'The stop-start intensity is tiring. Avoid training legs the next day.',
    defaultMinutes: 90,
    intensity: SideIntensity.vigorous,
    icon: Icons.sports_soccer,
  ),
  SideActivityDef(
    id: 'dance',
    nameKo: '댄스',
    nameEn: 'Dance',
    descKo: '줌바·K팝 댄스·에어로빅처럼 음악에 맞춰 계속 움직이면 중~고강도 유산소가 됩니다. 하체 운동 다음 날은 점프 동작을 줄이세요.',
    descEn: 'Zumba, K-pop or aerobics — moving to music without stopping is moderate-to-vigorous cardio. Go easy on jumps the day after legs.',
    defaultMinutes: 45,
    intensity: SideIntensity.moderate,
    icon: Icons.music_note,
  ),
  SideActivityDef(
    id: 'yoga',
    nameKo: '요가 · 스트레칭',
    nameEn: 'Yoga / stretching',
    descKo: '유연성과 회복을 돕습니다. 유산소 시간에는 거의 잡히지 않지만 쉬는 날에 좋습니다.',
    descEn: 'Helps flexibility and recovery. It barely counts as aerobic work, but it is a good rest-day filler.',
    defaultMinutes: 30,
    intensity: SideIntensity.light,
    icon: Icons.self_improvement,
  ),
  SideActivityDef(
    id: 'jumprope',
    nameKo: '줄넘기',
    nameEn: 'Jump rope',
    descKo: '짧은 시간에 심박이 크게 오릅니다. 종아리와 발목에 충격이 있으니 딱딱한 바닥은 피하세요.',
    descEn: 'Spikes your heart rate fast. Hard on the calves and ankles, so avoid concrete.',
    defaultMinutes: 20,
    intensity: SideIntensity.vigorous,
    icon: Icons.bolt,
  ),
];

SideActivityDef? sideActivityById(String id) {
  // 'climbing' was split into indoor / outdoor on 2026-09-14; old logs keep
  // the old id and read as indoor
  final key = id == 'climbing' ? 'climbing_indoor' : id;
  for (final a in kSideActivities) {
    if (a.id == key) return a;
  }
  return null;
}
