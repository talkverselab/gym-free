import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/data/exercise_catalog.dart';
import 'package:gym_free/models/models.dart';

void main() {
  test('splits sentences and easier/harder', () {
    final p = GuideParts.parse('하나입니다. 둘입니다. 쉽게: 의자를 씁니다. 어렵게: 2초 멈춥니다.');
    expect(p.steps, ['하나입니다.', '둘입니다.']);
    expect(p.easier, '의자를 씁니다.');
    expect(p.harder, '2초 멈춥니다.');
  });

  test('every exercise has steps plus easier and harder in both languages', () {
    for (final e in kAllExercises) {
      for (final ko in [true, false]) {
        final p = e.guideParts(ko);
        expect(p.steps.length, greaterThanOrEqualTo(3), reason: e.id);
        expect(p.easier, isNotNull, reason: '${e.id} $ko');
        expect(p.harder, isNotNull, reason: '${e.id} $ko');
      }
    }
  });
}
