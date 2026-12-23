import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/storage.dart';
import '../data/weight_prefs.dart';
import '../logic/acsm_scheduler.dart';
import '../logic/rotation.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import '../widgets/weight_picker.dart';
import 'exercise_detail_screen.dart';
import 'exercise_swap.dart';

/// 운동 기록 — the one screen for "what I actually did" (review 4.6).
///
/// It replaces three screens that each asked the same thing differently:
/// logging today by hand (no phone), logging a day of the plan, and checking
/// what the counter recorded. One row per exercise, a column header over the
/// cells, values the counter recorded already filled in, empty cells for what
/// was not done. "I rested this day" is a quiet link at the bottom and saving
/// is the fixed button.
///
/// Storage stays as it was: a [PerformanceLog] per day (logs/) and the
/// counted [WorkoutSession] (sessions/). When both exist for the day, saving
/// writes the same reps into both so the two never disagree.
class WorkoutLogScreen extends StatefulWidget {
  const WorkoutLogScreen._({
    super.key,
    required this.date,
    this.day,
    this.session,
    this.today = false,
  });

  /// Today, typed by hand: the next session of the rotation (plus anything
  /// carried over). Saving moves the rotation on like a counted session.
  factory WorkoutLogScreen.today({Key? key}) =>
      WorkoutLogScreen._(key: key, date: dateOnly(DateTime.now()), today: true);

  /// A day of the plan (any date): the saved log, or an empty one for [day].
  factory WorkoutLogScreen.day({
    Key? key,
    required ScheduleDay day,
    required DateTime date,
  }) => WorkoutLogScreen._(key: key, date: date, day: day);

  /// What the counter recorded. Uses that day's log when there is one (so
  /// loads can be entered too), otherwise edits the session alone.
  factory WorkoutLogScreen.session({
    Key? key,
    required WorkoutSession session,
    ScheduleDay? day,
  }) => WorkoutLogScreen._(
    key: key,
    date: dateOnly(session.date),
    session: session,
    day: day,
  );

  final DateTime date;
  final ScheduleDay? day;
  final WorkoutSession? session;
  final bool today;

  @override
  State<WorkoutLogScreen> createState() => _WorkoutLogScreenState();
}

class _WorkoutLogScreenState extends State<WorkoutLogScreen> {
  TrainingSchedule? _schedule;
  ExercisePrefs _prefs = const ExercisePrefs();
  PerformanceLog? _log;
  WorkoutSession? _session;

  /// True when only a session exists: the log is a view of it, not saved.
  bool _sessionOnly = false;

  /// A log for this date was already on disk.
  bool _existing = false;

  /// Items from this index on were carried over from a missed day.
  int _makeupFrom = 1 << 30;
  List<MakeupItem> _attached = const [];

  bool _loading = true;
  bool _saving = false;

  final _cells = <String, TextEditingController>{};
  final _note = TextEditingController();
  final _cardio = TextEditingController();
  WeightPrefs _wp = WeightPrefs();
  final Map<String, double> _lastKg = {};
  final Set<String> _addLoad = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _disposeCells();
    _note.dispose();
    _cardio.dispose();
    super.dispose();
  }

  void _disposeCells() {
    for (final c in _cells.values) {
      c.dispose();
    }
    _cells.clear();
  }

  // ------------------------------------------------------------------ load

  Future<void> _load() async {
    final s = await Storage.loadSchedule();
    final prefs = await Storage.loadExercisePrefs();
    final saved = await Storage.loadLog(widget.date);
    _wp = await WeightPrefs.load();
    final all = await Storage.loadLogs()
      ..sort((a, b) => b.date.compareTo(a.date));
    final recent = await Storage.recentLogs();

    // the counted session of this date, if any
    var session = widget.session;
    if (session == null) {
      final sessions = await Storage.loadSessions();
      for (final x in sessions) {
        if (dateKeyOf(x.date) == dateKeyOf(widget.date)) session = x;
      }
    }

    // last load per exercise, for the weight picker's starting point
    final key = PerformanceLog.keyFor(widget.date);
    for (final l in all) {
      if (l.dateKey == key) continue;
      for (final it in l.items) {
        if (_lastKg.containsKey(it.exerciseId)) continue;
        final w = it.sets.fold(0.0, (m, x) => x.weightKg > m ? x.weightKg : m);
        if (w > 0) _lastKg[it.exerciseId] = w;
      }
    }

    final usable = saved != null && !saved.isSide && saved.items.isNotEmpty;
    PerformanceLog? log;
    var sessionOnly = false;
    var attached = const <MakeupItem>[];
    if (usable) {
      log = PerformanceLog.fromJson(saved.toJson());
    } else if (widget.today) {
      if (s != null && s.days.isNotEmpty) {
        final day = s.nextSession;
        attached = s.makeupsFor(day);
        log = PerformanceLog.forDay(day, widget.date);
        log.items.addAll(
          attached.map((m) => LoggedItem.fromScheduleItem(m.item)),
        );
        for (final it in log.items) {
          for (final x in it.sets) {
            x.reps = 0;
            x.timeSec = 0;
          }
        }
      }
    } else if (widget.day != null && widget.session == null) {
      log = PerformanceLog.forDay(widget.day!, widget.date);
      for (final it in log.items) {
        for (final x in it.sets) {
          x.reps = 0;
          x.timeSec = 0;
        }
      }
    } else if (session != null) {
      log = _logOfSession(session);
      sessionOnly = true;
    }

    if (log != null) {
      for (final it in log.items) {
        if (AcsmScheduler.shouldAddLoad(recent, it.exerciseId)) {
          _addLoad.add(it.exerciseId);
        }
      }
    }
    if (!mounted) return;
    _disposeCells();
    if (log != null) _buildCells(log);
    _note.text = log?.note ?? '';
    _cardio.text = (log?.cardioMin ?? 0) > 0 ? '${log!.cardioMin}' : '';
    setState(() {
      _schedule = s;
      _prefs = prefs;
      _log = log;
      _session = session;
      _sessionOnly = sessionOnly;
      _existing = usable;
      _attached = attached;
      _makeupFrom = log == null ? 1 << 30 : log.items.length - attached.length;
      _loading = false;
    });
  }

  /// A read of a counted session as a log, for days that have no log.
  static PerformanceLog _logOfSession(WorkoutSession s) {
    return PerformanceLog(
      dateKey: dateKeyOf(s.date),
      date: s.date,
      dayIndex: 0,
      titleKey: 'reviewTitle',
      items: [
        for (final e in s.exercises)
          () {
            final timed =
                exerciseByIdOrNull(e.exerciseId)?.countMode == CountMode.time;
            return LoggedItem(
              exerciseId: e.exerciseId,
              plannedSets: e.sets.length,
              plannedReps: timed ? 0 : e.targetReps,
              plannedTimeSec: timed ? e.targetReps : 0,
              sets: [
                for (final r in e.sets)
                  LoggedSet(
                    done: r.reps > 0,
                    reps: timed ? 0 : r.reps,
                    timeSec: timed ? r.reps : 0,
                  ),
              ],
            );
          }(),
      ],
    );
  }

  static bool _timed(LoggedItem it) => it.plannedTimeSec > 0;

  static int _value(LoggedItem it, LoggedSet x) =>
      _timed(it) ? x.timeSec : x.reps;

  void _buildCells(PerformanceLog log) {
    for (var i = 0; i < log.items.length; i++) {
      final it = log.items[i];
      for (var k = 0; k < it.sets.length; k++) {
        final x = it.sets[k];
        final v = _value(it, x);
        _cells['$i-$k'] = TextEditingController(
          text: x.done && v > 0 ? '$v' : '',
        );
      }
    }
  }

  // ------------------------------------------------------------------ edit

  void _setValue(LoggedItem it, LoggedSet x, int v) {
    if (_timed(it)) {
      x.timeSec = v;
    } else {
      x.reps = v;
    }
    x.done = v > 0;
    if (x.done) _log?.skipped = false;
  }

  /// Fills every empty set with the plan: "I did it as written".
  void _asPlanned(int i) {
    final it = _log!.items[i];
    setState(() {
      for (var k = 0; k < it.sets.length; k++) {
        final x = it.sets[k];
        if (x.done && _value(it, x) > 0) continue;
        final planned = _timed(it) ? it.plannedTimeSec : it.plannedReps;
        _setValue(it, x, planned);
        _cells['$i-$k']?.text = planned > 0 ? '$planned' : '';
      }
    });
  }

  /// Swiping a set clears it (not done); the snack bar can bring it back.
  void _clearSet(int i, int k) {
    final it = _log!.items[i];
    final x = it.sets[k];
    final before = (x.done, x.reps, x.timeSec, x.weightKg);
    setState(() {
      x.done = false;
      x.reps = 0;
      x.timeSec = 0;
      _cells['$i-$k']?.text = '';
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(S.t('logSetCleared').replaceAll('{n}', '${k + 1}')),
          action: SnackBarAction(
            label: S.t('logUndo'),
            onPressed: () {
              if (!mounted) return;
              setState(() {
                x.done = before.$1;
                x.reps = before.$2;
                x.timeSec = before.$3;
                x.weightKg = before.$4;
                final v = _value(it, x);
                _cells['$i-$k']?.text = x.done && v > 0 ? '$v' : '';
              });
            },
          ),
        ),
      );
  }

  Future<void> _swap(int i) async {
    final s = _schedule;
    if (s == null) return;
    final ok = await showExerciseSwap(
      context,
      schedule: s,
      slot: s.nextIndex,
      itemIndex: i,
      prefs: _prefs,
    );
    if (ok) {
      setState(() => _loading = true);
      await _load();
    }
  }

  // ------------------------------------------------------------------ save

  Future<void> _save() async {
    final log = _log;
    if (log == null) return;
    setState(() => _saving = true);
    log.note = _note.text.trim();
    log.cardioMin = int.tryParse(_cardio.text.trim()) ?? 0;

    var carried = 0;
    if (!_sessionOnly) {
      await Storage.saveLog(log);
      final s = _schedule;
      if (widget.today && !_existing && s != null) {
        final next = Rotation.applyLog(s, log, attached: _attached);
        if (next.nextIndex != s.nextIndex ||
            next.makeups.length != s.makeups.length) {
          await Storage.saveSchedule(
            next,
            reason: log.skipped ? 'skipped' : 'performed',
          );
        }
        carried = Rotation.carryOver(log).length;
      }
    }
    final session = _session;
    if (session != null) await Storage.saveSession(_syncSession(session, log));

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          carried > 0
              ? S.t('logSavedCarried').replaceFirst('{n}', '$carried')
              : S.t('logSaved'),
        ),
      ),
    );
    Navigator.of(context).pop(true);
  }

  /// The counted session with the reps from the log; rests and the motion
  /// file stay as recorded.
  static WorkoutSession _syncSession(WorkoutSession s, PerformanceLog log) {
    final pending = [...log.items];
    return WorkoutSession(
      id: s.id,
      date: s.date,
      totalDurationSec: s.totalDurationSec,
      exercises: [
        for (final e in s.exercises)
          () {
            final idx = pending.indexWhere((i) => i.exerciseId == e.exerciseId);
            if (idx < 0) return e;
            final it = pending.removeAt(idx);
            return ExerciseResult(
              exerciseId: e.exerciseId,
              targetReps: e.targetReps,
              poseFile: e.poseFile,
              selfCheck: e.selfCheck,
              form: e.form,
              sets: [
                for (var k = 0; k < e.sets.length; k++)
                  SetRecord(
                    reps: k < it.sets.length
                        ? (it.sets[k].done ? _value(it, it.sets[k]) : 0)
                        : e.sets[k].reps,
                    durationSec: e.sets[k].durationSec,
                    restAfterSec: e.sets[k].restAfterSec,
                  ),
              ],
            );
          }(),
      ],
    );
  }

  Future<void> _delete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(S.t('deleteLog')),
        content: Text(S.t('logDeleteBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(S.t('cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: GfColors.error,
              foregroundColor: Colors.white,
            ),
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

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final log = _log;
    final ko = S.isKo;
    final date = DateFormat(
      ko ? 'M월 d일 (E)' : 'EEE, MMM d',
      ko ? 'ko' : 'en',
    ).format(widget.date);
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(S.t('logScreenTitle')),
            Text(
              log == null || _sessionOnly || log.titleKey == 'reviewTitle'
                  ? date
                  : '$date · ${S.t(log.titleKey)}',
              style: GfType.label,
            ),
          ],
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : log == null
          ? Padding(
              padding: const EdgeInsets.all(24),
              child: Text(S.t('noScheduleTitle'), style: GfType.body),
            )
          : _body(log),
      bottomNavigationBar: _loading || log == null
          ? null
          : SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: GfColors.onAction,
                          ),
                        )
                      : Text(S.t('save')),
                ),
              ),
            ),
    );
  }

  Widget _body(PerformanceLog log) {
    final counted = _session != null;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
          child: Text(
            log.skipped
                ? S.t('logRestedOn')
                : counted
                ? S.t('logHintCounted')
                : S.t('logHintHand'),
            style: GfType.label,
          ),
        ),
        if (!log.skipped)
          for (var i = 0; i < log.items.length; i++) ...[
            _exercise(log, i),
            const SizedBox(height: 10),
          ],
        if (!log.skipped &&
            !_sessionOnly &&
            (log.plannedCardioMin > 0 || log.cardioMin > 0))
          _cardioRow(log),
        if (!_sessionOnly) ...[
          const SizedBox(height: 10),
          TextField(
            controller: _note,
            minLines: 1,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: S.t('noteHint'),
              fillColor: GfColors.surfaceHi,
            ),
          ),
        ],
        const SizedBox(height: 16),
        if (!_sessionOnly)
          Center(
            child: TextButton(
              onPressed: () => setState(() {
                log.skipped = !log.skipped;
                if (log.skipped) {
                  for (var i = 0; i < log.items.length; i++) {
                    for (var k = 0; k < log.items[i].sets.length; k++) {
                      log.items[i].sets[k].done = false;
                      _cells['$i-$k']?.text = '';
                    }
                  }
                }
              }),
              child: Text(
                log.skipped ? S.t('logRestedUndo') : S.t('logRested'),
                style: GfType.label.copyWith(color: GfColors.textDim),
              ),
            ),
          ),
        if (_existing)
          Center(
            child: TextButton(
              onPressed: _delete,
              child: Text(
                S.t('deleteLog'),
                style: GfType.label.copyWith(color: GfColors.error),
              ),
            ),
          ),
      ],
    );
  }

  Widget _exercise(PerformanceLog log, int i) {
    final ko = S.isKo;
    final it = log.items[i];
    final def = exerciseByIdOrNull(it.exerciseId);
    final timed = _timed(it);
    final weighted = (def?.weighted ?? false) && !_sessionOnly;
    final makeup = i >= _makeupFrom;
    final planned = timed
        ? '${it.plannedSets}×${it.plannedTimeSec}${S.t('seconds')}'
        : '${it.plannedSets}×${it.plannedReps}';
    final canSwap = widget.today && !_existing && !makeup;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 8, 10),
      decoration: const BoxDecoration(
        color: GfColors.surface,
        borderRadius: GfRadius.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (makeup) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: GfColors.warn),
                    borderRadius: GfRadius.smAll,
                  ),
                  child: Text(
                    S.t('makeupBadge'),
                    style: GfType.caption.copyWith(color: GfColors.warn),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: InkWell(
                  borderRadius: GfRadius.smAll,
                  onTap: () =>
                      ExerciseDetailScreen.open(context, it.exerciseId),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      def?.name(ko) ?? it.exerciseId,
                      style: GfType.title2,
                    ),
                  ),
                ),
              ),
              if (canSwap)
                IconButton(
                  tooltip: S.t('swapShort'),
                  icon: const Icon(Icons.swap_horiz, size: 20),
                  onPressed: () => _swap(i),
                ),
              TextButton(
                onPressed: () => _asPlanned(i),
                child: Text(S.t('logAsPlanned')),
              ),
            ],
          ),
          Text(
            '${S.t('planned')} $planned',
            style: GfType.tabular(GfType.label),
          ),
          if (_addLoad.contains(it.exerciseId))
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Row(
                children: [
                  const Icon(Icons.trending_up, size: 14, color: GfColors.warn),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      S.t('addLoadHint'),
                      style: GfType.label.copyWith(color: GfColors.warn),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          // column names over the cells
          Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  child: Text(S.t('logColSet'), style: GfType.caption),
                ),
                if (weighted) ...[
                  Expanded(
                    child: Text(S.t('logColWeight'), style: GfType.caption),
                  ),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: Text(
                    timed ? S.t('logColTime') : S.t('logColReps'),
                    style: GfType.caption,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          for (var k = 0; k < it.sets.length; k++) _setRow(it, i, k, weighted),
        ],
      ),
    );
  }

  Widget _setRow(LoggedItem it, int i, int k, bool weighted) {
    final x = it.sets[k];
    final timed = _timed(it);
    final planned = timed ? it.plannedTimeSec : it.plannedReps;
    final row = Padding(
      padding: const EdgeInsets.fromLTRB(0, 3, 6, 3),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Text(
              '${k + 1}',
              style: GfType.tabular(GfType.body).copyWith(
                color: x.done ? GfColors.text : GfColors.textDim,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          if (weighted) ...[
            Expanded(child: _weightCell(it, x)),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: TextField(
              controller: _cells['$i-$k'],
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: GfType.tabular(
                GfType.body,
              ).copyWith(fontWeight: FontWeight.w700),
              decoration: InputDecoration(
                isDense: true,
                filled: true,
                fillColor: GfColors.surfaceHi,
                hintStyle: GfType.tabular(
                  GfType.body,
                ).copyWith(color: GfColors.textDim.withValues(alpha: 0.45)),
                hintText: planned > 0 ? '$planned' : null,
                suffixText: timed ? S.t('seconds') : S.t('reps'),
                suffixStyle: GfType.label,
              ),
              onChanged: (v) =>
                  setState(() => _setValue(it, x, int.tryParse(v) ?? 0)),
            ),
          ),
        ],
      ),
    );
    return Dismissible(
      key: ValueKey('set-$i-$k-${x.hashCode}'),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        _clearSet(i, k);
        return false; // the row stays; only its values go
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        decoration: BoxDecoration(
          color: GfColors.error.withValues(alpha: 0.2),
          borderRadius: GfRadius.smAll,
        ),
        child: const Icon(Icons.delete_outline, color: GfColors.error),
      ),
      child: row,
    );
  }

  /// The load, tapped rather than typed: opens the picker (kg / lb, step,
  /// last time's value). A chosen load also fills the exercise's other sets
  /// that are still empty.
  Widget _weightCell(LoggedItem it, LoggedSet x) {
    final has = x.weightKg > 0;
    return InkWell(
      borderRadius: GfRadius.smAll,
      onTap: () async {
        final def = exerciseByIdOrNull(it.exerciseId);
        final kg = await showWeightPicker(
          context,
          prefs: _wp,
          exerciseId: it.exerciseId,
          exerciseName: def?.name(S.isKo) ?? it.exerciseId,
          currentKg: x.weightKg,
          lastKg: _lastKg[it.exerciseId] ?? 0,
        );
        if (kg == null || !mounted) return;
        setState(() {
          x.weightKg = kg;
          if (kg > 0) {
            for (final other in it.sets) {
              if (other.weightKg <= 0) other.weightKg = kg;
            }
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        decoration: const BoxDecoration(
          color: GfColors.surfaceHi,
          borderRadius: GfRadius.smAll,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                has ? _wp.label(x.weightKg) : S.t('weightEmpty'),
                style: GfType.tabular(GfType.body).copyWith(
                  fontWeight: FontWeight.w700,
                  color: has ? GfColors.text : GfColors.textDim,
                ),
              ),
            ),
            const Icon(Icons.unfold_more, size: 16, color: GfColors.textDim),
          ],
        ),
      ),
    );
  }

  Widget _cardioRow(PerformanceLog log) => Container(
    padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
    decoration: const BoxDecoration(
      color: GfColors.surface,
      borderRadius: GfRadius.mdAll,
    ),
    child: Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(S.t('cardioBlock'), style: GfType.title2),
              if (log.plannedCardioMin > 0)
                Text(
                  '${S.t('planned')} ${log.plannedCardioMin}${S.t('minutes')}',
                  style: GfType.label,
                ),
            ],
          ),
        ),
        SizedBox(
          width: 110,
          child: TextField(
            controller: _cardio,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: GfType.tabular(
              GfType.body,
            ).copyWith(fontWeight: FontWeight.w700),
            decoration: InputDecoration(
              isDense: true,
              filled: true,
              fillColor: GfColors.surfaceHi,
              hintStyle: GfType.tabular(
                GfType.body,
              ).copyWith(color: GfColors.textDim.withValues(alpha: 0.45)),
              hintText: log.plannedCardioMin > 0
                  ? '${log.plannedCardioMin}'
                  : null,
              suffixText: S.t('minutes'),
              suffixStyle: GfType.label,
            ),
          ),
        ),
      ],
    ),
  );
}
