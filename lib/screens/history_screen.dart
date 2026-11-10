import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/storage.dart';
import '../data/side_activities.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import 'schedule_common.dart';
import 'schedule_log_screen.dart';
import 'replay_screen.dart';
import 'session_review_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => HistoryScreenState();
}

class HistoryScreenState extends State<HistoryScreen> {
  // one timeline: counted sessions, plus the days that only have a log
  // (entered by hand, or a side activity). Newest first.
  List<Object> _entries = [];
  TrainingSchedule? _schedule;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    final sessions = await Storage.loadSessions();
    final logs = await Storage.loadLogs();
    final schedule = await Storage.loadSchedule();
    if (!mounted) return;
    // a counted session also writes that day's log; show the session, not both
    final counted = {for (final s in sessions) dateKeyOf(s.date)};
    final entries = <Object>[
      ...sessions,
      ...logs.where((l) => !counted.contains(l.dateKey)),
    ];
    DateTime at(Object e) =>
        e is WorkoutSession ? e.date : (e as PerformanceLog).date;
    entries.sort((a, b) => at(b).compareTo(at(a)));
    setState(() {
      _entries = entries;
      _schedule = schedule;
      _loaded = true;
    });
  }

  Future<void> _editLog(PerformanceLog log) async {
    final s = _schedule;
    if (s == null || log.isSide || log.dayIndex <= 0) return;
    await Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => ScheduleLogScreen(
            day: s.days[s.wrap(log.dayIndex - 1)], date: log.date)));
    reload();
  }

  Widget _tag(String text, Color color) => Container(
        margin: const EdgeInsets.only(left: 8),
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(text,
            style: TextStyle(
                color: color, fontSize: 11, fontWeight: FontWeight.w700)),
      );

  Widget _logCard(PerformanceLog log, DateFormat df, bool ko) => Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _editLog(log),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(df.format(log.date),
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    _tag(S.t(log.isSide ? 'histSide' : 'histManual'),
                        log.isSide ? GfColors.cyan : GfColors.orange),
                    const Spacer(),
                    Text(statusLabel(log.status),
                        style: TextStyle(
                            color: statusColor(log.status),
                            fontSize: 12,
                            fontWeight: FontWeight.w700)),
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
                  style:
                      const TextStyle(color: GfColors.textDim, fontSize: 13),
                ),
                if (log.note.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(log.note,
                      style: const TextStyle(fontSize: 13, height: 1.4)),
                ],
              ],
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final ko = S.isKo;
    final df = DateFormat(ko ? 'M월 d일 (E) HH:mm' : 'MMM d (E) HH:mm',
        ko ? 'ko' : 'en');
    final dayFmt = DateFormat(ko ? 'M월 d일 (E)' : 'MMM d (E)', ko ? 'ko' : 'en');
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('tabHistory'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : _entries.isEmpty
              ? Center(
                  child: Text(S.t('noHistory'),
                      style: const TextStyle(color: GfColors.textDim)))
              : RefreshIndicator(
                  onRefresh: reload,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: _entries.length,
                    itemBuilder: (ctx, i) {
                      final e = _entries[i];
                      if (e is PerformanceLog) return _logCard(e, dayFmt, ko);
                      final s = e as WorkoutSession;
                      return Card(
                        child: ExpansionTile(
                          shape: const Border(),
                          title: Row(
                            children: [
                              Flexible(
                                child: Text(df.format(s.date),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700)),
                              ),
                              _tag(S.t('histAuto'), GfColors.neon),
                            ],
                          ),
                          subtitle: Text(
                            '${s.totalDurationSec ~/ 60}${S.t('minutes')} · '
                            '${S.t('totalReps')} ${s.totalReps} · '
                            '${S.t('avgRest')} ${s.avgRestSec.toStringAsFixed(0)}${S.t('seconds')}',
                            style: const TextStyle(
                                color: GfColors.textDim, fontSize: 13),
                          ),
                          childrenPadding:
                              const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                icon: const Icon(Icons.edit_note,
                                    size: 18, color: GfColors.cyan),
                                label: Text(S.t('reviewRecords'),
                                    style: const TextStyle(
                                        color: GfColors.cyan)),
                                onPressed: () async {
                                  final changed = await Navigator.of(context)
                                      .push<bool>(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          SessionReviewScreen(session: s),
                                    ),
                                  );
                                  if (changed == true) reload();
                                },
                              ),
                            ),
                            for (final e in s.exercises)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                          exerciseById(e.exerciseId).name(ko)),
                                    ),
                                    Text(
                                      e.sets
                                          .map((x) => '${x.reps}')
                                          .join(' / '),
                                      style: const TextStyle(
                                          color: GfColors.textDim),
                                    ),
                                    const SizedBox(width: 8),
                                    if (e.poseFile != null)
                                      IconButton(
                                        icon: const Icon(Icons.play_circle,
                                            color: GfColors.neon),
                                        tooltip: S.t('replay'),
                                        onPressed: () =>
                                            Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => ReplayScreen(
                                                poseFile: e.poseFile!),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
