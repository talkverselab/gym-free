import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/logic/acsm_scheduler.dart';
import 'package:gym_free/logic/schedule_advisor.dart';
import 'package:gym_free/models/models.dart';
import 'package:gym_free/models/schedule.dart';

void main() {
  final today = DateTime(2026, 9, 14);

  ScheduleConfig config({SplitType split = SplitType.split3, bool returning = false}) =>
      ScheduleConfig(
        mode: TrainingMode.bodyweight,
        split: split,
        gear: const {},
        machineIds: const {},
        goal: Goal.strength,
        minutesPerSession: 45,
        level: 2,
        age: 30,
        returning: returning,
      );

  /// A log for rotation slot [dayIndex] on [date]; every set done at
  /// planned reps + [over] unless [doneSets] trims it.
  PerformanceLog logFor(TrainingSchedule s, int dayIndex, DateTime date,
      {int over = 0, int? doneSets, String note = '', int cardio = 0}) {
    final day = s.days[s.wrap(dayIndex - 1)];
    final log = PerformanceLog.forDay(day, date);
    var left = doneSets ?? 1 << 20;
    for (final it in log.items) {
      for (final set in it.sets) {
        if (left <= 0) break;
        set.done = true;
        set.reps = it.plannedReps + over;
        set.timeSec = it.plannedTimeSec;
        left--;
      }
    }
    log.note = note;
    log.cardioMin = cardio;
    return log;
  }

  /// [n] sessions a week for [weeks] weeks, ending yesterday.
  List<PerformanceLog> regular(TrainingSchedule s,
      {int perWeek = 3, int weeks = 3, int over = 0, int cardio = 0}) {
    final out = <PerformanceLog>[];
    var slot = 1;
    for (var w = 0; w < weeks; w++) {
      for (var k = 0; k < perWeek; k++) {
        final date = today.subtract(Duration(days: 1 + w * 7 + k * (7 ~/ perWeek)));
        out.add(logFor(s, slot, date, over: over, cardio: cardio));
        slot = slot % s.days.length + 1;
      }
    }
    return out;
  }

  test('nothing logged: no change, says so', () {
    final s = AcsmScheduler.generate(config());
    final r = ScheduleAdvisor.run(current: s, logs: const [], today: today);
    expect(r.changed, isFalse);
    expect(r.advices.single.key, 'advNoChange');
  });

  test('two weeks away: comes back in returning mode (one set fewer)', () {
    final s = AcsmScheduler.generate(config());
    final logs = [logFor(s, 1, today.subtract(const Duration(days: 20)))];
    final r = ScheduleAdvisor.run(current: s, logs: logs, today: today);
    expect(r.advices.map((a) => a.key), contains('advGap'));
    expect(r.schedule.config.returning, isTrue);
    expect(r.schedule.days.first.items.first.sets,
        lessThan(s.days.first.items.first.sets));
  });

  test('three solid weeks earn a deload, but not twice in a month', () {
    final s = AcsmScheduler.generate(config());
    final logs = regular(s, perWeek: 3, weeks: 3);
    final r = ScheduleAdvisor.run(current: s, logs: logs, today: today);
    expect(r.advices.map((a) => a.key), contains('advDeload'));
    expect(r.deloadApplied, isTrue);
    expect(r.schedule.days.first.items.first.sets, 2);
    final again = ScheduleAdvisor.run(
        current: s, logs: logs, today: today, lastDeload: today.subtract(const Duration(days: 7)));
    expect(again.advices.map((a) => a.key), isNot(contains('advDeload')));
  });

  test('beating targets by a lot steps the reps up and names the lifts', () {
    final s = AcsmScheduler.generate(config());
    // four weeks so the six-day rotation comes round to day 1 a second time
    final logs = regular(s, perWeek: 2, weeks: 4, over: 3);
    final r = ScheduleAdvisor.run(current: s, logs: logs, today: today);
    expect(r.factor, greaterThanOrEqualTo(1.10));
    expect(r.advices.map((a) => a.key), contains('advProgress'));
    expect(r.advices.map((a) => a.key), contains('advAddLoad'));
  });

  test('pain in this week\'s notes lightens the load and raises RIR', () {
    final s = AcsmScheduler.generate(config());
    final logs = [logFor(s, 1, today.subtract(const Duration(days: 2)), note: '어깨가 아픔')];
    final r = ScheduleAdvisor.run(current: s, logs: logs, today: today);
    expect(r.advices.map((a) => a.key), contains('advPain'));
    expect(r.schedule.days.first.items.first.rir, s.days.first.items.first.rir + 1);
  });

  test('sessions cut short four times in a row drop one exercise', () {
    final s = AcsmScheduler.generate(config());
    final logs = [
      for (var i = 1; i <= 4; i++)
        logFor(s, i, today.subtract(Duration(days: i * 2)), doneSets: 4),
    ];
    final r = ScheduleAdvisor.run(current: s, logs: logs, today: today);
    expect(r.advices.map((a) => a.key), contains('advTimePressure'));
    expect(r.schedule.days.first.items.length, s.days.first.items.length - 1);
  });

  test('an exercise skipped twice while the rest got done is swapped out', () {
    final s = AcsmScheduler.generate(config());
    final victim = s.days.first.items.first.exerciseId;
    final logs = <PerformanceLog>[];
    for (var i = 0; i < 2; i++) {
      final l = logFor(s, 1, today.subtract(Duration(days: 2 + i * 6)));
      for (final it in l.items) {
        if (it.exerciseId == victim) {
          for (final set in it.sets) {
            set.done = false;
            set.reps = 0;
          }
        }
      }
      logs.add(l);
    }
    final r = ScheduleAdvisor.run(current: s, logs: logs, today: today);
    expect(r.advices.map((a) => a.key), contains('advSwapped'));
    expect(r.schedule.days.expand((d) => d.items).map((i) => i.exerciseId),
        isNot(contains(victim)));
  });

  test('training twice a week on a five-day split drops to three days', () {
    final s = AcsmScheduler.generate(config(split: SplitType.split5));
    final logs = regular(s, perWeek: 2, weeks: 3);
    final r = ScheduleAdvisor.run(current: s, logs: logs, today: today);
    expect(r.advices.map((a) => a.key), contains('advSplitDown'));
    expect(r.schedule.config.split, SplitType.split3);
    expect(r.schedule.nextIndex, 0);
  });

  test('no cardio logged while training hard adds cardio to the days', () {
    final s = AcsmScheduler.generate(config());
    final logs = regular(s, perWeek: 3, weeks: 1);
    final r = ScheduleAdvisor.run(current: s, logs: logs, today: today);
    expect(r.advices.map((a) => a.key), contains('advCardioLow'));
    expect(r.schedule.days.first.cardioMin, greaterThan(s.days.first.cardioMin));
  });
}
