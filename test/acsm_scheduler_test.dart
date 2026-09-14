import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/data/exercise_catalog.dart';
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

  test('the rotation holds two variants of every split day, all filled', () {
    for (final split in SplitType.values) {
      final s = AcsmScheduler.generate(config(split: split));
      expect(s.days.length, split.days * AcsmScheduler.rotationVariants,
          reason: split.name);
      for (final d in s.days) {
        expect(d.items, isNotEmpty, reason: '${split.name} day ${d.index}');
        expect(d.items.every((i) => i.sets > 0), isTrue);
      }
    }
  });

  test('no body part is trained on back-to-back sessions', () {
    // training daily, consecutive rotation slots are consecutive days, so a
    // part showing up twice in a row would break the 48 h recovery rule
    for (final split in SplitType.values) {
      final s = AcsmScheduler.generate(config(split: split));
      for (var i = 0; i < s.days.length; i++) {
        final today = s.days[i].parts.toSet();
        final tomorrow = s.days[(i + 1) % s.days.length].parts.toSet();
        expect(today.intersection(tomorrow), isEmpty,
            reason: '${split.name}: slot $i and ${i + 1} share a part');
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

  test('older adults are steered away from training to failure', () {
    final s = AcsmScheduler.generate(config(age: 70, goal: Goal.strength));
    final items = s.days.expand((d) => d.items);
    expect(items, isNotEmpty);
    for (final i in items) {
      expect(i.rir >= 3, isTrue, reason: 'RIR ${i.rir} is too close to failure');
      expect(i.sets <= 3, isTrue, reason: '${i.sets} sets is too many');
    }
  });

  test('strength stays inside the ACSM 2026 2-3 sets per exercise band', () {
    for (final level in [1, 3, 5]) {
      final s = AcsmScheduler.generate(config(goal: Goal.strength, level: level));
      for (final i in s.days.expand((d) => d.items)) {
        expect(i.sets >= 2 && i.sets <= 3, isTrue,
            reason: 'level $level gave ${i.sets} sets');
      }
    }
  });

  test('every prescription leaves reps in reserve rather than going to failure',
      () {
    for (final goal in Goal.values) {
      final s = AcsmScheduler.generate(config(goal: goal));
      for (final i in s.days.expand((d) => d.items)) {
        expect(i.rir >= 2, isTrue, reason: '${goal.name} gave RIR ${i.rir}');
      }
    }
  });

  test('weight loss gets a bigger aerobic target than strength', () {
    final strength = AcsmScheduler.generate(config(goal: Goal.strength));
    final loss = AcsmScheduler.generate(config(goal: Goal.weightLoss));
    expect(loss.weeklyCardioMin, greaterThan(strength.weeklyCardioMin));
  });

  test('a 3-way split over six days reaches the ACSM 2x per week', () {
    expect(config(split: SplitType.split3).meetsAcsmFrequency, isTrue);
    expect(config(split: SplitType.split3).weeklyFrequency, 2.0);
    // 4- and 5-way splits reach 2x through a secondary part on another day
    expect(config(split: SplitType.split4).meetsAcsmFrequency, isTrue);
    expect(config(split: SplitType.split4).weeklyFrequency, 3.0);
    expect(config(split: SplitType.split5).meetsAcsmFrequency, isTrue);
    expect(config(split: SplitType.split5).weeklyFrequency, 2.4);
  });

  test('every body part appears on exactly two template days of a 4/5 split', () {
    for (final split in [SplitType.split4, SplitType.split5]) {
      final tmpl = AcsmScheduler.template(split);
      for (final part in BodyPart.values) {
        if (part == BodyPart.cardio) continue;
        final n = tmpl.where((t) => t.parts.contains(part) || t.secondary.contains(part)).length;
        expect(n, 2, reason: '$split: $part appears on $n days');
      }
    }
  });

  test('the second variant of a split day prefers different exercises', () {
    final s = AcsmScheduler.generate(
        config(mode: TrainingMode.machine, split: SplitType.split3));
    final a = s.days[0].items.map((i) => i.exerciseId).toSet();
    final b = s.days[3].items.map((i) => i.exerciseId).toSet();
    expect(s.days[0].titleKey, s.days[3].titleKey);
    expect(a.difference(b), isNotEmpty, reason: 'push A and push B are identical');
  });

  test('experience caps difficulty and a return trims one set', () {
    final novice = AcsmScheduler.generate(config(
        mode: TrainingMode.machine, level: 3).copyWith(experienceLevel: 1));
    for (final i in novice.days.expand((d) => d.items)) {
      expect(exerciseById(i.exerciseId).difficulty <= 2, isTrue,
          reason: '${i.exerciseId} is too hard for experience level 1');
    }

    final base = AcsmScheduler.generate(config(goal: Goal.weightLoss));
    final back = AcsmScheduler.generate(
        config(goal: Goal.weightLoss).copyWith(returning: true));
    expect(back.days.first.items.first.sets,
        base.days.first.items.first.sets - 1);
  });

  test('side activities count toward the weekly aerobic target', () {
    const hike = SideSession(
        activityId: 'hiking', weekday: DateTime.sunday, minutes: 180);
    final plain = AcsmScheduler.generate(config());
    final withSide = AcsmScheduler.generate(
        config().copyWith(sideSessions: const [hike]));

    // a vigorous 3 h hike counts double, so it covers the whole 150 min target
    expect(AcsmScheduler.sideAerobicMinutes(const [hike]), 360);
    final plainCardio = plain.days.fold(0, (a, d) => a + d.cardioMin);
    final sideCardio = withSide.days.fold(0, (a, d) => a + d.cardioMin);
    expect(sideCardio, lessThan(plainCardio));
    expect(sideCardio, 0);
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
