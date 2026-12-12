import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/core/strings.dart';
import 'package:gym_free/core/text.dart';
import 'package:gym_free/core/theme.dart';
import 'package:gym_free/data/storage.dart';
import 'package:gym_free/models/models.dart';
import 'package:gym_free/screens/profile_screen.dart';
import 'package:package_info_plus/package_info_plus.dart';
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory tmp;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('gymfree_profile');
    SharedPreferences.setMockInitialValues({});
    PathProviderPlatform.instance = _FakePathProvider(tmp.path);
    PackageInfo.setMockInitialValues(
      appName: 'Gym Free',
      packageName: 'com.gymfree.gymfree',
      version: '1.0.0',
      buildNumber: '7',
      buildSignature: '',
    );
  });

  tearDown(() async {
    if (await tmp.exists()) await tmp.delete(recursive: true);
  });

  /// Storage reads real files, which only resolve outside the fake-async zone.
  Future<void> pumpProfile(WidgetTester t) async {
    // tall enough that the lazily built list shows every section
    await t.binding.setSurfaceSize(const Size(800, 2000));
    addTearDown(() => t.binding.setSurfaceSize(null));
    await t.runAsync(() async {
      await t.pumpWidget(
          MaterialApp(theme: gfTheme(), home: const ProfileScreen()));
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await t.pump();
  }

  testWidgets('profile screen lists settings and build info', (t) async {
    await t.runAsync(() => Storage.saveProfile(UserProfile(
          heightCm: 175,
          weightKg: 72,
          age: 30,
          sex: 'm',
          goal: Goal.strength,
          daysPerWeek: 3,
          minutesPerSession: 30,
          equipment: {Equipment.band},
          maxPushups: 20,
          maxSquats: 30,
        )));

    await pumpProfile(t);

    // profile card
    expect(find.textContaining('Lv.'), findsOneWidget);
    expect(find.text(S.t('goalStrength')), findsOneWidget);

    // signed out by default: the account row offers to sign in
    expect(find.text(S.t('accountTitle')), findsOneWidget);
    expect(find.text(S.t('accountSignedOut')), findsOneWidget);

    // sections and rows
    expect(find.text(S.t('sectionSettings')), findsOneWidget);
    expect(find.text(S.t('sectionInfo')), findsOneWidget);
    expect(find.text(S.t('profileEdit')), findsOneWidget);
    expect(find.text(S.t('settingLanguage')), findsOneWidget);

    // developer items stay out of the settings (review 3.2)
    expect(find.text(S.t('updateTitle')), findsNothing);
    expect(find.text(S.t('poseSend')), findsNothing);
    expect(find.text(S.t('mtTitle')), findsNothing);
    expect(find.text(S.t('devMenu')), findsNothing);

    // build number comes from PackageInfo
    expect(find.textContaining('build 7'), findsOneWidget);
  });

  testWidgets('seven taps on the version open the developer menu', (t) async {
    await pumpProfile(t);
    final version = find.textContaining('build 7');
    for (var i = 0; i < 6; i++) {
      await t.tap(version);
      await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await t.pump();
    }
    expect(find.text(S.t('devMenu')), findsNothing);
    await t.tap(version);
    await t.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await t.pump();
    expect(find.text(S.t('devMenu')), findsOneWidget);
    expect(await t.runAsync(Storage.loadDevMenu), isTrue);

    await t.tap(find.text(S.t('devMenu')));
    await t.pumpAndSettle();
    expect(find.text(S.t('updateTitle')), findsOneWidget);
    expect(find.text(S.t('poseSend')), findsOneWidget);
    expect(find.text(S.t('mtTitle')), findsOneWidget);
  });

  testWidgets('language switch flips the whole app copy', (t) async {
    S.lang.value = 'ko';
    await pumpProfile(t);
    expect(find.text(keepWords('프로필 · 설정')), findsOneWidget);

    await t.tap(find.text('EN'));
    await t.pumpAndSettle();

    expect(S.lang.value, 'en');
    expect(find.text('Profile & settings'), findsOneWidget);

    S.lang.value = 'ko';
  });
}
