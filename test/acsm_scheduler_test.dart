import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/data/gym_catalog.dart';
import 'package:gym_free/logic/acsm_scheduler.dart';
import 'package:gym_free/models/models.dart';
import 'package:gym_free/models/schedule.dart';

void main() {
  ScheduleConfig config({
    TrainingMode mode = TrainingMode.bodyweight,
    SplitType split = SplitType.split3,
    Set<Equipment> gear = const {},
    Set<String>? machines,
    Goal goal = Goal.strength,
    int level = 2,
    int age = 30,
  }) =>
      ScheduleConfig(
        mode: mode,
        split: split,
        gear: gear,
        machineIds: machines ?? kCommonMachines.map((m) => m.id).toSet(),
        goal: goal,
        minutesPerSession: 45,
        level: level,
        age: age,
      );

  test('each split produces its number of days, all filled', () {
    for (final split in SplitType.values) {
      final s = AcsmScheduler.generate(config(split: split));
      expect(s.days.length, split.days, reason: split.name);
      for (final d in s.days) {
        expect(d.items, isNotEmpty, reason: '${split.name} day ${d.index}');
        expect(d.items.every((i) => i.sets > 0), isTrue);
      }
    }
  });

  test('same muscle group gets at least 48h between sessions', () {
    for (final split in SplitType.values) {
      final s = AcsmScheduler.generate(config(split: split));
      final byPart = <BodyPart, List<int>>{};
      for (final d in s.days) {
        for (final p in d.parts) {
          byPart.putIfAbsent(p, () => []).add(d.weekday);
        }
      }
      for (final entry in byPart.entries) {
        final days = entry.value..sort();
        for (var i = 1; i < days.length; i++) {
          expect(days[i] - days[i - 1] >= 2, isTrue,
              reason: '${entry.key.name} trained on $days in ${split.name}');
        }
      }
    }
  });

  test('bodyweight mode never prescribes gear or machines', () {
    final s = AcsmScheduler.generate(config(split: SplitType.split5));
    for (final d in s.days) {
      for (final item in d.items) {
        final e = AcsmScheduler.pool(config())
            .where((x) => x.id == item.exerciseId);
        expect(e.isNotEmpty, isTrue,
            reason: '${item.exerciseId} is not a bodyweight exercise');
      }
    }
  });

  test('gym mode only uses machines the user selected', () {
    final selected = {
      'm_chest_press',
      'm_lat_pulldown',
      'm_shoulder_press',
      'm_leg_press',
      'm_biceps_curl',
      'm_triceps_pushdown',
      'm_ab_crunch',
    };
    final s = AcsmScheduler.generate(
        config(mode: TrainingMode.machine, machines: selected, split: SplitType.split4));
    final machineIds = kMachines.map((m) => m.id).toSet();
    for (final d in s.days) {
      for (final item in d.items) {
        if (machineIds.contains(item.exerciseId)) {
          expect(selected.contains(item.exerciseId), isTrue,
              reason: '${item.exerciseId} was not selected');
        }
      }
    }
  });

  test('a nearly empty gym still fills every day via bodyweight fallback', () {
    final s = AcsmScheduler.generate(config(
        mode: TrainingMode.machine,
        machines: {'m_leg_press'},
        split: SplitType.split3));
    for (final d in s.days) {
      expect(d.items.length >= 3, isTrue, reason: 'day ${d.index} too thin');
    }
  });

  test('older adults get the ACSM 10-15 rep range', () {
    final s = AcsmScheduler.generate(config(age: 70, goal: Goal.strength));
    final reps = s.days
        .expand((d) => d.items)
        .where((i) => i.reps > 0)
        .map((i) => i.reps);
    expect(reps, isNotEmpty);
    for (final r in reps) {
      expect(r >= 10 && r <= 15, isTrue, reason: '$r reps outside 10-15');
    }
  });

  test('strength rest periods are longer than fat-loss rest periods', () {
    final strength = AcsmScheduler.generate(config(goal: Goal.strength));
    final loss = AcsmScheduler.generate(config(goal: Goal.weightLoss));
    expect(strength.days.first.items.first.restSec,
        greaterThan(loss.days.first.items.first.restSec));
    expect(loss.weeklyCardioMin, greaterThan(strength.weeklyCardioMin));
  });

  test('adherence reflects the sets actually ticked', () {
    final s = AcsmScheduler.generate(config());
    final log = PerformanceLog.forDay(s.days.first, DateTime.now());
    expect(log.adherence, 0);
    expect(log.status, DayStatus.notLogged);

    for (final set in log.items.first.sets) {
      set.done = true;
    }
    expect(log.adherence, greaterThan(0));
    expect(log.status, DayStatus.partial);

    for (final item in log.items) {
      for (final set in item.sets) {
        set.done = true;
      }
    }
    expect(log.adherence, 1.0);
    expect(log.status, DayStatus.done);

    log.skipped = true;
    expect(log.status, DayStatus.skipped);
    expect(log.adherence, 0);
  });

  test('beating the target twice raises the next schedule', () {
    final base = AcsmScheduler.generate(config());
    final crushed = List.generate(2, (i) {
      final log = PerformanceLog.forDay(
          base.days.first, DateTime.now().subtract(Duration(days: i + 1)));
      for (final item in log.items) {
        for (final set in item.sets) {
          set.done = true;
          set.reps = item.plannedReps + 4;
        }
      }
      return log;
    });

    expect(AcsmScheduler.progressionFactor(crushed), greaterThan(1.0));
    final id = base.days.first.items.firstWhere((i) => i.reps > 0).exerciseId;
    expect(AcsmScheduler.shouldAddLoad(crushed, id), isTrue);

    final next = AcsmScheduler.generate(config(), recent: crushed);
    int total(TrainingSchedule s) =>
        s.days.expand((d) => d.items).fold(0, (a, i) => a + i.reps);
    expect(total(next), greaterThan(total(base)));
  });

  test('schedule survives a save/load round trip', () {
    final s = AcsmScheduler.generate(
        config(mode: TrainingMode.machine, split: SplitType.split5));
    final back = TrainingSchedule.fromJson(s.toJson());
    expect(back.days.length, s.days.length);
    expect(back.config.mode, s.config.mode);
    expect(back.config.split, s.config.split);
    expect(back.config.machineIds, s.config.machineIds);
    expect(back.days.first.items.first.exerciseId,
        s.days.first.items.first.exerciseId);

    final log = PerformanceLog.forDay(s.days.first, DateTime.now());
    log.items.first.sets.first
      ..done = true
      ..reps = 12
      ..weightKg = 40;
    log.note = 'shoulder felt tight';
    final logBack = PerformanceLog.fromJson(log.toJson());
    expect(logBack.note, 'shoulder felt tight');
    expect(logBack.items.first.sets.first.weightKg, 40);
    expect(logBack.completedSets, 1);
  });
}
