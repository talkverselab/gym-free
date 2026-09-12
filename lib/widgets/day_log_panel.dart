import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../models/schedule.dart';
import '../screens/exercise_detail_screen.dart';

/// The "what I actually did" form, embedded right in the schedule card.
///
/// It edits [log] in place and calls [onChanged] after every change so the
/// parent can refresh its progress bar; saving is the parent's job.
class DayLogPanel extends StatefulWidget {
  final PerformanceLog log;

  /// Items from this index on were carried over from a missed day. By
  /// position, not id, because a carry-over can repeat an exercise the day
  /// already has.
  final int makeupFrom;

  final VoidCallback onChanged;

  /// Called with the item index when the user wants a different exercise in
  /// that slot. Null hides the swap button (a saved log cannot be swapped).
  final ValueChanged<int>? onSwap;

  const DayLogPanel({
    super.key,
    required this.log,
    required this.onChanged,
    this.makeupFrom = 1 << 30,
    this.onSwap,
  });

  @override
  State<DayLogPanel> createState() => _DayLogPanelState();
}

class _DayLogPanelState extends State<DayLogPanel> {
  final _reps = <String, TextEditingController>{};
  final _weight = <String, TextEditingController>{};
  late final _note = TextEditingController(text: widget.log.note);
  late final _cardio = TextEditingController(
      text: widget.log.cardioMin > 0 ? '${widget.log.cardioMin}' : '');

  PerformanceLog get log => widget.log;

  @override
  void initState() {
    super.initState();
    _buildControllers();
  }

  @override
  void didUpdateWidget(covariant DayLogPanel old) {
    super.didUpdateWidget(old);
    if (!identical(old.log, widget.log)) {
      _disposeSets();
      _buildControllers();
      _note.text = widget.log.note;
      _cardio.text = widget.log.cardioMin > 0 ? '${widget.log.cardioMin}' : '';
    }
  }

  void _buildControllers() {
    for (var i = 0; i < log.items.length; i++) {
      final item = log.items[i];
      for (var s = 0; s < item.sets.length; s++) {
        final set = item.sets[s];
        final timed = item.plannedTimeSec > 0;
        _reps['$i-$s'] = TextEditingController(
            text: timed
                ? (set.timeSec > 0 ? '${set.timeSec}' : '')
                : (set.reps > 0 ? '${set.reps}' : ''));
        _weight['$i-$s'] = TextEditingController(
            text: set.weightKg > 0 ? _trim(set.weightKg) : '');
      }
    }
  }

  void _disposeSets() {
    for (final c in [..._reps.values, ..._weight.values]) {
      c.dispose();
    }
    _reps.clear();
    _weight.clear();
  }

  @override
  void dispose() {
    _disposeSets();
    _note.dispose();
    _cardio.dispose();
    super.dispose();
  }

  static String _trim(double v) =>
      v == v.roundToDouble() ? '${v.round()}' : v.toStringAsFixed(1);

  void _changed() {
    log.note = _note.text.trim();
    log.cardioMin = int.tryParse(_cardio.text.trim()) ?? 0;
    setState(() {});
    widget.onChanged();
  }

  /// Ticking a set without typing numbers means "as planned".
  void _fill(LoggedItem item, int i, int s) {
    final set = item.sets[s];
    if (item.plannedTimeSec > 0) {
      if (set.timeSec <= 0) set.timeSec = item.plannedTimeSec;
      _reps['$i-$s']?.text = '${set.timeSec}';
    } else {
      if (set.reps <= 0) set.reps = item.plannedReps;
      _reps['$i-$s']?.text = '${set.reps}';
    }
  }

  @override
  Widget build(BuildContext context) {
    final ko = S.isKo;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile.adaptive(
          dense: true,
          contentPadding: EdgeInsets.zero,
          value: log.skipped,
          activeThumbColor: GfColors.danger,
          title: Text(S.t('markSkipped'),
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(S.t('skipCarriesOver'),
              style: const TextStyle(color: GfColors.textDim, fontSize: 12)),
          onChanged: (v) {
            log.skipped = v;
            if (v) {
              for (final item in log.items) {
                for (final set in item.sets) {
                  set.done = false;
                }
              }
            }
            _changed();
          },
        ),
        if (!log.skipped)
          for (var i = 0; i < log.items.length; i++) _item(i, ko),
        if (!log.skipped && log.plannedCardioMin > 0) _cardioRow(),
        const SizedBox(height: 8),
        TextField(
          controller: _note,
          minLines: 1,
          maxLines: 3,
          onChanged: (_) => _changed(),
          decoration: InputDecoration(
            isDense: true,
            hintText: S.t('noteHint'),
            hintStyle: const TextStyle(color: GfColors.textDim, fontSize: 13),
            fillColor: GfColors.surfaceHi,
          ),
        ),
      ],
    );
  }

  Widget _item(int i, bool ko) {
    final item = log.items[i];
    final def = exerciseByIdOrNull(item.exerciseId);
    final timed = item.plannedTimeSec > 0;
    final weighted = def?.weighted ?? false;
    final allDone = item.sets.isNotEmpty && item.sets.every((s) => s.done);
    final makeup = i >= widget.makeupFrom;

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (makeup) ...[
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: GfColors.orange.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(S.t('makeupBadge'),
                      style: const TextStyle(
                          color: GfColors.orange,
                          fontSize: 11,
                          fontWeight: FontWeight.w800)),
                ),
                const SizedBox(width: 6),
              ],
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(6),
                  onTap: () =>
                      ExerciseDetailScreen.open(context, item.exerciseId),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        Flexible(
                          child: Text(def?.name(ko) ?? item.exerciseId,
                              style: const TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 4),
                        const Icon(Icons.help_outline,
                            size: 15, color: GfColors.textDim),
                      ],
                    ),
                  ),
                ),
              ),
              Text(
                '${item.plannedSets}×'
                '${timed ? '${item.plannedTimeSec}${S.t('seconds')}' : item.plannedReps}',
                style: const TextStyle(
                    color: GfColors.textDim, fontWeight: FontWeight.w600),
              ),
              if (widget.onSwap != null && !makeup)
                TextButton.icon(
                  style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact,
                      padding: const EdgeInsets.symmetric(horizontal: 8)),
                  icon: const Icon(Icons.swap_horiz, size: 18),
                  label: Text(S.t('swapShort'),
                      style: const TextStyle(fontSize: 12)),
                  onPressed: () => widget.onSwap!(i),
                ),
              IconButton(
                visualDensity: VisualDensity.compact,
                tooltip: S.t('doneLabel'),
                icon: Icon(Icons.done_all,
                    color: allDone ? GfColors.neon : GfColors.textDim),
                onPressed: () {
                  final target = !allDone;
                  for (var s = 0; s < item.sets.length; s++) {
                    item.sets[s].done = target;
                    if (target) _fill(item, i, s);
                  }
                  if (target) log.skipped = false;
                  _changed();
                },
              ),
            ],
          ),
          for (var s = 0; s < item.sets.length; s++)
            _setRow(item, i, s, timed, weighted),
        ],
      ),
    );
  }

  Widget _setRow(LoggedItem item, int i, int s, bool timed, bool weighted) {
    final set = item.sets[s];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child: Checkbox(
              value: set.done,
              activeColor: GfColors.neon,
              checkColor: Colors.black,
              onChanged: (v) {
                set.done = v == true;
                if (set.done) {
                  _fill(item, i, s);
                  log.skipped = false;
                }
                _changed();
              },
            ),
          ),
          SizedBox(
            width: 44,
            child: Text('${s + 1}${S.t('setNo')}',
                style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: set.done ? GfColors.text : GfColors.textDim)),
          ),
          Expanded(
            child: _num(
              _reps['$i-$s']!,
              timed ? S.t('seconds') : S.t('reps'),
              onChanged: (v) {
                final n = int.tryParse(v) ?? 0;
                if (timed) {
                  set.timeSec = n;
                } else {
                  set.reps = n;
                }
                if (n > 0) {
                  set.done = true;
                  log.skipped = false;
                }
                _changed();
              },
            ),
          ),
          if (weighted) ...[
            const SizedBox(width: 8),
            Expanded(
              child: _num(
                _weight['$i-$s']!,
                'kg',
                decimal: true,
                onChanged: (v) {
                  set.weightKg = double.tryParse(v) ?? 0;
                  _changed();
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _cardioRow() => Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Row(
          children: [
            const Icon(Icons.directions_run, color: GfColors.cyan, size: 18),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                '${S.t('cardioBlock')} · ${S.t('planned')} '
                '${log.plannedCardioMin}${S.t('minutes')}',
                style: const TextStyle(fontSize: 13),
              ),
            ),
            SizedBox(
              width: 96,
              child: _num(_cardio, S.t('minutes'), onChanged: (_) => _changed()),
            ),
          ],
        ),
      );

  Widget _num(
    TextEditingController c,
    String suffix, {
    required ValueChanged<String> onChanged,
    bool decimal = false,
  }) =>
      TextField(
        controller: c,
        keyboardType: TextInputType.numberWithOptions(decimal: decimal),
        inputFormatters: [
          FilteringTextInputFormatter.allow(
              decimal ? RegExp(r'[0-9.]') : RegExp(r'[0-9]')),
        ],
        style: const TextStyle(fontWeight: FontWeight.w700),
        decoration: InputDecoration(
          isDense: true,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
          fillColor: GfColors.surfaceHi,
          suffixText: suffix,
          suffixStyle: const TextStyle(color: GfColors.textDim, fontSize: 12),
        ),
        onChanged: onChanged,
      );
}
