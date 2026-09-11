import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/data/exercise_catalog.dart';
import 'package:gym_free/logic/acsm_scheduler.dart';
import 'package:gym_free/models/models.dart';
import 'package:gym_free/models/schedule.dart';

void main() {
  reorderTests();
  const cfg = ScheduleConfig(
    mode: TrainingMode.bodyweight,
    split: SplitType.split3,
    goal: Goal.strength,
    minutesPerSession: 45,
    level: 3,
  );

  test('a swap scores the old exercise down and the new one up', () {
    final p = const ExercisePrefs().swapped(from: 'pushup', to: 'diamond_pushup');
    expect(p.of('pushup'), -1);
    expect(p.of('diamond_pushup'), 1);
    expect(p.isRejected('pushup'), isTrue);
    expect(ExercisePrefs.fromJson(p.toJson()).score, p.score);
  });

  test('rejected exercises go to the bottom of the alternatives', () {
    final prefs = const ExercisePrefs().swapped(from: 'pushup', to: 'incline_pushup');
    final alts = AcsmScheduler.alternatives(cfg, BodyPart.chest, prefs: prefs);
    final ids = alts.map((e) => e.id).toList();
    expect(ids.first, 'incline_pushup', reason: 'chosen before -> first');
    expect(ids.last, 'pushup', reason: 'swapped out -> last');
    expect(alts.every((e) => e.part == BodyPart.chest), isTrue);
  });

  test('the current exercise is left out of its own alternatives', () {
    final alts = AcsmScheduler.alternatives(cfg, BodyPart.chest,
        prefs: const ExercisePrefs(), excluding: 'pushup');
    expect(alts.any((e) => e.id == 'pushup'), isFalse);
    expect(alts, isNotEmpty);
  });

  test('a rejected exercise stops being picked when there is a choice', () {
    // reject every chest option but one: the schedule must lead with that one
    final chest = kExercises
        .where((e) => e.equipment == Equipment.none && e.part == BodyPart.chest)
        .map((e) => e.id)
        .toList();
    var prefs = const ExercisePrefs();
    for (final id in chest.where((id) => id != 'incline_pushup')) {
      prefs = prefs.bump(id, -2);
    }
    final s = AcsmScheduler.generate(cfg, prefs: prefs);
    final pushDay = s.days.first;
    final firstChest = pushDay.items
        .map((i) => exerciseById(i.exerciseId))
        .firstWhere((e) => e.part == BodyPart.chest);
    expect(firstChest.id, 'incline_pushup');
  });

  test('withItem replaces one exercise and nothing else', () {
    final s = AcsmScheduler.generate(cfg);
    final before = s.days.first.items;
    final swapped = s.withItem(0, 1, const ScheduleItem(exerciseId: 'chair_dip', sets: 3, reps: 10));
    expect(swapped.days.first.items[1].exerciseId, 'chair_dip');
    expect(swapped.days.first.items[0].exerciseId, before[0].exerciseId);
    expect(swapped.days.first.items.length, before.length);
    expect(swapped.days[1].items, s.days[1].items);
    expect(swapped.nextIndex, s.nextIndex);
  });
}

void reorderTests() {
  test('withItems reorders one session and leaves the rest alone', () {
    final s = AcsmScheduler.generate(const ScheduleConfig(
      mode: TrainingMode.bodyweight,
      split: SplitType.split3,
      goal: Goal.strength,
      minutesPerSession: 45,
      level: 3,
    ));
    final items = [...s.days.first.items];
    final moved = items.removeAt(0);
    items.add(moved);
    final r = s.withItems(0, items);
    expect(r.days.first.items.last.exerciseId, moved.exerciseId);
    expect(r.days.first.items.length, s.days.first.items.length);
    expect(r.days[1].items, s.days[1].items);
  });
}
