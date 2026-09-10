import 'dart:math' as math;

import '../data/exercise_catalog.dart';
import '../data/gym_catalog.dart';
import '../models/models.dart';
import '../models/schedule.dart';

/// Split builder that follows the ACSM 2026 resistance-training guidance.
///
/// What is encoded here:
/// * Every major muscle group is trained across the week, and each group gets
///   at least 48 h before it is trained again (hence the weekday spreads).
/// * Each week covers the upper/lower x push/pull movement frame plus core.
/// * Multi-joint (compound) work is ordered before single-joint work.
/// * Sets / reps / rest follow the goal-specific ranges: strength 2-4 x 6-12
///   with 2-3 min rest, hypertrophy-endurance 2-3 x 12-20 with 30-90 s rest.
/// * Adults 65+ are prescribed the higher-rep, lower-load range (10-15).
/// * 5-10 min warm-up before every session.
/// * Aerobic target of 150+ min/week moderate intensity (more when the goal is
///   weight loss), spread over the training days.
///
/// Progression uses the 2-for-2 rule: clear the top of the rep range on the
/// last two logged sessions and the next schedule nudges the target up.
class AcsmScheduler {
  /// Body parts trained on each day of a split, with its title string key.
  static List<({String titleKey, List<BodyPart> parts})> template(
      SplitType split) {
    switch (split) {
      case SplitType.split3:
        return const [
          (titleKey: 'dayPush', parts: [BodyPart.chest, BodyPart.shoulders, BodyPart.triceps]),
          (titleKey: 'dayPull', parts: [BodyPart.back, BodyPart.biceps]),
          (titleKey: 'dayLegsCore', parts: [BodyPart.legs, BodyPart.glutes, BodyPart.core]),
        ];
      case SplitType.split4:
        return const [
          (titleKey: 'dayChestTri', parts: [BodyPart.chest, BodyPart.triceps]),
          (titleKey: 'dayBackBi', parts: [BodyPart.back, BodyPart.biceps]),
          (titleKey: 'dayShoulderCore', parts: [BodyPart.shoulders, BodyPart.core]),
          (titleKey: 'dayLegs', parts: [BodyPart.legs, BodyPart.glutes]),
        ];
      case SplitType.split5:
        return const [
          (titleKey: 'dayChest', parts: [BodyPart.chest]),
          (titleKey: 'dayBack', parts: [BodyPart.back]),
          (titleKey: 'dayShoulder', parts: [BodyPart.shoulders]),
          (titleKey: 'dayLegs', parts: [BodyPart.legs, BodyPart.glutes]),
          (titleKey: 'dayArmsCore', parts: [BodyPart.biceps, BodyPart.triceps, BodyPart.core]),
        ];
    }
  }

  /// Weekday spread that keeps 48 h between sessions hitting the same group.
  static List<int> weekdays(SplitType split) => switch (split) {
        SplitType.split3 => const [
            DateTime.monday,
            DateTime.wednesday,
            DateTime.friday,
          ],
        SplitType.split4 => const [
            DateTime.monday,
            DateTime.tuesday,
            DateTime.thursday,
            DateTime.friday,
          ],
        SplitType.split5 => const [
            DateTime.monday,
            DateTime.tuesday,
            DateTime.wednesday,
            DateTime.thursday,
            DateTime.friday,
          ],
      };

  /// Exercises the user can actually perform under this config.
  static List<ExerciseDef> pool(ScheduleConfig cfg) {
    switch (cfg.mode) {
      case TrainingMode.bodyweight:
        return kExercises.where((e) => e.equipment == Equipment.none).toList();
      case TrainingMode.bodyweightGear:
        return kExercises
            .where((e) =>
                e.equipment == Equipment.none || cfg.gear.contains(e.equipment))
            .toList();
      case TrainingMode.machine:
        return kMachines.where((m) => cfg.machineIds.contains(m.id)).toList();
    }
  }

  /// Bodyweight moves used to top up a gym day when too few machines are
  /// selected to fill it.
  static List<ExerciseDef> get _fallback =>
      kExercises.where((e) => e.equipment == Equipment.none).toList();

  static TrainingSchedule generate(
    ScheduleConfig cfg, {
    List<PerformanceLog> recent = const [],
  }) {
    final tmpl = template(cfg.split);
    final wds = weekdays(cfg.split);
    final basePool = pool(cfg);
    final factor = progressionFactor(recent);

    final weeklyCardio = switch (cfg.goal) {
      Goal.weightLoss => 250,
      Goal.endurance => 200,
      Goal.strength => 150,
      Goal.habit => 150,
    };
    final perDayCardio =
        ((weeklyCardio / cfg.split.days) / 5).round() * 5;

    final used = <String>{};
    final days = <ScheduleDay>[];
    for (var i = 0; i < tmpl.length; i++) {
      final t = tmpl[i];
      final picks = _pickForDay(cfg, basePool, t.parts, used);
      days.add(ScheduleDay(
        index: i + 1,
        weekday: wds[i],
        titleKey: t.titleKey,
        parts: t.parts,
        items: picks.map((e) => prescribe(e, cfg, factor)).toList(),
        warmupMin: cfg.minutesPerSession >= 45 ? 10 : 6,
        cardioMin: perDayCardio.clamp(10, 40),
      ));
    }

    return TrainingSchedule(
      created: DateTime.now(),
      config: cfg,
      days: days,
      weeklyCardioMin: weeklyCardio,
    );
  }

  /// How many exercises fit in the session.
  static int exerciseCount(ScheduleConfig cfg) {
    // machines take longer per exercise (setup + heavier rest periods)
    final perExercise = cfg.mode == TrainingMode.machine ? 9 : 7;
    final working = cfg.minutesPerSession - (cfg.minutesPerSession >= 45 ? 10 : 6);
    return (working / perExercise).round().clamp(3, 6).toInt();
  }

  /// Multi-joint work first (ACSM ordering), then easiest to hardest.
  static int _order(ExerciseDef a, ExerciseDef b) {
    final ca = a.musclesEn.length >= 2 ? 0 : 1;
    final cb = b.musclesEn.length >= 2 ? 0 : 1;
    if (ca != cb) return ca - cb;
    return a.difficulty.compareTo(b.difficulty);
  }

  /// The movement patterns a day is really about, derived from its parts.
  static Set<MovementPattern> _patternsFor(List<BodyPart> parts) => {
        for (final p in parts)
          switch (p) {
            BodyPart.chest ||
            BodyPart.shoulders ||
            BodyPart.triceps =>
              MovementPattern.upperPush,
            BodyPart.back || BodyPart.biceps => MovementPattern.upperPull,
            BodyPart.legs => MovementPattern.lowerPush,
            BodyPart.glutes => MovementPattern.lowerPull,
            BodyPart.core => MovementPattern.core,
            BodyPart.cardio => MovementPattern.cardio,
          }
      };

  /// Never leave a session with fewer than this many exercises.
  static const _minExercises = 3;

  static List<ExerciseDef> _pickForDay(
    ScheduleConfig cfg,
    List<ExerciseDef> basePool,
    List<BodyPart> parts,
    Set<String> used,
  ) {
    final maxDifficulty = cfg.level + 1;
    bool fits(ExerciseDef e) =>
        e.part != BodyPart.cardio && e.difficulty <= maxDifficulty;

    // On-target work: exercises for the parts this day trains. What the user
    // actually has comes first; bodyweight substitutes only fill the gaps a
    // thin gym (or a thin selection) leaves behind.
    final preferred = basePool
        .where((e) => fits(e) && parts.contains(e.part))
        .toList()
      ..sort(_order);
    final substitutes = _fallback
        .where((e) =>
            fits(e) &&
            parts.contains(e.part) &&
            !preferred.any((p) => p.id == e.id))
        .toList()
      ..sort(_order);
    preferred.addAll(substitutes);

    // Padding, used only to reach the 3-exercise floor. Same movement pattern
    // first, so a shoulder day pads with pressing, not with leg work.
    final dayPatterns = _patternsFor(parts);
    final filler = <ExerciseDef>[
      ...basePool.where((e) => fits(e) && !parts.contains(e.part)),
      ..._fallback.where((e) =>
          fits(e) &&
          !parts.contains(e.part) &&
          !basePool.any((b) => b.id == e.id)),
    ]..sort((a, b) {
        final pa = dayPatterns.contains(a.pattern) ? 0 : 1;
        final pb = dayPatterns.contains(b.pattern) ? 0 : 1;
        if (pa != pb) return pa - pb;
        return _order(a, b);
      });

    final want = exerciseCount(cfg);
    final picked = <ExerciseDef>[];

    void take(ExerciseDef? e) {
      if (e != null && !picked.any((p) => p.id == e.id)) picked.add(e);
    }

    ExerciseDef? firstOf(List<ExerciseDef> src, bool Function(ExerciseDef) test) {
      for (final e in src) {
        if (test(e)) return e;
      }
      return null;
    }

    // Round-robin over the day's body parts: every part gets its first
    // exercise before any part gets a second one, so a shoulder+core day does
    // not turn into four core moves.
    final byPart = {
      for (final p in parts) p: preferred.where((e) => e.part == p).toList()
    };

    void fill({required bool allowRepeat}) {
      var progress = true;
      while (picked.length < want && progress) {
        progress = false;
        for (final part in parts) {
          if (picked.length >= want) break;
          final next = firstOf(
              byPart[part]!,
              (e) =>
                  !picked.any((p) => p.id == e.id) &&
                  (allowRepeat || !used.contains(e.id)));
          if (next != null) {
            take(next);
            progress = true;
          }
        }
      }
    }

    fill(allowRepeat: false);
    // only repeat an exercise from an earlier day if nothing fresh is left
    fill(allowRepeat: true);

    // only pad with other parts if the day would otherwise be too thin
    for (final e in filler) {
      if (picked.length >= _minExercises) break;
      take(e);
    }

    for (final e in picked) {
      used.add(e.id);
    }
    return picked;
  }

  /// ACSM sets / reps / rest for the goal, level and age.
  static ScheduleItem prescribe(ExerciseDef e, ScheduleConfig cfg, double factor) {
    final senior = cfg.age >= 65;
    int sets;
    int reps;
    int rest;

    switch (cfg.goal) {
      case Goal.strength:
        // novice / intermediate: 8-12 reps; advanced lifters go heavier
        sets = cfg.level >= 3 ? 4 : 3;
        reps = cfg.level >= 4 ? 6 : (cfg.level >= 3 ? 8 : 10);
        rest = cfg.level >= 3 ? 180 : 120;
      case Goal.weightLoss:
        sets = 3;
        reps = 14;
        rest = 60;
      case Goal.endurance:
        sets = cfg.level >= 3 ? 3 : 2;
        reps = 18;
        rest = 45;
      case Goal.habit:
        sets = 2;
        reps = 12;
        rest = 90;
    }

    if (senior) {
      // ACSM: 10-15 reps at moderate intensity for older adults
      reps = reps.clamp(10, 15);
      sets = math.min(sets, 3);
      rest = math.max(rest, 60);
    }

    reps = (reps * factor).round().clamp(senior ? 10 : 5, senior ? 15 : 20);

    if (e.countMode == CountMode.time) {
      final base = 20 + cfg.level * 10;
      final hold = (base * factor).round().clamp(15, 90);
      return ScheduleItem(
          exerciseId: e.id, sets: sets, timeSec: hold, restSec: rest);
    }
    return ScheduleItem(
        exerciseId: e.id, sets: sets, reps: reps, restSec: rest);
  }

  /// >1 when the user is beating the prescription, <1 when falling short.
  static double progressionFactor(List<PerformanceLog> recent) {
    if (recent.isEmpty) return 1.0;
    var sum = 0.0;
    var n = 0;
    for (final log in recent) {
      if (log.skipped) continue;
      for (final item in log.items) {
        if (item.plannedReps <= 0) continue;
        final done = item.sets.where((s) => s.done).toList();
        if (done.isEmpty) continue;
        final avg = done.map((s) => s.reps).reduce((a, b) => a + b) / done.length;
        sum += (avg / item.plannedReps).clamp(0.0, 2.0);
        n++;
      }
    }
    if (n == 0) return 1.0;
    final ratio = sum / n;
    if (ratio >= 1.15) return 1.10; // 2-for-2 cleared → step up
    if (ratio >= 1.0) return 1.05;
    if (ratio >= 0.7) return 1.0;
    return 0.9; // struggled → back off
  }

  /// True when the last two logged sessions cleared the target by 2+ reps on
  /// every set — the ACSM "2-for-2 rule" cue to add load.
  static bool shouldAddLoad(List<PerformanceLog> recent, String exerciseId) {
    final hits = <bool>[];
    for (final log in recent) {
      if (log.skipped) continue;
      for (final item in log.items) {
        if (item.exerciseId != exerciseId || item.plannedReps <= 0) continue;
        final done = item.sets.where((s) => s.done).toList();
        if (done.length < item.plannedSets) {
          hits.add(false);
        } else {
          hits.add(done.every((s) => s.reps >= item.plannedReps + 2));
        }
      }
      if (hits.length >= 2) break;
    }
    return hits.length >= 2 && hits[0] && hits[1];
  }
}
