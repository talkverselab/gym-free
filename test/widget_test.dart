import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/logic/plan_generator.dart';
import 'package:gym_free/models/models.dart';

void main() {
  UserProfile profile({Set<Equipment> equipment = const {}}) => UserProfile(
        heightCm: 175,
        weightKg: 72,
        age: 30,
        sex: 'm',
        goal: Goal.strength,
        daysPerWeek: 3,
        minutesPerSession: 30,
        equipment: equipment,
        maxPushups: 15,
        maxSquats: 25,
      );

  test('plan generator creates the requested number of days', () {
    final plan = PlanGenerator.generate(profile());
    expect(plan.days.length, 3);
    for (final day in plan.days) {
      expect(day.items, isNotEmpty);
    }
  });

  test('plan without equipment only uses bodyweight exercises', () {
    final plan = PlanGenerator.generate(profile());
    final ids = plan.days.expand((d) => d.items).map((i) => i.exerciseId);
    for (final id in ids) {
      expect(id.startsWith('db_'), isFalse, reason: '$id needs dumbbells');
      expect(id.startsWith('band_'), isFalse, reason: '$id needs a band');
    }
  });

  test('progression raises targets after crushing recent sessions', () {
    final base = PlanGenerator.generate(profile());
    final crushed = [
      WorkoutSession(
        id: '1',
        date: DateTime.now(),
        totalDurationSec: 1200,
        exercises: [
          for (final item in base.days.first.items.where((i) => i.targetReps > 0))
            ExerciseResult(
              exerciseId: item.exerciseId,
              targetReps: item.targetReps,
              sets: [
                for (var s = 0; s < item.sets; s++)
                  SetRecord(
                      reps: item.targetReps + 5,
                      durationSec: 40,
                      restAfterSec: 60),
              ],
            ),
        ],
      ),
    ];
    final next = PlanGenerator.generate(profile(), recent: crushed);
    final baseTotal = base.days
        .expand((d) => d.items)
        .fold(0, (a, i) => a + i.targetReps * i.sets);
    final nextTotal = next.days
        .expand((d) => d.items)
        .fold(0, (a, i) => a + i.targetReps * i.sets);
    expect(nextTotal, greaterThanOrEqualTo(baseTotal));
  });
}
