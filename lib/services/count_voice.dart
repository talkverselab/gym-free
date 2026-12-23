import 'dart:io';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/strings.dart';
import 'coach_voice.dart';

/// Which rep numbers are said out loud.
enum VoiceCount { off, all, lastThree, lastOnly }

/// Says the rep count over whatever is already playing.
///
/// The music keeps going: on iOS the voice mixes with other audio and only
/// dips its volume while a number is spoken; on Android the speech engine
/// plays alongside without taking audio focus.
class CountVoice {
  CountVoice._();

  static const _kMode = 'voice.count';
  static FlutterTts? _tts;
  static VoiceCount mode = VoiceCount.off;
  static bool _loaded = false;

  static Future<VoiceCount> load() async {
    if (!_loaded) {
      final sp = await SharedPreferences.getInstance();
      final i = sp.getInt(_kMode) ?? 0;
      mode = VoiceCount.values[i.clamp(0, VoiceCount.values.length - 1)];
      _loaded = true;
    }
    return mode;
  }

  static Future<void> save(VoiceCount m) async {
    mode = m;
    _loaded = true;
    final sp = await SharedPreferences.getInstance();
    await sp.setInt(_kMode, m.index);
  }

  /// Whether rep [n] of [target] is one to say under [m].
  static bool speaks(VoiceCount m, int n, int target) {
    if (n <= 0) return false;
    switch (m) {
      case VoiceCount.off:
        return false;
      case VoiceCount.all:
        return true;
      case VoiceCount.lastThree:
        return target > 0 && n > target - 3 && n <= target;
      case VoiceCount.lastOnly:
        return target > 0 && n == target;
    }
  }

  static Future<FlutterTts> _engine() async {
    final existing = _tts;
    if (existing != null) return existing;
    final t = FlutterTts();
    if (Platform.isIOS) {
      await t.setSharedInstance(true);
      await t.setIosAudioCategory(
        IosTextToSpeechAudioCategory.playback,
        [
          IosTextToSpeechAudioCategoryOptions.mixWithOthers,
          IosTextToSpeechAudioCategoryOptions.duckOthers,
        ],
        IosTextToSpeechAudioMode.voicePrompt,
      );
    }
    await t.awaitSpeakCompletion(false);
    await t.setSpeechRate(Platform.isIOS ? 0.55 : 0.6);
    return _tts = t;
  }

  /// Says rep [n] if the chosen mode covers it. Never throws: a phone
  /// without a speech engine simply stays quiet.
  static Future<void> rep(int n, int target) async {
    if (!speaks(mode, n, target)) return;
    // the coach is mid-sentence: the number is on screen, let it finish
    if (CoachVoice.busy) return;
    try {
      final t = await _engine();
      await t.setLanguage(S.isKo ? 'ko-KR' : 'en-US');
      await t.stop(); // a fast rep cuts the previous number short
      await t.speak('$n');
    } catch (_) {}
  }

  static Future<void> stop() async {
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}
