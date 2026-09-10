import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/storage.dart';
import '../models/models.dart';
import 'session_screen.dart';
import 'update_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  UserProfile? _profile;
  WorkoutPlan? _plan;
  List<WorkoutSession> _week = [];

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    final profile = await Storage.loadProfile();
    final plan = await Storage.loadPlan();
    final week = await Storage.recentSessions(days: 7);
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _plan = plan;
      _week = week;
    });
  }

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    final today = plan?.dayFor(DateTime.now());
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('appName'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
        actions: [
          TextButton(
            onPressed: () {
              final next = S.isKo ? 'en' : 'ko';
              S.lang.value = next;
              Storage.saveLang(next);
            },
            child: Text(S.isKo ? 'EN' : '한국어',
                style: const TextStyle(color: GfColors.textDim)),
          ),
          IconButton(
            tooltip: S.t('updateTitle'),
            icon: const Icon(Icons.system_update_alt, color: GfColors.textDim),
            onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const UpdateScreen())),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: reload,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            if (_profile != null) _statsRow(),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Text(S.t('todayWorkout'),
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            ),
            if (today == null) _restDayCard() else _todayCard(today),
          ],
        ),
      ),
    );
  }

  Widget _statsRow() {
    final p = _profile!;
    final done = _week.length;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          _statCard(S.t('level'), 'Lv.${p.level}', GfColors.neon),
          const SizedBox(width: 10),
          _statCard(S.t('weeklyGoal'), '$done / ${p.daysPerWeek} ${S.t('sessions')}',
              GfColors.cyan),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value, Color color) => Expanded(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: GfColors.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: const TextStyle(color: GfColors.textDim, fontSize: 13)),
              const SizedBox(height: 6),
              Text(value,
                  style: TextStyle(
                      color: color, fontSize: 20, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      );

  Widget _restDayCard() => Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(S.t('restDay'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Text(S.t('restDayBody'),
                  style: const TextStyle(color: GfColors.textDim)),
            ],
          ),
        ),
      );

  Widget _todayCard(PlanDay day) {
    final ko = S.isKo;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: GfColors.neon.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(S.t(day.focusKey),
                      style: const TextStyle(
                          color: GfColors.neon, fontWeight: FontWeight.w700)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            for (final item in day.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    const Icon(Icons.bolt, color: GfColors.cyan, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                        child: Text(exerciseById(item.exerciseId).name(ko),
                            style: const TextStyle(fontSize: 16))),
                    Text(
                      item.targetTimeSec > 0
                          ? '${item.sets}×${item.targetTimeSec}${S.t('seconds')}'
                          : '${item.sets}×${item.targetReps}',
                      style: const TextStyle(
                          color: GfColors.textDim, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: Text(S.t('startWorkout')),
                onPressed: () async {
                  await Navigator.of(context).push(MaterialPageRoute(
                      builder: (_) => SessionScreen(day: day)));
                  reload();
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
