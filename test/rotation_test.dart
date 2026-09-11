import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/data/exercise_catalog.dart';
import 'package:gym_free/logic/acsm_scheduler.dart';
import 'package:gym_free/logic/rotation.dart';
import 'package:gym_free/models/models.dart';
import 'package:gym_free/models/schedule.dart';

/// The schedule follows the days the user actually trains — no week start, no
/// weekday a session belongs to.
void main() {
  TrainingSchedule schedule() => AcsmScheduler.generate(const ScheduleConfig(
        mode: TrainingMode.bodyweight,
        split: SplitType.split3,
        goal: Goal.strength,
        minutesPerSession: 45,
        level: 3,
      ));

  PerformanceLog logFor(TrainingSchedule s, int slot, DateTime date,
      {bool all = true, bool skip = false}) {
    final log = PerformanceLog.forDay(s.days[slot], date);
    if (skip) {
      log.skipped = true;
    } else {
      for (final item in log.items) {
        for (final set in all ? item.sets : item.sets.take(1)) {
          set.done = true;
          set.reps = item.plannedReps;
        }
      }
    }
    return log;
  }

  final today = DateTime(2026, 9, 11); // a Friday — it must not matter

  test('training moves the rotation to the next session', () {
    final s = schedule();
    expect(s.nextIndex, 0);
    final after = Rotation.applyLog(s, logFor(s, 0, today));
    expect(after.nextIndex, 1);
    expect(after.makeups, isEmpty);
  });

  test('a day with nothing logged changes nothing — the session waits', () {
    final s = schedule();
    final empty = PerformanceLog.forDay(s.days[0], today);
    final after = Rotation.applyLog(s, empty);
    expect(after.nextIndex, 0);
  });

  test('skipping moves on and carries one exercise per body part', () {
    final s = schedule();
    final pushDay = s.days[0];
    final after = Rotation.applyLog(s, logFor(s, 0, today, skip: true));
    expect(after.nextIndex, 1);

    final parts = pushDay.items
        .map((i) => exerciseById(i.exerciseId).part)
        .toSet();
    expect(after.makeups.length, parts.length);
    expect(after.makeups.map((m) => m.part).toSet(), parts);
  });

  test('a carried exercise rides with the next session for its part only', () {
    final s = Rotation.applyLog(schedule(), logFor(schedule(), 0, today, skip: true));
    // slot 1 is pull, slot 2 legs: nothing from push rides along
    expect(s.makeupsFor(s.days[1]), isEmpty);
    expect(s.makeupsFor(s.days[2]), isEmpty);
    // slot 3 is push B: the chest carry-over joins it
    final riding = s.makeupsFor(s.days[3]);
    expect(riding, isNotEmpty);
    expect(riding.every((m) => s.days[3].parts.contains(m.part)), isTrue);
    expect(riding.map((m) => m.part).toSet().length, riding.length,
        reason: 'at most one per body part');
  });

  test('partly done carries only what was left unfinished', () {
    final s = schedule();
    final log = logFor(s, 0, today, all: false); // one set of each
    final after = Rotation.applyLog(s, log);
    expect(after.nextIndex, 1);
    expect(after.makeups, isNotEmpty);
    for (final m in after.makeups) {
      expect(m.item.sets >= 1 && m.item.sets <= 3, isTrue);
    }
  });

  test('saving the same day twice never stacks carry-overs', () {
    final s = schedule();
    final log = logFor(s, 0, today, skip: true);
    final once = Rotation.applyLog(s, log);
    final twice = Rotation.applyLog(once, log);
    expect(twice.makeups.length, once.makeups.length);
    expect(twice.nextIndex, once.nextIndex);
  });

  test('doing a session consumes the carry-overs that rode along', () {
    var s = Rotation.applyLog(schedule(), logFor(schedule(), 0, today, skip: true));
    final waiting = s.makeups.length;
    // train pull and legs, then push B with its carry-overs attached
    s = Rotation.applyLog(s, logFor(s, 1, today.add(const Duration(days: 1))));
    s = Rotation.applyLog(s, logFor(s, 2, today.add(const Duration(days: 2))));
    final riding = s.makeupsFor(s.days[3]);
    final day4 = logFor(s, 3, today.add(const Duration(days: 3)));
    day4.items.addAll(riding.map((m) {
      final item = LoggedItem.fromScheduleItem(m.item);
      for (final set in item.sets) {
        set.done = true;
      }
      return item;
    }));
    s = Rotation.applyLog(s, day4, attached: riding);
    expect(s.makeups.length, waiting - riding.length);
  });

  test('swapping today re-anchors: the next session follows on from it', () {
    final s = schedule().swappedTo(4); // pull B today instead of push A
    expect(s.nextSession.titleKey, 'dayPull');
    final after = Rotation.applyLog(s, logFor(s, 4, today));
    expect(after.nextIndex, 5);
    expect(after.nextSession.titleKey, 'dayLegsCore');
  });

  test('six training days in a row make the seventh an off day', () {
    final s = schedule();
    final logs = <String, PerformanceLog>{};
    for (var i = 1; i <= 6; i++) {
      final d = today.subtract(Duration(days: i));
      logs[dateKeyOf(d)] = logFor(s, i % s.days.length, d);
    }
    expect(Rotation.streakBefore(today, logs), 6);
    expect(Rotation.offDayDue(today, logs), isTrue);

    logs.remove(dateKeyOf(today.subtract(const Duration(days: 3))));
    expect(Rotation.offDayDue(today, logs), isFalse);
  });

  test('the week is the last seven days, whatever weekday today is', () {
    final s = schedule();
    final logs = <String, PerformanceLog>{};
    for (var i = 0; i < 10; i++) {
      final d = today.subtract(Duration(days: i));
      logs[dateKeyOf(d)] = logFor(s, i % s.days.length, d);
    }
    // ten days logged, only seven in the window, capped at the six planned
    expect(Rotation.sessionsInWindow(today, logs), 7);
    expect(Rotation.weekAdherence(today, logs), 1.0);
  });

  test('the projection walks the rotation and breaks after six days', () {
    final s = schedule();
    final logs = <String, PerformanceLog>{};
    for (var i = 1; i <= 5; i++) {
      final d = today.subtract(Duration(days: i));
      logs[dateKeyOf(d)] = logFor(s, 0, d);
    }
    final ahead = Rotation.projection(s, today, logs);
    expect(ahead.first.session, isNotNull, reason: 'day 6 of the streak');
    expect(ahead[1].session, isNull, reason: 'day 7 is off');
    expect(ahead[2].session, isNotNull);
  });
}
