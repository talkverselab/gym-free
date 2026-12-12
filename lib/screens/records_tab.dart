import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/side_activities.dart';
import '../data/storage.dart';
import '../logic/rotation.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import '../widgets/shell_scope.dart';
import '../widgets/tab_header.dart';
import '../widgets/week_strip.dart';
import 'replay_screen.dart';
import 'schedule_common.dart';
import 'schedule_log_screen.dart';
import 'session_review_screen.dart';

/// 기록 — what happened, newest first (review 4.2, 4.6): a few numbers, the
/// last five weeks as a calendar, eight weeks of bars, then every entry
/// grouped by week. Replaces the old 나 tab and the history screen; profile
/// and settings moved to the icon at the top right.
class RecordsTab extends StatefulWidget {
  const RecordsTab({super.key});

  @override
  State<RecordsTab> createState() => RecordsTabState();
}

class RecordsTabState extends State<RecordsTab> {
  UserProfile? _profile;
  List<WorkoutSession> _sessions = const [];
  List<PerformanceLog> _logs = const [];
  TrainingSchedule? _schedule;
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
    final schedule = await Storage.loadSchedule();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _sessions = sessions;
      _logs = logs;
      _schedule = schedule;
      _loaded = true;
    });
  }

  /// Days trained in each of the last [n] Monday-based weeks, oldest first.
  static List<int> weeklyCounts(
    DateTime today,
    Iterable<PerformanceLog> logs,
    int n,
  ) {
    final monday = WeekDoneStrip.mondayOf(today);
    final out = List<int>.filled(n, 0);
    for (final l in logs) {
      if (!Rotation.trained(l)) continue;
      final lm = WeekDoneStrip.mondayOf(l.date);
      final back = (monday.difference(lm).inHours / (24 * 7)).round();
      if (back >= 0 && back < n) out[n - 1 - back]++;
    }
    return out;
  }

  /// One timeline: counted sessions, plus the days that only have a log
  /// (entered by hand, or a side activity). Newest first.
  List<Object> get _entries {
    final counted = {for (final s in _sessions) dateKeyOf(s.date)};
    final entries = <Object>[
      ..._sessions,
      ..._logs.where((l) => !counted.contains(l.dateKey)),
    ];
    entries.sort((a, b) => _at(b).compareTo(_at(a)));
    return entries;
  }

  static DateTime _at(Object e) =>
      e is WorkoutSession ? e.date : (e as PerformanceLog).date;

  Future<void> _push(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    reload();
  }

  Future<void> _editLog(PerformanceLog log) async {
    final s = _schedule;
    if (s == null || log.isSide || log.dayIndex <= 0) return;
    await _push(
      ScheduleLogScreen(day: s.days[s.wrap(log.dayIndex - 1)], date: log.date),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TabHeader(title: S.t('tabRecords'), onReturn: reload),
            Expanded(
              child: !_loaded
                  ? const SizedBox.shrink()
                  : RefreshIndicator(onRefresh: reload, child: _body()),
            ),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    final entries = _entries;
    final byDate = {for (final l in _logs) l.dateKey: l};
    if (entries.isEmpty) {
      // nothing to sum up yet: say so and point at today's workout
      return ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
        children: [
          Text(S.t('recEmpty'), style: GfType.body),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: () =>
                ShellScope.maybeOf(context)?.goTab(ShellScope.today),
            child: Text(S.t('recStart')),
          ),
        ],
      );
    }
    final children = <Widget>[
      _summary(byDate),
      const SizedBox(height: 24),
      _section(S.t('recCalendar')),
      _calendar(byDate),
      const SizedBox(height: 24),
      _section(S.t('meWeeks')),
      _weeksChart(),
      const SizedBox(height: 24),
    ];
    DateTime? week;
    final weekCount = <DateTime, int>{};
    for (final l in _logs) {
      if (!Rotation.trained(l)) continue;
      final m = WeekDoneStrip.mondayOf(l.date);
      weekCount[m] = (weekCount[m] ?? 0) + 1;
    }
    for (final e in entries) {
      final m = WeekDoneStrip.mondayOf(_at(e));
      if (m != week) {
        week = m;
        children.add(_weekHeader(m, weekCount[m] ?? 0));
      }
      children.add(
        e is PerformanceLog ? _logCard(e) : _sessionCard(e as WorkoutSession),
      );
      children.add(const SizedBox(height: 8));
    }
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: children,
    );
  }

  Widget _section(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(text, style: GfType.title2),
  );

  // ----------------------------------------------------------- numbers

  Widget _summary(Map<String, PerformanceLog> byDate) {
    final todayLog = byDate[dateKeyOf(_today)];
    final streak =
        Rotation.streakBefore(_today, byDate) +
        (todayLog != null && Rotation.trained(todayLog) ? 1 : 0);
    final goal = (_profile?.daysPerWeek ?? 3).clamp(
      1,
      ScheduleConfig.sessionsPerWeek,
    );
    final week = WeekDoneStrip.trainedThisWeek(_today, byDate);
    final workouts = _logs.where(Rotation.trained).length;
    final reps = _sessions.fold(0, (a, s) => a + s.totalReps);
    return Column(
      children: [
        Row(
          children: [
            _stat('$streak', S.t('meDays'), S.t('meStreak'), streak > 0),
            const SizedBox(width: 10),
            _stat('$week', '/$goal', S.t('meThisWeek'), week >= goal),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _stat('$workouts', S.t('meTimes'), S.t('meAllSessions'), false),
            const SizedBox(width: 10),
            _stat(
              NumberFormat.decimalPattern().format(reps),
              S.t('meTimes'),
              S.t('meAllReps'),
              false,
            ),
          ],
        ),
      ],
    );
  }

  Widget _stat(String value, String unit, String label, bool good) => Expanded(
    child: Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: const BoxDecoration(
        color: GfColors.surface,
        borderRadius: GfRadius.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: GfType.label),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(
                  value,
                  style: GfType.numberM.copyWith(
                    color: good ? GfColors.action : GfColors.text,
                  ),
                ),
                const SizedBox(width: 3),
                Text(unit, style: GfType.label),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  // ---------------------------------------------------------- calendar

  /// The last five Monday-based weeks; a trained day is a lime circle, a
  /// day with only a side activity is a lime ring.
  Widget _calendar(Map<String, PerformanceLog> byDate) {
    final ko = S.isKo;
    final wd = ko
        ? const ['월', '화', '수', '목', '금', '토', '일']
        : const ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final first = WeekDoneStrip.mondayOf(
      _today,
    ).subtract(const Duration(days: 28));
    Widget cell(DateTime d) {
      final log = byDate[dateKeyOf(d)];
      final trained = log != null && Rotation.trained(log);
      final side = log != null && log.isSide && !trained;
      final future = d.isAfter(_today);
      final isToday = d == _today;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 3),
          child: Center(
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: trained ? GfColors.action : Colors.transparent,
                border: side
                    ? Border.all(color: GfColors.action, width: 1.6)
                    : isToday && !trained
                    ? Border.all(color: GfColors.text, width: 1.2)
                    : null,
              ),
              child: Text(
                '${d.day}',
                style: GfType.tabular(GfType.label).copyWith(
                  color: trained
                      ? GfColors.onAction
                      : future
                      ? GfColors.textDim.withValues(alpha: 0.4)
                      : isToday
                      ? GfColors.text
                      : GfColors.textDim,
                  fontWeight: trained ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            for (final w in wd)
              Expanded(
                child: Center(child: Text(w, style: GfType.caption)),
              ),
          ],
        ),
        const SizedBox(height: 4),
        for (var r = 0; r < 5; r++)
          Row(
            children: [
              for (var c = 0; c < 7; c++)
                cell(first.add(Duration(days: r * 7 + c))),
            ],
          ),
        const SizedBox(height: 8),
        Row(
          children: [
            _legend(filled: true, text: S.t('recDone')),
            const SizedBox(width: 16),
            _legend(filled: false, text: S.t('histSide')),
          ],
        ),
      ],
    );
  }

  Widget _legend({required bool filled, required String text}) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 12,
        height: 12,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: filled ? GfColors.action : Colors.transparent,
          border: filled
              ? null
              : Border.all(color: GfColors.action, width: 1.6),
        ),
      ),
      const SizedBox(width: 6),
      Text(text, style: GfType.caption),
    ],
  );

  // ------------------------------------------------------------- trend

  /// One bar per week; full lime when the weekly goal was met.
  Widget _weeksChart() {
    final weeks = weeklyCounts(_today, _logs, 8);
    final goal = (_profile?.daysPerWeek ?? 3).clamp(
      1,
      ScheduleConfig.sessionsPerWeek,
    );
    final top = [goal, ...weeks].reduce((a, b) => a > b ? a : b).clamp(1, 7);
    return SizedBox(
      height: 100,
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
                    Text(
                      weeks[i] == 0 ? '' : '${weeks[i]}',
                      style: GfType.tabular(GfType.caption).copyWith(
                        color: i == weeks.length - 1
                            ? GfColors.text
                            : GfColors.textDim,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      height: 4 + 64 * weeks[i] / top,
                      decoration: BoxDecoration(
                        color: weeks[i] == 0
                            ? GfColors.surfaceHi
                            : weeks[i] >= goal
                            ? GfColors.action
                            : GfColors.action.withValues(alpha: 0.45),
                        borderRadius: GfRadius.smAll,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ------------------------------------------------------------ entries

  Widget _weekHeader(DateTime monday, int count) {
    final ko = S.isKo;
    final thisWeek = WeekDoneStrip.mondayOf(_today);
    final String label;
    if (monday == thisWeek) {
      label = S.t('recWeekThis');
    } else if (monday == thisWeek.subtract(const Duration(days: 7))) {
      label = S.t('recWeekLast');
    } else {
      final d = DateFormat(
        ko ? 'M월 d일' : 'MMM d',
        ko ? 'ko' : 'en',
      ).format(monday);
      label = S.t('recWeekOf').replaceAll('{d}', d);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: GfType.title2)),
          Text(
            S.t('recWeekCount').replaceAll('{n}', '$count'),
            style: GfType.tabular(GfType.label),
          ),
        ],
      ),
    );
  }

  /// Where the entry came from, in plain grey so it never competes with
  /// the status colour.
  Widget _tag(String text) => Container(
    margin: const EdgeInsets.only(left: 8),
    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
    decoration: BoxDecoration(
      border: Border.all(color: GfColors.textDim.withValues(alpha: 0.5)),
      borderRadius: GfRadius.smAll,
    ),
    child: Text(text, style: GfType.caption),
  );

  Widget _status(DayStatus s) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(statusIcon(s), size: 16, color: statusColor(s)),
      const SizedBox(width: 4),
      Text(statusLabel(s), style: GfType.label.copyWith(color: statusColor(s))),
    ],
  );

  DateFormat get _dayFmt {
    final ko = S.isKo;
    return DateFormat(ko ? 'M월 d일 (E)' : 'MMM d (E)', ko ? 'ko' : 'en');
  }

  Widget _logCard(PerformanceLog log) {
    final ko = S.isKo;
    return Material(
      color: GfColors.surface,
      borderRadius: GfRadius.mdAll,
      child: InkWell(
        borderRadius: GfRadius.mdAll,
        onTap: () => _editLog(log),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(_dayFmt.format(log.date), style: GfType.title2),
                  _tag(S.t(log.isSide ? 'histSide' : 'histManual')),
                  const Spacer(),
                  if (!log.isSide) _status(log.status),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                log.isSide
                    ? '${sideActivityById(log.sideActivityId ?? '')?.name(ko) ?? S.t('sideActivity')}'
                          ' · ${log.cardioMin}${S.t('minutes')}'
                    : '${S.t(log.titleKey)} · ${S.t('adherence')} ${(log.adherence * 100).round()}%'
                          ' · ${log.completedSets}/${log.plannedSets} ${S.t('sets')}'
                          '${log.totalVolumeKg > 0 ? ' · ${S.t('totalVolume')} ${log.totalVolumeKg.round()}kg' : ''}',
                style: GfType.label,
              ),
              if (log.note.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(log.note, style: GfType.body),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _sessionCard(WorkoutSession s) {
    final ko = S.isKo;
    final midnight = s.date.hour == 0 && s.date.minute == 0;
    final when = midnight
        ? _dayFmt.format(s.date)
        : '${_dayFmt.format(s.date)} ${DateFormat('HH:mm').format(s.date)}';
    return Material(
      color: GfColors.surface,
      borderRadius: GfRadius.mdAll,
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        title: Row(
          children: [
            Flexible(child: Text(when, style: GfType.title2)),
            _tag(S.t('histAuto')),
          ],
        ),
        subtitle: Text(
          '${s.totalDurationSec ~/ 60}${S.t('minutes')} · '
          '${S.t('totalReps')} ${s.totalReps} · '
          '${S.t('avgRest')} ${s.avgRestSec.toStringAsFixed(0)}${S.t('seconds')}',
          style: GfType.label,
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              icon: const Icon(Icons.edit_note, size: 18),
              label: Text(S.t('reviewRecords')),
              onPressed: () async {
                final changed = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (_) => SessionReviewScreen(session: s),
                  ),
                );
                if (changed == true) reload();
              },
            ),
          ),
          for (final e in s.exercises)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      exerciseById(e.exerciseId).name(ko),
                      style: GfType.body,
                    ),
                  ),
                  Text(
                    e.sets.map((x) => '${x.reps}').join(' / '),
                    style: GfType.tabular(GfType.label),
                  ),
                  const SizedBox(width: 8),
                  if (e.poseFile != null)
                    IconButton(
                      icon: const Icon(
                        Icons.play_circle,
                        color: GfColors.action,
                      ),
                      tooltip: S.t('replay'),
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ReplayScreen(poseFile: e.poseFile!),
                        ),
                      ),
                    ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
