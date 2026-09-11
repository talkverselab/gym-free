import 'dart:math' as math;

import '../data/exercise_catalog.dart';
import '../models/models.dart';
import '../models/schedule.dart';

/// Moves the schedule along from what the user actually did.
///
/// Everything here is keyed to the days the user trained — there is no week
/// start and no weekday a session is supposed to happen on.
class Rotation {
  Rotation._();

  /// Rolling window for "this week": the last seven days, today included.
  static const windowDays = 7;

  /// After this many training days in a row, the next day is for something
  /// else (a side activity or rest) — six on, one off.
  static const streakBeforeOffDay = ScheduleConfig.sessionsPerWeek;

  /// Rotation slot a log was done on (logs store the 1-based day index).
  static int slotOf(PerformanceLog log) => log.dayIndex - 1;

  /// Did this log count as a training session?
  static bool trained(PerformanceLog log) =>
      !log.isSide && !log.skipped && log.completedSets > 0;

  /// The slot to show for [today]: what was logged today if anything was,
  /// otherwise whatever is next in the rotation.
  static int todaySlot(TrainingSchedule s, PerformanceLog? todayLog) {
    if (todayLog != null && !todayLog.isSide && todayLog.dayIndex > 0) {
      return s.wrap(slotOf(todayLog));
    }
    return s.nextIndex;
  }

  /// Folds a saved log for its day back into the schedule.
  ///
  /// * trained → next session is the one after this slot; exercises that were
  ///   left unfinished are carried to the next day that trains their part,
  ///   one per body part.
  /// * skipped → the rotation still moves on, and one exercise per body part
  ///   of the skipped session is carried forward, so nothing is dropped.
  /// * nothing ticked and not skipped → no change; the session waits.
  ///
  /// Safe to call again for the same day: whatever that day carried forward
  /// before is replaced, never stacked.
  static TrainingSchedule applyLog(
    TrainingSchedule s,
    PerformanceLog log, {
    List<MakeupItem> attached = const [],
  }) {
    if (log.isSide || log.dayIndex <= 0) return s;

    // what this day carried forward last time, and what it was carrying
    final attachedKeys = attached.map(_key).toSet();
    var makeups = s.makeups
        .where((m) =>
            m.fromDateKey != log.dateKey && !attachedKeys.contains(_key(m)))
        .toList();

    final slot = slotOf(log);
    final moved = log.skipped || log.completedSets > 0;
    if (!moved) {
      // an empty save: put back what was riding along and change nothing
      return s.copyWith(makeups: [...makeups, ...attached]);
    }

    makeups = [...makeups, ...carryOver(log)];
    return s.copyWith(nextIndex: s.wrap(slot + 1), makeups: makeups);
  }

  /// One carried-over exercise per body part the day left unfinished.
  static List<MakeupItem> carryOver(PerformanceLog log) {
    final byPart = <BodyPart, MakeupItem>{};
    for (final item in log.items) {
      final missed = log.skipped ? item.plannedSets : item.plannedSets - item.doneSets;
      if (missed <= 0) continue;
      final def = exerciseByIdOrNull(item.exerciseId);
      if (def == null || def.part == BodyPart.cardio) continue;
      byPart.putIfAbsent(
        def.part,
        () => MakeupItem(
          fromDateKey: log.dateKey,
          part: def.part,
          item: ScheduleItem(
            exerciseId: item.exerciseId,
            // a carry-over is one exercise, kept short: 1-3 sets
            sets: missed.clamp(1, 3),
            reps: item.plannedReps,
            timeSec: item.plannedTimeSec,
          ),
        ),
      );
    }
    return byPart.values.toList();
  }

  static String _key(MakeupItem m) =>
      '${m.fromDateKey}|${m.part.name}|${m.item.exerciseId}';

  /// Training days in a row, ending yesterday.
  static int streakBefore(DateTime today, Map<String, PerformanceLog> logs) {
    var n = 0;
    var d = dateOnly(today).subtract(const Duration(days: 1));
    for (var guard = 0; guard < 30; guard++) {
      final log = logs[dateKeyOf(d)];
      if (log == null || !trained(log)) break;
      n++;
      d = d.subtract(const Duration(days: 1));
    }
    return n;
  }

  /// Six days trained in a row → today is for something else.
  static bool offDayDue(DateTime today, Map<String, PerformanceLog> logs) =>
      streakBefore(today, logs) >= streakBeforeOffDay;

  /// Logs from the last [windowDays] days, today included.
  static List<PerformanceLog> window(
      DateTime today, Map<String, PerformanceLog> logs) {
    final out = <PerformanceLog>[];
    for (var i = 0; i < windowDays; i++) {
      final log = logs[dateKeyOf(dateOnly(today).subtract(Duration(days: i)))];
      if (log != null) out.add(log);
    }
    return out;
  }

  /// Training sessions done in the last seven days.
  static int sessionsInWindow(DateTime today, Map<String, PerformanceLog> logs) =>
      window(today, logs).where(trained).length;

  /// Share of the six planned sessions done in the last seven days.
  static double weekAdherence(DateTime today, Map<String, PerformanceLog> logs) =>
      math.min(1.0,
          sessionsInWindow(today, logs) / ScheduleConfig.sessionsPerWeek);

  /// Aerobic minutes logged in the last seven days.
  static int cardioInWindow(DateTime today, Map<String, PerformanceLog> logs) =>
      window(today, logs).fold(0, (a, l) => a + l.cardioMin);

  /// What the coming days look like if the user keeps training from today:
  /// the rotation continues, and every seventh day after six in a row is off.
  static List<({DateTime date, ScheduleDay? session})> projection(
    TrainingSchedule s,
    DateTime today,
    Map<String, PerformanceLog> logs, {
    int days = 7,
  }) {
    final out = <({DateTime date, ScheduleDay? session})>[];
    var streak = streakBefore(today, logs);
    final todayLog = logs[dateKeyOf(today)];
    var slot = todaySlot(s, todayLog);
    for (var i = 0; i < days; i++) {
      final date = dateOnly(today).add(Duration(days: i));
      final pinnedSide = s.sideFor(date) != null;
      if (streak >= streakBeforeOffDay || (pinnedSide && i > 0)) {
        out.add((date: date, session: null));
        streak = 0;
        continue;
      }
      out.add((date: date, session: s.days[s.wrap(slot)]));
      slot++;
      streak++;
    }
    return out;
  }
}
