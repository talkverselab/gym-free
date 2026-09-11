import '../models/models.dart';
import '../models/schedule.dart';

/// Glue between the ACSM schedule and the camera session.
///
/// The session screen was written against the original [PlanDay] model and
/// still speaks it; the schedule speaks [ScheduleDay]. Rather than rewrite
/// the camera flow, translate at the boundary in both directions: a session
/// is launched from a schedule day, and what the camera counted becomes the
/// day's performance log so the rotation moves on.
class ScheduleBridge {
  ScheduleBridge._();

  /// The camera session's view of a schedule day, carried-over exercises
  /// included.
  static PlanDay planDay(ScheduleDay day, {List<MakeupItem> makeups = const []}) =>
      PlanDay(
        weekday: DateTime.now().weekday,
        focusKey: day.titleKey,
        items: [
          for (final i in [...day.items, ...makeups.map((m) => m.item)])
            PlannedExercise(
              exerciseId: i.exerciseId,
              sets: i.sets,
              targetReps: i.reps,
              targetTimeSec: i.timeSec,
            ),
        ],
      );

  /// A performance log for [day] filled in from what the camera recorded:
  /// every set the session captured counts as done with the reps it counted.
  static PerformanceLog logFromSession(
    ScheduleDay day,
    WorkoutSession session,
    DateTime date, {
    List<MakeupItem> makeups = const [],
  }) {
    final log = PerformanceLog.forDay(day, date);
    log.items.addAll(makeups.map((m) => LoggedItem.fromScheduleItem(m.item)));

    // results come in schedule order; match by exercise id, first unmatched
    final pending = [...log.items];
    for (final r in session.exercises) {
      final idx = pending.indexWhere((i) => i.exerciseId == r.exerciseId);
      if (idx < 0) continue;
      final item = pending.removeAt(idx);
      for (var s = 0; s < r.sets.length && s < item.sets.length; s++) {
        final rec = r.sets[s];
        final set = item.sets[s];
        set.done = true;
        if (item.plannedTimeSec > 0) {
          set.timeSec = rec.reps; // time mode stores seconds in reps
        } else {
          set.reps = rec.reps;
        }
      }
    }
    log.note = '';
    return log;
  }
}
