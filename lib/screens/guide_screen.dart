import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../models/models.dart';
import '../services/anim_pack.dart';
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
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final list = kAllExercises
        .where((e) => _filter == null || e.equipment == _filter)
        .where((e) =>
            q.isEmpty ||
            e.nameKo.toLowerCase().contains(q) ||
            e.nameEn.toLowerCase().contains(q))
        .toList();
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(S.t('tabMoves'),
                    style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5)),
                const SizedBox(width: 10),
                Text('${list.length}',
                    style: const TextStyle(
                        color: GfColors.textDim,
                        fontSize: 16,
                        fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              onChanged: (v) => setState(() => _query = v),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                isDense: true,
                hintText: S.t('mvSearch'),
                prefixIcon: const Icon(Icons.search, size: 20),
              ),
            ),
          ),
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
                      label: Text(eq == null ? S.t('trFilterAll') : label),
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
          const _AnimPackBanner(),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 48),
              child: Text(S.t('mvNone'),
                  style: const TextStyle(color: GfColors.textDim)),
            ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 24),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                // picture is square; the caption strip sits under it
                childAspectRatio: 1 / 1.34,
              ),
              itemCount: list.length,
              itemBuilder: (ctx, i) => _GuideTile(list[i]),
            ),
          ),
        ],
      ),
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
            // 1:1 picture — the bundled 360 px still; the downloaded loop
            // plays on the detail screen
            AspectRatio(
              aspectRatio: 1,
              child: ColoredBox(
                color: hasArt ? ExerciseIllustration.paper : GfColors.surfaceHi,
                child: hasArt
                    ? Image.asset(
                        ExerciseIllustration.thumbPath(
                            e.id, ExerciseIllustration.thumbFrame(e.id)),
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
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

/// Offers to pre-download every loop; hidden once they are all cached.
class _AnimPackBanner extends StatelessWidget {
  const _AnimPackBanner();

  @override
  Widget build(BuildContext context) {
    final pack = AnimPack.instance;
    final ids = ExerciseIllustration.rasterFrames.keys.toList();
    return ValueListenableBuilder<int>(
      valueListenable: pack.revision,
      builder: (_, _, _) => ValueListenableBuilder<(int, int)?>(
        valueListenable: pack.bulkProgress,
        builder: (context, progress, _) {
          if (!pack.ready) return const SizedBox.shrink();
          final missing = ids.where((id) => pack.local(id) == null).length;
          if (missing == 0 && progress == null) return const SizedBox.shrink();
          return Container(
            margin: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
            decoration: BoxDecoration(
              color: GfColors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: GfColors.surfaceHi),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(S.t('animPackTitle'),
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 14)),
                      const SizedBox(height: 3),
                      Text(
                        progress == null
                            ? S
                                .t('animPackBody')
                                .replaceFirst('{n}', '$missing')
                                .replaceFirst(
                                    '{mb}', (missing * 0.42).round().toString())
                            : S
                                .t('animPackProgress')
                                .replaceFirst('{d}', '${progress.$1}')
                                .replaceFirst('{t}', '${progress.$2}'),
                        style: const TextStyle(
                            color: GfColors.textDim, fontSize: 12, height: 1.4),
                      ),
                      if (progress != null) ...[
                        const SizedBox(height: 6),
                        LinearProgressIndicator(
                          value: progress.$2 == 0
                              ? null
                              : progress.$1 / progress.$2,
                          color: GfColors.neon,
                          backgroundColor: GfColors.surfaceHi,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (progress == null)
                  FilledButton(
                    onPressed: () => _downloadAll(context, ids),
                    child: Text(S.t('animPackAll')),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _downloadAll(BuildContext context, List<String> ids) async {
    final messenger = ScaffoldMessenger.of(context);
    final failed = await AnimPack.instance.fetchAll(ids);
    messenger.showSnackBar(SnackBar(
      content: Text(failed == 0
          ? S.t('animPackDone').replaceFirst('{n}', '${AnimPack.instance.localCount}')
          : S.t('animPackFailed').replaceFirst('{n}', '$failed')),
    ));
  }
}
