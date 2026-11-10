import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/side_activities.dart';
import '../data/storage.dart';
import '../logic/rotation.dart';
import '../logic/schedule_bridge.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import 'exercise_detail_screen.dart';
import 'exercise_swap.dart';
import 'manual_log_screen.dart';
import 'profile_screen.dart';
import 'schedule_common.dart';
import 'schedule_setup_screen.dart';
import 'session_screen.dart';

/// Home: today's session from the ACSM rotation and the button that starts
/// the camera. Same source of truth as the schedule tab — finishing a camera
/// session here logs the day there.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  UserProfile? _profile;
  TrainingSchedule? _schedule;
  ExercisePrefs _prefs = const ExercisePrefs();
  Map<String, PerformanceLog> _logs = {};
  // "train anyway" on a rest / side day shows the strength session instead
  bool _trainAnyway = false;

  DateTime get _today => dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    final profile = await Storage.loadProfile();
    final schedule = await Storage.loadSchedule();
    final logs = await Storage.recentLogs(days: 30);
    final prefs = await Storage.loadExercisePrefs();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _schedule = schedule;
      _prefs = prefs;
      _logs = {for (final l in logs) l.dateKey: l};
    });
  }

  PerformanceLog? get _todayLog => _logs[dateKeyOf(_today)];

  /// Start the camera on today's session; when it comes back with a saved
  /// session, turn it into the day's performance log and move the rotation.
  Future<void> _startSession(TrainingSchedule s, int slot) async {
    final day = s.days[slot];
    final makeups = s.makeupsFor(day);
    final result = await Navigator.of(context).push<WorkoutSession?>(
        MaterialPageRoute(
            builder: (_) => SessionScreen(
                day: ScheduleBridge.planDay(day, makeups: makeups))));
    if (result != null) {
      final log = ScheduleBridge.logFromSession(day, result, _today,
          makeups: makeups);
      await Storage.saveLog(log);
      final next = Rotation.applyLog(s, log, attached: makeups);
      await Storage.saveSchedule(next, reason: 'camera session');
    }
    reload();
  }

  Future<void> _openManualLog() async {
    await Navigator.of(context)
        .push(MaterialPageRoute(builder: (_) => const ManualLogScreen()));
    reload();
  }

  @override
  Widget build(BuildContext context) {
    final s = _schedule;
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('appName'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          IconButton(
            tooltip: S.t('profileTitle'),
            icon: const Icon(Icons.person_outline, color: GfColors.textDim),
            onPressed: () async {
              await Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const ProfileScreen()));
              reload();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: reload,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            if (_profile != null) _statsRow(),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text(S.t('todayWorkout'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            ),
            if (s == null || s.days.isEmpty)
              _noScheduleCard()
            else if (_todayLog != null && _todayLog!.isSide)
              _sideDoneCard(_todayLog!)
            else if (_todayLog == null &&
                !_trainAnyway &&
                (Rotation.offDayDue(_today, _logs) || s.sideFor(_today) != null))
              _offDayCard(s)
            else
              _todayCard(s),
          ],
        ),
      ),
    );
  }

  Widget _statsRow() {
    final p = _profile!;
    final done = Rotation.sessionsInWindow(_today, _logs);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _statCard(S.t('level'), 'Lv.${p.level}', GfColors.neon),
          const SizedBox(width: 10),
          _statCard(S.t('last7Adherence'),
              // the goal is the weekly count the user gave in onboarding,
              // not the rotation's fixed six
              '$done / ${p.daysPerWeek.clamp(1, ScheduleConfig.sessionsPerWeek)} ${S.t('sessions')}',
              GfColors.cyan),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, Color color) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: GfColors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(color: GfColors.textDim, fontSize: 13)),
              const SizedBox(height: 6),
              Text(value,
                  style: TextStyle(
                      color: color, fontSize: 20, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      );

  Widget _noScheduleCard() => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(S.t('noScheduleTitle'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(S.t('noScheduleBody'),
                  style: const TextStyle(color: GfColors.textDim, height: 1.5)),
              const SizedBox(height: 14),
              FilledButton.icon(
                icon: const Icon(Icons.auto_awesome),
                label: Text(S.t('makeSchedule')),
                onPressed: () async {
                  await Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => const ScheduleSetupScreen()));
                  reload();
                },
              ),
            ],
          ),
        ),
      );

  /// Six days trained in a row, or a side activity pinned to today.
  Widget _offDayCard(TrainingSchedule s) {
    final ko = S.isKo;
    final pinned = s.sideFor(_today);
    final suggestions = <SideActivityDef>[
      if (pinned != null) ?sideActivityById(pinned.activityId),
      for (final side in s.sideSessions)
        if (side.activityId != pinned?.activityId)
          ?sideActivityById(side.activityId),
    ];
    if (suggestions.isEmpty) {
      suggestions.addAll(kSideActivities.where(
          (a) => const {'walking', 'yoga', 'dance', 'hiking'}.contains(a.id)));
    }
    final streak = Rotation.streakBefore(_today, _logs);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.self_improvement, color: GfColors.cyan),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(S.t('offDayTitle'),
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              pinned != null
                  ? S.t('offDayPinned')
                  : S.t('offDayBody').replaceFirst('{n}', '$streak'),
              style: const TextStyle(
                  color: GfColors.textDim, fontSize: 13, height: 1.5),
            ),
            const SizedBox(height: 12),
            for (final a in suggestions)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(a.icon,
                    color: GfColors.neon),
                title: Text(a.name(ko),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                subtitle: Text(a.desc(ko),
                    style: const TextStyle(
                        color: GfColors.textDim, fontSize: 12, height: 1.4)),
                trailing: TextButton(
                  onPressed: () => _logSide(a, pinned?.minutes ?? a.defaultMinutes),
                  child: Text(S.t('didIt')),
                ),
              ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              icon: const Icon(Icons.fitness_center, size: 18),
              label: Text(S.t('trainAnyway')),
              onPressed: () => setState(() => _trainAnyway = true),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logSide(SideActivityDef a, int minutes) async {
    final log = PerformanceLog.forSide(
        SideSession(activityId: a.id, weekday: _today.weekday, minutes: minutes),
        _today)
      ..cardioMin = minutes;
    await Storage.saveLog(log);
    await reload();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(S.t('logSaved'))));
  }

  Widget _sideDoneCard(PerformanceLog log) {
    final ko = S.isKo;
    final a = sideActivityById(log.sideActivityId ?? '');
    return Card(
      child: ListTile(
        leading: Icon(a?.icon ?? Icons.self_improvement, color: GfColors.cyan),
        title: Text(a?.name(ko) ?? S.t('sideActivity'),
            style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text('${log.cardioMin}${S.t('minutes')} · ${statusLabel(log.status)}',
            style: const TextStyle(color: GfColors.textDim)),
      ),
    );
  }

  Widget _exerciseRow(TrainingSchedule s, int slot, int i, ScheduleItem item,
      bool ko,
      {required bool swappable, bool makeup = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Icon(makeup ? Icons.replay : Icons.bolt,
              color: makeup ? GfColors.orange : GfColors.cyan, size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => ExerciseDetailScreen.open(context, item.exerciseId),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Flexible(
                      child: Text(
                          exerciseByIdOrNull(item.exerciseId)?.name(ko) ??
                              item.exerciseId,
                          style: const TextStyle(fontSize: 16)),
                    ),
                    const SizedBox(width: 4),
                    const Icon(Icons.help_outline,
                        size: 14, color: GfColors.textDim),
                  ],
                ),
              ),
            ),
          ),
          Text(itemTarget(item),
              style: const TextStyle(
                  color: GfColors.textDim, fontWeight: FontWeight.w600)),
          if (swappable)
            TextButton.icon(
              style: TextButton.styleFrom(
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(horizontal: 8)),
              icon: const Icon(Icons.swap_horiz, size: 18),
              label: Text(S.t('swapShort'),
                  style: const TextStyle(fontSize: 12)),
              onPressed: () async {
                final ok = await showExerciseSwap(context,
                    schedule: s, slot: slot, itemIndex: i, prefs: _prefs);
                if (ok) reload();
              },
            ),
        ],
      ),
    );
  }

  Widget _todayCard(TrainingSchedule s) {
    final ko = S.isKo;
    final log = _todayLog;
    final slot = Rotation.todaySlot(s, log);
    final day = s.days[s.wrap(slot)];
    final makeups = log == null ? s.makeupsFor(day) : const <MakeupItem>[];
    final variant = String.fromCharCode('A'.codeUnitAt(0) + s.wrap(slot) ~/ s.config.split.days);
    final done = log != null && log.status == DayStatus.done;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: GfColors.neon.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text('${S.t(day.titleKey)} $variant',
                      style: const TextStyle(
                          color: GfColors.neon, fontWeight: FontWeight.w700)),
                ),
                const Spacer(),
                if (log == null)
                  TextButton.icon(
                    style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact),
                    icon: const Icon(Icons.tune, size: 18),
                    label: Text(S.t('editSession')),
                    onPressed: () async {
                      final changed = await showSessionEditor(context,
                          schedule: s, slot: s.wrap(slot), prefs: _prefs);
                      if (changed) reload();
                    },
                  ),
                if (log != null)
                  Text(
                    '${statusLabel(log.status)} · ${(log.adherence * 100).round()}%',
                    style: TextStyle(
                        color: statusColor(log.status),
                        fontWeight: FontWeight.w700,
                        fontSize: 13),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            // name opens the guide; the swap button offers alternatives
            for (var i = 0; i < day.items.length; i++)
              _exerciseRow(s, s.wrap(slot), i, day.items[i], ko,
                  swappable: log == null),
            for (final m in makeups)
              _exerciseRow(s, s.wrap(slot), -1, m.item, ko,
                  swappable: false, makeup: true),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: Icon(done ? Icons.replay : Icons.play_arrow),
                label: Text(done ? S.t('trainAgain') : S.t('startWorkout')),
                onPressed: () => _startSession(s, s.wrap(slot)),
              ),
            ),
            // the fallback, kept visually light: counting with the camera or
            // the pocket is the main path
            Center(
              child: TextButton(
                style: TextButton.styleFrom(
                    foregroundColor: GfColors.textDim,
                    visualDensity: VisualDensity.compact),
                onPressed: _openManualLog,
                child: Text(done ? S.t('editLog') : S.t('noPhoneDid'),
                    style: const TextStyle(fontSize: 13)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
