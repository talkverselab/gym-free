import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/text.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../models/models.dart';
import '../widgets/exercise_illustration.dart';
import '../widgets/gf_icon.dart';

/// One exercise, full screen: the moving illustration, the muscles it
/// trains and how to do it. Pushed from anywhere an exercise name appears,
/// so the back button always returns to where the user was.
class ExerciseDetailScreen extends StatelessWidget {
  final String exerciseId;

  const ExerciseDetailScreen({super.key, required this.exerciseId});

  static Future<void> open(BuildContext context, String exerciseId) =>
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ExerciseDetailScreen(exerciseId: exerciseId),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final ko = S.isKo;
    final e = exerciseByIdOrNull(exerciseId);
    if (e == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(exerciseId)),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(
          e.name(ko),
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          ExerciseIllustration(exerciseId: e.id, height: 280),
          const SizedBox(height: 14),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              Chip(
                avatar: GfIconView(
                  gearIcon(e.equipment),
                  size: 16,
                  color: GfColors.text,
                ),
                label: Text(
                  e.equipment == Equipment.none
                      ? S.t('bodyweight')
                      : _equipLabel(e.equipment),
                  style: const TextStyle(fontSize: 12),
                ),
                visualDensity: VisualDensity.compact,
              ),
              Chip(
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GfDifficulty(
                      difficulty: e.difficulty,
                      size: 14,
                      color: GfColors.text,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${S.t('difficulty')} '
                      '${GfDifficulty.label(e.difficulty)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
                visualDensity: VisualDensity.compact,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            S.t('muscles'),
            style: const TextStyle(
              color: GfColors.danger,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final m in e.muscles(ko))
                Chip(
                  label: Text(
                    m,
                    style: const TextStyle(
                      fontSize: 12,
                      color: GfColors.danger,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  backgroundColor: GfColors.danger.withValues(alpha: 0.14),
                  side: BorderSide(
                    color: GfColors.danger.withValues(alpha: 0.45),
                  ),
                  avatar: const Icon(
                    Icons.local_fire_department,
                    size: 14,
                    color: GfColors.danger,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            S.t('howTo'),
            style: const TextStyle(
              color: GfColors.neon,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          _Guide(parts: e.guideParts(ko), ko: ko),
          if (e.repSpec != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                const Icon(Icons.auto_awesome, size: 14, color: GfColors.cyan),
                const SizedBox(width: 6),
                Text(
                  S.t('trackable'),
                  style: const TextStyle(color: GfColors.cyan, fontSize: 12),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  static String _equipLabel(Equipment e) => switch (e) {
    Equipment.band => S.t('equipBand'),
    Equipment.dumbbell => S.t('equipDumbbell'),
    Equipment.mat => S.t('equipMat'),
    Equipment.bar => S.t('equipBar'),
    Equipment.kettlebell => S.t('equipKettlebell'),
    Equipment.machine => S.t('modeMachine'),
    Equipment.none => S.t('bodyweight'),
  };
}

/// The how-to text: one sentence per row, then easier / harder variations.
class _Guide extends StatelessWidget {
  final GuideParts parts;
  final bool ko;
  const _Guide({required this.parts, required this.ko});

  String _w(String s) => ko ? keepWords(s) : s;

  @override
  Widget build(BuildContext context) {
    const body = TextStyle(fontSize: 15, height: 1.55);
    Widget variant(String label, String text, Color color) => Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: ko ? 48 : 60,
            child: Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w700,
                height: 1.55,
              ),
            ),
          ),
          Expanded(child: Text(_w(text), style: body)),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final s in parts.steps)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 9, right: 10),
                  child: Icon(Icons.circle, size: 5, color: GfColors.neon),
                ),
                Expanded(child: Text(_w(s), style: body)),
              ],
            ),
          ),
        if (parts.easier != null)
          variant(S.t('guideEasier'), parts.easier!, GfColors.cyan),
        if (parts.harder != null)
          variant(S.t('guideHarder'), parts.harder!, GfColors.danger),
      ],
    );
  }
}
