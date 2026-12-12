import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:gym_free/core/strings.dart';
import 'package:gym_free/core/theme.dart';
import 'package:gym_free/data/storage.dart';
import 'package:gym_free/logic/acsm_scheduler.dart';
import 'package:gym_free/models/models.dart';
import 'package:gym_free/models/schedule.dart';
import 'package:gym_free/screens/workout_log_screen.dart';
import 'package:gym_free/screens/schedule_screen.dart';
import 'package:gym_free/screens/schedule_setup_screen.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Stands in for the path_provider plugin, which has no host side in tests.
class _FakePathProvider extends PathProviderPlatform {
  _FakePathProvider(this.root);
  final String root;

  @override
  Future<String?> getApplicationDocumentsPath() async => root;

  @override
  Future<String?> getTemporaryPath() async => root;

  @override
  Future<String?> getApplicationSupportPath() async => root;
}

/// Smoke tests: the schedule screens must build and survive interaction with
/// the local-storage plugins stubbed out.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;

  setUpAll(() async {
    await initializeDateFormatting('ko');
    await initializeDateFormatting('en');
  });

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('gymfree_test');
    SharedPreferences.setMockInitialValues({});
    PathProviderPlatform.instance = _FakePathProvider(tmp.path);
  });

  tearDown(() async {
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  Widget app(Widget home) => MaterialApp(theme: gfTheme(), home: home);

  /// Real file I/O does not complete inside the fake-async test zone, so let
  /// the storage futures run for real before pumping the next frame.
  /// These screens read real files on startup. File futures only complete
  /// outside the fake-async test zone, so build them inside runAsync and pump
  /// explicit frames afterwards (pumpAndSettle would spin forever on the
  /// indeterminate progress indicator).
  Future<void> pumpWithIO(WidgetTester t, Widget home) async {
    await t.runAsync(() async {
      await t.pumpWidget(app(home));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await t.pump();
  }

  testWidgets('schedule tab shows the empty state before setup', (t) async {
    await pumpWithIO(t, const ScheduleScreen());

    expect(find.text(S.t('noScheduleTitle')), findsOneWidget);
    expect(find.widgetWithText(FilledButton, S.t('planMake')),
        findsOneWidget);
    // an empty plan is one line and one button, no explainer cards
    expect(find.text(S.t('acsmTipTitle')), findsNothing);
  });

  testWidgets('plan settings is one screen with every answer on it',
      (t) async {
    await t.pumpWidget(app(const ScheduleSetupScreen()));
    await t.pumpAndSettle();

    expect(find.text(S.t('setupTitle')), findsOneWidget);
    expect(find.text(S.t('next')), findsNothing); // no wizard steps
    await t.tap(find.text(S.t('whereGym')));
    await t.pump();
    // machines show as a count with a change button, not a long list
    expect(find.text(S.t('setupMachines')), findsOneWidget);
    expect(find.text(S.t('setupChange')), findsOneWidget);
    // a beginner gets the three-way split suggested, with its reason
    expect(find.text(S.t('splitWhy3')), findsOneWidget);
    final four = find.text(S.t('setupSplitPick').replaceFirst('{n}', '4'));
    await t.scrollUntilVisible(four, 120,
        scrollable: find.byType(Scrollable).first);
    await t.pumpAndSettle();
    await t.tap(four);
    await t.pump();
    expect(find.text(S.t('setupSplitFreq').replaceFirst('{n}', '3')),
        findsOneWidget);

    await t.scrollUntilVisible(find.text('등산'), 120,
        scrollable: find.byType(Scrollable).first);
    await t.tap(find.text('등산'));
    await t.pumpAndSettle();
    expect(find.text(S.t('sideWhichDay')), findsOneWidget);
    expect(find.widgetWithText(FilledButton, S.t('setupSave')),
        findsOneWidget);
  });

  testWidgets('a gym with no machines cannot be saved', (t) async {
    await t.pumpWidget(app(const ScheduleSetupScreen()));
    await t.pumpAndSettle();

    await t.tap(find.text(S.t('whereGym')));
    await t.pump();
    await t.tap(find.text(S.t('setupChange')));
    await t.pumpAndSettle();
    await t.tap(find.text(S.t('machinesCommonOff')));
    await t.pumpAndSettle();
    expect(find.text(S.t('machinesPicked').replaceFirst('{n}', '0')),
        findsWidgets);
    await t.tap(find.text(S.t('close')));
    await t.pumpAndSettle();
    await t.tap(find.text(S.t('setupSave')));
    await t.pumpAndSettle();

    expect(find.text(S.t('noMachineSelected')), findsOneWidget);
    expect(find.text(S.t('setupTitle')), findsOneWidget); // still here
  });

  testWidgets('logging a set lifts the day adherence', (t) async {
    final schedule = AcsmScheduler.generate(const ScheduleConfig(
      mode: TrainingMode.bodyweight,
      split: SplitType.split3,
      goal: Goal.strength,
      minutesPerSession: 45,
      level: 2,
    ));
    final day = schedule.days.first;

    await pumpWithIO(t, WorkoutLogScreen.day(day: day, date: DateTime.now()));

    expect(find.text(S.t('logScreenTitle')), findsOneWidget);
    expect(find.text(S.t('logColSet')), findsWidgets);
    // nothing typed yet: every cell is empty (hand log)
    final cells = find.byType(TextField);
    expect((t.widget<TextField>(cells.first)).controller!.text, isEmpty);

    await t.enterText(cells.first, '9');
    await t.pump();

    PerformanceLog? saved;
    await t.runAsync(() async {
      await t.tap(find.text(S.t('save')));
      await Future<void>.delayed(const Duration(milliseconds: 200));
      saved = await Storage.loadLog(DateTime.now());
    });
    expect(saved, isNotNull);
    expect(saved!.completedSets, 1);
    expect(saved!.items.first.sets.first.reps, 9);
  });

  testWidgets('"as planned" fills an exercise, a swipe clears one set',
      (t) async {
    final schedule = AcsmScheduler.generate(const ScheduleConfig(
      mode: TrainingMode.bodyweight,
      split: SplitType.split3,
      goal: Goal.strength,
      minutesPerSession: 45,
      level: 2,
    ));
    final day = schedule.days.first;
    final planned = day.items.first;
    await pumpWithIO(t, WorkoutLogScreen.day(day: day, date: DateTime.now()));

    await t.tap(find.text(S.t('logAsPlanned')).first);
    await t.pump();
    final first = find.byType(TextField).first;
    final want = planned.timeSec > 0 ? planned.timeSec : planned.reps;
    expect(t.widget<TextField>(first).controller!.text, '$want');

    // drag from the set number, not the text field
    final row = find.byType(Dismissible).first;
    await t.dragFrom(t.getTopLeft(row) + const Offset(16, 18),
        const Offset(-500, 0));
    await t.pumpAndSettle();
    expect(t.widget<TextField>(find.byType(TextField).first).controller!.text,
        isEmpty);
    expect(find.text(S.t('logUndo')), findsOneWidget);

    PerformanceLog? saved;
    await t.runAsync(() async {
      await t.tap(find.text(S.t('save')));
      await Future<void>.delayed(const Duration(milliseconds: 200));
      saved = await Storage.loadLog(DateTime.now());
    });
    expect(saved!.completedSets, planned.sets - 1);
  });
}
