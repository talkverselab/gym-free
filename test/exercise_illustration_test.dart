import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/data/exercise_catalog.dart';
import 'package:gym_free/services/anim_pack.dart';
import 'package:gym_free/widgets/exercise_illustration.dart';

void main() {
  test('every plate declared in the widget exists in art/ with a bundled thumb', () {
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

  test('nothing but thumbnails is bundled under assets/exercises', () {
    final stray = Directory('assets/exercises')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => !f.uri.pathSegments.last.startsWith('thumb-'));
    expect(stray.map((f) => f.path), isEmpty);
  });

  test('every plate exercise has a baked animation built from its frames',
      () {
    for (final e in ExerciseIllustration.rasterFrames.entries) {
      final anim = File(ExerciseIllustration.animPath(e.key));
      expect(anim.existsSync(), isTrue, reason: 'missing ${anim.path} — run '
          'python tools/art/interpolate.py');
      // an animated WebP, not a stray still
      final head = anim.readAsBytesSync().sublist(0, 16);
      expect(String.fromCharCodes(head.sublist(0, 4)), 'RIFF');
      expect(String.fromCharCodes(head.sublist(8, 12)), 'WEBP');
      expect(String.fromCharCodes(head.sublist(12, 16)), 'VP8X',
          reason: '${e.key} anim.webp is not an animated (extended) WebP');
      // it must be newer than the key frames it was morphed from. A fresh git
      // checkout writes every file within a second or two in no fixed order,
      // so allow that much slack (CI failed at random without it).
      final baked = anim.lastModifiedSync().add(const Duration(seconds: 30));
      for (var frame = 1; frame <= e.value; frame++) {
        final src = File(ExerciseIllustration.framePath(e.key, frame));
        expect(src.lastModifiedSync().isAfter(baked), isFalse,
            reason: '${e.key} frame-$frame.jpg is newer than anim.webp — '
                'run python tools/art/interpolate.py');
      }
    }
  });

  test('every loop decodes to the last frame with the engine codec', () async {
    // Pillow's minimize_size=True used to emit sub-frames Skia cannot decode,
    // so the animation stopped part-way on the phone. Decode every frame.
    for (final e in ExerciseIllustration.rasterFrames.entries) {
      final bytes = File(ExerciseIllustration.animPath(e.key)).readAsBytesSync();
      final codec = await ui.instantiateImageCodec(bytes);
      expect(codec.repetitionCount, -1, reason: '${e.key} must loop forever');
      for (var i = 0; i < codec.frameCount; i++) {
        final frame = await codec.getNextFrame();
        frame.image.dispose();
      }
    }
  });

  test('the interpolation tool reads the same frame counts as the widget', () {
    final tool = File('tools/art/interpolate.py');
    expect(tool.existsSync(), isTrue);
    expect(tool.readAsStringSync(), contains('rasterFrames'));
  });

  test('no third-party artwork is left in the assets', () {
    final svgs = Directory('assets/exercises')
        .listSync(recursive: true)
        .where((f) => f.path.endsWith('.svg'));
    expect(svgs, isEmpty);
  });

  testWidgets('before the loop is downloaded the big picture is the still',
      (t) async {
    await t.pumpWidget(const MaterialApp(
      home: Scaffold(body: ExerciseIllustration(exerciseId: 'squat')),
    ));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(Image), findsOneWidget);
    final img = t.widget<Image>(find.byType(Image));
    expect((img.image as AssetImage).assetName,
        'assets/exercises/squat/thumb-3.jpg');
    // the cache was never initialised in a test, so nothing is fetched
    expect(AnimPack.instance.ready, isFalse);
    expect(AnimPack.instance.local('squat'), isNull);
    expect(AnimPack.instance.isFetching('squat'), isFalse);
  });

  test('loops are fetched from the public releases repo by exercise id', () {
    expect(AnimPack.fileUrl('squat').toString(),
        'https://github.com/talkverselab/gym-free-releases/releases/download/latest/anim-squat.webp');
  });

  testWidgets('small heights use one static thumbnail', (t) async {
    await t.pumpWidget(const MaterialApp(
      home: Scaffold(
          body: ExerciseIllustration(exerciseId: 'pullup', height: 52)),
    ));
    await t.pump(const Duration(milliseconds: 100));
    expect(find.byType(Image), findsOneWidget);
    final img = t.widget<Image>(find.byType(Image));
    expect((img.image as AssetImage).assetName, contains('thumb-'));
    // no ticker: a list row must not animate
    expect(t.binding.hasScheduledFrame, isFalse);
  });

  test('the list thumbnail is the middle key frame', () {
    expect(ExerciseIllustration.thumbFrame('squat'), 3); // 5 frames
    expect(ExerciseIllustration.thumbFrame('pullup'), 2); // 3 frames
    expect(ExerciseIllustration.thumbFrame('diamond_pushup'), 1); // 2 frames
  });

  testWidgets('an exercise without plates shows a placeholder', (t) async {
    await t.pumpWidget(const MaterialApp(
      home: Scaffold(body: ExerciseIllustration(exerciseId: 'no_such_exercise')),
    ));
    await t.pump();
    expect(find.byType(Image), findsNothing);
    expect(find.byIcon(Icons.accessibility_new), findsOneWidget);
    expect(t.binding.hasScheduledFrame, isFalse);
  });
}
