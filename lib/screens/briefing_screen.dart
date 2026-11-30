import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/motion_fit.dart';
import '../models/models.dart';
import '../services/count_voice.dart';
import '../widgets/exercise_illustration.dart';
import 'exercise_detail_screen.dart';
import 'session_screen.dart';

/// The step between 「운동 시작」 and the camera: today's order at a glance and
/// the one question the session needs — count with the camera or from the
/// pocket. Asked once here instead of in the middle of the first exercise.
class BriefingScreen extends StatefulWidget {
  final String title;
  final PlanDay day;
  const BriefingScreen({super.key, required this.title, required this.day});

  @override
  State<BriefingScreen> createState() => _BriefingScreenState();
}

class _BriefingScreenState extends State<BriefingScreen> {
  bool _pocket = false;
  VoiceCount _voice = CountVoice.mode;

  @override
  void initState() {
    super.initState();
    CountVoice.load().then((m) {
      if (mounted) setState(() => _voice = m);
    });
  }

  Future<void> _go() async {
    final nav = Navigator.of(context);
    final result = await nav.push<WorkoutSession?>(MaterialPageRoute(
        builder: (_) =>
            SessionScreen(day: widget.day, startPocket: _pocket)));
    // hand the finished session straight back to whoever opened the briefing
    if (mounted) nav.pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final ko = S.isKo;
    final items = widget.day.items;
    var auto = 0, manual = 0;
    for (final it in items) {
      final def = exerciseByIdOrNull(it.exerciseId);
      if (def == null || def.countMode == CountMode.time) continue;
      (_pocket ? pocketCounts(def) : def.repSpec != null) ? auto++ : manual++;
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title,
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                children: [
                  Text(S.t('brHow'),
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _choice(false, Icons.videocam, S.t('brCamera')),
                      const SizedBox(width: 10),
                      _choice(true, Icons.vibration, S.t('brPocket')),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(_pocket ? S.t('brPocketSub') : S.t('brCameraSub'),
                      style: const TextStyle(
                          color: GfColors.textDim, fontSize: 13, height: 1.5)),
                  if (manual > 0) ...[
                    const SizedBox(height: 6),
                    Text(
                        S
                            .t(_pocket ? 'brPocketNote' : 'brAutoNote')
                            .replaceFirst('{a}', '$auto')
                            .replaceFirst('{m}', '$manual'),
                        style: const TextStyle(
                            color: GfColors.textDim,
                            fontSize: 13,
                            height: 1.5)),
                  ],
                  const SizedBox(height: 22),
                  Text(S.t('brVoice'),
                      style: const TextStyle(
                          color: GfColors.textDim,
                          fontSize: 13,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<VoiceCount>(
                      segments: [
                        ButtonSegment(
                            value: VoiceCount.off,
                            label: Text(S.t('voiceOff'))),
                        ButtonSegment(
                            value: VoiceCount.all,
                            label: Text(S.t('voiceAll'))),
                        ButtonSegment(
                            value: VoiceCount.lastThree,
                            label: Text(S.t('voiceLast3'))),
                        ButtonSegment(
                            value: VoiceCount.lastOnly,
                            label: Text(S.t('voiceLast'))),
                      ],
                      selected: {_voice},
                      showSelectedIcon: false,
                      style: const ButtonStyle(
                          visualDensity: VisualDensity.compact),
                      onSelectionChanged: (v) {
                        setState(() => _voice = v.first);
                        CountVoice.save(v.first);
                      },
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(S.t('brVoiceSub'),
                      style: const TextStyle(
                          color: GfColors.textDim, fontSize: 12, height: 1.4)),
                  const SizedBox(height: 22),
                  Text(S.t('brOrder'),
                      style: const TextStyle(
                          color: GfColors.textDim,
                          fontSize: 13,
                          fontWeight: FontWeight.w800)),
                  const SizedBox(height: 6),
                  for (var i = 0; i < items.length; i++) _row(i, items[i], ko),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: SizedBox(
                width: double.infinity,
                height: 60,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    textStyle: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                  icon: const Icon(Icons.play_arrow_rounded, size: 26),
                  label: Text(S.t('brGo')),
                  onPressed: _go,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _choice(bool pocket, IconData icon, String label) {
    final on = _pocket == pocket;
    return Expanded(
      child: Material(
        color: on ? GfColors.neon : GfColors.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => setState(() => _pocket = pocket),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 18),
            child: Column(
              children: [
                Icon(icon, size: 30, color: on ? Colors.black : GfColors.text),
                const SizedBox(height: 6),
                Text(label,
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: on ? Colors.black : GfColors.text)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(int i, PlannedExercise it, bool ko) {
    final def = exerciseByIdOrNull(it.exerciseId);
    final hasArt = ExerciseIllustration.hasArt(it.exerciseId);
    final target = it.targetTimeSec > 0
        ? '${it.sets}×${it.targetTimeSec}${S.t('seconds')}'
        : '${it.sets}×${it.targetReps}';
    final how = def == null
        ? ''
        : def.countMode == CountMode.time
            ? S.t('tdTimer')
            : (_pocket ? pocketCounts(def) : def.repSpec != null)
                ? S.t('tdAuto')
                : S.t('tdManual');
    return InkWell(
      onTap: () => ExerciseDetailScreen.open(context, it.exerciseId),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: Row(
          children: [
            SizedBox(
              width: 22,
              child: Text('${i + 1}',
                  style: const TextStyle(
                      color: GfColors.textDim, fontWeight: FontWeight.w800)),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 52,
                height: 52,
                color:
                    hasArt ? ExerciseIllustration.paper : GfColors.surfaceHi,
                child: hasArt
                    ? Image.asset(
                        ExerciseIllustration.thumbPath(it.exerciseId, 1),
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const Icon(
                            Icons.fitness_center,
                            color: GfColors.textDim))
                    : const Icon(Icons.fitness_center,
                        color: GfColors.textDim),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(def?.name(ko) ?? it.exerciseId,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                          fontSize: 15, fontWeight: FontWeight.w800)),
                  Text(how,
                      style: const TextStyle(
                          color: GfColors.textDim, fontSize: 12)),
                ],
              ),
            ),
            Text(target,
                style: const TextStyle(
                    color: GfColors.neon,
                    fontSize: 15,
                    fontWeight: FontWeight.w900)),
          ],
        ),
      ),
    );
  }
}
