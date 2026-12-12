import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/models/models.dart';
import 'package:gym_free/widgets/gf_icon.dart';

void main() {
  test('every equipment has an icon', () {
    for (final e in Equipment.values) {
      expect(gearIcon(e), isA<GfIcon>());
    }
  });

  test('difficulty 1-5 maps onto three bars', () {
    expect(
      [for (var d = 1; d <= 5; d++) GfDifficulty.bars(d)],
      [1, 1, 2, 3, 3],
    );
  });

  testWidgets('every icon paints at its size', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Wrap(
          children: [
            for (final i in GfIcon.values) GfIconView(i, size: 24),
            const GfDifficulty(difficulty: 3, color: Colors.white),
          ],
        ),
      ),
    );
    expect(t.takeException(), isNull);
    expect(find.byType(GfIconView), findsNWidgets(GfIcon.values.length));
    expect(t.getSize(find.byType(GfIconView).first), const Size(24, 24));
  });
}
