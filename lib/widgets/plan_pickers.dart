import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/gym_catalog.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import 'gf_icon.dart';

/// Where the user trains — the one question that decides which exercises a
/// plan can use. Asked once in onboarding, shown again (pre-filled) in plan
/// settings. Review 4.4: home bodyweight · home gear · gym, pick one.
enum TrainWhere { bodyweight, homeGear, gym }

extension TrainWhereX on TrainWhere {
  TrainingMode get mode => switch (this) {
    TrainWhere.bodyweight => TrainingMode.bodyweight,
    TrainWhere.homeGear => TrainingMode.bodyweightGear,
    TrainWhere.gym => TrainingMode.machine,
  };

  String get label => S.t(switch (this) {
    TrainWhere.bodyweight => 'whereBody',
    TrainWhere.homeGear => 'whereGear',
    TrainWhere.gym => 'whereGym',
  });

  String get sub => S.t(switch (this) {
    TrainWhere.bodyweight => 'whereBodySub',
    TrainWhere.homeGear => 'whereGearSub',
    TrainWhere.gym => 'whereGymSub',
  });

  GfIcon get icon => switch (this) {
    TrainWhere.bodyweight => GfIcon.bodyweight,
    TrainWhere.homeGear => GfIcon.dumbbell,
    TrainWhere.gym => GfIcon.machine,
  };

  /// The "heaviest" track decides: a gym config that also lists home gear is
  /// still a gym plan.
  static TrainWhere ofModes(Set<TrainingMode> modes) =>
      modes.contains(TrainingMode.machine)
      ? TrainWhere.gym
      : modes.contains(TrainingMode.bodyweightGear)
      ? TrainWhere.homeGear
      : TrainWhere.bodyweight;

  /// From an onboarding profile, which stores the answer as equipment.
  static TrainWhere ofEquipment(Set<Equipment> eq) =>
      eq.contains(Equipment.machine)
      ? TrainWhere.gym
      : eq.any((e) => e != Equipment.none)
      ? TrainWhere.homeGear
      : TrainWhere.bodyweight;
}

/// Home gear that changes the exercise list.
const kHomeGear = [
  Equipment.dumbbell,
  Equipment.band,
  Equipment.kettlebell,
  Equipment.bar,
  Equipment.mat,
];

String gearName(Equipment e) => S.t(switch (e) {
  Equipment.band => 'equipBand',
  Equipment.dumbbell => 'equipDumbbell',
  Equipment.mat => 'equipMat',
  Equipment.bar => 'equipBar',
  Equipment.kettlebell => 'equipKettlebell',
  Equipment.machine => 'whereGym',
  Equipment.none => 'whereBody',
});

String _partName(BodyPart p) => S.t(switch (p) {
  BodyPart.chest => 'partChest',
  BodyPart.back => 'partBack',
  BodyPart.shoulders => 'partShoulders',
  BodyPart.biceps => 'partBiceps',
  BodyPart.triceps => 'partTriceps',
  BodyPart.legs => 'partLegs',
  BodyPart.glutes => 'partGlutes',
  BodyPart.core => 'partCore',
  BodyPart.cardio => 'partCardio',
});

/// A chip that shows a check when picked, so several-at-once is obvious.
class PickChip extends StatelessWidget {
  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;
  final GfIcon? icon;
  const PickChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onSelected,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => FilterChip(
    label: Text(label),
    selected: selected,
    avatar: icon == null
        ? null
        : GfIconView(
            icon!,
            size: 18,
            color: selected ? GfColors.onAction : GfColors.textDim,
          ),
    showCheckmark: icon == null,
    checkmarkColor: GfColors.onAction,
    selectedColor: GfColors.action,
    backgroundColor: GfColors.surfaceHi,
    side: BorderSide.none,
    labelStyle: GfType.label.copyWith(
      fontWeight: FontWeight.w700,
      color: selected ? GfColors.onAction : GfColors.text,
    ),
    onSelected: onSelected,
  );
}

/// Home gear, several at once.
class GearPicker extends StatelessWidget {
  final Set<Equipment> selected;
  final ValueChanged<Set<Equipment>> onChanged;
  const GearPicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final e in kHomeGear)
        PickChip(
          label: gearName(e),
          icon: gearIcon(e),
          selected: selected.contains(e),
          onSelected: (v) =>
              onChanged(v ? ({...selected, e}) : ({...selected}..remove(e))),
        ),
    ],
  );
}

/// Gym machines grouped by body part, no anatomy subtitles, with one button
/// for "the machines most gyms have". Review 3.2 (27_schedule_setup_3).
class MachinePicker extends StatelessWidget {
  final Set<String> selected;
  final ValueChanged<Set<String>> onChanged;
  const MachinePicker({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  static Set<String> get common => kCommonMachines.map((m) => m.id).toSet();

  @override
  Widget build(BuildContext context) {
    final ko = S.isKo;
    final byPart = <BodyPart, List<ExerciseDef>>{};
    for (final m in kMachines) {
      byPart.putIfAbsent(m.part, () => []).add(m);
    }
    final allCommon = selected.containsAll(common);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                S.t('machinesPicked').replaceFirst('{n}', '${selected.length}'),
                style: GfType.label.copyWith(
                  color: GfColors.action,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton(
              onPressed: () => onChanged(
                allCommon
                    ? ({...selected}..removeAll(common))
                    : {...selected, ...common},
              ),
              child: Text(
                S.t(allCommon ? 'machinesCommonOff' : 'machinesCommon'),
              ),
            ),
          ],
        ),
        for (final part in BodyPart.values)
          if (byPart[part] case final list?) ...[
            Padding(
              padding: const EdgeInsets.only(top: 14, bottom: 8),
              child: Text(
                _partName(part),
                style: GfType.label.copyWith(
                  color: GfColors.textDim,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in list)
                  PickChip(
                    label: m.name(ko),
                    selected: selected.contains(m.id),
                    onSelected: (v) => onChanged(
                      v ? ({...selected, m.id}) : ({...selected}..remove(m.id)),
                    ),
                  ),
              ],
            ),
          ],
      ],
    );
  }
}

/// The split the plan suggests, and why, in one line. More experience means
/// more recovery capacity, so the four-way split (each part 3× a week) is
/// offered from level 3 up; everyone else starts on three.
({SplitType split, String reasonKey}) recommendedSplit(int experienceLevel) =>
    experienceLevel >= 3
    ? (split: SplitType.split4, reasonKey: 'splitWhy4')
    : (split: SplitType.split3, reasonKey: 'splitWhy3');
