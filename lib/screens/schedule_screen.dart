import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/storage.dart';
import '../models/schedule.dart';
import 'schedule_common.dart';
import 'schedule_log_screen.dart';
import 'schedule_setup_screen.dart';

/// The ACSM schedule tab: the generated split, how far this week has actually
/// gone, and the way into the per-day performance log.
class ScheduleScreen extends StatefulWidget {
  const ScheduleScreen({super.key});

  @override
  State<ScheduleScreen> createState() => ScheduleScreenState();
}

class ScheduleScreenState extends State<ScheduleScreen> {
  TrainingSchedule? _schedule;
  Map<String, PerformanceLog> _logs = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    final schedule = await Storage.loadSchedule();
    final logs = await Storage.recentLogs(days: 60);
    if (!mounted) return;
    setState(() {
      _schedule = schedule;
      _logs = {for (final l in logs) l.dateKey: l};
      _loading = false;
    });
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

  Future<void> _openDay(ScheduleDay day) async {
    final date = dateForWeekday(DateTime.now(), day.weekday);
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => ScheduleLogScreen(day: day, date: date),
    ));
    reload();
  }

  PerformanceLog? _logFor(ScheduleDay day) {
    final date = dateForWeekday(DateTime.now(), day.weekday);
    return _logs[PerformanceLog.keyFor(date)];
  }

  /// Fraction of this week's prescribed sets that were actually logged.
  double get _weekAdherence {
    final s = _schedule;
    if (s == null) return 0;
    var planned = 0;
    var done = 0;
    for (final day in s.days) {
      planned += day.items.fold(0, (a, i) => a + i.sets);
      done += _logFor(day)?.completedSets ?? 0;
    }
    if (planned == 0) return 0;
    return (done / planned).clamp(0.0, 1.0);
  }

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
              tooltip: S.t('logHistory'),
              icon: const Icon(Icons.fact_check_outlined),
              onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const ScheduleLogHistoryScreen())),
            ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : s == null
              ? _empty()
              : RefreshIndicator(onRefresh: reload, child: _content(s)),
      floatingActionButton: s == null
          ? null
          : FloatingActionButton.extended(
              backgroundColor: GfColors.neon,
              foregroundColor: Colors.black,
              icon: const Icon(Icons.auto_awesome),
              label: Text(S.t('remakeSchedule')),
              onPressed: _openSetup,
            ),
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

  Widget _content(TrainingSchedule s) {
    final ko = S.isKo;
    final today = DateTime.now().weekday;
    return ListView(
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        _summaryCard(s),
        for (final day in s.days) _dayCard(s, day, ko, day.weekday == today),
        _acsmCard(),
      ],
    );
  }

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

  Widget _summaryCard(TrainingSchedule s) {
    final pct = (_weekAdherence * 100).round();
    final scheduledCardio = s.days.fold(0, (a, d) => a + d.cardioMin);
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
                _pill(modeLabel(s.config.mode), GfColors.cyan),
                _pill(S.t(s.config.split.labelKey), GfColors.neon),
                _pill('Lv.${s.config.level}', GfColors.textDim),
                _pill(S.t('acsmBadge'), GfColors.orange),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(S.t('weekAdherence'),
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                const Spacer(),
                Text('$pct%',
                    style: const TextStyle(
                        color: GfColors.neon,
                        fontWeight: FontWeight.w800,
                        fontSize: 18)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: _weekAdherence,
                minHeight: 8,
                backgroundColor: GfColors.surfaceHi,
                valueColor: const AlwaysStoppedAnimation(GfColors.neon),
              ),
            ),
            const SizedBox(height: 14),
            _note(
              Icons.directions_run,
              '${S.t('weeklyCardio')} ${s.weeklyCardioMin}${S.t('minutes')}'
              '  ·  ${S.t('cardioSum')} $scheduledCardio${S.t('minutes')}'
              '${scheduledCardio < s.weeklyCardioMin ? '\n${S.t('cardioGapNote')}' : ''}',
            ),
            const SizedBox(height: 8),
            _note(Icons.info_outline, S.t('freqNote')),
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

  Widget _dayCard(
      TrainingSchedule s, ScheduleDay day, bool ko, bool isToday) {
    final log = _logFor(day);
    final status = log?.status ?? DayStatus.notLogged;
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openDay(day),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor:
                        isToday ? GfColors.neon : GfColors.surfaceHi,
                    child: Text(
                      weekdayLabel(day.weekday),
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: isToday ? Colors.black : GfColors.text,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(S.t(day.titleKey),
                            style: const TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(
                          '${S.t('warmup')} ${day.warmupMin}${S.t('minutes')}'
                          ' · ${S.t('cardioBlock')} ${day.cardioMin}${S.t('minutes')}',
                          style: const TextStyle(
                              color: GfColors.textDim, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  _statusChip(status),
                ],
              ),
              const SizedBox(height: 12),
              for (final item in day.items)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      const Icon(Icons.circle, size: 6, color: GfColors.cyan),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          exerciseByIdOrNull(item.exerciseId)?.name(ko) ??
                              item.exerciseId,
                          style: const TextStyle(fontSize: 14.5),
                        ),
                      ),
                      Text(itemTarget(item),
                          style: const TextStyle(
                              color: GfColors.textDim,
                              fontWeight: FontWeight.w600)),
                      const SizedBox(width: 8),
                      Text('${S.t('restBetweenSets')} ${item.restSec}s',
                          style: const TextStyle(
                              color: GfColors.textDim, fontSize: 11)),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      icon: Icon(
                          status == DayStatus.notLogged
                              ? Icons.edit_note
                              : Icons.edit,
                          size: 18),
                      label: Text(status == DayStatus.notLogged
                          ? S.t('logToday')
                          : S.t('editLog')),
                      onPressed: () => _openDay(day),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _statusChip(DayStatus status) {
    final c = statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(statusLabel(status),
          style:
              TextStyle(color: c, fontSize: 11, fontWeight: FontWeight.w700)),
    );
  }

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

/// Flat list of every performance log the user has written.
class ScheduleLogHistoryScreen extends StatefulWidget {
  const ScheduleLogHistoryScreen({super.key});

  @override
  State<ScheduleLogHistoryScreen> createState() =>
      _ScheduleLogHistoryScreenState();
}

class _ScheduleLogHistoryScreenState extends State<ScheduleLogHistoryScreen> {
  List<PerformanceLog> _logs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final logs = await Storage.loadLogs();
    if (!mounted) return;
    setState(() {
      _logs = logs;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(S.t('logHistory'),
              style: const TextStyle(fontWeight: FontWeight.w800))),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _logs.isEmpty
              ? Center(
                  child: Text(S.t('noLogs'),
                      style: const TextStyle(color: GfColors.textDim)))
              : ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    for (final log in _logs)
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(log.dateKey,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.w700)),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(S.t(log.titleKey),
                                        style: const TextStyle(
                                            color: GfColors.textDim,
                                            fontSize: 13)),
                                  ),
                                  Text(statusLabel(log.status),
                                      style: TextStyle(
                                          color: statusColor(log.status),
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700)),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                '${S.t('adherence')} ${(log.adherence * 100).round()}%'
                                '  ·  ${log.completedSets}/${log.plannedSets} ${S.t('sets')}'
                                '${log.totalVolumeKg > 0 ? '  ·  ${S.t('totalVolume')} ${log.totalVolumeKg.round()}kg' : ''}',
                                style: const TextStyle(
                                    color: GfColors.textDim, fontSize: 12.5),
                              ),
                              if (log.note.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(log.note,
                                    style: const TextStyle(
                                        fontSize: 13, height: 1.4)),
                              ],
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
    );
  }
}
