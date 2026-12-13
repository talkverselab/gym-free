// Writes docs/review/EXERCISES.md: every exercise with its pictures and guide text.
// Run: flutter test tool/dump_exercises_test.dart
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/data/exercise_catalog.dart';
import 'package:gym_free/widgets/exercise_illustration.dart';

void main() {
  test('dump', () {
    const raw = 'https://raw.githubusercontent.com/talkverselab/gym-free/main';
    const rel = 'https://github.com/talkverselab/gym-free-releases/releases/download/latest';
    final b = StringBuffer()
      ..writeln('# 짐프리 운동 목록 — 그림과 설명 (${kAllExercises.length}개)')
      ..writeln()
      ..writeln('자동 생성 파일(`flutter test tool/dump_exercises_test.dart`). 설명 원본은 `lib/data/exercise_catalog.dart`, `lib/data/gym_catalog.dart` 의 `guideKo`/`guideEn`.')
      ..writeln();
    for (final e in kAllExercises) {
      final n = ExerciseIllustration.rasterFrames[e.id] ?? 0;
      b
        ..writeln('## ${e.id} — ${e.nameKo} / ${e.nameEn}')
        ..writeln('- 기구: ${e.equipment.name} · 부위: ${e.part.name} · 패턴: ${e.pattern.name} · 난이도: ${e.difficulty}/5 · 세는 방식: ${e.countMode.name}${e.repSpec != null ? ' · 카메라 자동 카운트' : ''}')
        ..writeln('- 자극 부위: ${e.musclesKo.join(', ')} / ${e.musclesEn.join(', ')}')
        ..writeln('- 설명(ko): ${e.guideKo}')
        ..writeln('- 설명(en): ${e.guideEn}');
      if (n == 0) {
        b.writeln('- 그림: 없음');
      } else {
        b.writeln('- 원화: ${[for (var i = 1; i <= n; i++) '$raw/art/plates/${e.id}/frame-$i.jpg'].join(' , ')}');
        b.writeln('- 애니메이션: $rel/anim-${e.id}.webp');
      }
      b.writeln();
    }
    File('docs/review/EXERCISES.md').writeAsStringSync(b.toString());
  });
}
