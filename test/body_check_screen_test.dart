import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/core/strings.dart';
import 'package:gym_free/core/theme.dart';
import 'package:gym_free/logic/body_map.dart';
import 'package:gym_free/models/body_profile.dart';
import 'package:gym_free/screens/body_check_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<void> open(WidgetTester t, {required Size size}) async {
    t.view.physicalSize = size;
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MaterialApp(theme: gfTheme(), home: const BodyCheckScreen()),
    );
    await t.pump(const Duration(milliseconds: 300));
  }

  for (final lang in ['ko', 'en']) {
    testWidgets('guide page fits a small phone ($lang)', (t) async {
      SharedPreferences.setMockInitialValues({});
      S.lang.value = lang;
      await open(t, size: const Size(360, 640));
      expect(find.text(S.t('bodyTitle')), findsOneWidget);
      expect(find.textContaining(S.t('bodyStepfront')), findsWidgets);
      // the guide figure keeps moving through the three poses
      await t.pump(const Duration(seconds: 4));
      await t.scrollUntilVisible(find.text(S.t('bodyStart')), 300);
      expect(find.text(S.t('bodyMale')), findsOneWidget);
      expect(find.text(S.t('bodyFemale')), findsOneWidget);
      expect(t.takeException(), isNull);
      await t.pumpWidget(const SizedBox());
    });
  }

  testWidgets('an earlier check is shown with its lengths', (t) async {
    final b = BodyProfile(
      sex: 'f',
      capturedAt: DateTime(2026, 12, 24),
      seg: kDefaultSegs['f']!,
      edited: 3,
    );
    SharedPreferences.setMockInitialValues({});
    await b.save();
    S.lang.value = 'ko';
    await open(t, size: const Size(390, 844));
    await t.pump(const Duration(milliseconds: 300));
    await t.scrollUntilVisible(find.text(S.t('bodyLast')), 300);
    expect(find.textContaining('${BodyMap.total}'), findsOneWidget);
    expect(find.textContaining(S.t('bodySegthigh')), findsOneWidget);
    await t.pumpWidget(const SizedBox());
  });
}
