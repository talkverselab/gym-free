import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/side_activities.dart';
import '../data/storage.dart';
import '../logic/rotation.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import 'history_screen.dart';
import 'profile_screen.dart';
import 'schedule_common.dart';
import 'trainers_screen.dart';

/// 나 — how it is going, in numbers that need no explaining: the streak, this
/// week against the goal, eight weeks of bars, and the last few entries.
/// Settings and the full history are one tap further.
class MeScreen extends StatefulWidget {
  const MeScreen({super.key});

  @override
  State<MeScreen> createState() => MeScreenState();
}

class MeScreenState extends State<MeScreen> {
  UserProfile? _profile;
  List<WorkoutSession> _sessions = const [];
  List<PerformanceLog> _logs = const [];
  bool _loaded = false;

  DateTime get _today => dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    final profile = await Storage.loadProfile();
    final sessions = await Storage.loadSessions();
    final logs = await Storage.loadLogs();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _sessions = sessions;
      _logs = logs;
      _loaded = true;
    });
  }

  Future<void> _push(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    reload();
  }

  /// Days trained in each of the last [n] Monday-based weeks, oldest first.
  static List<int> weeklyCounts(
      DateTime today, Iterable<PerformanceLog> logs, int n) {
    final monday = today.subtract(Duration(days: today.weekday - 1));
    final out = List<int>.filled(n, 0);
    for (final l in logs) {
      if (!Rotation.trained(l)) continue;
      final d = dateOnly(l.date);
      final lm = d.subtract(Duration(days: d.weekday - 1));
      final back = (monday.difference(lm).inHours / (24 * 7)).round();
      if (back >= 0 && back < n) out[n - 1 - back]++;
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final byDate = {for (final l in _logs) l.dateKey: l};
    final todayLog = byDate[dateKeyOf(_today)];
    final streak = Rotation.streakBefore(_today, byDate) +
        (todayLog != null && Rotation.trained(todayLog) ? 1 : 0);
    final goal =
        (_profile?.daysPerWeek ?? 3).clamp(1, ScheduleConfig.sessionsPerWeek);
    final week = Rotation.sessionsInWindow(_today, byDate);
    final workouts = _logs.where(Rotation.trained).length;
    final reps = _sessions.fold(0, (a, s) => a + s.totalReps);
    final weeks = weeklyCounts(_today, _logs, 8);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: reload,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(S.t('tabMe'),
                        style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                            letterSpacing: -0.5)),
                  ),
                  IconButton(
                    tooltip: S.t('meSettings'),
                    icon: const Icon(Icons.settings_outlined),
                    onPressed: () => _push(const ProfileScreen()),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _stat('$streak', S.t('meDays'), S.t('meStreak'),
                      streak > 0 ? GfColors.neon : GfColors.text),
                  const SizedBox(width: 10),
                  _stat('$week', '/$goal', S.t('meThisWeek'),
                      week >= goal ? GfColors.neon : GfColors.text),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _stat('$workouts', S.t('meTimes'), S.t('meAllSessions'),
                      GfColors.text),
                  const SizedBox(width: 10),
                  _stat(NumberFormat.decimalPattern().format(reps),
                      S.t('meTimes'), S.t('meAllReps'), GfColors.text),
                ],
              ),
              const SizedBox(height: 22),
              _weeksChart(weeks, goal),
              const SizedBox(height: 22),
              _recent(),
              const SizedBox(height: 16),
              _row(Icons.history, S.t('meAllHistory'),
                  () => _push(const HistoryScreen())),
              _row(Icons.people_alt_outlined, S.t('trFindTitle'),
                  () => _push(const TrainersScreen())),
              _row(Icons.settings_outlined, S.t('meSettings'),
                  () => _push(const ProfileScreen())),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stat(String value, String unit, String label, Color color) =>
      Expanded(
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(
              color: GfColors.surface,
              borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(
                      color: GfColors.textDim,
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 6),
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(value,
                        style: TextStyle(
                            color: color,
                            fontSize: 30,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(width: 3),
                    Text(unit,
                        style: const TextStyle(
                            color: GfColors.textDim,
                            fontSize: 14,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ],
          ),
        ),
      );

  /// One bar per week; the dashed line is the weekly goal.
  Widget _weeksChart(List<int> weeks, int goal) {
    final top = [goal, ...weeks].reduce((a, b) => a > b ? a : b).clamp(1, 7);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Text(S.t('meWeeks'),
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
            const SizedBox(width: 8),
            Text(S.t('meWeeksSub'),
                style: const TextStyle(color: GfColors.textDim, fontSize: 12)),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 120,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (var i = 0; i < weeks.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(weeks[i] == 0 ? '' : '${weeks[i]}',
                            style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: i == weeks.length - 1
                                    ? GfColors.text
                                    : GfColors.textDim)),
                        const SizedBox(height: 4),
                        Container(
                          height: 4 + 84 * weeks[i] / top,
                          decoration: BoxDecoration(
                            color: weeks[i] == 0
                                ? GfColors.surfaceHi
                                : weeks[i] >= goal
                                    ? GfColors.neon
                                    : GfColors.neon.withValues(alpha: 0.45),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _recent() {
    final ko = S.isKo;
    final df = DateFormat(ko ? 'M월 d일 (E)' : 'MMM d (E)', ko ? 'ko' : 'en');
    final bySession = {for (final s in _sessions) dateKeyOf(s.date): s};
    final logs = [..._logs]..sort((a, b) => b.date.compareTo(a.date));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(S.t('meRecent'),
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        if (logs.isEmpty)
          Text(S.t('meNoRecent'),
              style: const TextStyle(color: GfColors.textDim, height: 1.5)),
        for (final l in logs.take(5))
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: l.isSide
                          ? GfColors.cyan
                          : l.skipped
                              ? GfColors.danger
                              : statusColor(l.status)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          l.isSide
                              ? (sideActivityById(l.sideActivityId ?? '')
                                      ?.name(ko) ??
                                  S.t('sideActivity'))
                              : S.t(l.titleKey),
                          style: const TextStyle(
                              fontSize: 15, fontWeight: FontWeight.w800)),
                      Text(df.format(l.date),
                          style: const TextStyle(
                              color: GfColors.textDim, fontSize: 12)),
                    ],
                  ),
                ),
                Text(
                    l.isSide
                        ? '${l.cardioMin}${S.t('minutes')}'
                        : bySession[l.dateKey] != null
                            ? '${bySession[l.dateKey]!.totalReps}${S.t('meTimes')} · ${bySession[l.dateKey]!.totalDurationSec ~/ 60}${S.t('minutes')}'
                            : '${(l.adherence * 100).round()}%',
                    style: const TextStyle(
                        color: GfColors.textDim,
                        fontSize: 13,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _row(IconData icon, String label, VoidCallback onTap) => InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Row(
            children: [
              Icon(icon, size: 20, color: GfColors.textDim),
              const SizedBox(width: 14),
              Expanded(
                child: Text(label,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w700)),
              ),
              const Icon(Icons.chevron_right, color: GfColors.textDim),
            ],
          ),
        ),
      );
}
