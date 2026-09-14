import 'dart:math' as math;

import '../data/exercise_catalog.dart';
import '../data/side_activities.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import 'acsm_scheduler.dart';

/// What the "AI 일정" button actually is: not a model, but a set of written
/// rules that look at the last four weeks of logs and decide how the next
/// rotation should differ from the current one. Every rule that fires is
/// reported to the user in plain words, so the change is never a surprise.
///
/// Inputs are the things a coach would look at: how long since the last
/// session, how many sessions a week actually happen, whether targets are
/// being beaten or missed, whether sessions get cut short, cardio minutes
/// against the weekly target, which body part has been neglected, which
/// exercise keeps getting skipped, plateaus, pain in the notes, and whether a
/// deload is due after a run of hard weeks. Each situation maps to one
/// concrete adjustment (or a suggestion the user can act on).
class Advice {
  /// strings key, `adv…`; the text may contain `{…}` placeholders.
  final String key;
  final Map<String, String> params;

  /// False for suggestions the advisor cannot apply itself (e.g. a bigger
  /// split), true for changes baked into the returned schedule.
  final bool applied;

  const Advice(this.key, {this.params = const {}, this.applied = true});
}

class AdvisorReport {
  final List<Advice> advices;
  final TrainingSchedule schedule;
  final double factor;

  /// True when a deload was written into this rotation; the caller records
  /// the date so the next deload is not offered for another four weeks.
  final bool deloadApplied;

  const AdvisorReport({
    required this.advices,
    required this.schedule,
    required this.factor,
    required this.deloadApplied,
  });

  bool get changed => advices.any((a) => a.applied);
}

/// Per-rotation tweaks the rules accumulate before the new days are built.
class _Tweaks {
  int setsDelta = 0;
  double repsScale = 1.0;
  int rirDelta = 0;
  int cardioDelta = 0;
  bool cardioOff = false;
  bool trimLast = false;
  final Set<String> plusOneRep = {};
  BodyPart? firstPart;
}

class ScheduleAdvisor {
  static const windowDays = 28;
  static const gapDaysForReturn = 14;
  static const deloadEveryDays = 28;
  static const neglectDays = 10;

  static final _painWords =
      RegExp(r'아프|아파|아픈|아픔|통증|부상|삐끗|결림|쑤시|pain|hurt|injur|sore', caseSensitive: false);

  static AdvisorReport run({
    required TrainingSchedule current,
    required List<PerformanceLog> logs,
    required DateTime today,
    ExercisePrefs prefs = const ExercisePrefs(),
    DateTime? lastDeload,
  }) {
    final day0 = DateTime(today.year, today.month, today.day);
    final since = day0.subtract(const Duration(days: windowDays));
    final recent = logs
        .where((l) => !l.date.isBefore(since) && !l.date.isAfter(day0))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    final trained = recent
        .where((l) => !l.isSide && !l.skipped && l.completedSets > 0)
        .toList();
    final advices = <Advice>[];
    final t = _Tweaks();
    var cfg = current.config;
    var p = prefs;
    var deload = false;

    int daysAgo(DateTime d) => day0.difference(DateTime(d.year, d.month, d.day)).inDays;
    List<PerformanceLog> within(int days, [List<PerformanceLog>? src]) =>
        (src ?? trained).where((l) => daysAgo(l.date) < days).toList();

    // ---- 1. a long break: come back one set lighter
    final lastTrained = trained.isEmpty ? null : trained.last.date;
    final gap = lastTrained == null
        ? (logs.isEmpty ? 0 : windowDays)
        : daysAgo(lastTrained);
    if (gap >= gapDaysForReturn && logs.isNotEmpty) {
      cfg = cfg.copyWith(returning: true);
      advices.add(Advice('advGap', params: {'d': '$gap'}));
    } else if (cfg.returning && within(21).length >= 6) {
      // three weeks of two-plus sessions: the ramp is over
      cfg = cfg.copyWith(returning: false);
      advices.add(const Advice('advBackOnTrack'));
    }

    // ---- 2. pain in the notes this week: lighter, further from failure
    final painful = within(7, recent).where((l) => _painWords.hasMatch(l.note));
    if (painful.isNotEmpty) {
      t.repsScale *= 0.9;
      t.rirDelta += 1;
      advices.add(const Advice('advPain'));
    }

    // ---- 3. deload after three hard weeks
    final weeks = [for (var w = 0; w < 3; w++) within(7 * (w + 1)).length - within(7 * w).length];
    final adherence14 = _meanAdherence(within(14, recent));
    final deloadDue = lastDeload == null || daysAgo(lastDeload) >= deloadEveryDays;
    if (weeks.every((n) => n >= 3) && adherence14 >= 0.8 && deloadDue && gap < 7) {
      t.setsDelta -= 1;
      t.repsScale *= 0.85;
      deload = true;
      advices.add(const Advice('advDeload'));
    }

    // ---- 4 / 5. beating or missing the targets
    final factor = AcsmScheduler.progressionFactor(within(windowDays));
    if (!deload && factor >= 1.10) {
      advices.add(Advice('advProgress', params: {'f': factor.toStringAsFixed(2)}));
      final names = <String>[];
      for (final id in _exerciseIds(current)) {
        if (AcsmScheduler.shouldAddLoad(within(windowDays), id)) {
          names.add(_name(id));
        }
      }
      if (names.isNotEmpty) {
        advices.add(Advice('advAddLoad', params: {'list': names.join(', ')}, applied: false));
      }
    } else if (!deload && trained.length >= 3 && (factor <= 0.9 || adherence14 < 0.5)) {
      t.setsDelta -= 1;
      advices.add(Advice('advStruggle', params: {'a': (adherence14 * 100).round().toString()}));
    }

    // ---- 6. sessions keep getting cut short: one exercise fewer
    final last4 = trained.length >= 4 ? trained.sublist(trained.length - 4) : const <PerformanceLog>[];
    if (last4.isNotEmpty && last4.every(_cutShort)) {
      t.trimLast = true;
      advices.add(const Advice('advTimePressure'));
    }

    // ---- 7. cardio against the weekly target
    final aerobic7 = _aerobicMinutes(within(7, recent));
    final side7 = _aerobicMinutes(within(7, recent).where((l) => l.isSide));
    final target = current.weeklyCardioMin;
    if (target > 0 && side7 >= target) {
      t.cardioOff = true;
      advices.add(Advice('advCardioCovered', params: {'m': '$side7'}));
    } else if (target > 0 && within(7).length >= 3 && aerobic7 < target * 0.5) {
      t.cardioDelta += 10;
      advices.add(Advice('advCardioLow', params: {'m': '$aerobic7', 't': '$target'}));
    }

    // ---- 8. a body part nobody has touched in a while goes first
    if (within(neglectDays).length >= 4) {
      final lastByPart = <BodyPart, int>{};
      for (final l in trained) {
        final day = _dayOf(current, l);
        if (day == null) continue;
        for (final part in day.parts) {
          final d = daysAgo(l.date);
          lastByPart[part] = math.min(lastByPart[part] ?? 999, d);
        }
      }
      final covered = current.days.expand((d) => d.parts).toSet()..remove(BodyPart.cardio);
      BodyPart? worst;
      var worstAge = neglectDays - 1;
      for (final part in covered) {
        final age = lastByPart[part] ?? 999;
        if (age > worstAge) {
          worst = part;
          worstAge = age;
        }
      }
      if (worst != null) {
        t.firstPart = worst;
        advices.add(Advice('advNeglected', params: {'part': _partName(worst), 'd': worstAge >= 999 ? '$neglectDays+' : '$worstAge'}));
      }
    }

    // ---- 9. an exercise that keeps being skipped while the rest gets done
    final skips = <String, int>{};
    for (final l in trained) {
      // only exercises passed over in the middle of a session count; a
      // tail of undone exercises is a session cut short (rule 6), not a skip
      final lastDone = l.items.lastIndexWhere((it) => it.doneSets > 0);
      for (var i = 0; i < lastDone; i++) {
        final it = l.items[i];
        if (it.doneSets == 0) skips[it.exerciseId] = (skips[it.exerciseId] ?? 0) + 1;
      }
    }
    final dropped = skips.entries.where((e) => e.value >= 2).map((e) => e.key).toList();
    if (dropped.isNotEmpty) {
      for (final id in dropped) {
        p = p.bump(id, -2);
      }
      advices.add(Advice('advSwapped', params: {'list': dropped.map(_name).join(', ')}));
    }

    // ---- 10. plateau: same reps as planned for four sessions, never over
    final flat = <String>[];
    for (final id in _exerciseIds(current)) {
      final hist = <double>[];
      for (final l in trained) {
        for (final it in l.items) {
          if (it.exerciseId != id || it.plannedReps <= 0 || it.doneSets == 0) continue;
          final done = it.sets.where((s) => s.done);
          hist.add(done.map((s) => s.reps).reduce((a, b) => a + b) / done.length - it.plannedReps);
        }
      }
      if (hist.length >= 4 && hist.skip(hist.length - 4).every((d) => d.abs() <= 1)) {
        flat.add(id);
      }
    }
    if (flat.isNotEmpty && !deload) {
      t.plusOneRep.addAll(flat);
      advices.add(Advice('advPlateau', params: {'list': flat.map(_name).join(', ')}));
    }

    // ---- 11. the split against how often training really happens
    final perWeek = within(21).length / 3.0;
    if (trained.length >= 4 && perWeek <= 2.5 && cfg.split != SplitType.split3) {
      cfg = cfg.copyWith(split: SplitType.split3);
      advices.add(Advice('advSplitDown', params: {'n': perWeek.toStringAsFixed(1)}));
    } else if (trained.length >= 12 && perWeek >= 5 && cfg.split == SplitType.split3) {
      advices.add(Advice('advSplitUp', params: {'n': perWeek.toStringAsFixed(1)}, applied: false));
    }

    // ---- build the new rotation
    final fresh = AcsmScheduler.generate(cfg, recent: within(windowDays), prefs: p);
    final poolAll = AcsmScheduler.pool(cfg);
    final days = <ScheduleDay>[];
    for (final d in fresh.days) {
      var items = d.items;
      // preferences only reorder the generator's choices; a dropped exercise
      // can still come back when the pool is small, so swap it here for the
      // nearest alternative that trains the same part
      if (dropped.isNotEmpty) {
        final taken = items.map((i) => i.exerciseId).toSet();
        final kept = <ScheduleItem>[];
        for (final it in items) {
          if (!dropped.contains(it.exerciseId)) {
            kept.add(it);
            continue;
          }
          final alt = _replacement(it, poolAll, dropped, taken, d.parts, cfg, factor);
          // no alternative left in a small pool: better one exercise fewer
          // than one the user will skip again
          if (alt != null) {
            kept.add(alt);
          } else if (items.length <= 3) {
            kept.add(it);
          }
        }
        items = kept;
      }
      if (t.trimLast && items.length > 3) items = items.sublist(0, items.length - 1);
      final cardio = t.cardioOff
          ? 0
          : (d.cardioMin + t.cardioDelta).clamp(0, 40);
      days.add(ScheduleDay(
        index: d.index,
        weekday: d.weekday,
        titleKey: d.titleKey,
        parts: d.parts,
        warmupMin: d.warmupMin,
        cardioMin: cardio,
        items: [
          for (final it in items)
            ScheduleItem(
              exerciseId: it.exerciseId,
              sets: math.max(2, it.sets + t.setsDelta),
              reps: it.reps <= 0
                  ? 0
                  : ((it.reps * t.repsScale).round() +
                          (t.plusOneRep.contains(it.exerciseId) ? 1 : 0))
                      .clamp(5, 25),
              timeSec: it.timeSec <= 0 ? 0 : (it.timeSec * t.repsScale).round().clamp(15, 90),
              rir: (it.rir + t.rirDelta).clamp(1, 4),
              restSec: it.restSec,
            ),
        ],
      ));
    }
    var next = fresh.wrap(current.nextIndex);
    if (t.firstPart != null) {
      final i = days.indexWhere((d) => d.parts.contains(t.firstPart));
      if (i >= 0) next = i;
    }
    // a different split has a different rotation length; start it fresh
    if (cfg.split != current.config.split) next = 0;
    final schedule = fresh.copyWith(days: days, nextIndex: next, makeups: current.makeups);

    if (advices.isEmpty) advices.add(const Advice('advNoChange', applied: false));
    return AdvisorReport(
        advices: advices, schedule: schedule, factor: factor, deloadApplied: deload);
  }

  // ---------------------------------------------------------------- helpers

  /// Same body part (and movement pattern when possible), not dropped, not
  /// already in the day.
  static ScheduleItem? _replacement(
      ScheduleItem it,
      List<ExerciseDef> pool,
      List<String> dropped,
      Set<String> taken,
      List<BodyPart> dayParts,
      ScheduleConfig cfg,
      double factor) {
    final orig = exerciseByIdOrNull(it.exerciseId);
    if (orig == null) return null;
    final options = pool
        .where((e) =>
            e.id != it.exerciseId &&
            !dropped.contains(e.id) &&
            !taken.contains(e.id) &&
            (e.part == orig.part || dayParts.contains(e.part)))
        .toList()
      ..sort((a, b) {
        // same part first, then same movement pattern, then easiest
        final sa = (a.part == orig.part ? 0 : 2) + (a.pattern == orig.pattern ? 0 : 1);
        final sb = (b.part == orig.part ? 0 : 2) + (b.pattern == orig.pattern ? 0 : 1);
        return sa != sb ? sa - sb : a.difficulty.compareTo(b.difficulty);
      });
    if (options.isEmpty) return null;
    taken.add(options.first.id);
    return AcsmScheduler.prescribe(options.first, cfg, factor);
  }

  static double _meanAdherence(List<PerformanceLog> logs) {
    final strength = logs.where((l) => !l.isSide).toList();
    if (strength.isEmpty) return 1.0;
    return strength.map((l) => l.adherence).reduce((a, b) => a + b) / strength.length;
  }

  /// Sets were dropped but the sets that were done hit their reps: the user
  /// ran out of time, not strength.
  static bool _cutShort(PerformanceLog l) {
    if (l.completedSets >= l.plannedSets) return false;
    for (final it in l.items) {
      for (final s in it.sets.where((s) => s.done)) {
        if (it.plannedReps > 0 && s.reps < it.plannedReps) return false;
      }
    }
    return true;
  }

  static int _aerobicMinutes(Iterable<PerformanceLog> logs) {
    var total = 0.0;
    for (final l in logs) {
      final w = l.isSide ? (sideActivityById(l.sideActivityId!)?.aerobicWeight ?? 1.0) : 1.0;
      total += l.cardioMin * w;
    }
    return total.round();
  }

  static ScheduleDay? _dayOf(TrainingSchedule s, PerformanceLog l) =>
      l.dayIndex > 0 && s.days.isNotEmpty ? s.days[s.wrap(l.dayIndex - 1)] : null;

  static Set<String> _exerciseIds(TrainingSchedule s) =>
      s.days.expand((d) => d.items).map((i) => i.exerciseId).toSet();

  static String _name(String id) => exerciseByIdOrNull(id)?.name(_ko) ?? id;

  static String _partName(BodyPart p) => switch (p) {
        BodyPart.chest => _ko ? '가슴' : 'chest',
        BodyPart.back => _ko ? '등' : 'back',
        BodyPart.shoulders => _ko ? '어깨' : 'shoulders',
        BodyPart.biceps => _ko ? '이두' : 'biceps',
        BodyPart.triceps => _ko ? '삼두' : 'triceps',
        BodyPart.legs => _ko ? '하체' : 'legs',
        BodyPart.glutes => _ko ? '엉덩이' : 'glutes',
        BodyPart.core => _ko ? '코어' : 'core',
        BodyPart.cardio => _ko ? '유산소' : 'cardio',
      };

  /// Set by the UI before [run]; tests leave it Korean.
  static bool _ko = true;
  static set korean(bool v) => _ko = v;
}
