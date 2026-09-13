import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../models/models.dart';
import '../widgets/exercise_illustration.dart';
import 'exercise_detail_screen.dart';

/// The exercise catalogue as a grid of square tiles — the plate as the
/// picture, the name under it — so a page of it reads like a poster wall
/// rather than a list. Tapping a tile opens the detail screen with the
/// animated plate, muscles and instructions.
class GuideScreen extends StatefulWidget {
  const GuideScreen({super.key});

  @override
  State<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends State<GuideScreen> {
  Equipment? _filter;

  @override
  Widget build(BuildContext context) {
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
                  (Equipment.kettlebell, S.t('equipKettlebell')),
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
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                // picture is square; the caption strip sits under it
                childAspectRatio: 1 / 1.28,
              ),
              itemCount: list.length,
              itemBuilder: (ctx, i) => _GuideTile(list[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _GuideTile extends StatelessWidget {
  final ExerciseDef e;
  const _GuideTile(this.e);

  @override
  Widget build(BuildContext context) {
    final ko = S.isKo;
    final hasArt = ExerciseIllustration.hasArt(e.id);
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => ExerciseDetailScreen.open(context, e.id),
      child: Container(
        decoration: BoxDecoration(
          color: GfColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: GfColors.surfaceHi),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1:1 picture — one still plate, decoded small so a full grid
            // of them stays cheap; the animation lives on the detail screen
            AspectRatio(
              aspectRatio: 1,
              child: ColoredBox(
                color: hasArt ? ExerciseIllustration.paper : GfColors.surfaceHi,
                child: hasArt
                    ? Image.asset(
                        ExerciseIllustration.framePath(
                            e.id, ExerciseIllustration.thumbFrame(e.id)),
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                        cacheHeight: 540,
                        gaplessPlayback: true,
                      )
                    : Center(
                        child: Icon(
                          e.lowerBody
                              ? Icons.airline_seat_legroom_extra
                              : e.core
                                  ? Icons.circle_outlined
                                  : Icons.fitness_center,
                          color: GfColors.textDim,
                          size: 40,
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(e.name(ko),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      for (var d = 0; d < 5; d++)
                        Icon(Icons.local_fire_department,
                            size: 12,
                            color: d < e.difficulty
                                ? GfColors.orange
                                : GfColors.surfaceHi),
                      const Spacer(),
                      if (e.repSpec != null || e.countMode == CountMode.time)
                        const Icon(Icons.videocam,
                            size: 14, color: GfColors.cyan),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
