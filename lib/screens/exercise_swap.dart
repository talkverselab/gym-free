import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/storage.dart';
import '../logic/acsm_scheduler.dart';
import '../models/models.dart';
import '../models/schedule.dart';
import '../widgets/exercise_illustration.dart';
import 'exercise_detail_screen.dart';
import 'schedule_common.dart';

/// Swapping an exercise, from anywhere a schedule is shown.
///
/// [showExerciseSwap] offers every exercise that can stand in for one slot
/// of one session — the user's favourites first, the ones they rejected at
/// the bottom — writes the choice into the schedule and nudges the
/// preference scores. [showSessionEditor] lists a whole session with a swap
/// button on every line, for the week view.
///
/// Both save; the caller only has to reload.
Future<bool> showExerciseSwap(
  BuildContext context, {
  required TrainingSchedule schedule,
  required int slot,
  required int itemIndex,
  required ExercisePrefs prefs,
}) async {
  final s = schedule;
  final day = s.days[s.wrap(slot)];
  if (itemIndex >= day.items.length) return false;
  final current = day.items[itemIndex];
  final def = exerciseByIdOrNull(current.exerciseId);
  if (def == null) return false;
  final ko = S.isKo;

  final options = AcsmScheduler.alternatives(s.config, def.part,
      prefs: prefs, excluding: def.id);
  if (options.isEmpty) return false;
  final liked = options.where((e) => !prefs.isRejected(e.id)).toList();
  final rejected = options.where((e) => prefs.isRejected(e.id)).toList();

  final picked = await showModalBottomSheet<ExerciseDef>(
    context: context,
    backgroundColor: GfColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => SafeArea(
      child: ConstrainedBox(
        constraints:
            BoxConstraints(maxHeight: MediaQuery.of(ctx).size.height * 0.8),
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            Text(S.t('swapExerciseTitle').replaceFirst('{name}', def.name(ko)),
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 6),
            Text(S.t('swapExerciseBody'),
                style: const TextStyle(
                    color: GfColors.textDim, fontSize: 13, height: 1.4)),
            const SizedBox(height: 12),
            for (final e in liked) _AltTile(e, prefs, rejected: false),
            if (rejected.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(S.t('swapRejectedHeader'),
                  style: const TextStyle(
                      color: GfColors.textDim,
                      fontSize: 12,
                      fontWeight: FontWeight.w700)),
              const SizedBox(height: 4),
              for (final e in rejected) _AltTile(e, prefs, rejected: true),
            ],
          ],
        ),
      ),
    ),
  );
  if (picked == null) return false;

  // same sets / reps / effort, different movement
  final replacement = ScheduleItem(
    exerciseId: picked.id,
    sets: current.sets,
    reps: picked.countMode == CountMode.time
        ? 0
        : (current.reps > 0 ? current.reps : 10),
    timeSec: picked.countMode == CountMode.time
        ? (current.timeSec > 0 ? current.timeSec : 30)
        : 0,
    rir: current.rir,
    restSec: current.restSec,
  );
  await Storage.saveSchedule(s.withItem(slot, itemIndex, replacement),
      reason: 'exercise swapped');
  await Storage.saveExercisePrefs(prefs.swapped(from: def.id, to: picked.id));
  return true;
}

class _AltTile extends StatelessWidget {
  final ExerciseDef e;
  final ExercisePrefs prefs;
  final bool rejected;

  const _AltTile(this.e, this.prefs, {required this.rejected});

  @override
  Widget build(BuildContext context) {
    final ko = S.isKo;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: rejected ? GfColors.surface : GfColors.surfaceHi,
      child: ListTile(
        onTap: () => Navigator.pop(context, e),
        leading: SizedBox(
          width: 52,
          height: 52,
          child: ExerciseIllustration(
              exerciseId: e.id,
              height: 52,
              frameDuration: const Duration(milliseconds: 900)),
        ),
        title: Text(e.name(ko),
            style: TextStyle(
                fontWeight: FontWeight.w700,
                color: rejected ? GfColors.textDim : GfColors.text)),
        subtitle: Text(
          '${e.muscles(ko).join(' · ')}'
          '${prefs.of(e.id) > 0 ? '  ·  ${S.t('swapChosenBefore')}' : ''}',
          style: const TextStyle(color: GfColors.textDim, fontSize: 12),
        ),
        trailing: IconButton(
          tooltip: S.t('howTo'),
          icon: const Icon(Icons.help_outline, size: 18, color: GfColors.textDim),
          onPressed: () => ExerciseDetailScreen.open(context, e.id),
        ),
      ),
    );
  }
}

/// One session of the rotation: drag the handle to reorder, tap Swap to
/// pick a different exercise for that line. Returns true when anything
/// changed.
Future<bool> showSessionEditor(
  BuildContext context, {
  required TrainingSchedule schedule,
  required int slot,
  required ExercisePrefs prefs,
}) async {
  var s = schedule;
  var p = prefs;
  var changed = false;
  final ko = S.isKo;

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: GfColors.surface,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) {
        final day = s.days[s.wrap(slot)];
        final variant = String.fromCharCode(
            'A'.codeUnitAt(0) + s.wrap(slot) ~/ s.config.split.days);
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 6),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('${S.t(day.titleKey)} $variant',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(S.t('sessionEditBody'),
                          style: const TextStyle(
                              color: GfColors.textDim,
                              fontSize: 13,
                              height: 1.4)),
                    ],
                  ),
                ),
                Flexible(
                  child: ReorderableListView.builder(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(8, 4, 16, 24),
                    itemCount: day.items.length,
                    onReorder: (from, to) async {
                      final items = [...day.items];
                      final moved = items.removeAt(from);
                      items.insert(to > from ? to - 1 : to, moved);
                      s = s.withItems(slot, items);
                      changed = true;
                      setSheet(() {});
                      await Storage.saveSchedule(s, reason: 'reordered');
                    },
                    itemBuilder: (ctx, i) {
                      final item = day.items[i];
                      return ListTile(
                        key: ValueKey('${item.exerciseId}-$i'),
                        contentPadding: const EdgeInsets.only(left: 4),
                        leading: SizedBox(
                          width: 44,
                          height: 44,
                          child: ExerciseIllustration(
                              exerciseId: item.exerciseId,
                              height: 44,
                              frameDuration:
                                  const Duration(milliseconds: 900)),
                        ),
                        title: Text(
                            exerciseByIdOrNull(item.exerciseId)?.name(ko) ??
                                item.exerciseId,
                            style:
                                const TextStyle(fontWeight: FontWeight.w700)),
                        subtitle: Text(itemTarget(item),
                            style: const TextStyle(
                                color: GfColors.textDim, fontSize: 12)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                  visualDensity: VisualDensity.compact),
                              icon: const Icon(Icons.swap_horiz, size: 18),
                              label: Text(S.t('swapShort')),
                              onPressed: () async {
                                final ok = await showExerciseSwap(ctx,
                                    schedule: s,
                                    slot: slot,
                                    itemIndex: i,
                                    prefs: p);
                                if (!ok) return;
                                changed = true;
                                s = (await Storage.loadSchedule()) ?? s;
                                p = await Storage.loadExercisePrefs();
                                setSheet(() {});
                              },
                            ),
                            ReorderableDragStartListener(
                              index: i,
                              child: const Padding(
                                padding: EdgeInsets.all(8),
                                child: Icon(Icons.drag_handle,
                                    color: GfColors.textDim),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
  return changed;
}
