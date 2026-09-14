import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/weight_prefs.dart';

/// Bottom sheet for entering the load of a set without typing: a big value
/// with − / + in the chosen increment, a row of nearby values to tap, the
/// kg / lb switch and the increment for this exercise (or for all).
///
/// Starts from the set's current load, else the last load the user logged
/// for this exercise, else zero. Returns the value in kg; 0 clears; null
/// means the sheet was dismissed.
Future<double?> showWeightPicker(
  BuildContext context, {
  required WeightPrefs prefs,
  required String exerciseId,
  required String exerciseName,
  required double currentKg,
  required double lastKg,
}) {
  return showModalBottomSheet<double>(
    context: context,
    backgroundColor: GfColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (_) => _WeightSheet(
      prefs: prefs,
      exerciseId: exerciseId,
      exerciseName: exerciseName,
      currentKg: currentKg,
      lastKg: lastKg,
    ),
  );
}

class _WeightSheet extends StatefulWidget {
  final WeightPrefs prefs;
  final String exerciseId;
  final String exerciseName;
  final double currentKg;
  final double lastKg;

  const _WeightSheet({
    required this.prefs,
    required this.exerciseId,
    required this.exerciseName,
    required this.currentKg,
    required this.lastKg,
  });

  @override
  State<_WeightSheet> createState() => _WeightSheetState();
}

class _WeightSheetState extends State<_WeightSheet> {
  late double _kg; // the value being edited, always kept in kg

  WeightPrefs get p => widget.prefs;
  double get _step => p.stepOf(widget.exerciseId);
  double get _shown => p.toDisplay(_kg);

  @override
  void initState() {
    super.initState();
    _kg = widget.currentKg > 0 ? widget.currentKg : widget.lastKg;
    _kg = p.toKg(p.snap(_shown, widget.exerciseId));
  }

  void _set(double shown) =>
      setState(() => _kg = p.toKg(shown < 0 ? 0 : shown));

  Future<void> _setUnit(String u) async {
    setState(() {
      p.unit = u;
      // keep the increments sensible when the unit flips
      if (!p.choices.contains(p.step)) p.step = p.isKg ? 2.5 : 5;
      p.steps.removeWhere((_, v) => !p.choices.contains(v));
      _kg = p.toKg(p.snap(_shown, widget.exerciseId));
    });
    await p.save();
  }

  Future<void> _setStep(double s, {bool all = false}) async {
    setState(() {
      if (all) {
        p.step = s;
        p.steps.remove(widget.exerciseId);
      } else {
        p.steps[widget.exerciseId] = s;
      }
      _kg = p.toKg(p.snap(_shown, widget.exerciseId));
    });
    await p.save();
  }

  @override
  Widget build(BuildContext context) {
    final step = _step;
    final base = _shown;
    // nearby values to tap: three below, four above
    final quick = [
      for (var i = -3; i <= 4; i++)
        if (base + i * step >= 0) base + i * step,
    ];
    final ownStep = p.steps.containsKey(widget.exerciseId);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(widget.exerciseName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 17, fontWeight: FontWeight.w800)),
                ),
                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'kg', label: Text('kg')),
                    ButtonSegment(value: 'lb', label: Text('lb')),
                  ],
                  selected: {p.unit},
                  showSelectedIcon: false,
                  style: const ButtonStyle(
                      visualDensity: VisualDensity.compact),
                  onSelectionChanged: (v) => _setUnit(v.first),
                ),
              ],
            ),
            if (widget.lastKg > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                    S.t('weightLast').replaceFirst('{w}', p.label(widget.lastKg)),
                    style: const TextStyle(
                        color: GfColors.textDim, fontSize: 12)),
              ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _round(Icons.remove, () => _set(base - step)),
                const SizedBox(width: 18),
                Column(
                  children: [
                    Text(WeightPrefs.trim(base),
                        style: const TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.w900,
                            height: 1.0)),
                    Text(p.unit,
                        style: const TextStyle(
                            color: GfColors.textDim,
                            fontSize: 13,
                            fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(width: 18),
                _round(Icons.add, () => _set(base + step)),
              ],
            ),
            const SizedBox(height: 14),
            SizedBox(
              height: 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  for (final v in quick)
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        label: Text(WeightPrefs.trim(v)),
                        selected: (v - base).abs() < 1e-6,
                        selectedColor: GfColors.neon,
                        labelStyle: TextStyle(
                            color: (v - base).abs() < 1e-6
                                ? Colors.black
                                : GfColors.text,
                            fontWeight: FontWeight.w700),
                        visualDensity: VisualDensity.compact,
                        onSelected: (_) => _set(v),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Text(S.t('weightStep'),
                    style: const TextStyle(
                        color: GfColors.textDim,
                        fontSize: 12,
                        fontWeight: FontWeight.w700)),
                const SizedBox(width: 6),
                Text(ownStep ? S.t('weightStepThis') : S.t('weightStepAllNote'),
                    style: const TextStyle(
                        color: GfColors.textDim, fontSize: 11)),
                const Spacer(),
                TextButton(
                  onPressed: () => _setStep(step, all: true),
                  style: TextButton.styleFrom(
                      visualDensity: VisualDensity.compact),
                  child: Text(S.t('weightStepAll'),
                      style: const TextStyle(fontSize: 12)),
                ),
              ],
            ),
            Wrap(
              spacing: 6,
              children: [
                for (final s in p.choices)
                  ChoiceChip(
                    label: Text('${WeightPrefs.trim(s)} ${p.unit}'),
                    selected: s == step,
                    selectedColor: GfColors.cyan,
                    labelStyle: TextStyle(
                        color: s == step ? Colors.black : GfColors.text,
                        fontWeight: FontWeight.w700),
                    visualDensity: VisualDensity.compact,
                    onSelected: (_) => _setStep(s),
                  ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                OutlinedButton(
                  onPressed: () => Navigator.pop(context, 0.0),
                  child: Text(S.t('weightClear')),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, _kg),
                    style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(46)),
                    child: Text(S.t('confirmBtn')),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _round(IconData icon, VoidCallback onTap) => Material(
        color: GfColors.surfaceHi,
        shape: const CircleBorder(),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 56,
            height: 56,
            child: Icon(icon, color: GfColors.neon, size: 28),
          ),
        ),
      );
}
