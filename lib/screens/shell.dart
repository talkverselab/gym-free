import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../widgets/shell_scope.dart';
import 'guide_screen.dart';
import 'plan_tab.dart';
import 'records_tab.dart';
import 'today_screen.dart';

/// The app's frame (2026-12 redesign, review 4.2): four places, one job each.
///
///  * **오늘** — what to do now, and the one button that starts it.
///  * **계획** — the next three sessions, this week, the automatic adjustment.
///  * **운동** — the library: how every move is done.
///  * **기록** — what happened: calendar, weeks, every entry.
///
/// Profile and settings are the icon at the top right of every tab.
class MainShell extends StatefulWidget {
  /// Straight from onboarding's "start the first workout".
  final bool startFirst;
  const MainShell({super.key, this.startFirst = false});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _tab = ShellScope.today;
  final _todayKey = GlobalKey<TodayScreenState>();
  final _planKey = GlobalKey<PlanTabState>();
  final _recordsKey = GlobalKey<RecordsTabState>();

  void _go(int i) {
    setState(() => _tab = i);
    switch (i) {
      case ShellScope.today:
        _todayKey.currentState?.reload();
      case ShellScope.plan:
        _planKey.currentState?.reload();
      case ShellScope.records:
        _recordsKey.currentState?.reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ShellScope(
      goTab: _go,
      child: Scaffold(
        body: IndexedStack(
          index: _tab,
          children: [
            TodayScreen(key: _todayKey, autoStart: widget.startFirst),
            PlanTab(key: _planKey),
            const GuideScreen(),
            RecordsTab(key: _recordsKey),
          ],
        ),
        bottomNavigationBar: _bar(),
      ),
    );
  }

  Widget _bar() {
    Widget item(int i, IconData icon, IconData on, String label) {
      final sel = _tab == i;
      return Expanded(
        child: Semantics(
          selected: sel,
          button: true,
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: sel ? GfColors.action : Colors.transparent,
                      borderRadius: GfRadius.mdAll,
                    ),
                    child: Icon(
                      sel ? on : icon,
                      size: 22,
                      color: sel ? GfColors.onAction : GfColors.textDim,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    label,
                    style: GfType.tab.copyWith(
                      color: sel ? GfColors.text : GfColors.textDim,
                    ),
                  ),
                ],
              ),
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
            item(
              ShellScope.today,
              Icons.check_circle_outline,
              Icons.check_circle,
              S.t('tabHome'),
            ),
            item(
              ShellScope.plan,
              Icons.format_list_bulleted,
              Icons.format_list_bulleted,
              S.t('tabPlan'),
            ),
            item(
              ShellScope.moves,
              Icons.fitness_center_outlined,
              Icons.fitness_center,
              S.t('tabMoves'),
            ),
            item(
              ShellScope.records,
              Icons.calendar_month_outlined,
              Icons.calendar_month,
              S.t('tabRecords'),
            ),
          ],
        ),
      ),
    );
  }
}
