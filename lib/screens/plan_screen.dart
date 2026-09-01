import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/storage.dart';
import '../logic/plan_generator.dart';
import '../models/models.dart';

class PlanScreen extends StatefulWidget {
  const PlanScreen({super.key});

  @override
  State<PlanScreen> createState() => _PlanScreenState();
}

class _PlanScreenState extends State<PlanScreen> {
  WorkoutPlan? _plan;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final plan = await Storage.loadPlan();
    if (mounted) setState(() => _plan = plan);
  }

  Future<void> _regenerate() async {
    final profile = await Storage.loadProfile();
    if (profile == null) return;
    final recent = await Storage.recentSessions(days: 14);
    final plan = PlanGenerator.generate(profile, recent: recent);
    await Storage.savePlan(plan);
    if (mounted) setState(() => _plan = plan);
  }

  static const _dayKeys = {
    DateTime.monday: 'mon',
    DateTime.tuesday: 'tue',
    DateTime.wednesday: 'wed',
    DateTime.thursday: 'thu',
    DateTime.friday: 'fri',
    DateTime.saturday: 'sat',
    DateTime.sunday: 'sun',
  };

  @override
  Widget build(BuildContext context) {
    final plan = _plan;
    final ko = S.isKo;
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('myPlan'), style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: plan == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.only(bottom: 100),
              children: [
                for (final day in plan.days)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 18,
                                backgroundColor:
                                    day.weekday == DateTime.now().weekday
                                        ? GfColors.neon
                                        : GfColors.surfaceHi,
                                child: Text(
                                  S.t(_dayKeys[day.weekday]!),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    fontSize: 13,
                                    color: day.weekday == DateTime.now().weekday
                                        ? Colors.black
                                        : GfColors.text,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Text(S.t(day.focusKey),
                                  style: const TextStyle(
                                      fontSize: 16, fontWeight: FontWeight.w700)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          for (final item in day.items)
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 4),
                              child: Row(
                                children: [
                                  Expanded(
                                      child: Text(
                                          exerciseById(item.exerciseId).name(ko))),
                                  Text(
                                    item.targetTimeSec > 0
                                        ? '${item.sets}×${item.targetTimeSec}${S.t('seconds')}'
                                        : '${item.sets}×${item.targetReps}',
                                    style: const TextStyle(
                                        color: GfColors.textDim,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: GfColors.neon,
        foregroundColor: Colors.black,
        icon: const Icon(Icons.refresh),
        label: Text(S.t('regeneratePlan')),
        onPressed: () async {
          final ok = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              backgroundColor: GfColors.surface,
              title: Text(S.t('regeneratePlan')),
              content: Text(S.t('regenerateBody')),
              actions: [
                TextButton(
                    onPressed: () => Navigator.pop(ctx, false),
                    child: Text(S.t('back'))),
                FilledButton(
                    onPressed: () => Navigator.pop(ctx, true),
                    child: Text(S.t('regeneratePlan'))),
              ],
            ),
          );
          if (ok == true) _regenerate();
        },
      ),
    );
  }
}
