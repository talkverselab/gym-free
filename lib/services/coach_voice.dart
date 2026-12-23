import 'dart:io';

import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/strings.dart';

/// The voice coach: speaks the move's summary, reminder cues and form
/// corrections. Shares the phone's speech engine with the rep count; while a
/// coach line is being said the count stays quiet so the two never talk over
/// each other (the count is on screen anyway).
class CoachVoice {
  CoachVoice._();

  static const _kOn = 'voice.coach';
  static FlutterTts? _tts;
  static bool on = true;
  static bool _loaded = false;
  static DateTime _busyUntil = DateTime.fromMillisecondsSinceEpoch(0);

  /// A coach line is still being spoken.
  static bool get busy => DateTime.now().isBefore(_busyUntil);

  static Future<bool> load() async {
    if (!_loaded) {
      final sp = await SharedPreferences.getInstance();
      on = sp.getBool(_kOn) ?? true;
      _loaded = true;
    }
    return on;
  }

  static Future<void> save(bool value) async {
    on = value;
    _loaded = true;
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_kOn, value);
    if (!value) await stop();
  }

  /// Roughly how long the engine takes to say [text].
  static Duration estimate(String text, {required bool ko}) {
    final perChar = ko ? 190 : 75; // ms; Korean syllable vs Latin letter
    return Duration(milliseconds: 500 + text.length * perChar);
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
    await t.setSpeechRate(Platform.isIOS ? 0.52 : 0.55);
    t.setCompletionHandler(() => _busyUntil = DateTime.now());
    return _tts = t;
  }

  /// Says [text]. A line already being spoken is finished first unless
  /// [interrupt] is set. Never throws.
  static Future<void> say(String? text, {bool interrupt = false}) async {
    if (!on || text == null || text.trim().isEmpty) return;
    if (busy && !interrupt) return;
    _busyUntil = DateTime.now().add(estimate(text, ko: S.isKo));
    try {
      final t = await _engine();
      await t.setLanguage(S.isKo ? 'ko-KR' : 'en-US');
      if (interrupt) await t.stop();
      await t.speak(text);
    } catch (_) {
      _busyUntil = DateTime.now();
    }
  }

  static Future<void> stop() async {
    _busyUntil = DateTime.now();
    try {
      await _tts?.stop();
    } catch (_) {}
  }
}
