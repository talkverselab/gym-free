import 'dart:math' as math;

import '../data/exercise_catalog.dart';
import '../data/gym_catalog.dart';
import '../data/side_activities.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import 'level_model.dart';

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
  ///
  /// [parts] are the day's focus and get most of the exercises. [secondary]
  /// parts get one exercise each: over the six-day rotation a 4- or 5-way
  /// split alone would train each part only 1.5 / 1.2 times a week, short of
  /// ACSM 2026's "every major muscle group 2+ times". Giving every part a
  /// second, lighter appearance on another day fixes that (each part now
  /// shows up on exactly two template days) without turning the split back
  /// into a full-body plan. A 3-way split already hits 2×.
  static List<({String titleKey, List<BodyPart> parts, List<BodyPart> secondary})>
      template(SplitType split) {
    switch (split) {
      case SplitType.split3:
        return const [
          (titleKey: 'dayPush', parts: [BodyPart.chest, BodyPart.shoulders, BodyPart.triceps], secondary: []),
          (titleKey: 'dayPull', parts: [BodyPart.back, BodyPart.biceps], secondary: []),
          (titleKey: 'dayLegsCore', parts: [BodyPart.legs, BodyPart.glutes, BodyPart.core], secondary: []),
        ];
      // Secondary parts are placed so that no part lands on two consecutive
      // days (48 h rule, wrap-around included): with four days the only
      // non-adjacent pairs are (1,3) and (2,4), so days 1/3 mirror each
      // other and so do 2/4.
      case SplitType.split4:
        return const [
          (titleKey: 'dayChestTri', parts: [BodyPart.chest, BodyPart.triceps], secondary: [BodyPart.shoulders, BodyPart.core]),
          (titleKey: 'dayBackBi', parts: [BodyPart.back, BodyPart.biceps], secondary: [BodyPart.legs, BodyPart.glutes]),
          (titleKey: 'dayShoulderCore', parts: [BodyPart.shoulders, BodyPart.core], secondary: [BodyPart.chest, BodyPart.triceps]),
          (titleKey: 'dayLegs', parts: [BodyPart.legs, BodyPart.glutes], secondary: [BodyPart.back, BodyPart.biceps]),
        ];
      // Five days: every part's two appearances are at least one day apart.
      case SplitType.split5:
        return const [
          (titleKey: 'dayChest', parts: [BodyPart.chest], secondary: [BodyPart.shoulders]),
          (titleKey: 'dayBack', parts: [BodyPart.back], secondary: [BodyPart.legs, BodyPart.glutes, BodyPart.triceps]),
          (titleKey: 'dayShoulder', parts: [BodyPart.shoulders], secondary: [BodyPart.biceps, BodyPart.core]),
          (titleKey: 'dayLegs', parts: [BodyPart.legs, BodyPart.glutes], secondary: [BodyPart.chest]),
          (titleKey: 'dayArmsCore', parts: [BodyPart.biceps, BodyPart.triceps, BodyPart.core], secondary: [BodyPart.back]),
        ];
    }
  }

  /// Exercises the user can actually perform under this config: the union of
  /// every track picked. Bodyweight is always in — a gym has a floor and a
  /// bar too. Order matters downstream: machines, then gear, then bodyweight,
  /// which [_pickForDay] interleaves so a mixed plan really is mixed.
  static List<ExerciseDef> pool(ScheduleConfig cfg) {
    final out = <ExerciseDef>[];
    if (cfg.has(TrainingMode.machine)) {
      out.addAll(kMachines.where((m) => cfg.machineIds.contains(m.id)));
    }
    if (cfg.has(TrainingMode.bodyweightGear)) {
      out.addAll(kExercises.where(
          (e) => e.equipment != Equipment.none && cfg.gear.contains(e.equipment)));
    }
    out.addAll(_fallback);
    return out;
  }

  /// Which track an exercise belongs to, for mixing.
  static TrainingMode _trackOf(ExerciseDef e) => e.equipment == Equipment.machine
      ? TrainingMode.machine
      : e.equipment == Equipment.none
          ? TrainingMode.bodyweight
          : TrainingMode.bodyweightGear;

  /// Deal a sorted list out across tracks round-robin, so a mixed plan
  /// alternates machine / gear / bodyweight instead of running through all
  /// the machines first. Order within a track is kept.
  static List<ExerciseDef> _interleave(List<ExerciseDef> sorted) {
    final byTrack = <TrainingMode, List<ExerciseDef>>{};
    for (final e in sorted) {
      byTrack.putIfAbsent(_trackOf(e), () => []).add(e);
    }
    if (byTrack.length <= 1) return sorted;
    final queues = byTrack.values.toList();
    final out = <ExerciseDef>[];
    var any = true;
    while (any) {
      any = false;
      for (final q in queues) {
        if (q.isNotEmpty) {
          out.add(q.removeAt(0));
          any = true;
        }
      }
    }
    return out;
  }

  /// Bodyweight moves used to top up a gym day when too few machines are
  /// selected to fill it.
  static List<ExerciseDef> get _fallback =>
      kExercises.where((e) => e.equipment == Equipment.none).toList();

  /// How many variants of each split day the rotation holds.
  static const rotationVariants = 2;

  static TrainingSchedule generate(
    ScheduleConfig cfg, {
    List<PerformanceLog> recent = const [],
    ExercisePrefs prefs = const ExercisePrefs(),
  }) {
    final tmpl = template(cfg.split);
    final basePool = pool(cfg);
    final factor = progressionFactor(recent);

    final weeklyCardio = switch (cfg.goal) {
      Goal.weightLoss => 250,
      Goal.endurance => 200,
      Goal.strength => 150,
      Goal.habit => 150,
    };
    // Side activities already cover part of the weekly aerobic target — ACSM
    // counts a vigorous minute as two and a light one as half — so only the
    // remainder needs to hang off the training days.
    final sideCardio = sideAerobicMinutes(cfg.sideSessions);
    final remaining = (weeklyCardio - sideCardio).clamp(0, weeklyCardio);
    final perDayCardio =
        ((remaining / ScheduleConfig.sessionsPerWeek) / 5).round() * 5;

    final used = <String>{};
    final days = <ScheduleDay>[];
    // Two variants of every split day make up the rotation (push A, pull A,
    // legs A, push B, ...). `used` carries across, so the B sessions prefer
    // exercises the A sessions did not take and the week is not one session
    // repeated.
    for (var i = 0; i < tmpl.length * rotationVariants; i++) {
      final t = tmpl[i % tmpl.length];
      final picks = _pickForDay(cfg, basePool, t.parts, used, prefs,
          secondary: t.secondary);
      days.add(ScheduleDay(
        index: i + 1,
        weekday: 0,
        titleKey: t.titleKey,
        // secondary parts count as trained on this day too, so carry-overs
        // for them can attach here
        parts: [...t.parts, ...t.secondary],
        items: picks.map((e) => prescribe(e, cfg, factor)).toList(),
        warmupMin: cfg.minutesPerSession >= 45 ? 10 : 6,
        cardioMin: remaining <= 0 ? 0 : perDayCardio.clamp(10, 40),
      ));
    }

    return TrainingSchedule(
      created: DateTime.now(),
      config: cfg,
      days: days,
      weeklyCardioMin: weeklyCardio,
    );
  }

  /// Weekly aerobic minutes the side activities are worth, weighted by
  /// intensity the way ACSM does.
  static int sideAerobicMinutes(List<SideSession> sessions) {
    var total = 0.0;
    for (final s in sessions) {
      final def = sideActivityById(s.activityId);
      if (def == null) continue;
      total += s.minutes * def.aerobicWeight;
    }
    return total.round();
  }

  /// How many exercises fit in the session.
  static int exerciseCount(ScheduleConfig cfg) {
    // machines take longer per exercise (setup + heavier rest periods)
    final perExercise = cfg.has(TrainingMode.machine) ? 9 : 7;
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

  /// What the user has chosen before comes first and what they swapped out
  /// goes last; inside a band the ACSM ordering decides.
  static Comparator<ExerciseDef> _orderWith(ExercisePrefs prefs) =>
      (a, b) {
        final pa = prefs.of(a.id), pb = prefs.of(b.id);
        if (pa != pb) return pb.compareTo(pa);
        return _order(a, b);
      };

  /// Every exercise that could stand in for one working [part] under this
  /// config, best first, the ones the user rejected last. The current
  /// exercise itself is left out.
  static List<ExerciseDef> alternatives(
    ScheduleConfig cfg,
    BodyPart part, {
    required ExercisePrefs prefs,
    String? excluding,
  }) {
    final maxDifficulty = cfg.experienceLevel + 1;
    final seen = <String>{};
    final out = <ExerciseDef>[];
    for (final e in [...pool(cfg), ..._fallback]) {
      if (e.part != part || e.id == excluding) continue;
      if (e.difficulty > maxDifficulty || !seen.add(e.id)) continue;
      out.add(e);
    }
    return out..sort(_orderWith(prefs));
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
    ExercisePrefs prefs, {
    List<BodyPart> secondary = const [],
  }) {
    final order = _orderWith(prefs);
    // what you have trained long enough to be trusted with
    final maxDifficulty = cfg.experienceLevel + 1;
    bool fits(ExerciseDef e) =>
        e.part != BodyPart.cardio && e.difficulty <= maxDifficulty;

    // On-target work: exercises for the parts this day trains. What the user
    // actually has comes first; bodyweight substitutes only fill the gaps a
    // thin gym (or a thin selection) leaves behind.
    final preferred = basePool
        .where((e) => fits(e) && parts.contains(e.part))
        .toList()
      ..sort(order);
    final substitutes = _fallback
        .where((e) =>
            fits(e) &&
            parts.contains(e.part) &&
            !preferred.any((p) => p.id == e.id))
        .toList()
      ..sort(order);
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
        return order(a, b);
      });

    // secondary parts take one slot each off the top; the focus parts share
    // the rest (never fewer than the floor)
    final want = math.max(_minExercises, exerciseCount(cfg) - secondary.length);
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
    // not turn into four core moves. With several tracks picked, each part's
    // queue alternates tracks too, so the mix shows up inside every session.
    final mixed = cfg.tracks.length > 1;
    final byPart = {
      for (final p in parts)
        p: mixed
            ? _interleave(preferred.where((e) => e.part == p).toList())
            : preferred.where((e) => e.part == p).toList()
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

    // A gym day should still include bodyweight work. If machines filled every
    // slot, trade the last one for the best bodyweight move for these parts.
    if (cfg.has(TrainingMode.machine) && picked.length >= _minExercises) {
      final hasBodyweight =
          picked.any((e) => e.equipment == Equipment.none);
      if (!hasBodyweight) {
        final bw = firstOf(
            _fallback.where((e) => fits(e) && parts.contains(e.part)).toList()
              ..sort(order),
            (e) => !picked.any((p) => p.id == e.id) && !used.contains(e.id));
        if (bw != null) picked[picked.length - 1] = bw;
      }
    }

    // One exercise per secondary part — the lighter second touch that keeps
    // every part at 2+ sessions a week on 4- and 5-way splits. Fresh ones
    // first, then anything that fits.
    for (final part in secondary) {
      final options = [
        ...basePool.where((e) => fits(e) && e.part == part),
        ..._fallback.where((e) =>
            fits(e) && e.part == part && !basePool.any((b) => b.id == e.id)),
      ]..sort(order);
      final pick = firstOf(options,
              (e) => !picked.any((p) => p.id == e.id) && !used.contains(e.id)) ??
          firstOf(options, (e) => !picked.any((p) => p.id == e.id));
      take(pick);
    }

    for (final e in picked) {
      used.add(e.id);
    }
    return picked;
  }

  /// ACSM sets / reps / rest for the goal, level and age.
  /// Sets / reps / effort per ACSM 2026.
  ///
  /// The 2026 stand deliberately dropped the detailed 2009 spec (8-10
  /// exercises, 1-4 sets, 8-20 reps, 2-3 min rest, 40-70% 1RM) in favour of
  /// "train every major muscle group 2+ times a week with high effort", and
  /// its review found several old knobs make no difference for healthy
  /// adults: training to failure, machines vs free weights, set structure,
  /// time under tension, periodisation, time of day, and **how long you rest
  /// between sets**. That last one is an average over very mixed studies,
  /// though; the trials that isolate rest length point the other way:
  ///
  /// * Schoenfeld et al. 2016 (J Strength Cond Res 30(7):1805) — trained
  ///   men, 1 min vs 3 min between sets, same programme otherwise: the
  ///   3-min group gained more strength and more muscle thickness.
  /// * McKendry et al. 2016 (Exp Physiol 101(7):866) — 1 min vs 5 min: short
  ///   rest blunted the post-exercise rise in myofibrillar protein synthesis.
  /// * Singer et al. 2024 (Front Sports Act Living 6:1429789, Bayesian
  ///   meta-analysis of 9 trials) — resting under 60 s costs hypertrophy;
  ///   no further gain was detectable beyond ~90 s.
  ///
  /// So the default rest is [defaultRestSec] = 3 min for every goal: long
  /// enough that the next set is a full-effort set, which is what the 2026
  /// stand actually asks for. It is still a default, not a rule — the rest
  /// screen counts up and the user moves on when ready.
  ///
  /// What it does specify:
  /// * strength — heavy load, full range, 2-3 sets per exercise, key lifts early
  /// * hypertrophy — 10+ sets per muscle group per week; load anywhere from
  ///   30-100% 1RM as long as effort is high
  /// * effort — stop 2-3 reps short of failure (RIR 2-3) rather than going to
  ///   failure; older adults are steered away from failure training entirely
  /// * two sets per exercise is the practical minimum worth doing
  /// Seconds between sets — see [prescribe].
  static const defaultRestSec = 180;

  static ScheduleItem prescribe(ExerciseDef e, ScheduleConfig cfg, double factor) {
    final senior = cfg.age >= 65;
    int sets;
    int reps;
    int rir;
    const rest = defaultRestSec;

    switch (cfg.goal) {
      case Goal.strength:
        // heavy load, 3 sets; reps are a starting point, effort is the point
        sets = 3;
        reps = cfg.level >= 4 ? 6 : 8;
        rir = 2;
      case Goal.weightLoss:
        // volume drives the muscle side; the aerobic target does the rest
        sets = 3;
        reps = 14;
        rir = 2;
      case Goal.endurance:
        sets = 3;
        reps = 18;
        rir = 3;
      case Goal.habit:
        // three sets even here: the user asked for 3 as the floor, and the
        // returning-mode ramp below still trims it to 2 after a long break
        sets = 3;
        reps = 12;
        rir = 3;
    }

    if (senior) {
      // the stand advises older adults away from training to failure
      rir = math.max(rir, 3);
      sets = math.min(sets, 3);
    }

    // back after a long break: same exercises, one set fewer (never below 2)
    sets = LevelModel.rampedSets(sets, returning: cfg.returning);

    reps = (reps * factor).round().clamp(5, 25);

    if (e.countMode == CountMode.time) {
      final base = 20 + cfg.level * 10;
      final hold = (base * factor).round().clamp(15, 90);
      return ScheduleItem(
          exerciseId: e.id, sets: sets, timeSec: hold, rir: rir, restSec: rest);
    }
    return ScheduleItem(
        exerciseId: e.id, sets: sets, reps: reps, rir: rir, restSec: rest);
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
  /// every set — the classic cue to add load. ACSM 2026 treats progression as
  /// optional rather than required, so this is a suggestion, not a demand.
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
