import 'dart:math' as math;

/// How training experience turns into a level, and what a layoff does to it.
///
/// Two separate things decide a prescription, and mixing them up gives bad
/// advice:
///
/// * **Experience** — how long you have trained. It decides which exercises
///   you can be trusted with (a barbell deadlift is not a beginner move) and
///   how fast targets may climb.
/// * **Capacity** — what you can do *today*. It decides sets and reps.
///
/// Someone who trained for three years and then stopped for one still knows
/// how to deadlift; they just cannot do as much of it. Resetting them to
/// "beginner" would be wrong on both counts — muscle memory is well
/// established, and retrained lifters regain strength far faster than novices.
///
/// So experience decays with a layoff instead of resetting: a half-life of
/// 12 weeks, with a floor. That lands almost exactly on the intuition that
/// three months off is worth about half — and it keeps a long-time trainee
/// above true-novice forever, which is what actually happens.
class LevelModel {
  /// Layoff length after which the retained fraction has halved.
  static const halfLifeWeeks = 12.0;

  /// Experience never decays below this fraction — you do not forget how to
  /// train, and retraining is much faster than learning it the first time.
  static const retentionFloor = 0.35;

  /// A layoff this long puts the user into [returning] mode for a while.
  static const layoffWeeksForReturn = 8;

  /// How many weeks of reduced volume a returning trainee gets.
  static const returnRampWeeks = 3;

  /// Fraction of past training that still counts after [layoffWeeks] off.
  ///
  /// 0 weeks -> 1.00, 6 weeks -> 0.71, 12 weeks -> 0.50,
  /// 26 weeks (6 months) -> 0.35 (floor), and it stays there.
  static double retained(int layoffWeeks) {
    if (layoffWeeks <= 0) return 1.0;
    final decayed = math.pow(0.5, layoffWeeks / halfLifeWeeks).toDouble();
    return math.max(retentionFloor, decayed);
  }

  /// Training weeks that still count toward experience.
  static double effectiveWeeks({
    required int monthsTrained,
    required int layoffWeeks,
  }) =>
      monthsTrained * 4.345 * retained(layoffWeeks);

  /// 1..5 from effective training weeks.
  ///
  /// 1 under 2 months, 2 under 6 months, 3 under a year,
  /// 4 under three years, 5 beyond that.
  static int experienceLevel({
    required int monthsTrained,
    required int layoffWeeks,
  }) {
    final w = effectiveWeeks(
        monthsTrained: monthsTrained, layoffWeeks: layoffWeeks);
    if (w < 8) return 1;
    if (w < 26) return 2;
    if (w < 52) return 3;
    if (w < 156) return 4;
    return 5;
  }

  /// 1..5 from what the user can do right now, via the self test.
  static int capacityLevel({required int maxPushups, required int maxSquats}) {
    final score = maxPushups * 1.5 + maxSquats;
    if (score < 15) return 1;
    if (score < 35) return 2;
    if (score < 60) return 3;
    if (score < 95) return 4;
    return 5;
  }

  /// Coming back after a long break: keep the exercises you know, but start
  /// with less of them. This is a temporary state, not a demotion.
  static bool isReturning({required int layoffWeeks}) =>
      layoffWeeks >= layoffWeeksForReturn;

  /// Sets are trimmed by one during the return ramp, never below two — ACSM
  /// 2026 calls two sets per exercise the smallest dose clearly worth doing.
  static int rampedSets(int sets, {required bool returning}) =>
      returning ? math.max(2, sets - 1) : sets;
}
