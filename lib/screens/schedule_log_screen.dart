import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/storage.dart';
import '../data/weight_prefs.dart';
import '../logic/acsm_scheduler.dart';
import '../models/schedule.dart';
import '../widgets/weight_picker.dart';
import 'schedule_common.dart';

/// "Did I actually do it?" — the user ticks the sets they really completed and
/// types the real reps and load. This is what feeds progression back into the
/// next generated schedule.
class ScheduleLogScreen extends StatefulWidget {
  final ScheduleDay day;
  final DateTime date;

  const ScheduleLogScreen({super.key, required this.day, required this.date});

  @override
  State<ScheduleLogScreen> createState() => _ScheduleLogScreenState();
}

class _ScheduleLogScreenState extends State<ScheduleLogScreen> {
  PerformanceLog? _log;
  bool _loading = true;
  bool _existing = false;
  final Set<String> _addLoad = {};

  final _noteCtl = TextEditingController();
  final _cardioCtl = TextEditingController();
  final _repCtls = <String, TextEditingController>{};
  WeightPrefs _wp = WeightPrefs();

  /// Last load logged per exercise (kg) — the picker's starting point.
  final Map<String, double> _lastKg = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _noteCtl.dispose();
    _cardioCtl.dispose();
    for (final c in _repCtls.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final saved = await Storage.loadLog(widget.date);
    final recent = await Storage.recentLogs();
    _wp = await WeightPrefs.load();
    // newest first; the first log with a load for an exercise is "last time"
    final all = await Storage.loadLogs()
      ..sort((a, b) => b.date.compareTo(a.date));
    final today = PerformanceLog.keyFor(widget.date);
    for (final l in all) {
      if (l.dateKey == today) continue;
      for (final it in l.items) {
        if (_lastKg.containsKey(it.exerciseId)) continue;
        final w = it.sets.fold(0.0, (m, s) => s.weightKg > m ? s.weightKg : m);
        if (w > 0) _lastKg[it.exerciseId] = w;
      }
    }
    final log = saved ?? PerformanceLog.forDay(widget.day, widget.date);
    if (!mounted) return;

    for (var i = 0; i < log.items.length; i++) {
      final item = log.items[i];
      for (var s = 0; s < item.sets.length; s++) {
        final key = '$i-$s';
        final set = item.sets[s];
        _repCtls[key] = TextEditingController(
            text: item.plannedTimeSec > 0
                ? (set.timeSec > 0 ? '${set.timeSec}' : '')
                : (set.reps > 0 ? '${set.reps}' : ''));
      }
      if (AcsmScheduler.shouldAddLoad(recent, item.exerciseId)) {
        _addLoad.add(item.exerciseId);
      }
    }
    _noteCtl.text = log.note;
    _cardioCtl.text = log.cardioMin > 0 ? '${log.cardioMin}' : '';

    setState(() {
      _log = log;
      _existing = saved != null;
      _loading = false;
    });
  }

  Future<void> _save() async {
    final log = _log;
    if (log == null) return;
    log.note = _noteCtl.text.trim();
    log.cardioMin = int.tryParse(_cardioCtl.text.trim()) ?? 0;
    await Storage.saveLog(log);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(S.t('logSaved'))));
    Navigator.pop(context, true);
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        backgroundColor: GfColors.surface,
        title: Text(S.t('deleteLog')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(S.t('cancel'))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: GfColors.danger),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(S.t('delete')),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await Storage.deleteLog(widget.date);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final log = _log;
    if (_loading || log == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final ko = S.isKo;
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.t(widget.day.titleKey),
                style: const TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 17)),
            Text('${log.dateKey} (${weekdayLabel(widget.date.weekday)})',
                style:
                    const TextStyle(color: GfColors.textDim, fontSize: 12)),
          ],
        ),
        actions: [
          if (_existing)
            IconButton(
              tooltip: S.t('deleteLog'),
              icon: const Icon(Icons.delete_outline, color: GfColors.textDim),
              onPressed: _delete,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 120),
        children: [
          _headerCard(log),
          if (!log.skipped)
            for (var i = 0; i < log.items.length; i++) _itemCard(log, i, ko),
          if (!log.skipped) _cardioCard(),
          _noteCard(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: const Icon(Icons.save),
              label: Text(S.t('saveLog')),
              onPressed: _save,
            ),
          ),
        ),
      ),
    );
  }

  Widget _headerCard(PerformanceLog log) {
    final pct = (log.adherence * 100).round();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.t('logTitle'),
                style:
                    const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(S.t('logBody'),
                style: const TextStyle(
                    color: GfColors.textDim, fontSize: 13, height: 1.4)),
            const SizedBox(height: 14),
            Row(
              children: [
                Text('${S.t('adherence')}  ',
                    style: const TextStyle(fontWeight: FontWeight.w700)),
                Text('$pct%',
                    style: TextStyle(
                        color: statusColor(log.status),
                        fontWeight: FontWeight.w800,
                        fontSize: 18)),
                const Spacer(),
                Text('${log.completedSets}/${log.plannedSets} ${S.t('sets')}',
                    style: const TextStyle(
                        color: GfColors.textDim, fontSize: 13)),
              ],
            ),
            const SizedBox(height: 10),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: log.skipped,
              activeThumbColor: GfColors.danger,
              title: Text(S.t('markSkipped'),
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              onChanged: (v) => setState(() {
                log.skipped = v;
                if (v) {
                  for (final item in log.items) {
                    for (final s in item.sets) {
                      s.done = false;
                    }
                  }
                }
              }),
            ),
          ],
        ),
      ),
    );
  }

  Widget _itemCard(PerformanceLog log, int index, bool ko) {
    final item = log.items[index];
    final def = exerciseByIdOrNull(item.exerciseId);
    final timed = item.plannedTimeSec > 0;
    final weighted = def?.weighted ?? false;
    final allDone = item.sets.every((s) => s.done);

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(def?.name(ko) ?? item.exerciseId,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 3),
                      Text(
                        '${S.t('planned')} ${item.plannedSets}×'
                        '${timed ? '${item.plannedTimeSec}${S.t('seconds')}' : '${item.plannedReps}${S.t('reps')}'}',
                        style: const TextStyle(
                            color: GfColors.textDim, fontSize: 12.5),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: S.t('doneLabel'),
                  icon: Icon(allDone ? Icons.done_all : Icons.done_all_outlined,
                      color: allDone ? GfColors.neon : GfColors.textDim),
                  onPressed: () => setState(() {
                    final target = !allDone;
                    for (var s = 0; s < item.sets.length; s++) {
                      item.sets[s].done = target;
                      if (target) _fillDefaults(item, index, s, timed);
                    }
                    if (target) log.skipped = false;
                  }),
                ),
              ],
            ),
            if (_addLoad.contains(item.exerciseId))
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  children: [
                    const Icon(Icons.trending_up,
                        size: 14, color: GfColors.orange),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(S.t('addLoadHint'),
                          style: const TextStyle(
                              color: GfColors.orange, fontSize: 12)),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 6),
            for (var s = 0; s < item.sets.length; s++)
              _setRow(log, item, index, s, timed, weighted),
          ],
        ),
      ),
    );
  }

  /// When a set is ticked without typed numbers, assume the plan was met.
  void _fillDefaults(LoggedItem item, int index, int s, bool timed) {
    final key = '$index-$s';
    final set = item.sets[s];
    if (timed) {
      if (set.timeSec <= 0) set.timeSec = item.plannedTimeSec;
      _repCtls[key]?.text = '${set.timeSec}';
    } else {
      if (set.reps <= 0) set.reps = item.plannedReps;
      _repCtls[key]?.text = '${set.reps}';
    }
  }

  Widget _setRow(PerformanceLog log, LoggedItem item, int index, int s,
      bool timed, bool weighted) {
    final key = '$index-$s';
    final set = item.sets[s];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Checkbox(
              value: set.done,
              activeColor: GfColors.neon,
              checkColor: Colors.black,
              onChanged: (v) => setState(() {
                set.done = v == true;
                if (set.done) {
                  _fillDefaults(item, index, s, timed);
                  log.skipped = false;
                }
              }),
            ),
          ),
          SizedBox(
            width: 46,
            child: Text('${s + 1}${S.t('setNo')}',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: set.done ? GfColors.text : GfColors.textDim)),
          ),
          Expanded(
            child: _numField(
              controller: _repCtls[key]!,
              suffix: timed ? S.t('seconds') : S.t('reps'),
              onChanged: (v) => setState(() {
                final n = int.tryParse(v) ?? 0;
                if (timed) {
                  set.timeSec = n;
                } else {
                  set.reps = n;
                }
                if (n > 0 && !set.done) {
                  set.done = true;
                  log.skipped = false;
                }
              }),
            ),
          ),
          if (weighted) ...[
            const SizedBox(width: 8),
            Expanded(
              child: _weightCell(item, set),
            ),
          ],
        ],
      ),
    );
  }

  /// The load, tapped rather than typed: opens the picker (kg / lb, step,
  /// last time's value). A chosen load also fills the exercise's other sets
  /// that are still empty — the same weight across sets is the norm.
  Widget _weightCell(LoggedItem item, LoggedSet set) {
    final has = set.weightKg > 0;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () async {
        final def = exerciseByIdOrNull(item.exerciseId);
        final kg = await showWeightPicker(
          context,
          prefs: _wp,
          exerciseId: item.exerciseId,
          exerciseName: def?.name(S.isKo) ?? item.exerciseId,
          currentKg: set.weightKg,
          lastKg: _lastKg[item.exerciseId] ?? 0,
        );
        if (kg == null || !mounted) return;
        setState(() {
          set.weightKg = kg;
          if (kg > 0) {
            for (final other in item.sets) {
              if (other.weightKg <= 0) other.weightKg = kg;
            }
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: GfColors.surfaceHi,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                has ? _wp.label(set.weightKg) : S.t('weightEmpty'),
                style: TextStyle(
                    fontWeight: FontWeight.w700,
                    color: has ? GfColors.text : GfColors.textDim),
              ),
            ),
            const Icon(Icons.unfold_more, size: 16, color: GfColors.textDim),
          ],
        ),
      ),
    );
  }

  Widget _numField({
    required TextEditingController controller,
    required String suffix,
    required ValueChanged<String> onChanged,
    bool decimal = false,
  }) =>
      TextField(
        controller: controller,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        inputFormatters: [
          FilteringTextInputFormatter.allow(
              decimal ? RegExp(r'[0-9.]') : RegExp(r'[0-9]')),
        ],
        style: const TextStyle(fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          fillColor: GfColors.surfaceHi,
          suffixText: suffix,
          suffixStyle:
              const TextStyle(color: GfColors.textDim, fontSize: 12),
        ),
        onChanged: onChanged,
      );

  Widget _cardioCard() => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              const Icon(Icons.directions_run, color: GfColors.cyan, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${S.t('cardioDone')}\n'
                  '${S.t('planned')} ${widget.day.cardioMin}${S.t('minutes')}',
                  style: const TextStyle(fontSize: 13, height: 1.5),
                ),
              ),
              SizedBox(
                width: 96,
                child: _numField(
                  controller: _cardioCtl,
                  suffix: S.t('minutes'),
                  onChanged: (_) {},
                ),
              ),
            ],
          ),
        ),
      );

  Widget _noteCard() => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _noteCtl,
            maxLines: 4,
            minLines: 3,
            decoration: InputDecoration(
              hintText: S.t('noteHint'),
              hintStyle: const TextStyle(color: GfColors.textDim, fontSize: 13),
              fillColor: GfColors.surfaceHi,
            ),
          ),
        ),
      );
}
