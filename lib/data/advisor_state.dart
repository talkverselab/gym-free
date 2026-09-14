import 'package:shared_preferences/shared_preferences.dart';

/// The little the schedule advisor has to remember between runs.
class AdvisorState {
  static const _kLastDeload = 'advisor.lastDeload';

  static Future<DateTime?> lastDeload() async {
    final raw = (await SharedPreferences.getInstance()).getString(_kLastDeload);
    return raw == null ? null : DateTime.tryParse(raw);
  }

  static Future<void> markDeload(DateTime when) async =>
      (await SharedPreferences.getInstance())
          .setString(_kLastDeload, when.toIso8601String());
}
