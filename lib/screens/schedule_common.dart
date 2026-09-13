import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../models/models.dart';
import '../models/schedule.dart';

/// Shared labels and colors for the schedule screens.

const kWeekdayKeys = {
  DateTime.monday: 'mon',
  DateTime.tuesday: 'tue',
  DateTime.wednesday: 'wed',
  DateTime.thursday: 'thu',
  DateTime.friday: 'fri',
  DateTime.saturday: 'sat',
  DateTime.sunday: 'sun',
};

String weekdayLabel(int weekday) => S.t(kWeekdayKeys[weekday] ?? 'mon');

String partLabel(BodyPart p) => switch (p) {
      BodyPart.chest => S.t('partChest'),
      BodyPart.back => S.t('partBack'),
      BodyPart.shoulders => S.t('partShoulders'),
      BodyPart.biceps => S.t('partBiceps'),
      BodyPart.triceps => S.t('partTriceps'),
      BodyPart.legs => S.t('partLegs'),
      BodyPart.glutes => S.t('partGlutes'),
      BodyPart.core => S.t('partCore'),
      BodyPart.cardio => S.t('partCardio'),
    };

String equipmentLabel(Equipment e) => switch (e) {
      Equipment.band => S.t('equipBand'),
      Equipment.dumbbell => S.t('equipDumbbell'),
      Equipment.mat => S.t('equipMat'),
      Equipment.bar => S.t('equipBar'),
      Equipment.kettlebell => S.t('equipKettlebell'),
      Equipment.machine => S.t('modeMachine'),
      Equipment.none => S.t('bodyweight'),
    };

String modeLabel(TrainingMode m) => switch (m) {
      TrainingMode.bodyweight => S.t('modeBodyweight'),
      TrainingMode.bodyweightGear => S.t('modeGear'),
      TrainingMode.machine => S.t('modeMachine'),
    };

String statusLabel(DayStatus s) => switch (s) {
      DayStatus.done => S.t('statusDone'),
      DayStatus.partial => S.t('statusPartial'),
      DayStatus.skipped => S.t('statusSkipped'),
      DayStatus.notLogged => S.t('statusNotLogged'),
    };

Color statusColor(DayStatus s) => switch (s) {
      DayStatus.done => GfColors.neon,
      DayStatus.partial => GfColors.orange,
      DayStatus.skipped => GfColors.danger,
      DayStatus.notLogged => GfColors.textDim,
    };

/// "3×12" or "3×45초" summary for a prescribed item.
String itemTarget(ScheduleItem item) => item.timeSec > 0
    ? '${item.sets}×${item.timeSec}${S.t('seconds')}'
    : '${item.sets}×${item.reps}';

/// The date of [weekday] inside the week containing [ref] (Mon-based).
DateTime dateForWeekday(DateTime ref, int weekday) {
  final monday = DateTime(ref.year, ref.month, ref.day)
      .subtract(Duration(days: ref.weekday - DateTime.monday));
  return monday.add(Duration(days: weekday - DateTime.monday));
}

/// Small neon-tinted section header used across the schedule screens.
class GfSectionTitle extends StatelessWidget {
  final String text;
  final String? sub;
  const GfSectionTitle(this.text, {super.key, this.sub});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text,
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
            if (sub != null) ...[
              const SizedBox(height: 6),
              Text(sub!,
                  style: const TextStyle(
                      color: GfColors.textDim, fontSize: 13, height: 1.4)),
            ],
          ],
        ),
      );
}
