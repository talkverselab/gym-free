import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../models/models.dart';
import '../widgets/exercise_illustration.dart';
import 'exercise_detail_screen.dart';

class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  Equipment? _filter;

  @override
  Widget build(BuildContext context) {
    final ko = S.isKo;
    final list = _filter == null
        ? kAllExercises
        : kAllExercises.where((e) => e.equipment == _filter).toList();
    return Scaffold(
      appBar: AppBar(
        title:
            Text(S.t('guideTitle'), style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: Column(
        children: [
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: [
                for (final (eq, label) in [
                  (null, S.t('guideTitle')),
                  (Equipment.none, S.t('bodyweight')),
                  (Equipment.band, S.t('equipBand')),
                  (Equipment.dumbbell, S.t('equipDumbbell')),
                  (Equipment.mat, S.t('equipMat')),
                  (Equipment.bar, S.t('equipBar')),
                  (Equipment.machine, S.t('modeMachine')),
                ])
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(eq == null ? 'ALL' : label),
                      selected: _filter == eq,
                      selectedColor: GfColors.neon,
                      labelStyle: TextStyle(
                          color: _filter == eq ? Colors.black : GfColors.text,
                          fontWeight: FontWeight.w600),
                      onSelected: (_) => setState(() => _filter = eq),
                    ),
                  ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: list.length,
              itemBuilder: (ctx, i) {
                final e = list[i];
                return Card(
                  child: ExpansionTile(
                    shape: const Border(),
                    leading: CircleAvatar(
                      backgroundColor: GfColors.surfaceHi,
                      child: Icon(
                        e.lowerBody
                            ? Icons.airline_seat_legroom_extra
                            : e.core
                                ? Icons.circle_outlined
                                : Icons.fitness_center,
                        color: GfColors.neon,
                        size: 20,
                      ),
                    ),
                    title: Text(e.name(ko),
                        style: const TextStyle(fontWeight: FontWeight.w700)),
                    trailing: IconButton(
                      tooltip: S.t('howTo'),
                      icon: const Icon(Icons.open_in_full,
                          size: 18, color: GfColors.textDim),
                      onPressed: () => ExerciseDetailScreen.open(context, e.id),
                    ),
                    subtitle: Row(
                      children: [
                        Text('${S.t('difficulty')} ',
                            style: const TextStyle(
                                color: GfColors.textDim, fontSize: 12)),
                        for (var d = 0; d < 5; d++)
                          Icon(Icons.local_fire_department,
                              size: 13,
                              color: d < e.difficulty
                                  ? GfColors.orange
                                  : GfColors.surfaceHi),
                        const SizedBox(width: 8),
                        if (e.repSpec != null || e.countMode == CountMode.time)
                          const Icon(Icons.videocam,
                              size: 14, color: GfColors.cyan),
                      ],
                    ),
                    childrenPadding:
                        const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      ExerciseIllustration(exerciseId: e.id),
                      const SizedBox(height: 12),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Wrap(
                          spacing: 6,
                          children: [
                            Chip(
                              label: Text(
                                e.equipment == Equipment.none
                                    ? S.t('bodyweight')
                                    : S.t(_equipKey(e.equipment)),
                                style: const TextStyle(fontSize: 12),
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                            // the muscles this movement trains, in red
                            for (final m in e.muscles(ko))
                              Chip(
                                label: Text(m,
                                    style: const TextStyle(
                                        fontSize: 12,
                                        color: GfColors.danger,
                                        fontWeight: FontWeight.w700)),
                                backgroundColor:
                                    GfColors.danger.withValues(alpha: 0.14),
                                side: BorderSide(
                                    color: GfColors.danger
                                        .withValues(alpha: 0.45)),
                                avatar: const Icon(Icons.local_fire_department,
                                    size: 14, color: GfColors.danger),
                                visualDensity: VisualDensity.compact,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(S.t('howTo'),
                            style: const TextStyle(
                                color: GfColors.neon,
                                fontWeight: FontWeight.w700)),
                      ),
                      const SizedBox(height: 6),
                      Text(e.guide(ko),
                          style: const TextStyle(
                              color: GfColors.text, height: 1.5)),
                      if (e.repSpec != null) ...[
                        const SizedBox(height: 8),
                        Row(children: [
                          const Icon(Icons.auto_awesome,
                              size: 14, color: GfColors.cyan),
                          const SizedBox(width: 6),
                          Text(S.t('trackable'),
                              style: const TextStyle(
                                  color: GfColors.cyan, fontSize: 12)),
                        ]),
                      ],
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  static String _equipKey(Equipment e) => switch (e) {
        Equipment.band => 'equipBand',
        Equipment.dumbbell => 'equipDumbbell',
        Equipment.mat => 'equipMat',
        Equipment.bar => 'equipBar',
        Equipment.machine => 'modeMachine',
        Equipment.none => 'bodyweight',
      };
}
