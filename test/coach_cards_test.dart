import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/data/exercise_catalog.dart';
import 'package:gym_free/models/coach_card.dart';

void main() {
  test('every exercise has a coach card with four check items and sources', () {
    CoachCards.parse(
      File('assets/coach/cards.json').readAsStringSync(),
      File('assets/coach/sources.json').readAsStringSync(),
    );
    for (final e in kAllExercises) {
      final c = CoachCards.of(e.id);
      expect(c, isNotNull, reason: e.id);
      expect(c!.primary, isNotEmpty, reason: e.id);
      expect(c.summary.ko, isNotEmpty, reason: e.id);
      for (final k in CheckKey.values) {
        expect(c.check[k]?.ko, isNotEmpty, reason: '${e.id} $k');
        expect(c.check[k]?.en, isNotEmpty, reason: '${e.id} $k');
      }
      expect(c.sources, isNotEmpty, reason: e.id);
      for (final s in c.sources) {
        expect(CoachCards.source(s), isNotNull, reason: '${e.id} $s');
      }
      // depth and lockout need a tracked joint
      if (e.repSpec == null) {
        expect(c.faults.keys, isNot(contains(FormCheck.depth)), reason: e.id);
        expect(c.faults.keys, isNot(contains(FormCheck.lockout)), reason: e.id);
      }
    }
    expect(CoachCards.count, kAllExercises.length);
  });
}
