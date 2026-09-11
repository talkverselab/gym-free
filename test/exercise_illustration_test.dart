import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/data/exercise_catalog.dart';
import 'package:gym_free/widgets/exercise_illustration.dart';

void main() {
  test('every plate declared in the widget exists on disk, with a thumb', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final e in ExerciseIllustration.rasterFrames.entries) {
      expect(kAllExercises.any((x) => x.id == e.key), isTrue,
          reason: '${e.key} is not a catalog exercise');
      expect(pubspec.contains('assets/exercises/${e.key}/'), isTrue,
          reason: '${e.key} is not registered in pubspec.yaml');
      for (var frame = 1; frame <= e.value; frame++) {
        for (final thumb in [false, true]) {
          final path =
              ExerciseIllustration.framePath(e.key, frame, thumb: thumb);
          expect(File(path).existsSync(), isTrue, reason: 'missing $path');
        }
      }
    }
  });

  test('no third-party artwork is left in the assets', () {
    final svgs = Directory('assets/exercises')
        .listSync(recursive: true)
        .where((f) => f.path.endsWith('.svg'));
    expect(svgs, isEmpty);
  });

  testWidgets('a plate exercise stacks one image per frame and animates',
      (t) async {
    await t.pumpWidget(const MaterialApp(
      home: Scaffold(body: ExerciseIllustration(exerciseId: 'squat')),
    ));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(Image), findsNWidgets(5));
    // a repeating controller always has the next frame queued
    expect(t.binding.hasScheduledFrame, isTrue);
  });

  testWidgets('small heights use the thumbnails', (t) async {
    await t.pumpWidget(const MaterialApp(
      home: Scaffold(
          body: ExerciseIllustration(exerciseId: 'pullup', height: 52)),
    ));
    await t.pump(const Duration(milliseconds: 100));
    final img = t.widget<Image>(find.byType(Image).first);
    expect((img.image as AssetImage).assetName, contains('thumb-'));
  });

  testWidgets('an exercise without plates shows a placeholder', (t) async {
    await t.pumpWidget(const MaterialApp(
      home: Scaffold(body: ExerciseIllustration(exerciseId: 'underhand_row')),
    ));
    await t.pump();
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.accessibility_new), findsOneWidget);
    expect(t.binding.hasScheduledFrame, isFalse);
  });
}
