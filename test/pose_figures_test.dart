import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:gym_free/data/exercise_catalog.dart';
import 'package:gym_free/data/pose_figures.dart';
import 'package:gym_free/widgets/exercise_figure_view.dart';

void main() {
  test('every figure refers to a real exercise and stays inside the box', () {
    for (final entry in kFigures.entries) {
      expect(exerciseByIdOrNull(entry.key), isNotNull,
          reason: '${entry.key} is not in the catalog');
      expect(entry.value.poses, isNotEmpty, reason: entry.key);

      for (final pose in entry.value.poses) {
        for (final p in pose.toLandmarks()) {
          if (p == null) continue;
          expect(p.dx >= -0.05 && p.dx <= 1.05, isTrue,
              reason: '${entry.key} x=${p.dx} off canvas');
          expect(p.dy >= -0.05 && p.dy <= 1.05, isTrue,
              reason: '${entry.key} y=${p.dy} off canvas');
        }
      }
    }
  });

  test('poses carry the joints the skeleton painter draws', () {
    const needed = [
      PoseLandmarkType.nose,
      PoseLandmarkType.leftShoulder,
      PoseLandmarkType.rightShoulder,
      PoseLandmarkType.leftElbow,
      PoseLandmarkType.leftWrist,
      PoseLandmarkType.leftHip,
      PoseLandmarkType.leftKnee,
      PoseLandmarkType.leftAnkle,
    ];
    final points = kFigures['squat']!.poses.first.toLandmarks();
    for (final t in needed) {
      expect(points[t.index], isNotNull, reason: t.name);
    }
  });

  test('lerp lands exactly on the endpoints', () {
    final poses = kFigures['squat']!.poses;
    final a = FigurePose.lerp(poses.first, poses.last, 0);
    final b = FigurePose.lerp(poses.first, poses.last, 1);
    expect(a.hip, poses.first.hip);
    expect(b.hip, poses.last.hip);
  });

  testWidgets('an animated figure keeps redrawing', (t) async {
    await t.pumpWidget(MaterialApp(
      home: Scaffold(
        body: ExerciseFigureView(figure: kFigures['squat']!),
      ),
    ));
    await t.pump(const Duration(milliseconds: 200));
    // a repeating controller means a frame is always queued
    expect(t.binding.hasScheduledFrame, isTrue);
    await t.pump(const Duration(milliseconds: 400));
    expect(t.binding.hasScheduledFrame, isTrue);
  });

  testWidgets('a single-pose figure does not animate', (t) async {
    await t.pumpWidget(MaterialApp(
      home: Scaffold(body: ExerciseFigureView(figure: kFigures['plank']!)),
    ));
    // no repeating controller, so the tree settles
    await t.pumpAndSettle();
    expect(find.byType(ExerciseFigureView), findsOneWidget);
  });
}
