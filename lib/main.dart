import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/strings.dart';
import 'core/theme.dart';
import 'data/storage.dart';
import 'services/anim_pack.dart';
import 'services/auth_service.dart';
import 'services/update_service.dart';
import 'screens/onboarding_screen.dart';
import 'screens/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // dark app on both phones: light status-bar icons, and on Android a
  // transparent nav bar so the bottom tabs sit over the gesture area
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: GfColors.bg,
    systemNavigationBarIconBrightness: Brightness.light,
  ));
  await initializeDateFormatting('ko');
  await initializeDateFormatting('en');
  // first run follows the phone's language; the welcome screen can change it
  final device = WidgetsBinding.instance.platformDispatcher.locale.languageCode;
  S.lang.value =
      await Storage.loadLang(fallback: device == 'ko' ? 'ko' : 'en');
  // Sign-in is optional; a network hiccup must never keep the app from opening.
  try {
    await AuthService.init();
    // During development the app signs itself in, so records always reach
    // the server and survive a reinstall without anyone logging in.
    await AuthService.signInAsDeveloper();
    // The server is the source of truth: pull the signed-in user's records
    // down before the first screen reads local storage.
    if (AuthService.signedIn) await Storage.syncDown();
  } catch (_) {}
  // scan the downloaded animation cache (no network) so the guide knows
  // which loops it already has
  try {
    await AnimPack.instance.init();
  } catch (_) {}
  final hasProfile = await Storage.loadProfile() != null;
  runApp(GymFreeApp(onboarded: hasProfile));
}

class GymFreeApp extends StatefulWidget {
  final bool onboarded;
  const GymFreeApp({super.key, required this.onboarded});

  @override
  State<GymFreeApp> createState() => _GymFreeAppState();
}

class _GymFreeAppState extends State<GymFreeApp> {
  late bool _onboarded = widget.onboarded;
  bool _startFirst = false;
  final _messenger = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    // A background APK download that finishes while the app is open puts an
    // "Install" bar on whatever screen is showing.
    if (Platform.isAndroid) {
      UpdateService.instance.bindChannel();
      UpdateService.instance.completed.addListener(_onDownloadComplete);
    }
  }

  @override
  void dispose() {
    UpdateService.instance.completed.removeListener(_onDownloadComplete);
    super.dispose();
  }

  void _onDownloadComplete() {
    final d = UpdateService.instance.completed.value;
    if (d?.path == null) return;
    _messenger.currentState?.showSnackBar(SnackBar(
      duration: const Duration(seconds: 12),
      content: Text(S.t('updateReadyToInstall')),
      action: SnackBarAction(
        label: S.t('updateInstallNow'),
        textColor: GfColors.neon,
        onPressed: () => UpdateService.instance.install(d!.path!),
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: S.lang,
      builder: (context, lang, _) => MaterialApp(
        title: 'Gym Free',
        debugShowCheckedModeBanner: false,
        scaffoldMessengerKey: _messenger,
        theme: gfTheme(),
        home: _onboarded
            ? MainShell(startFirst: _startFirst)
            : OnboardingScreen(
                onDone: () => setState(() => _onboarded = true),
                // the last onboarding button opens the first workout
                onStartFirst: () => setState(() {
                  _onboarded = true;
                  _startFirst = true;
                })),
      ),
    );
  }
}
