import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/core/strings.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:gym_free/core/theme.dart';
import 'package:gym_free/data/storage.dart';
import 'package:gym_free/logic/acsm_scheduler.dart';
import 'package:gym_free/logic/rotation.dart';
import 'package:gym_free/logic/schedule_bridge.dart';
import 'package:gym_free/models/models.dart';
import 'package:gym_free/models/schedule.dart';
import 'package:gym_free/screens/briefing_screen.dart';
import 'package:gym_free/screens/records_tab.dart';
import 'package:gym_free/widgets/week_strip.dart';
import 'package:gym_free/screens/onboarding_screen.dart';
import 'package:gym_free/screens/shell.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

/// The rebuilt frame (오늘 · 운동 · 나) on a phone-sized surface. Besides the
/// assertions, a layout overflow anywhere fails the test. Run with
/// `--update-goldens` to write pictures of each screen to test/goldens/
/// (not compared in CI: they depend on the host's fonts).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory tmp;

  Future<void> loadFont(String family, List<String> paths) async {
    final loader = FontLoader(family);
    var any = false;
    for (final p in paths) {
      final f = File(p);
      if (!f.existsSync()) continue;
      final bytes = f.readAsBytesSync();
      loader.addFont(Future.value(ByteData.view(bytes.buffer)));
      any = true;
    }
    if (any) await loader.load();
  }

  setUpAll(() async {
    await initializeDateFormatting('ko');
    await initializeDateFormatting('en');
    final flutter = Platform.environment['FLUTTER_ROOT'] ?? '';
    await loadFont('MaterialIcons', [
      '$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    ]);
    // The app's own face (pubspec fonts are not loaded by the test engine).
    const pretendard = [
      'assets/fonts/pretendard/Pretendard-Regular.otf',
      'assets/fonts/pretendard/Pretendard-Medium.otf',
      'assets/fonts/pretendard/Pretendard-SemiBold.otf',
      'assets/fonts/pretendard/Pretendard-Bold.otf',
      'assets/fonts/pretendard/Pretendard-ExtraBold.otf',
    ];
    await loadFont('Pretendard', pretendard);
    // paragraphs that name no family (see realFonts) fall back to the same
    await loadFont('Roboto', pretendard);
  });

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('gymfree_ux');
    SharedPreferences.setMockInitialValues({});
    PathProviderPlatform.instance = _FakePathProvider(tmp.path);
    S.lang.value = 'ko';
  });

  tearDown(() async {
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  TrainingSchedule schedule() => AcsmScheduler.generate(
    const ScheduleConfig(
      mode: TrainingMode.bodyweight,
      split: SplitType.split3,
      goal: Goal.strength,
      minutesPerSession: 45,
      level: 3,
    ),
  );

  UserProfile profile() => UserProfile(
    heightCm: 172,
    weightKg: 68,
    age: 34,
    sex: 'm',
    goal: Goal.strength,
    daysPerWeek: 4,
    minutesPerSession: 45,
    equipment: {Equipment.none},
    maxPushups: 20,
    maxSquats: 30,
  );

  PerformanceLog doneLog(TrainingSchedule s, int slot, DateTime date) {
    final log = PerformanceLog.forDay(s.days[slot], date);
    for (final item in log.items) {
      for (final set in item.sets) {
        set.done = true;
        set.reps = item.plannedReps;
      }
    }
    return log;
  }

  Future<void> pumpPhone(WidgetTester t, Widget home) async {
    t.view.physicalSize = const Size(390 * 3, 844 * 3);
    t.view.devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.runAsync(() async {
      await t.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: gfTheme(),
          home: home,
        ),
      );
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
  }

  Future<void> shot(WidgetTester t, String name) async {
    if (!autoUpdateGoldenFiles) return;
    // decode the bundled thumbnails before the picture is taken
    await t.runAsync(() async {
      for (final e in find.byType(Image).evaluate()) {
        await precacheImage((e.widget as Image).image, e);
      }
    });
    await t.pump();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/$name.png'),
    );
  }

  Future<void> seed(WidgetTester t, {int pastDays = 0}) async {
    await t.runAsync(() async {
      await Storage.saveProfile(profile(), sync: false);
      var s = schedule();
      final today = dateOnly(DateTime.now());
      for (var i = pastDays; i >= 1; i--) {
        if (i == 3) continue; // one gap, so the strip shows an empty day
        final log = doneLog(
          s,
          s.wrap(Rotation.todaySlot(s, null)),
          today.subtract(Duration(days: i)),
        );
        await Storage.saveLog(log, sync: false);
        s = Rotation.applyLog(s, log);
      }
      await Storage.saveSchedule(s, sync: false);
    });
  }

  testWidgets('no plan yet: today offers to build one', (t) async {
    await pumpPhone(t, const MainShell());
    expect(find.text(S.t('tdHeadNone')), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, S.t('planMake')),
      findsOneWidget,
    );
    expect(find.text(S.t('startWorkout')), findsNothing);
    await shot(t, 'today_none');
  });

  testWidgets('training day: headline, move cards and the one button', (
    t,
  ) async {
    await seed(t, pastDays: 5);
    await pumpPhone(t, const MainShell());
    final s = (await t.runAsync(Storage.loadSchedule))!;
    final first = s.days[s.wrap(s.nextIndex)].items.first;
    expect(find.text(S.t('startWorkout')), findsOneWidget);
    expect(
      find.textContaining(S.t(s.days[s.wrap(s.nextIndex)].titleKey)),
      findsWidgets,
    );
    expect(find.text(itemTargetOf(first)), findsWidgets);
    await shot(t, 'today_train');
  });

  testWidgets('four tabs switch between today, plan, moves and records',
      (t) async {
    await seed(t, pastDays: 5);
    await pumpPhone(t, const MainShell());
    await t.tap(find.text(S.t('tabMoves')).last);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.byType(TextField), findsOneWidget);
    await shot(t, 'moves');

    await t.enterText(find.byType(TextField), 'zzzz-no-such-move');
    await t.pump();
    expect(find.text(S.t('mvNone')), findsOneWidget);

    await t.runAsync(() async {
      await t.tap(find.text(S.t('tabRecords')).last);
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text(S.t('recCalendar')), findsOneWidget);
    expect(find.text(S.t('meWeeks')), findsOneWidget);
    expect(find.byTooltip(S.t('profileOpen')), findsWidgets);
    await shot(t, 'records');

    await t.runAsync(() async {
      await t.tap(find.text(S.t('tabPlan')).last);
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await t.pump();
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text(S.t('planNext')), findsOneWidget);
    expect(find.text(S.t('planNext1')), findsOneWidget);
    await shot(t, 'plan');
    // the cards carry a row of plates now, so this week sits below the fold
    await t.scrollUntilVisible(find.text(S.t('planWeek')), 200,
        scrollable: find.byType(Scrollable).last);
    expect(find.text(S.t('planWeek')), findsOneWidget);
  });

  testWidgets('briefing lists the order and offers camera or pocket', (
    t,
  ) async {
    final s = schedule();
    await pumpPhone(
      t,
      BriefingScreen(
        title: '${S.t(s.days[0].titleKey)} A',
        day: ScheduleBridge.planDay(s.days[0]),
      ),
    );
    expect(find.text(S.t('brCamera')), findsOneWidget);
    expect(find.text(S.t('brPocket')), findsOneWidget);
    expect(find.text(S.t('brCameraSub')), findsOneWidget);
    await t.tap(find.text(S.t('brPocket')));
    await t.pump();
    expect(find.text(S.t('brPocketSub')), findsOneWidget);
    // the spoken count is a setting now, not a briefing question
    expect(find.text(S.t('brVoice')), findsNothing);
    expect(find.text(S.t('brChange')), findsOneWidget);
    await shot(t, 'briefing');
  });

  testWidgets('briefing offers the last choice first', (t) async {
    await t.runAsync(() => Storage.saveCountPocket(true));
    final s = schedule();
    await pumpPhone(
      t,
      BriefingScreen(
        title: '${S.t(s.days[0].titleKey)} A',
        day: ScheduleBridge.planDay(s.days[0]),
      ),
    );
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump();
    expect(find.text(S.t('brPocketSub')), findsOneWidget);
  });

  testWidgets('onboarding: tap through the questions to a ready plan',
      (t) async {
    var done = false;
    var started = false;
    await pumpPhone(
        t,
        OnboardingScreen(
            onDone: () => done = true, onStartFirst: () => started = true));
    await shot(t, 'onboarding_welcome');
    Future<void> settle() async {
      await t.pump();
      await t.pump(const Duration(milliseconds: 400));
    }

    await t.tap(find.text(S.t('obStart')));
    await settle();
    expect(find.text(S.t('obQWhere')), findsOneWidget);
    await shot(t, 'onboarding_where');
    FilledButton next() =>
        t.widget<FilledButton>(find.widgetWithText(FilledButton, S.t('next')));
    // nothing is picked for the user: next stays off until they choose
    expect(next().onPressed, isNull);
    await t.tap(find.text(S.t('whereGym')));
    await settle();
    expect(next().onPressed, isNotNull);
    await t.tap(find.text(S.t('next')));
    await settle();
    // the gym answer brings the machines, grouped, with the usual ones on
    expect(find.text(S.t('obQGym')), findsOneWidget);
    expect(find.text(S.t('machinesCommonOff')), findsOneWidget);
    await t.tap(find.text(S.t('next')));
    await settle();
    expect(find.text(S.t('obQGoalDays')), findsOneWidget);
    expect(next().onPressed, isNull);
    await t.tap(find.text(S.t('goalWeightLoss')));
    await settle();
    expect(next().onPressed, isNull); // days still unanswered
    final four = find.text(S.t('obDaysN').replaceFirst('{n}', '4'));
    await t.ensureVisible(four);
    await t.tap(four);
    await settle();
    await t.tap(find.text(S.t('next')));
    await settle();
    expect(find.text(S.t('obQExp')), findsOneWidget);
    await t.tap(find.text(S.t('obExp3')));
    await settle();
    await t.tap(find.text(S.t('next')));
    await settle();
    expect(find.text(S.t('obQBody')), findsOneWidget);
    await shot(t, 'onboarding_body');
    // body is optional: skipping builds the plan straight away
    await t.runAsync(() async {
      await t.tap(find.text(S.t('obSkip')));
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await settle();
    expect(find.text(S.t('obReadyTitle')), findsOneWidget);
    expect(find.text(S.t('planNext1')), findsOneWidget);
    await shot(t, 'onboarding_ready');
    final p = (await t.runAsync(Storage.loadProfile))!;
    expect(p.goal, Goal.weightLoss);
    expect(p.daysPerWeek, 4);
    expect(p.equipment, {Equipment.machine});
    expect(p.heightCm, 0); // skipped, not made up
    expect(p.sex, 'n');
    final saved = (await t.runAsync(Storage.loadSchedule))!;
    expect(saved.config.tracks, {TrainingMode.machine});
    expect(saved.config.machineIds, isNotEmpty);
    // experienced enough for the four-way split
    expect(saved.config.split, SplitType.split4);
    await t.tap(find.text(S.t('obReadyStart')));
    expect(started, isTrue);
    expect(done, isFalse);
  });

  test('weekly bars count trained days per Monday-based week', () {
    final s = schedule();
    final today = DateTime(2026, 11, 22); // a Sunday
    final logs = [
      doneLog(s, 0, DateTime(2026, 11, 16)), // Monday of this week
      doneLog(s, 1, DateTime(2026, 11, 22)),
      doneLog(s, 2, DateTime(2026, 11, 15)), // Sunday of last week
      doneLog(s, 0, DateTime(2026, 9, 1)), // too old for 8 weeks
    ];
    final w = RecordsTabState.weeklyCounts(today, logs, 8);
    expect(w.length, 8);
    expect(w.last, 2);
    expect(w[6], 1);
    expect(w.take(6).every((n) => n == 0), isTrue);
    final byDate = {for (final l in logs) l.dateKey: l};
    expect(WeekDoneStrip.trainedThisWeek(today, byDate), 2);
  });
}

String itemTargetOf(ScheduleItem item) => item.timeSec > 0
    ? '${item.sets}×${item.timeSec}${S.t('seconds')}'
    : '${item.sets}×${item.reps}';
