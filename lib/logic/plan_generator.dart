import 'dart:math' as math;

import '../data/exercise_catalog.dart';
import '../models/models.dart';

/// Rule-based weekly plan generator.
///
/// Inputs: profile (level, goal, schedule, equipment) + recent session records.
/// Progression: if the user hit their targets in recent sessions, targets go up
/// ~10–15%; if they fell well short, targets come down. Designed so an AI or a
/// human trainer can later replace this module behind the same interface.
class PlanGenerator {
  static WorkoutPlan generate(UserProfile profile, {List<WorkoutSession> recent = const []}) {
    final level = profile.level;
    final pool = availableExercises(profile.equipment)
        .where((e) => e.difficulty <= level + 1)
        .toList();

    // progression factor from recent achievement ratio
    final factor = _progressionFactor(recent);

    final weekdays = _pickWeekdays(profile.daysPerWeek);
    final days = <PlanDay>[];
    for (var i = 0; i < weekdays.length; i++) {
      final focus = _focusFor(i, profile.daysPerWeek);
      final items = _pickExercises(pool, focus, profile, factor);
      days.add(PlanDay(weekday: weekdays[i], focusKey: focus, items: items));
    }
    return WorkoutPlan(created: DateTime.now(), level: level, days: days);
  }

  /// >1 when user is beating targets, <1 when struggling.
  static double _progressionFactor(List<WorkoutSession> recent) {
    if (recent.isEmpty) return 1.0;
    var achieved = 0.0;
    var n = 0;
    for (final s in recent) {
      for (final e in s.exercises) {
        if (e.targetReps <= 0 || e.sets.isEmpty) continue;
        final avg = e.sets.map((x) => x.reps).reduce((a, b) => a + b) / e.sets.length;
        achieved += (avg / e.targetReps).clamp(0.0, 2.0);
        n++;
      }
    }
    if (n == 0) return 1.0;
    final ratio = achieved / n;
    if (ratio >= 1.0) return 1.15; // crushed it → +15%
    if (ratio >= 0.85) return 1.05; // close → +5%
    if (ratio >= 0.6) return 1.0; // hold steady
    return 0.85; // struggled → deload
  }

  static List<int> _pickWeekdays(int daysPerWeek) {
    const spread = {
      1: [DateTime.wednesday],
      2: [DateTime.tuesday, DateTime.friday],
      3: [DateTime.monday, DateTime.wednesday, DateTime.friday],
      4: [DateTime.monday, DateTime.tuesday, DateTime.thursday, DateTime.friday],
      5: [
        DateTime.monday,
        DateTime.tuesday,
        DateTime.wednesday,
        DateTime.thursday,
        DateTime.friday
      ],
      6: [
        DateTime.monday,
        DateTime.tuesday,
        DateTime.wednesday,
        DateTime.thursday,
        DateTime.friday,
        DateTime.saturday
      ],
      7: [1, 2, 3, 4, 5, 6, 7],
    };
    return spread[daysPerWeek.clamp(1, 7)]!;
  }

  static String _focusFor(int dayIndex, int daysPerWeek) {
    if (daysPerWeek <= 3) return 'focusFullBody';
    // 4+: upper / lower / core rotation
    const rotation = ['focusUpper', 'focusLower', 'focusCore', 'focusFullBody'];
    return rotation[dayIndex % rotation.length];
  }

  static List<PlannedExercise> _pickExercises(
      List<ExerciseDef> pool, String focus, UserProfile p, double factor) {
    bool matches(ExerciseDef e) {
      switch (focus) {
        case 'focusUpper':
          return !e.lowerBody && !e.core;
        case 'focusLower':
          return e.lowerBody;
        case 'focusCore':
          return e.core;
        default:
          return true;
      }
    }

    var candidates = pool.where(matches).toList();
    if (candidates.length < 3) candidates = pool; // fall back to full pool

    // exercises per session scaled by available minutes (~7 min per exercise)
    final int count = (p.minutesPerSession / 7).round().clamp(3, 6).toInt();
    candidates.sort((a, b) => a.difficulty.compareTo(b.difficulty));
    // stable spread: easiest first day-to-day variety via rotation on focus hash
    final int start = focus.hashCode.abs() % math.max(1, candidates.length);
    final picked = <ExerciseDef>[];
    for (var i = 0; i < candidates.length && picked.length < count; i++) {
      picked.add(candidates[(start + i) % candidates.length]);
    }

    return picked.map((e) => _prescribe(e, p, factor)).toList();
  }

  static PlannedExercise _prescribe(ExerciseDef e, UserProfile p, double factor) {
    final level = p.level;
    int sets;
    int reps;
    int timeSec;

    switch (p.goal) {
      case Goal.strength:
        sets = 3 + (level >= 3 ? 1 : 0);
        reps = 6 + level;
        timeSec = 25 + level * 10;
      case Goal.weightLoss:
        sets = 3;
        reps = 12 + level * 2;
        timeSec = 30 + level * 10;
      case Goal.endurance:
        sets = 3;
        reps = 14 + level * 3;
        timeSec = 35 + level * 12;
      case Goal.habit:
        sets = 2;
        reps = 8 + level;
        timeSec = 20 + level * 8;
    }

    // anchor push/squat-family reps to the fitness test
    if (e.repSpec?.joint == TrackJoint.elbow && p.maxPushups > 0) {
      reps = math.min(reps, math.max(4, (p.maxPushups * 0.6).round()));
    }
    if (e.lowerBody && p.maxSquats > 0) {
      reps = math.min(reps, math.max(6, (p.maxSquats * 0.6).round()));
    }

    reps = (reps * factor).round().clamp(4, 40);
    timeSec = (timeSec * factor).round().clamp(15, 180);

    return e.countMode == CountMode.time
        ? PlannedExercise(exerciseId: e.id, sets: sets, targetTimeSec: timeSec)
        : PlannedExercise(exerciseId: e.id, sets: sets, targetReps: reps);
  }
}
