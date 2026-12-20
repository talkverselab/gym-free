import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/storage.dart';
import '../logic/schedule_advisor.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import '../widgets/auto_adjust.dart';
import '../widgets/exercise_illustration.dart';
import '../widgets/tab_header.dart';
import '../widgets/week_strip.dart';
import 'schedule_common.dart';
import 'schedule_screen.dart';
import 'schedule_setup_screen.dart';

/// 계획 — the rotation as it really works (review 4.3): the next three
/// sessions in order, this week showing only the days already trained, and
/// one line from the automatic adjustment. No weekday is ever promised.
class PlanTab extends StatefulWidget {
  const PlanTab({super.key});

  @override
  State<PlanTab> createState() => PlanTabState();
}

class PlanTabState extends State<PlanTab> {
  UserProfile? _profile;
  TrainingSchedule? _schedule;
  Map<String, PerformanceLog> _logs = {};
  AdvisorReport? _report;
  bool _loaded = false;

  DateTime get _today => dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    final profile = await Storage.loadProfile();
    final schedule = await Storage.loadSchedule();
    final logs = await Storage.recentLogs(days: 14);
    final prefs = await Storage.loadExercisePrefs();
    AdvisorReport? report;
    if (schedule != null && schedule.days.isNotEmpty) {
      try {
        report = await AutoAdjust.run(schedule, prefs, _today);
      } catch (_) {
        report = null; // the adjustment is a hint; the tab works without it
      }
    }
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _schedule = schedule;
      _logs = {for (final l in logs) l.dateKey: l};
      _report = report;
      _loaded = true;
    });
  }

  Future<void> _push(Widget screen) async {
    await Navigator.of(context).push(MaterialPageRoute(builder: (_) => screen));
    reload();
  }

  Future<void> _openAdjust() async {
    final r = _report;
    if (r == null) return;
    final changed = await AutoAdjust.confirm(context, r, _today);
    if (changed && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            S.t('aiUpdated').replaceFirst('{f}', r.factor.toStringAsFixed(2)),
          ),
        ),
      );
    }
    reload();
  }

  @override
  Widget build(BuildContext context) {
    final s = _schedule;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TabHeader(title: S.t('tabPlan'), onReturn: reload),
            Expanded(
              child: !_loaded
                  ? const SizedBox.shrink()
                  : (s == null || s.days.isEmpty)
                  ? _empty()
                  : _body(s),
            ),
          ],
        ),
      ),
    );
  }

  Widget _empty() => Padding(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(S.t('planEmpty'), style: GfType.body),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () => _push(const ScheduleSetupScreen()),
          child: Text(S.t('planMake')),
        ),
      ],
    ),
  );

  Widget _body(TrainingSchedule s) {
    final goal = (_profile?.daysPerWeek ?? 3).clamp(
      1,
      ScheduleConfig.sessionsPerWeek,
    );
    final done = WeekDoneStrip.trainedThisWeek(_today, _logs);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        _section(S.t('planNext')),
        for (var k = 0; k < 3; k++) ...[
          _nextCard(s, k),
          const SizedBox(height: 10),
        ],
        Text(S.t('planNextHint'), style: GfType.label),
        const SizedBox(height: 28),
        _section(S.t('planWeek')),
        WeekDoneStrip(today: _today, logs: _logs),
        const SizedBox(height: 10),
        Text(
          S
              .t('planWeekCount')
              .replaceAll('{n}', '$done')
              .replaceAll('{g}', '$goal'),
          style: GfType.label,
        ),
        const SizedBox(height: 28),
        _section(S.t('planAdjust')),
        _adjustLine(),
        const SizedBox(height: 28),
        OutlinedButton.icon(
          onPressed: () => _push(const ScheduleScreen()),
          icon: const Icon(Icons.tune, size: 20),
          label: Text(S.t('planChange')),
        ),
      ],
    );
  }

  Widget _section(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(text, style: GfType.title2),
  );

  Widget _nextCard(TrainingSchedule s, int k) {
    final slot = s.wrap(s.nextIndex + k);
    final day = s.days[slot];
    final ko = S.isKo;
    final names = [
      for (final it in day.items)
        exerciseByIdOrNull(it.exerciseId)?.name(ko) ?? it.exerciseId,
    ];
    final label = S.t(const ['planNext1', 'planNext2', 'planNext3'][k]);
    final meta = S
        .t('planCardMeta')
        .replaceAll('{n}', '${day.items.length}')
        .replaceAll('{m}', '${estimateMinutes(day)}');
    final first = k == 0;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: first ? GfColors.surfaceHi : GfColors.surface,
        borderRadius: GfRadius.mdAll,
        border: first ? Border.all(color: GfColors.action, width: 1.4) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GfType.caption.copyWith(
              color: first ? GfColors.action : GfColors.textDim,
            ),
          ),
          const SizedBox(height: 4),
          Text(dayName(s, slot), style: GfType.title2),
          const SizedBox(height: 2),
          Text(meta, style: GfType.tabular(GfType.label)),
          if (day.items.isNotEmpty) ...[
            const SizedBox(height: 10),
            _thumbRow(day),
          ],
          if (names.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              names.join(' · '),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GfType.body.copyWith(color: GfColors.textDim),
            ),
          ],
        ],
      ),
    );
  }

  /// The session at a glance: one small plate per move, in order.
  Widget _thumbRow(ScheduleDay day) {
    const size = 52.0;
    const max = 5;
    final ids = [for (final it in day.items) it.exerciseId];
    final shown = ids.take(max).toList();
    final more = ids.length - shown.length;
    return Row(
      children: [
        for (final id in shown)
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ClipRRect(
              borderRadius: GfRadius.smAll,
              child: Container(
                width: size,
                height: size,
                color: ExerciseIllustration.hasArt(id)
                    ? ExerciseIllustration.paper
                    : GfColors.surfaceHi,
                child: ExerciseIllustration.hasArt(id)
                    ? Image.asset(
                        ExerciseIllustration.thumbPath(id, 1),
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => _thumbBlank(),
                      )
                    : _thumbBlank(),
              ),
            ),
          ),
        if (more > 0)
          Text('+$more', style: GfType.tabular(GfType.label)),
      ],
    );
  }

  Widget _thumbBlank() => Container(
    color: GfColors.surfaceHi,
    alignment: Alignment.center,
    child: const Icon(Icons.fitness_center, size: 18, color: GfColors.textDim),
  );

  Widget _adjustLine() {
    final r = _report;
    final advices = r?.advices ?? const <Advice>[];
    if (r == null || advices.isEmpty) {
      return Text(S.t('planAdjustNone'), style: GfType.label);
    }
    var line = AutoAdjust.text(advices.first);
    if (advices.length > 1) {
      line +=
          ' ${S.t('planAdjustMore').replaceAll('{n}', '${advices.length - 1}')}';
    }
    return Row(
      children: [
        const Icon(
          Icons.auto_awesome_outlined,
          size: 18,
          color: GfColors.action,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            line,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GfType.body,
          ),
        ),
        TextButton(onPressed: _openAdjust, child: Text(S.t('planAdjustSee'))),
      ],
    );
  }
}
