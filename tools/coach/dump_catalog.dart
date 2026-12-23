// Writes the exercise catalog to build/coach/catalog.json for the coach tools.
// Run: flutter test tools/coach/dump_catalog.dart
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/data/exercise_catalog.dart';
import 'package:gym_free/widgets/exercise_illustration.dart';

void main() {
  test('dump catalog', () {
    final out = [
      for (final e in kAllExercises)
        {
          'id': e.id,
          'ko': e.nameKo,
          'en': e.nameEn,
          'equipment': e.equipment.name,
          'mode': e.countMode.name,
          'pattern': e.pattern.name,
          'part': e.part.name,
          'musclesKo': e.musclesKo,
          'musclesEn': e.musclesEn,
          'guideKo': e.guideKo,
          'guideEn': e.guideEn,
          'difficulty': e.difficulty,
          'joint': e.repSpec?.joint.name,
          'down': e.repSpec?.downAngle,
          'up': e.repSpec?.upAngle,
          'frames': ExerciseIllustration.rasterFrames[e.id] ?? 0,
        },
    ];
    File('build/coach/catalog.json')
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(out));
  });
}
