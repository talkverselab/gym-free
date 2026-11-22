import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/side_activities.dart';
import '../data/storage.dart';
import '../logic/rotation.dart';
import '../logic/schedule_bridge.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import '../widgets/exercise_illustration.dart';
import 'briefing_screen.dart';
import 'exercise_detail_screen.dart';
import 'exercise_swap.dart';
import 'manual_log_screen.dart';
import 'schedule_common.dart';
import 'schedule_screen.dart';
import 'schedule_setup_screen.dart';

/// 오늘 — the whole app in one screen: a headline that says what today is,
/// the week as a strip, today's moves as picture cards, and one button.
///
/// The screen is always in exactly one state: no plan yet / a training day /
/// a lighter day / already done.
class TodayScreen extends StatefulWidget {
  const TodayScreen({super.key});

  @override
  State<TodayScreen> createState() => TodayScreenState();
}

enum _State { none, train, rest, done }

class TodayScreenState extends State<TodayScreen> {
  UserProfile? _profile;
  TrainingSchedule? _schedule;
  ExercisePrefs _prefs = const ExercisePrefs();
  Map<String, PerformanceLog> _logs = {};
  bool _loaded = false;
  // "train anyway" on a lighter day shows the strength session instead
  bool _trainAnyway = false;

  DateTime get _today => dateOnly(DateTime.now());
  PerformanceLog? get _todayLog => _logs[dateKeyOf(_today)];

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
      _loaded = true;
    });
  }

  _State get _state {
    final s = _schedule;
    if (s == null || s.days.isEmpty) return _State.none;
    final log = _todayLog;
    if (log != null) return _State.done;
    if (!_trainAnyway &&
        (Rotation.offDayDue(_today, _logs) || s.sideFor(_today) != null)) {
      return _State.rest;
    }
    return _State.train;
  }

  int _slot(TrainingSchedule s) => s.wrap(Rotation.todaySlot(s, _todayLog));

  String _dayName(TrainingSchedule s, int slot) {
    final variant = String.fromCharCode(
        'A'.codeUnitAt(0) + slot ~/ s.config.split.days);
    return '${S.t(s.days[slot].titleKey)} $variant';
  }

  // ------------------------------------------------------------- actions

  Future<void> _start(TrainingSchedule s, int slot) async {
    final day = s.days[slot];
    final makeups = s.makeupsFor(day);
    final result = await Navigator.of(context).push<WorkoutSession?>(
        MaterialPageRoute(
            builder: (_) => BriefingScreen(
                title: _dayName(s, slot),
                day: ScheduleBridge.planDay(day, makeups: makeups))));
    if (result != null) {
      final log =
          ScheduleBridge.logFromSession(day, result, _today, makeups: makeups);
      await Storage.saveLog(log);
      final next = Rotation.applyLog(s, log, attached: makeups);
      await Storage.saveSchedule(next, reason: 'camera session');
    }
    reload();
  }

  Future<void> _push(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    reload();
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

  // --------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    if (!_loaded) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final s = _schedule;
    final state = _state;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: reload,
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 20),
                  children: [
                    _header(s, state),
                    if (s != null && s.days.isNotEmpty) _weekStrip(s),
                    const SizedBox(height: 8),
                    switch (state) {
                      _State.none => _noPlan(),
                      _State.train => _moves(s!, editable: true),
                      _State.done => _doneBody(s!),
                      _State.rest => _restBody(s!),
                    },
                  ],
                ),
              ),
            ),
            if (s != null && (state == _State.train || state == _State.done))
              _startBar(s, state),
          ],
        ),
      ),
    );
  }

  Widget _header(TrainingSchedule? s, _State state) {
    final ko = S.isKo;
    final date = DateFormat(ko ? 'M월 d일 EEEE' : 'EEEE, MMM d', ko ? 'ko' : 'en')
        .format(_today);
    final head = switch (state) {
      _State.none => S.t('tdHeadNone'),
      _State.rest => S.t('tdHeadRest'),
      _State.done => S.t('tdHeadDone'),
      _State.train =>
        S.t('tdHeadTrain').replaceFirst('{t}', _dayName(s!, _slot(s))),
    };
    final goal = (_profile?.daysPerWeek ?? 3)
        .clamp(1, ScheduleConfig.sessionsPerWeek);
    final done = Rotation.sessionsInWindow(_today, _logs);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date,
                    style: const TextStyle(
                        color: GfColors.textDim,
                        fontSize: 13,
                        fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                Text(head,
                    style: const TextStyle(
                        fontSize: 32,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5)),
              ],
            ),
          ),
          if (s != null) _goalRing(done, goal),
        ],
      ),
    );
  }

  /// Sessions in the last seven days against the weekly goal from onboarding.
  Widget _goalRing(int done, int goal) => SizedBox(
        width: 68,
        height: 68,
        child: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              width: 68,
              height: 68,
              child: CircularProgressIndicator(
                value: (done / goal).clamp(0.0, 1.0),
                strokeWidth: 6,
                strokeCap: StrokeCap.round,
                backgroundColor: GfColors.surfaceHi,
                color: GfColors.neon,
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('$done/$goal',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.w900)),
                Text(S.t('tdWeek'),
                    style: const TextStyle(
                        fontSize: 9,
                        color: GfColors.textDim,
                        fontWeight: FontWeight.w700)),
              ],
            ),
          ],
        ),
      );

  /// Three days back, today, three ahead. The plan lives behind it.
  Widget _weekStrip(TrainingSchedule s) {
    final ko = S.isKo;
    final wd = ko
        ? const ['월', '화', '수', '목', '금', '토', '일']
        : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final ahead = {
      for (final d in Rotation.projection(s, _today, _logs, days: 4))
        dateKeyOf(d.date): d.session
    };
    final cells = <Widget>[];
    for (var i = -3; i <= 3; i++) {
      final d = _today.add(Duration(days: i));
      final log = _logs[dateKeyOf(d)];
      final isToday = i == 0;
      Color color;
      IconData? mark;
      if (log != null) {
        color = log.isSide
            ? GfColors.cyan
            : log.skipped
                ? GfColors.danger
                : statusColor(log.status);
        mark = log.skipped
            ? Icons.close
            : (log.isSide || log.status == DayStatus.done)
                ? Icons.check
                : Icons.remove;
      } else if (i < 0) {
        color = GfColors.surfaceHi;
      } else {
        color = ahead[dateKeyOf(d)] == null ? GfColors.cyan : GfColors.neon;
      }
      final filled = log != null;
      cells.add(Expanded(
        child: Column(
          children: [
            Text(wd[d.weekday - 1],
                style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isToday ? GfColors.text : GfColors.textDim)),
            const SizedBox(height: 6),
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: filled ? color : Colors.transparent,
                border: Border.all(
                    color: filled
                        ? color
                        : (i < 0 ? GfColors.surfaceHi : color.withValues(alpha: 0.7)),
                    width: isToday ? 2.4 : 1.4),
              ),
              child: mark != null
                  ? Icon(mark, size: 18, color: Colors.black)
                  : Text('${d.day}',
                      style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: i < 0 ? GfColors.textDim : GfColors.text)),
            ),
            const SizedBox(height: 5),
            Container(
              width: 5,
              height: 5,
              decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: isToday ? GfColors.neon : Colors.transparent),
            ),
          ],
        ),
      ));
    }
    return InkWell(
      onTap: () => _push(const ScheduleScreen()),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
        child: Row(children: cells),
      ),
    );
  }

  // ------------------------------------------------------------ states

  Widget _noPlan() => Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(S.t('noScheduleBody'),
                style: const TextStyle(
                    color: GfColors.textDim, fontSize: 15, height: 1.5)),
            const SizedBox(height: 20),
            FilledButton.icon(
              icon: const Icon(Icons.auto_awesome),
              label: Text(S.t('makeSchedule')),
              onPressed: () => _push(const ScheduleSetupScreen()),
            ),
          ],
        ),
      );

  static int _estimateMin(ScheduleDay day, List<MakeupItem> makeups) {
    var sec = day.warmupMin * 60 + day.cardioMin * 60;
    for (final it in [...day.items, for (final m in makeups) m.item]) {
      final work = it.timeSec > 0 ? it.timeSec : it.reps * 3;
      sec += it.sets * (work + it.restSec);
    }
    return (sec / 60).round();
  }

  Widget _meta(ScheduleDay day, List<MakeupItem> makeups) {
    final n = day.items.length + makeups.length;
    final sets = [...day.items, for (final m in makeups) m.item]
        .fold(0, (a, it) => a + it.sets);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
      child: Text(
          S
              .t('tdMeta')
              .replaceFirst('{n}', '$n')
              .replaceFirst('{s}', '$sets')
              .replaceFirst('{m}', '${_estimateMin(day, makeups)}'),
          style: const TextStyle(
              color: GfColors.textDim,
              fontSize: 14,
              fontWeight: FontWeight.w600)),
    );
  }

  /// Today's moves as a row of picture cards.
  Widget _moves(TrainingSchedule s, {required bool editable}) {
    final slot = _slot(s);
    final day = s.days[slot];
    final makeups = editable ? s.makeupsFor(day) : const <MakeupItem>[];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _meta(day, makeups),
        SizedBox(
          height: 232,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            children: [
              for (var i = 0; i < day.items.length; i++)
                _moveCard(s, slot, i, day.items[i], order: i + 1,
                    swappable: editable),
              for (var k = 0; k < makeups.length; k++)
                _moveCard(s, slot, -1, makeups[k].item,
                    order: day.items.length + k + 1,
                    swappable: false,
                    makeup: true),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: Row(
            children: [
              if (editable)
                _link(Icons.tune, S.t('tdEdit'), () async {
                  final changed = await showSessionEditor(context,
                      schedule: s, slot: slot, prefs: _prefs);
                  if (changed) reload();
                }),
              _link(Icons.edit_note, editable ? S.t('tdByHand') : S.t('editLog'),
                  () => _push(const ManualLogScreen())),
              _link(Icons.event_note_outlined, S.t('tdPlan'),
                  () => _push(const ScheduleScreen())),
            ],
          ),
        ),
      ],
    );
  }

  Widget _link(IconData icon, String label, VoidCallback onTap) => Expanded(
        child: TextButton.icon(
          style: TextButton.styleFrom(
              foregroundColor: GfColors.text,
              padding: const EdgeInsets.symmetric(vertical: 12)),
          icon: Icon(icon, size: 18, color: GfColors.textDim),
          label: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w700))),
          onPressed: onTap,
        ),
      );

  Widget _moveCard(TrainingSchedule s, int slot, int i, ScheduleItem item,
      {required int order, required bool swappable, bool makeup = false}) {
    final def = exerciseByIdOrNull(item.exerciseId);
    final ko = S.isKo;
    final hasArt = ExerciseIllustration.hasArt(item.exerciseId);
    final how = def == null
        ? ''
        : def.countMode == CountMode.time
            ? S.t('tdTimer')
            : def.repSpec != null
                ? S.t('tdAuto')
                : S.t('tdManual');
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 5),
      child: SizedBox(
        width: 150,
        child: Material(
          color: GfColors.surface,
          borderRadius: BorderRadius.circular(20),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: () => ExerciseDetailScreen.open(context, item.exerciseId),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    Container(
                      height: 132,
                      width: double.infinity,
                      color: hasArt
                          ? ExerciseIllustration.paper
                          : GfColors.surfaceHi,
                      child: hasArt
                          ? Image.asset(
                              ExerciseIllustration.thumbPath(
                                  item.exerciseId,
                                  ExerciseIllustration.frameCount(
                                              item.exerciseId) >=
                                          2
                                      ? 2
                                      : 1),
                              fit: BoxFit.contain,
                              errorBuilder: (_, _, _) => const Icon(
                                  Icons.fitness_center,
                                  color: GfColors.textDim),
                            )
                          : const Icon(Icons.fitness_center,
                              size: 40, color: GfColors.textDim),
                    ),
                    Positioned(
                      left: 8,
                      top: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                            color: makeup ? GfColors.orange : Colors.black,
                            borderRadius: BorderRadius.circular(10)),
                        child: Text(makeup ? S.t('tdMakeup') : '$order',
                            style: TextStyle(
                                color: makeup ? Colors.black : GfColors.neon,
                                fontSize: 11,
                                fontWeight: FontWeight.w900)),
                      ),
                    ),
                    if (swappable)
                      Positioned(
                        right: 4,
                        top: 4,
                        child: IconButton(
                          tooltip: S.t('swapShort'),
                          visualDensity: VisualDensity.compact,
                          style: IconButton.styleFrom(
                              backgroundColor: Colors.black),
                          icon: const Icon(Icons.swap_horiz,
                              size: 18, color: Colors.white),
                          onPressed: () async {
                            final ok = await showExerciseSwap(context,
                                schedule: s,
                                slot: slot,
                                itemIndex: i,
                                prefs: _prefs);
                            if (ok) reload();
                          },
                        ),
                      ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                  child: Text(def?.name(ko) ?? item.exerciseId,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14,
                          height: 1.2,
                          fontWeight: FontWeight.w800)),
                ),
                const Spacer(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: Row(
                    children: [
                      Text(itemTarget(item),
                          style: const TextStyle(
                              color: GfColors.neon,
                              fontSize: 15,
                              fontWeight: FontWeight.w900)),
                      const Spacer(),
                      Flexible(
                        flex: 3,
                        child: Text(how,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                color: GfColors.textDim, fontSize: 10)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _doneBody(TrainingSchedule s) {
    final log = _todayLog!;
    final ko = S.isKo;
    if (log.isSide) {
      final a = sideActivityById(log.sideActivityId ?? '');
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
        child: Row(
          children: [
            Icon(a?.icon ?? Icons.self_improvement,
                color: GfColors.cyan, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                  '${a?.name(ko) ?? S.t('sideActivity')} · ${log.cardioMin}${S.t('minutes')}',
                  style: const TextStyle(
                      fontSize: 17, fontWeight: FontWeight.w800)),
            ),
          ],
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: Text(
              S
                  .t('tdDoneLine')
                  .replaceFirst('{t}', S.t(log.titleKey))
                  .replaceFirst('{p}', '${(log.adherence * 100).round()}'),
              style: TextStyle(
                  color: statusColor(log.status),
                  fontSize: 15,
                  fontWeight: FontWeight.w800)),
        ),
        _moves(s, editable: false),
      ],
    );
  }

  Widget _restBody(TrainingSchedule s) {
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
              pinned != null
                  ? S.t('offDayPinned')
                  : S.t('tdRestBody').replaceFirst('{n}', '$streak'),
              style: const TextStyle(
                  color: GfColors.textDim, fontSize: 15, height: 1.5)),
          const SizedBox(height: 14),
          for (final a in suggestions)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Material(
                color: GfColors.surface,
                borderRadius: BorderRadius.circular(16),
                child: ListTile(
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  leading: Icon(a.icon, color: GfColors.cyan),
                  title: Text(a.name(ko),
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  subtitle: Text(a.desc(ko),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: GfColors.textDim, fontSize: 12)),
                  trailing: FilledButton.tonal(
                    style: FilledButton.styleFrom(
                        backgroundColor: GfColors.surfaceHi,
                        foregroundColor: GfColors.text,
                        padding: const EdgeInsets.symmetric(horizontal: 14)),
                    onPressed: () =>
                        _logSide(a, pinned?.minutes ?? a.defaultMinutes),
                    child: Text(S.t('didIt')),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 4),
          OutlinedButton.icon(
            icon: const Icon(Icons.fitness_center, size: 18),
            label: Text(S.t('trainAnyway')),
            onPressed: () => setState(() => _trainAnyway = true),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: GfColors.textDim),
            onPressed: () => _push(const ScheduleScreen()),
            child: Text(S.t('tdPlan')),
          ),
        ],
      ),
    );
  }

  /// The one button. Stays put while the page scrolls.
  Widget _startBar(TrainingSchedule s, _State state) {
    final log = _todayLog;
    if (log != null && log.isSide) return const SizedBox.shrink();
    final done = state == _State.done;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
      child: SizedBox(
        width: double.infinity,
        height: 60,
        child: FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: done ? GfColors.surfaceHi : GfColors.neon,
            foregroundColor: done ? GfColors.text : Colors.black,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20)),
            textStyle:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
          icon: Icon(done ? Icons.replay : Icons.play_arrow_rounded, size: 26),
          label: Text(done ? S.t('trainAgain') : S.t('startWorkout')),
          onPressed: () => _start(s, _slot(s)),
        ),
      ),
    );
  }
}
