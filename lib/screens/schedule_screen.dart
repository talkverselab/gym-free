import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/side_activities.dart';
import '../data/storage.dart';
import '../data/advisor_state.dart';
import '../logic/acsm_scheduler.dart';
import '../logic/rotation.dart';
import '../logic/schedule_advisor.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import 'exercise_picker_screen.dart';
import 'exercise_swap.dart';
import 'schedule_common.dart';
import 'schedule_log_screen.dart';
import 'schedule_setup_screen.dart';

/// The schedule tab, built around today.
///
/// It shows the one session that is next in the rotation — or, after six days
/// trained in a row, a suggestion to do something else — and the user logs it
/// right here. Saving moves the rotation on, and anything left unfinished is
/// carried to the next day that trains the same part. The week ahead and the
/// log history are one tap away rather than on this screen.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => ScheduleScreenState();
}

class ScheduleScreenState extends State<ScheduleScreen> {
  TrainingSchedule? _schedule;
  UserProfile? _profile;
  ExercisePrefs _prefs = const ExercisePrefs();
  Map<String, PerformanceLog> _logs = {};
  bool _loggedToday = false;
  bool _loading = true;

  DateTime get _today => dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    final schedule = await Storage.loadSchedule();
    final logs = await Storage.recentLogs(days: 60);
    final prefs = await Storage.loadExercisePrefs();
    final profile = await Storage.loadProfile();
    if (!mounted) return;
    final byDate = {for (final l in logs) l.dateKey: l};
    setState(() {
      _schedule = schedule;
      _profile = profile;
      _prefs = prefs;
      _logs = byDate;
      final saved = byDate[dateKeyOf(_today)];
      _loggedToday = saved != null && !saved.isSide;
      _loading = false;
    });
  }

  /// A rest / side day: six trained in a row, or one pinned to today.
  bool get _offDay {
    final s = _schedule;
    if (s == null || _loggedToday) return false;
    return Rotation.offDayDue(_today, _logs) || s.sideFor(_today) != null;
  }

  Future<void> _openSetup() async {
    final created = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => ScheduleSetupScreen(initial: _schedule?.config),
    ));
    if (created == true) {
      await reload();
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(S.t('scheduleCreated'))));
      }
    }
  }

  Future<void> _swapToday() async {
    final s = _schedule;
    if (s == null) return;
    final ko = S.isKo;
    // an int picks a strength session; a SideActivityDef makes today a
    // one-off cardio / side day
    final picked = await showModalBottomSheet<Object>(
      context: context,
      backgroundColor: GfColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints: BoxConstraints(
              maxHeight: MediaQuery.of(ctx).size.height * 0.8),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Text(S.t('swapTitle'),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 6),
              Text(S.t('swapBody'),
                  style: const TextStyle(
                      color: GfColors.textDim, fontSize: 13, height: 1.4)),
              const SizedBox(height: 12),
              // cardio and other activities first: that is what a strength
              // list is missing when you want to run today
              Text(S.t('swapSideHeader'),
                  style: const TextStyle(
                      color: GfColors.cyan,
                      fontSize: 12,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(S.t('swapSideBody'),
                  style: const TextStyle(
                      color: GfColors.textDim, fontSize: 12, height: 1.4)),
              const SizedBox(height: 6),
              SizedBox(
                height: 92,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final a in kSideActivities)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => Navigator.pop(ctx, a),
                          child: Container(
                            width: 84,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: GfColors.surfaceHi,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(a.icon, color: GfColors.cyan, size: 26),
                                const SizedBox(height: 6),
                                Text(a.name(ko),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700)),
                                Text('${a.defaultMinutes}${S.t('minutes')}',
                                    style: const TextStyle(
                                        color: GfColors.textDim,
                                        fontSize: 11)),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Text(S.t('swapStrengthHeader'),
                  style: const TextStyle(
                      color: GfColors.neon,
                      fontSize: 12,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              for (var i = 0; i < s.days.length; i++)
                Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  color: i == s.nextIndex
                      ? GfColors.neon.withValues(alpha: 0.12)
                      : GfColors.surfaceHi,
                  child: ListTile(
                    onTap: () => Navigator.pop(ctx, i),
                    title: Text(_sessionLabel(s, i),
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text(
                      s.days[i].items
                          .map((it) =>
                              exerciseByIdOrNull(it.exerciseId)?.name(ko) ??
                              it.exerciseId)
                          .join(' · '),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          color: GfColors.textDim, fontSize: 12),
                    ),
                    trailing: i == s.nextIndex
                        ? const Icon(Icons.check_circle, color: GfColors.neon)
                        : null,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    if (picked == null) return;
    if (picked is SideActivityDef) {
      await Storage.saveSchedule(
          s.withSideOn(
              _today,
              SideSession(
                  activityId: picked.id,
                  weekday: _today.weekday,
                  minutes: picked.defaultMinutes)),
          reason: 'side day');
      await reload();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(S
              .t('sideTodaySet')
              .replaceFirst('{name}', picked.name(ko)))));
      return;
    }
    if (picked is! int || picked == s.nextIndex) return;
    // a strength pick cancels a one-off side day set earlier today
    final base = s.sideFor(_today)?.isOneOff == true
        ? s.withoutSideOn(_today)
        : s;
    await Storage.saveSchedule(base.swappedTo(picked), reason: 'swapped');
    await reload();
  }

  /// "Push A", "Legs B" — the variant letter tells the two apart.
  /// The 2x2 action buttons share one height so a longer label never makes
  /// its cell taller than its neighbour.
  static ButtonStyle _actionStyle({Color? color}) => OutlinedButton.styleFrom(
        fixedSize: const Size.fromHeight(52),
        foregroundColor: color,
        side: color == null ? null : BorderSide(color: color),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
      );

  static String _sessionLabel(TrainingSchedule s, int index) {
    final day = s.days[index];
    final variant = String.fromCharCode(
        'A'.codeUnitAt(0) + index ~/ s.config.split.days);
    return '${S.t(day.titleKey)} $variant';
  }

  // ---------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final s = _schedule;
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('scheduleTitle'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          if (s != null)
            IconButton(
              tooltip: S.t('remakeSchedule'),
              icon: const Icon(Icons.tune),
              onPressed: _openSetup,
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : s == null
              ? _empty()
              : RefreshIndicator(onRefresh: reload, child: _content(s)),
    );
  }

  Widget _empty() => ListView(
        children: [
          const SizedBox(height: 40),
          const Icon(Icons.calendar_month, size: 64, color: GfColors.surfaceHi),
          const SizedBox(height: 20),
          Center(
            child: Text(S.t('noScheduleTitle'),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(32, 12, 32, 24),
            child: Text(S.t('noScheduleBody'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: GfColors.textDim, height: 1.5)),
          ),
          Center(
            child: FilledButton.icon(
              icon: const Icon(Icons.auto_awesome),
              label: Text(S.t('makeSchedule')),
              onPressed: _openSetup,
            ),
          ),
          const SizedBox(height: 28),
          _acsmCard(),
        ],
      );

  Widget _content(TrainingSchedule s) => ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _weekStrip(s),
          _summaryCard(s),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            // a ListView gives unbounded height: stretch needs IntrinsicHeight
            child: IntrinsicHeight(child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    style: _actionStyle(),
                    icon: const Icon(Icons.view_week_outlined, size: 18),
                    label: Text(S.t('weeklySchedule')),
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => WeeklyScheduleScreen(
                                schedule: s, logs: _logs))),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    style: _actionStyle(),
                    icon: const Icon(Icons.auto_awesome, size: 18),
                    label: Text(S.t('aiUpdate')),
                    onPressed: () => _aiUpdate(s),
                  ),
                ),
              ],
            )),
          ),
          // today in one line — training and logging live on the Today tab
          _todayLine(s),
          // the wizard again — tracks, split, machines, side activities.
          // Was only the tune icon in the app bar, which nobody found.
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
            child: OutlinedButton.icon(
              icon: const Icon(Icons.tune, size: 18),
              label: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(S.t('remakeSchedule')),
                  Text(S.t('remakeScheduleSub'),
                      style: const TextStyle(
                          color: GfColors.textDim,
                          fontSize: 11,
                          fontWeight: FontWeight.w400)),
                ],
              ),
              style: OutlinedButton.styleFrom(
                  alignment: Alignment.centerLeft,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12)),
              onPressed: _openSetup,
            ),
          ),
          _acsmCard(),
        ],
      );

  Widget _summaryCard(TrainingSchedule s) {
    final cfg = s.config;
    // measured against the weekly count from onboarding, not the rotation's six
    final sessions = Rotation.sessionsInWindow(_today, _logs);
    final goal = (_profile?.daysPerWeek ?? ScheduleConfig.sessionsPerWeek)
        .clamp(1, ScheduleConfig.sessionsPerWeek);
    final adherence = (sessions / goal).clamp(0.0, 1.0);
    final cardio = Rotation.cardioInWindow(_today, _logs);
    final freq = cfg.weeklyFrequency;
    final freqText = freq == freq.roundToDouble()
        ? freq.round().toString()
        : freq.toStringAsFixed(1);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _pill(cfg.tracks.map(modeLabel).join(' + '), GfColors.cyan),
                _pill(S.t(cfg.split.labelKey), GfColors.neon),
                _pill(
                  '${S.t('freqBadge').replaceFirst('{n}', freqText)} '
                  '${cfg.meetsAcsmFrequency ? '✓' : '⚠'}',
                  cfg.meetsAcsmFrequency ? GfColors.neon : GfColors.orange,
                ),
                _pill('Lv.${_profile?.level ?? cfg.level}', GfColors.textDim),
                if (cfg.returning) _pill(S.t('returningBadge'), GfColors.orange),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(S.t('last7Adherence'),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text(
                  '$sessions/$goal  ${(adherence * 100).round()}%',
                  style: const TextStyle(
                      color: GfColors.neon,
                      fontWeight: FontWeight.w800,
                      fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: adherence,
                minHeight: 8,
                backgroundColor: GfColors.surfaceHi,
                valueColor: const AlwaysStoppedAnimation(GfColors.neon),
              ),
            ),
            const SizedBox(height: 12),
            _note(
              Icons.directions_run,
              '${S.t('last7Cardio')} $cardio / ${s.weeklyCardioMin}${S.t('minutes')}',
            ),
            if (!cfg.meetsAcsmFrequency) ...[
              const SizedBox(height: 6),
              _note(Icons.info_outline, S.t('freqLowNote')),
            ] else if (cfg.split != SplitType.split3) ...[
              const SizedBox(height: 6),
              _note(Icons.info_outline, S.t('freqSecondaryNote')),
            ],
            if (s.makeups.isNotEmpty) ...[
              const SizedBox(height: 6),
              _note(Icons.replay,
                  S.t('makeupPending').replaceFirst('{n}', '${s.makeups.length}')),
            ],
          ],
        ),
      ),
    );
  }

  /// What today is, and the two ways to change it. No sets, no saving: the
  /// workout itself is started (or logged by hand) from the Today tab.
  Widget _todayLine(TrainingSchedule s) {
    final ko = S.isKo;
    final saved = _logs[dateKeyOf(_today)];
    final pinned = s.sideFor(_today);
    String title;
    Color color = GfColors.neon;
    if (saved != null && saved.isSide) {
      title = sideActivityById(saved.sideActivityId ?? '')?.name(ko) ??
          S.t('sideActivity');
      color = GfColors.cyan;
    } else if (_offDay) {
      title = pinned == null
          ? S.t('offDayShort')
          : (sideActivityById(pinned.activityId)?.name(ko) ?? S.t('restShort'));
      color = GfColors.cyan;
    } else {
      title = _sessionLabel(s, s.wrap(Rotation.todaySlot(s, saved)));
    }
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(S.t('todayLabel'),
                      style: const TextStyle(
                          color: Colors.black,
                          fontWeight: FontWeight.w800,
                          fontSize: 12)),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(title,
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w800)),
                ),
                if (saved != null)
                  Text(statusLabel(saved.status),
                      style: TextStyle(
                          color: statusColor(saved.status),
                          fontWeight: FontWeight.w700,
                          fontSize: 13)),
              ],
            ),
            const SizedBox(height: 6),
            Text(S.t('planTodayHint'),
                style: const TextStyle(color: GfColors.textDim, fontSize: 12.5)),
            if (saved == null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      style: _actionStyle(),
                      icon: const Icon(Icons.swap_horiz, size: 18),
                      label: Text(S.t('swapToday')),
                      onPressed: _swapToday,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: _actionStyle(color: GfColors.cyan),
                      icon: const Icon(Icons.self_improvement, size: 18),
                      label: Text(S.t('restOrSide')),
                      onPressed: () => _restOrSide(s),
                    ),
                  ),
                ],
              ),
              // a one-off side day picked here can be undone
              if (pinned?.isOneOff == true)
                TextButton(
                  onPressed: () async {
                    await Storage.saveSchedule(s.withoutSideOn(_today),
                        reason: 'side day undone');
                    await reload();
                  },
                  child: Text(S.t('sideTodayUndo'),
                      style: const TextStyle(color: GfColors.textDim)),
                ),
            ],
          ],
        ),
      ),
    );
  }

  /// Today becomes a rest day or a side activity (a one-off); the strength
  /// rotation simply continues tomorrow.
  Future<void> _restOrSide(TrainingSchedule s) async {
    final ko = S.isKo;
    final picked = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: GfColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Text(S.t('restOrSide'),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(S.t('restOrSideBody'),
                style: const TextStyle(
                    color: GfColors.textDim, fontSize: 13, height: 1.4)),
            const SizedBox(height: 12),
            Card(
              color: GfColors.surfaceHi,
              child: ListTile(
                leading: const Icon(Icons.bedtime_outlined, color: GfColors.cyan),
                title: Text(S.t('restOnly'),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                onTap: () => Navigator.pop(ctx, 'rest'),
              ),
            ),
            for (final a in kSideActivities)
              Card(
                color: GfColors.surfaceHi,
                child: ListTile(
                  leading: Icon(a.icon, color: GfColors.cyan),
                  title: Text(a.name(ko),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  subtitle: Text('${a.defaultMinutes}${S.t('minutes')}',
                      style: const TextStyle(
                          color: GfColors.textDim, fontSize: 12)),
                  onTap: () => Navigator.pop(ctx, a.id),
                ),
              ),
          ],
        ),
      ),
    );
    if (picked == null) return;
    final def = sideActivityById(picked);
    await Storage.saveSchedule(
        s.withSideOn(
            _today,
            SideSession(
                activityId: picked,
                weekday: _today.weekday,
                minutes: def?.defaultMinutes ?? 0)),
        reason: picked == 'rest' ? 'rest day' : 'side day');
    await reload();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(S.t('sideTodaySet').replaceFirst(
            '{name}', def?.name(ko) ?? S.t('restShort')))));
  }

  /// Regenerate the plan from the same settings, with the recent logs
  /// steering reps and exercise choice. Keeps the place in the rotation and
  /// any carry-overs, so nothing the user is in the middle of is lost.
  /// "AI 일정": the rule engine in [ScheduleAdvisor] reads the last four
  /// weeks and proposes the next rotation; the user sees every rule that
  /// fired and confirms before it replaces the plan.
  Future<void> _aiUpdate(TrainingSchedule s) async {
    final logs = await Storage.loadLogs();
    final lastDeload = await AdvisorState.lastDeload();
    ScheduleAdvisor.korean = S.isKo;
    final report = ScheduleAdvisor.run(
      current: s,
      logs: logs,
      today: _today,
      prefs: _prefs,
      lastDeload: lastDeload,
    );
    if (!mounted) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        backgroundColor: GfColors.surface,
        title: Text(S.t('advTitle')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(S.t('advIntro'),
                  style: const TextStyle(
                      color: GfColors.textDim, fontSize: 12, height: 1.4)),
              const SizedBox(height: 10),
              for (final a in report.advices)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                          a.applied
                              ? Icons.check_circle
                              : Icons.lightbulb_outline,
                          size: 18,
                          color: a.applied ? GfColors.neon : GfColors.orange),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          a.params.entries.fold(
                              S.t(a.key),
                              (txt, e) =>
                                  txt.replaceAll('{${e.key}}', e.value)),
                          style: const TextStyle(fontSize: 13, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(S.t('cancel'))),
          if (report.changed)
            FilledButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(S.t('advApply'))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await Storage.saveSchedule(report.schedule, reason: 'ai update');
    if (report.deloadApplied) await AdvisorState.markDeload(_today);
    await reload();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(S
            .t('aiUpdated')
            .replaceFirst('{f}', report.factor.toStringAsFixed(2)))));
  }

  /// A past day: edit its log, or — if nothing was logged — say what was
  /// done that day (a session of the rotation or a side activity).
  Future<void> _logPastDay(TrainingSchedule s, DateTime date) async {
    final ko = S.isKo;
    final existing = _logs[dateKeyOf(date)];
    if (existing != null && !existing.isSide && existing.dayIndex > 0) {
      await Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ScheduleLogScreen(
              day: s.days[s.wrap(existing.dayIndex - 1)], date: date)));
      await reload();
      return;
    }
    if (existing != null && !existing.isSide && existing.items.isNotEmpty) {
      // a set the user put together themselves: rebuild the day from the log
      await Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ScheduleLogScreen(
              day: _customDay(
                  existing.items.map((i) => i.exerciseId).toList(), date),
              date: date)));
      await reload();
      return;
    }
    final picked = await showModalBottomSheet<Object>(
      context: context,
      backgroundColor: GfColors.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: ConstrainedBox(
          constraints:
              BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.8),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Text(
                  S.t('logPastDay').replaceFirst(
                      '{date}', '${date.month}/${date.day}'),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(S.t('pickSessionForDay'),
                  style: const TextStyle(
                      color: GfColors.textDim, fontSize: 13)),
              const SizedBox(height: 12),
              // two columns: the split's sessions on the left, cardio and
              // other activities on the right — one screen instead of a
              // long list to scroll through
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    flex: 5,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(S.t('logSessionsHeader'),
                            style: const TextStyle(
                                color: GfColors.neon,
                                fontSize: 12,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        for (var i = 0; i < s.days.length; i++)
                          Card(
                            margin: const EdgeInsets.symmetric(vertical: 3),
                            color: GfColors.surfaceHi,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => Navigator.pop(ctx, i),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                    12, 10, 12, 10),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(_sessionLabel(s, i),
                                        style: const TextStyle(
                                            fontWeight: FontWeight.w700,
                                            fontSize: 14)),
                                    const SizedBox(height: 2),
                                    Text(
                                      s.days[i].items
                                          .map((it) =>
                                              exerciseByIdOrNull(
                                                      it.exerciseId)
                                                  ?.name(ko) ??
                                              it.exerciseId)
                                          .join(' · '),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                          color: GfColors.textDim,
                                          fontSize: 11,
                                          height: 1.3),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        // the user's own set: pick from the catalogue
                        Card(
                          margin: const EdgeInsets.symmetric(vertical: 3),
                          color: GfColors.surfaceHi,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => Navigator.pop(ctx, 'custom'),
                            child: Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(12, 10, 12, 10),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.playlist_add,
                                          color: GfColors.neon, size: 18),
                                      const SizedBox(width: 6),
                                      Text(S.t('pickCustomSet'),
                                          style: const TextStyle(
                                              color: GfColors.neon,
                                              fontWeight: FontWeight.w700,
                                              fontSize: 14)),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Text(S.t('pickCustomSub'),
                                      maxLines: 2,
                                      style: const TextStyle(
                                          color: GfColors.textDim,
                                          fontSize: 11,
                                          height: 1.3)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 4,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(S.t('swapSideHeader'),
                            style: const TextStyle(
                                color: GfColors.cyan,
                                fontSize: 12,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        for (final a in kSideActivities)
                          Card(
                            margin: const EdgeInsets.symmetric(vertical: 3),
                            color: GfColors.surfaceHi,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () => Navigator.pop(ctx, a),
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                    10, 10, 8, 10),
                                child: Row(
                                  children: [
                                    Icon(a.icon,
                                        color: GfColors.cyan, size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(a.name(ko),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13)),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    if (picked is int) {
      await Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ScheduleLogScreen(day: s.days[picked], date: date)));
    } else if (picked == 'custom') {
      final ids = await ExercisePickerScreen.open(context);
      if (ids == null || ids.isEmpty || !mounted) return;
      await Navigator.of(context).push(MaterialPageRoute(
          builder: (_) =>
              ScheduleLogScreen(day: _customDay(ids, date), date: date)));
    } else if (picked is SideActivityDef) {
      final log = PerformanceLog.forSide(
          SideSession(
              activityId: picked.id,
              weekday: date.weekday,
              minutes: picked.defaultMinutes),
          date)
        ..cardioMin = picked.defaultMinutes;
      await Storage.saveLog(log);
    }
    await reload();
  }

  /// A one-off day from exercises the user picked themselves. Index 0 keeps
  /// it out of the split rotation; 3 sets each with the catalogue's count
  /// mode (10 reps or a 30 s hold) as the planned amount to log against.
  static ScheduleDay _customDay(List<String> ids, DateTime date) => ScheduleDay(
        index: 0,
        weekday: date.weekday,
        titleKey: 'dayCustom',
        parts: const [],
        items: [
          for (final id in ids)
            ScheduleItem(
              exerciseId: id,
              sets: 3,
              reps:
                  exerciseByIdOrNull(id)?.countMode == CountMode.time ? 0 : 10,
              timeSec:
                  exerciseByIdOrNull(id)?.countMode == CountMode.time ? 30 : 0,
              rir: 2,
              restSec: AcsmScheduler.defaultRestSec,
            ),
        ],
      );

  /// The week at a glance: three days back, today, three days ahead — what
  /// was done (or skipped), what is planned, where the off day falls. Tapping
  /// opens the full week view.
  Widget _weekStrip(TrainingSchedule s) {
    final ko = S.isKo;
    final ahead = Rotation.projection(s, _today, _logs, days: 4);
    final cells = <({DateTime date, String label, Color color, IconData? mark})>[];
    for (var i = 3; i >= 1; i--) {
      final d = _today.subtract(Duration(days: i));
      final log = _logs[dateKeyOf(d)];
      if (log == null) {
        cells.add((date: d, label: S.t('noneShort'), color: GfColors.textDim, mark: null));
      } else if (log.isSide) {
        cells.add((
          date: d,
          label: sideActivityById(log.sideActivityId ?? '')?.name(ko) ??
              S.t('sideActivity'),
          color: GfColors.cyan,
          mark: Icons.check,
        ));
      } else if (log.skipped) {
        cells.add((date: d, label: S.t('skippedShort'), color: GfColors.danger, mark: Icons.close));
      } else {
        cells.add((
          date: d,
          label: S.t(log.titleKey),
          color: statusColor(log.status),
          mark: log.status == DayStatus.done ? Icons.check : Icons.remove,
        ));
      }
    }
    for (final day in ahead) {
      final log = _logs[dateKeyOf(day.date)];
      final side = s.sideFor(day.date);
      if (log != null && day.date == _today) {
        cells.add((
          date: day.date,
          label: log.isSide
              ? (sideActivityById(log.sideActivityId ?? '')?.name(ko) ??
                  S.t('sideActivity'))
              : S.t(log.titleKey),
          color: log.isSide ? GfColors.cyan : statusColor(log.status),
          mark: Icons.check,
        ));
      } else if (day.session == null) {
        cells.add((
          date: day.date,
          label: side != null
              ? (sideActivityById(side.activityId)?.name(ko) ?? S.t('restShort'))
              : S.t('restShort'),
          color: GfColors.cyan,
          mark: null,
        ));
      } else {
        cells.add((
          date: day.date,
          label: S.t(day.session!.titleKey),
          color: GfColors.neon,
          mark: null,
        ));
      }
    }
    final wd = ko
        ? const ['월', '화', '수', '목', '금', '토', '일']
        : const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return InkWell(
      onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => WeeklyScheduleScreen(schedule: s, logs: _logs))),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(S.t('weekGlance'),
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.w800)),
                const SizedBox(width: 8),
                Text(S.t('weekGlanceSub'),
                    style: const TextStyle(
                        color: GfColors.textDim, fontSize: 11)),
                const Spacer(),
                const Icon(Icons.chevron_right,
                    size: 18, color: GfColors.textDim),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final c in cells)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      // past days open their log (or let you add one)
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: c.date.isBefore(_today)
                            ? () => _logPastDay(s, c.date)
                            : null,
                        child: Container(
                        padding: const EdgeInsets.symmetric(
                            vertical: 8, horizontal: 2),
                        decoration: BoxDecoration(
                          color: c.date == _today
                              ? c.color.withValues(alpha: 0.18)
                              : GfColors.surface,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                              color: c.date == _today
                                  ? c.color
                                  : GfColors.surfaceHi,
                              width: c.date == _today ? 1.4 : 1),
                        ),
                        child: Column(
                          children: [
                            Text(
                                c.date == _today
                                    ? S.t('todayShort')
                                    : wd[c.date.weekday - 1],
                                style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: c.date == _today
                                        ? c.color
                                        : GfColors.textDim)),
                            Text('${c.date.day}',
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800)),
                            const SizedBox(height: 4),
                            Icon(c.mark ?? Icons.circle_outlined,
                                size: 14, color: c.color),
                            const SizedBox(height: 2),
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(c.label,
                                  maxLines: 1,
                                  style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: c.color)),
                            ),
                          ],
                        ),
                      ),
                        ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _pill(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(text,
            style: TextStyle(
                color: color, fontSize: 12, fontWeight: FontWeight.w700)),
      );

  Widget _note(IconData icon, String text) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 15, color: GfColors.textDim),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text,
                style: const TextStyle(
                    color: GfColors.textDim, fontSize: 12.5, height: 1.5)),
          ),
        ],
      );

  Widget _acsmCard() => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  const Icon(Icons.verified_outlined,
                      color: GfColors.cyan, size: 18),
                  const SizedBox(width: 8),
                  Text(S.t('acsmTipTitle'),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                ],
              ),
              const SizedBox(height: 10),
              Text(S.t('acsmTipBody'),
                  style: const TextStyle(
                      color: GfColors.textDim, fontSize: 12.5, height: 1.6)),
            ],
          ),
        ),
      );
}

/// The week around today: what was done in the last seven days, and how the
/// rotation plays out over the next seven if the user keeps going. Every
/// upcoming session can be opened and its exercises swapped.
class WeeklyScheduleScreen extends StatefulWidget {
  final TrainingSchedule schedule;
  final Map<String, PerformanceLog> logs;

  const WeeklyScheduleScreen(
      {super.key, required this.schedule, required this.logs});

  @override
  State<WeeklyScheduleScreen> createState() => _WeeklyScheduleScreenState();
}

class _WeeklyScheduleScreenState extends State<WeeklyScheduleScreen> {
  late TrainingSchedule schedule = widget.schedule;
  ExercisePrefs _prefs = const ExercisePrefs();

  Map<String, PerformanceLog> get logs => widget.logs;

  @override
  void initState() {
    super.initState();
    Storage.loadExercisePrefs().then((p) {
      if (mounted) setState(() => _prefs = p);
    });
  }

  Future<void> _edit(ScheduleDay session) async {
    final slot = schedule.days.indexOf(session);
    if (slot < 0) return;
    final changed = await showSessionEditor(context,
        schedule: schedule, slot: slot, prefs: _prefs);
    if (!changed) return;
    final s = await Storage.loadSchedule();
    final p = await Storage.loadExercisePrefs();
    if (!mounted) return;
    setState(() {
      if (s != null) schedule = s;
      _prefs = p;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ko = S.isKo;
    final today = dateOnly(DateTime.now());
    final ahead = Rotation.projection(schedule, today, logs);
    final past = [
      for (var i = 6; i >= 1; i--) today.subtract(Duration(days: i)),
    ];
    return Scaffold(
      appBar: AppBar(
          title: Text(S.t('weeklySchedule'),
              style: const TextStyle(fontWeight: FontWeight.w800))),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Card(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
            child: ExpansionTile(
              leading: const Icon(Icons.timer_outlined, color: GfColors.neon),
              title: Text(S.t('restNoteTitle'),
                  style: const TextStyle(fontWeight: FontWeight.w700)),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
              children: [
                Text(S.t('restNoteBody'),
                    style: const TextStyle(
                        color: GfColors.textDim, fontSize: 13, height: 1.5)),
              ],
            ),
          ),
          GfSectionTitle(S.t('next7'), sub: S.t('next7Body')),
          for (final day in ahead)
            _row(
              date: day.date,
              isToday: day.date == today,
              onTap: day.session == null ? null : () => _edit(day.session!),
              title: day.session == null
                  ? S.t('offDayShort')
                  : S.t(day.session!.titleKey),
              detail: day.session == null
                  ? (schedule.sideFor(day.date) != null
                      ? sideActivityById(schedule.sideFor(day.date)!.activityId)
                              ?.name(ko) ??
                          ''
                      : S.t('offDayHint'))
                  : [
                      ...day.session!.items.map((it) =>
                          exerciseByIdOrNull(it.exerciseId)?.name(ko) ??
                          it.exerciseId),
                      ...schedule.makeupsFor(day.session!).map((m) =>
                          '${S.t('makeupBadge')} ${exerciseByIdOrNull(m.item.exerciseId)?.name(ko) ?? ''}'),
                    ].join(' · '),
              color: day.session == null ? GfColors.cyan : GfColors.neon,
            ),
          GfSectionTitle(S.t('last7')),
          for (final d in past.reversed)
            Builder(builder: (_) {
              final log = logs[dateKeyOf(d)];
              return _row(
                date: d,
                isToday: false,
                title: log == null
                    ? S.t('statusNotLogged')
                    : log.isSide
                        ? sideActivityById(log.sideActivityId ?? '')?.name(ko) ??
                            S.t('sideActivity')
                        : S.t(log.titleKey),
                detail: log == null
                    ? ''
                    : '${statusLabel(log.status)} · ${S.t('adherence')} '
                        '${(log.adherence * 100).round()}%',
                color: log == null
                    ? GfColors.textDim
                    : statusColor(log.status),
              );
            }),
        ],
      ),
    );
  }

  Widget _row({
    required DateTime date,
    required bool isToday,
    required String title,
    required String detail,
    required Color color,
    VoidCallback? onTap,
  }) =>
      Card(
        child: ListTile(
          onTap: onTap,
          trailing: onTap == null
              ? null
              : const Icon(Icons.edit_outlined,
                  size: 18, color: GfColors.textDim),
          leading: CircleAvatar(
            radius: 20,
            backgroundColor: isToday ? GfColors.neon : GfColors.surfaceHi,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(weekdayLabel(date.weekday),
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: isToday ? Colors.black : GfColors.text)),
                Text('${date.day}',
                    style: TextStyle(
                        fontSize: 10,
                        color: isToday ? Colors.black : GfColors.textDim)),
              ],
            ),
          ),
          title: Text(title,
              style: TextStyle(fontWeight: FontWeight.w700, color: color)),
          subtitle: detail.isEmpty
              ? null
              : Text(detail,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style:
                      const TextStyle(color: GfColors.textDim, fontSize: 12)),
        ),
      );
}

/// Flat list of every performance log the user has written.
