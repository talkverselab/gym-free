import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/storage.dart';
import '../logic/rotation.dart';
import '../models/schedule.dart';
import '../widgets/day_log_panel.dart';
import 'exercise_swap.dart';
import 'schedule_common.dart';

/// "Did it without the phone": today's session logged by hand.
///
/// The camera / pocket counter is the main way to train (home → start); this
/// is the fallback for a day the phone stayed in the bag. It used to sit on
/// the schedule tab as a second "today" card, which made two ways to do the
/// same workout. Saving moves the rotation on exactly like a counted session.
class ManualLogScreen extends StatefulWidget {
  const ManualLogScreen({super.key});

  @override
  State<ManualLogScreen> createState() => _ManualLogScreenState();
}

class _ManualLogScreenState extends State<ManualLogScreen> {
  TrainingSchedule? _schedule;
  ExercisePrefs _prefs = const ExercisePrefs();
  PerformanceLog? _draft;
  List<MakeupItem> _attached = [];
  bool _loggedToday = false;
  bool _loading = true;
  bool _saving = false;

  DateTime get _today => dateOnly(DateTime.now());

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await Storage.loadSchedule();
    final logs = await Storage.recentLogs(days: 7);
    final prefs = await Storage.loadExercisePrefs();
    if (!mounted) return;
    PerformanceLog? saved;
    for (final l in logs) {
      if (l.dateKey == dateKeyOf(_today)) saved = l;
    }
    setState(() {
      _schedule = s;
      _prefs = prefs;
      _loading = false;
      if (s == null || s.days.isEmpty) {
        _draft = null;
        return;
      }
      _loggedToday = saved != null && !saved.isSide;
      if (_loggedToday) {
        _draft = PerformanceLog.fromJson(saved!.toJson());
        _attached = const [];
        return;
      }
      final session = s.nextSession;
      _attached = s.makeupsFor(session);
      final log = PerformanceLog.forDay(session, _today);
      log.items
          .addAll(_attached.map((m) => LoggedItem.fromScheduleItem(m.item)));
      _draft = log;
    });
  }

  Future<void> _save() async {
    final s = _schedule;
    final log = _draft;
    if (s == null || log == null) return;
    setState(() => _saving = true);
    await Storage.saveLog(log);
    final next = Rotation.applyLog(s, log, attached: _attached);
    if (next.nextIndex != s.nextIndex ||
        next.makeups.length != s.makeups.length) {
      await Storage.saveSchedule(next,
          reason: log.skipped ? 'skipped' : 'performed');
    }
    final carried = Rotation.carryOver(log).length;
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(carried > 0
          ? S.t('logSavedCarried').replaceFirst('{n}', '$carried')
          : S.t('logSaved')),
    ));
    Navigator.of(context).pop(true);
  }

  Future<void> _swapExercise(int itemIndex) async {
    final s = _schedule;
    if (s == null) return;
    final ok = await showExerciseSwap(context,
        schedule: s, slot: s.nextIndex, itemIndex: itemIndex, prefs: _prefs);
    if (ok) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final s = _schedule;
    final log = _draft;
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('noPhoneTitle'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : s == null || log == null
              ? Center(
                  child: Text(S.t('noScheduleTitle'),
                      style: const TextStyle(color: GfColors.textDim)))
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                  children: [
                    Text(
                      S.t(s.days[s.wrap(Rotation.todaySlot(
                              s, _loggedToday ? log : null))]
                          .titleKey),
                      style: const TextStyle(
                          fontSize: 20, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _loggedToday
                          ? '${statusLabel(log.status)} · ${S.t('adherence')} ${(log.adherence * 100).round()}%'
                          : S.t('noPhoneBody'),
                      style: TextStyle(
                          color: _loggedToday
                              ? statusColor(log.status)
                              : GfColors.textDim,
                          fontSize: 13,
                          height: 1.4),
                    ),
                    const SizedBox(height: 8),
                    DayLogPanel(
                      key: ValueKey(
                          '${log.dateKey}-${log.dayIndex}-${log.items.length}'),
                      log: log,
                      makeupFrom: log.items.length - _attached.length,
                      onChanged: () => setState(() {}),
                      onSwap: _loggedToday ? null : _swapExercise,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      icon: _saving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.4, color: Colors.black))
                          : const Icon(Icons.check),
                      label: Text(
                          _loggedToday ? S.t('editLog') : S.t('saveLog')),
                      onPressed: _saving ? null : _save,
                    ),
                  ],
                ),
    );
  }
}
