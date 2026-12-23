import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../services/coach_voice.dart';
import '../services/count_voice.dart';

/// Label for a voice setting, for settings rows.
String voiceLabel(VoiceCount v) => S.t(switch (v) {
  VoiceCount.off => 'voiceOff',
  VoiceCount.all => 'voiceAll',
  VoiceCount.lastThree => 'voiceLast3',
  VoiceCount.lastOnly => 'voiceLast',
});

/// Counting defaults, kept out of the briefing (review 4.5): which rep
/// numbers are said out loud. Opened from the briefing's "change settings"
/// link and from the profile screen. Saves as soon as a row is tapped.
Future<void> showCountSettings(BuildContext context) async {
  var mode = await CountVoice.load();
  var coach = await CoachVoice.load();
  if (!context.mounted) return;
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: GfColors.surface,
    showDragHandle: true,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSheet) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 0, 8, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                child: Text(S.t('brVoice'), style: GfType.title2),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                child: Text(
                  S.t('brVoiceSub'),
                  style: GfType.label.copyWith(color: GfColors.textDim),
                ),
              ),
              SwitchListTile.adaptive(
                value: coach,
                activeThumbColor: GfColors.action,
                title: Text(S.t('coachVoice'), style: GfType.body),
                subtitle: Text(
                  S.t('coachVoiceSub'),
                  style: GfType.label.copyWith(color: GfColors.textDim),
                ),
                onChanged: (v) {
                  setSheet(() => coach = v);
                  CoachVoice.save(v);
                },
              ),
              RadioGroup<VoiceCount>(
                groupValue: mode,
                onChanged: (v) {
                  if (v == null) return;
                  setSheet(() => mode = v);
                  CountVoice.save(v);
                },
                child: Column(
                  children: [
                    for (final v in VoiceCount.values)
                      RadioListTile<VoiceCount>(
                        value: v,
                        activeColor: GfColors.action,
                        title: Text(voiceLabel(v), style: GfType.body),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
