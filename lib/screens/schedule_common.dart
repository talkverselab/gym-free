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

/// Status is shown as icon + word, never by colour alone (review 5.2).
IconData statusIcon(DayStatus s) => switch (s) {
      DayStatus.done => Icons.check_circle,
      DayStatus.partial => Icons.timelapse,
      DayStatus.skipped => Icons.remove_circle_outline,
      DayStatus.notLogged => Icons.radio_button_unchecked,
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

/// "밀기 (가슴·어깨·삼두) A": the session title plus which pass through the
/// split it is (A on the first, B on the second ...).
String dayName(TrainingSchedule s, int slot) {
  final i = s.wrap(slot);
  final variant =
      String.fromCharCode('A'.codeUnitAt(0) + i ~/ s.config.split.days);
  return '${S.t(s.days[i].titleKey)} $variant';
}

/// Rough minutes for a session: warm-up, cardio, work and rest.
int estimateMinutes(ScheduleDay day, [List<MakeupItem> makeups = const []]) {
  var sec = day.warmupMin * 60 + day.cardioMin * 60;
  for (final it in [...day.items, for (final m in makeups) m.item]) {
    final work = it.timeSec > 0 ? it.timeSec : it.reps * 3;
    sec += it.sets * (work + it.restSec);
  }
  return (sec / 60).round();
}
