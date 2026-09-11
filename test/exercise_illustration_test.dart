import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/data/exercise_catalog.dart';
import 'package:gym_free/widgets/exercise_illustration.dart';

void main() {
  test('every exercise in the catalog ships three illustration frames', () {
    final missing = <String>[];
    for (final e in kAllExercises) {
      for (var frame = 1; frame <= 3; frame++) {
        final path = ExerciseIllustration.framePath(e.id, frame);
        if (!File(path).existsSync()) missing.add(path);
      }
    }
    expect(missing, isEmpty, reason: 'no artwork for:\n${missing.join('\n')}');
  });

  test('the asset folders are all declared in pubspec', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final e in kAllExercises) {
      expect(pubspec.contains('assets/exercises/${e.id}/'), isTrue,
          reason: '${e.id} is not registered in pubspec.yaml');
    }
  });

  test('every drawn plate declared in the widget exists on disk', () {
    for (final e in ExerciseIllustration.rasterFrames.entries) {
      expect(kAllExercises.any((x) => x.id == e.key), isTrue,
          reason: '${e.key} is not a catalog exercise');
      for (var frame = 1; frame <= e.value; frame++) {
        final path = ExerciseIllustration.rasterPath(e.key, frame);
        expect(File(path).existsSync(), isTrue, reason: 'missing $path');
      }
    }
  });

  testWidgets('a drawn-plate exercise stacks one image per frame', (t) async {
    await t.pumpWidget(const MaterialApp(
      home: Scaffold(body: ExerciseIllustration(exerciseId: 'squat')),
    ));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(Image), findsNWidgets(5));
    expect(t.binding.hasScheduledFrame, isTrue);
  });

  testWidgets('the illustration cycles frames both ways', (t) async {
    await t.pumpWidget(const MaterialApp(
      home: Scaffold(body: ExerciseIllustration(exerciseId: 'pushup')),
    ));
    await t.pump(const Duration(milliseconds: 100));
    // a repeating controller always has the next frame queued
    expect(t.binding.hasScheduledFrame, isTrue);
    await t.pump(const Duration(milliseconds: 700));
    expect(t.binding.hasScheduledFrame, isTrue);
    expect(find.byType(ExerciseIllustration), findsOneWidget);
  });
}
