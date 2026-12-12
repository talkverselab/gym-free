import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/advisor_state.dart';
import '../data/storage.dart';
import '../logic/schedule_advisor.dart';
import '../models/schedule.dart';

/// 자동 조정 — the rule engine in [ScheduleAdvisor] (not a model) reads the
/// last four weeks and proposes the next rotation. Shared by the plan tab
/// (one line) and the plan detail screen.
class AutoAdjust {
  AutoAdjust._();

  static Future<AdvisorReport> run(
    TrainingSchedule s,
    ExercisePrefs prefs,
    DateTime today,
  ) async {
    final logs = await Storage.loadLogs();
    final lastDeload = await AdvisorState.lastDeload();
    ScheduleAdvisor.korean = S.isKo;
    return ScheduleAdvisor.run(
      current: s,
      logs: logs,
      today: today,
      prefs: prefs,
      lastDeload: lastDeload,
    );
  }

  static String text(Advice a) => a.params.entries.fold(
    S.t(a.key),
    (txt, e) => txt.replaceAll('{${e.key}}', e.value),
  );

  /// Shows every rule that fired; on "apply" saves the new rotation.
  /// Returns true when the plan changed.
  static Future<bool> confirm(
    BuildContext context,
    AdvisorReport report,
    DateTime today,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        title: Text(S.t('advTitle')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(S.t('advIntro'), style: GfType.label),
              const SizedBox(height: 10),
              for (final a in report.advices)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        a.applied
                            ? Icons.check_circle
                            : Icons.lightbulb_outline,
                        size: 18,
                        color: a.applied ? GfColors.action : GfColors.textDim,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(text(a), style: GfType.body)),
                    ],
                  ),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(S.t('cancel')),
          ),
          if (report.changed)
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(S.t('advApply')),
            ),
        ],
      ),
    );
    if (ok != true) return false;
    await Storage.saveSchedule(report.schedule, reason: 'auto adjust');
    if (report.deloadApplied) await AdvisorState.markDeload(today);
    return true;
  }
}
