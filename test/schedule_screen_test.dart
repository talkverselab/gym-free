import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/core/strings.dart';
import 'package:gym_free/core/theme.dart';
import 'package:gym_free/data/storage.dart';
import 'package:gym_free/logic/acsm_scheduler.dart';
import 'package:gym_free/models/models.dart';
import 'package:gym_free/models/schedule.dart';
import 'package:gym_free/screens/schedule_log_screen.dart';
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
    expect(find.widgetWithText(FilledButton, S.t('makeSchedule')),
        findsOneWidget);
    expect(find.text(S.t('acsmTipTitle')), findsOneWidget);
  });

  testWidgets('setup wizard walks mode -> machines -> split -> options',
      (t) async {
    await t.pumpWidget(app(const ScheduleSetupScreen()));
    await t.pumpAndSettle();

    expect(find.text(S.t('modeTitle')), findsOneWidget);
    await t.tap(find.text(S.t('modeMachine')));
    await t.pump();
    await t.tap(find.text(S.t('next')));
    await t.pumpAndSettle();

    // machines are pre-selected, so the step is immediately valid
    expect(find.text(S.t('machineCommon')), findsOneWidget);
    await t.tap(find.text(S.t('next')));
    await t.pumpAndSettle();

    expect(find.text(S.t('split4')), findsOneWidget);
    await t.tap(find.text(S.t('split4')));
    await t.pump();
    await t.tap(find.text(S.t('next')));
    await t.pumpAndSettle();

    // side activities are optional: pick hiking, pin it, move on
    expect(find.text(S.t('sideTitle')), findsOneWidget);
    await t.tap(find.text('등산'));
    await t.pumpAndSettle();
    expect(find.text(S.t('sideWhichDay')), findsOneWidget);
    await t.tap(find.text(S.t('next')));
    await t.pumpAndSettle();

    expect(find.text(S.t('optionTitle')), findsOneWidget);
    expect(find.widgetWithText(FilledButton, S.t('makeSchedule')),
        findsOneWidget);
  });

  testWidgets('gym step blocks when every machine is deselected', (t) async {
    await t.pumpWidget(app(const ScheduleSetupScreen()));
    await t.pumpAndSettle();

    await t.tap(find.text(S.t('modeMachine')));
    await t.pump();
    await t.tap(find.text(S.t('next')));
    await t.pumpAndSettle();

    await t.tap(find.text(S.t('clearAll')));
    await t.pumpAndSettle();
    await t.tap(find.text(S.t('next')));
    await t.pumpAndSettle();

    expect(find.text(S.t('noMachineSelected')), findsOneWidget);
    // still on the machine step
    expect(find.text(S.t('machineCommon')), findsOneWidget);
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

    await pumpWithIO(t, ScheduleLogScreen(day: day, date: DateTime.now()));

    expect(find.text(S.t('logTitle')), findsOneWidget);
    expect(find.text('0%'), findsOneWidget);

    await t.tap(find.byType(Checkbox).first);
    await t.pump();
    expect(find.text('0%'), findsNothing);

    PerformanceLog? saved;
    await t.runAsync(() async {
      await t.tap(find.text(S.t('saveLog')));
      await Future<void>.delayed(const Duration(milliseconds: 200));
      saved = await Storage.loadLog(DateTime.now());
    });
    expect(saved, isNotNull);
    expect(saved!.completedSets, 1);
  });
}
