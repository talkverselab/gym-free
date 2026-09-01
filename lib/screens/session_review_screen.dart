import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/storage.dart';
import '../models/models.dart';

/// Lets the user verify and correct what the app recorded automatically:
/// per-set rep counts and rest times. Saving overwrites the stored session.
class SessionReviewScreen extends StatefulWidget {
  final WorkoutSession session;
  const SessionReviewScreen({super.key, required this.session});

  @override
  State<SessionReviewScreen> createState() => _SessionReviewScreenState();
}

class _SessionReviewScreenState extends State<SessionReviewScreen> {
  // mutable working copy: exercises -> sets -> (reps, rest)
  late List<_EditableExercise> _items;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _items = widget.session.exercises
        .map((e) => _EditableExercise(
              exerciseId: e.exerciseId,
              targetReps: e.targetReps,
              poseFile: e.poseFile,
              sets: e.sets
                  .map((s) => _EditableSet(
                        reps: s.reps,
                        durationSec: s.durationSec,
                        restSec: s.restAfterSec.round(),
                      ))
                  .toList(),
            ))
        .toList();
  }

  Future<void> _save() async {
    final updated = WorkoutSession(
      id: widget.session.id,
      date: widget.session.date,
      totalDurationSec: widget.session.totalDurationSec,
      exercises: _items
          .map((e) => ExerciseResult(
                exerciseId: e.exerciseId,
                targetReps: e.targetReps,
                poseFile: e.poseFile,
                sets: e.sets
                    .map((s) => SetRecord(
                          reps: s.reps,
                          durationSec: s.durationSec,
                          restAfterSec: s.restSec.toDouble(),
                        ))
                    .toList(),
              ))
          .toList(),
    );
    await Storage.saveSession(updated);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(S.t('saved'))));
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final ko = S.isKo;
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('reviewTitle'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          TextButton(
            onPressed: _dirty ? _save : null,
            child: Text(S.t('save'),
                style: TextStyle(
                    color: _dirty ? GfColors.neon : GfColors.textDim,
                    fontWeight: FontWeight.w800)),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Text(S.t('reviewBody'),
                style: const TextStyle(color: GfColors.textDim, height: 1.4)),
          ),
          for (final ex in _items)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(exerciseById(ex.exerciseId).name(ko),
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 8),
                    for (var i = 0; i < ex.sets.length; i++)
                      _setRow(ex, i),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _setRow(_EditableExercise ex, int i) {
    final s = ex.sets[i];
    final isTime =
        exerciseById(ex.exerciseId).countMode == CountMode.time;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Text('${S.t('set')} ${i + 1}',
                style: const TextStyle(color: GfColors.textDim)),
          ),
          _stepper(
            value: s.reps,
            suffix: isTime ? S.t('seconds') : S.t('reps'),
            color: GfColors.neon,
            onChanged: (v) => setState(() {
              s.reps = v;
              _dirty = true;
            }),
          ),
          const Spacer(),
          const Icon(Icons.hourglass_bottom,
              size: 14, color: GfColors.textDim),
          const SizedBox(width: 4),
          _stepper(
            value: s.restSec,
            suffix: S.t('seconds'),
            color: GfColors.cyan,
            step: 5,
            onChanged: (v) => setState(() {
              s.restSec = v;
              _dirty = true;
            }),
          ),
        ],
      ),
    );
  }

  Widget _stepper({
    required int value,
    required String suffix,
    required Color color,
    required ValueChanged<int> onChanged,
    int step = 1,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: GfColors.surfaceHi,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            visualDensity: VisualDensity.compact,
            iconSize: 18,
            icon: const Icon(Icons.remove),
            onPressed:
                value - step >= 0 ? () => onChanged(value - step) : null,
          ),
          Text('$value$suffix',
              style: TextStyle(color: color, fontWeight: FontWeight.w800)),
          IconButton(
            visualDensity: VisualDensity.compact,
            iconSize: 18,
            icon: const Icon(Icons.add),
            onPressed: () => onChanged(value + step),
          ),
        ],
      ),
    );
  }
}

class _EditableExercise {
  final String exerciseId;
  final int targetReps;
  final String? poseFile;
  final List<_EditableSet> sets;
  _EditableExercise({
    required this.exerciseId,
    required this.targetReps,
    required this.poseFile,
    required this.sets,
  });
}

class _EditableSet {
  int reps;
  double durationSec;
  int restSec;
  _EditableSet({
    required this.reps,
    required this.durationSec,
    required this.restSec,
  });
}
