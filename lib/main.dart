import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'core/strings.dart';
import 'core/theme.dart';
import 'data/storage.dart';
import 'screens/guide_screen.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/onboarding_screen.dart';
import 'screens/plan_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ko');
  await initializeDateFormatting('en');
  S.lang.value = await Storage.loadLang();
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

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: S.lang,
      builder: (context, lang, _) => MaterialApp(
        title: 'Gym Free',
        debugShowCheckedModeBanner: false,
        theme: gfTheme(),
        home: _onboarded
            ? const MainShell()
            : OnboardingScreen(
                onDone: () => setState(() => _onboarded = true)),
      ),
    );
  }
}

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  final _homeKey = GlobalKey<HomeScreenState>();
  final _historyKey = GlobalKey<HistoryScreenState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          HomeScreen(key: _homeKey),
          const PlanScreen(),
          const GuideScreen(),
          HistoryScreen(key: _historyKey),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        backgroundColor: GfColors.surface,
        indicatorColor: GfColors.neon.withValues(alpha: 0.2),
        onDestinationSelected: (i) {
          setState(() => _tab = i);
          if (i == 0) _homeKey.currentState?.reload();
          if (i == 3) _historyKey.currentState?.reload();
        },
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.home_outlined),
              selectedIcon: const Icon(Icons.home, color: GfColors.neon),
              label: S.t('tabHome')),
          NavigationDestination(
              icon: const Icon(Icons.calendar_month_outlined),
              selectedIcon:
                  const Icon(Icons.calendar_month, color: GfColors.neon),
              label: S.t('tabPlan')),
          NavigationDestination(
              icon: const Icon(Icons.menu_book_outlined),
              selectedIcon: const Icon(Icons.menu_book, color: GfColors.neon),
              label: S.t('tabGuide')),
          NavigationDestination(
              icon: const Icon(Icons.bar_chart_outlined),
              selectedIcon: const Icon(Icons.bar_chart, color: GfColors.neon),
              label: S.t('tabHistory')),
        ],
      ),
    );
  }
}
