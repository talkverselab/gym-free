import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/core/strings.dart';
import 'package:gym_free/core/theme.dart';
import 'package:gym_free/data/exercise_catalog.dart';
import 'package:gym_free/screens/exercise_detail_screen.dart';

void main() {
  testWidgets('detail screen shows the guide and pops back on the back button',
      (t) async {
    final e = exerciseById('towel_row');
    await t.pumpWidget(MaterialApp(
      theme: gfTheme(),
      home: Builder(
        builder: (ctx) => Scaffold(
          body: Center(
            child: TextButton(
              onPressed: () => ExerciseDetailScreen.open(ctx, e.id),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    ));

    await t.tap(find.text('open'));
    await t.pump();
    await t.pump(const Duration(milliseconds: 400));

    expect(find.text(e.name(true)), findsOneWidget);
    expect(find.text(S.t('howTo')), findsOneWidget);
    expect(find.text(S.t('muscles')), findsOneWidget);
    for (final m in e.muscles(true)) {
      expect(find.text(m), findsOneWidget);
    }

    // system back returns to where we came from (the illustration animates
    // forever, so pump explicit frames rather than pumpAndSettle)
    await t.tap(find.byType(BackButton));
    for (var i = 0; i < 10; i++) {
      await t.pump(const Duration(milliseconds: 100));
    }
    expect(find.text('open'), findsOneWidget);
    expect(find.text(e.name(true)), findsNothing);
  });

  testWidgets('an unknown id does not crash', (t) async {
    await t.pumpWidget(const MaterialApp(
        home: ExerciseDetailScreen(exerciseId: 'nope')));
    await t.pump();
    expect(find.text('nope'), findsOneWidget);
  });
}
