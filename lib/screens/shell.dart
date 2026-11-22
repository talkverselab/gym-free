import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import 'guide_screen.dart';
import 'me_screen.dart';
import 'today_screen.dart';

/// The app's frame (2026-11-22 rebuild): three places, one job each.
///
///  * **오늘** — what to do now, and the one button that starts it. The plan
///    for the week is a strip on this screen, not a tab of its own.
///  * **운동** — the library: how every move is done.
///  * **나** — how it is going (streak, weeks, history) and settings.
class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = 0;
  final _todayKey = GlobalKey<TodayScreenState>();
  final _meKey = GlobalKey<MeScreenState>();

  void _go(int i) {
    setState(() => _tab = i);
    if (i == 0) _todayKey.currentState?.reload();
    if (i == 2) _meKey.currentState?.reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          TodayScreen(key: _todayKey),
          const GuideScreen(),
          MeScreen(key: _meKey),
        ],
      ),
      bottomNavigationBar: _bar(),
    );
  }

  Widget _bar() {
    Widget item(int i, IconData icon, IconData on, String label) {
      final sel = _tab == i;
      return Expanded(
        child: InkResponse(
          onTap: () => _go(i),
          radius: 44,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 18, vertical: 5),
                  decoration: BoxDecoration(
                    color: sel ? GfColors.neon : Colors.transparent,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(sel ? on : icon,
                      size: 22, color: sel ? Colors.black : GfColors.textDim),
                ),
                const SizedBox(height: 3),
                Text(label,
                    style: TextStyle(
                        fontSize: 11,
                        fontWeight: sel ? FontWeight.w800 : FontWeight.w600,
                        color: sel ? GfColors.text : GfColors.textDim)),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: const BoxDecoration(
        color: GfColors.bg,
        border: Border(top: BorderSide(color: GfColors.surfaceHi)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            item(0, Icons.bolt_outlined, Icons.bolt, S.t('tabHome')),
            item(1, Icons.grid_view_outlined, Icons.grid_view_rounded,
                S.t('tabMoves')),
            item(2, Icons.person_outline, Icons.person, S.t('tabMe')),
          ],
        ),
      ),
    );
  }
}
