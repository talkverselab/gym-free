import 'package:flutter/foundation.dart';

import '../models/models.dart';
import '../models/schedule.dart';
import 'api_client.dart';
import 'auth_service.dart';

/// Mirrors the local records to the Gym Free API (D1 `gymfree-db`), per
/// signed-in user.
///
/// The device stays the working copy — every screen reads local storage, so
/// the app keeps working offline. The server is the durable copy:
///
/// * **push** — every local save is also written up. Each call reports
///   whether it arrived; [Storage] keeps the change in an outbox until it
///   does, so a save made offline is sent later rather than lost.
/// * **pull** — on launch and right after sign-in, the outbox is flushed
///   first and only then do the user's rows come down and replace the local
///   copies. While the app is in development the server is the source of truth;
///   once real users are on it this becomes a merge.
///
/// Nothing is sent while nobody is signed in; those changes wait in the
/// outbox and go up at the next sign-in.
class SyncService {
  SyncService._();

  static String? get _uid => AuthService.currentUser?.id;

  static bool get signedIn => _uid != null;

  /// Runs one upload. True only when it reached the server — the caller keeps
  /// the change queued otherwise, so nothing is lost to a dropped connection.
  static Future<bool> _guard(String what, Future<void> Function() job) async {
    if (_uid == null) return false;
    try {
      await job();
      return true;
    } catch (e) {
      debugPrint('[sync] $what failed: $e');
      await _dropDeadToken(e);
      return false;
    }
  }

  /// A 401 means the token was revoked: forget it so the next launch signs in
  /// again instead of failing every sync quietly.
  static Future<void> _dropDeadToken(Object e) async {
    if (e is ApiException && e.status == 401) await AuthService.signOut();
  }

  // ---------------- push ----------------

  static Future<bool> pushProfile(UserProfile p) => _guard('profile',
      () => ApiClient.call('PUT', '/me/profile', body: {'data': p.toJson()}));

  /// Saves the schedule in effect and appends it to the change history with a
  /// short [reason] ("created", "swapped today", "makeup added", ...).
  static Future<bool> pushSchedule(TrainingSchedule s, {required String reason}) =>
      _guard(
          'schedule',
          () => ApiClient.call('PUT', '/me/schedule',
              body: {'data': s.toJson(), 'reason': reason}));

  static Future<bool> pushPrefs(ExercisePrefs p) => _guard('prefs',
      () => ApiClient.call('PUT', '/me/prefs', body: {'data': p.toJson()}));

  static Future<bool> deleteSchedule() => _guard(
      'schedule delete', () => ApiClient.call('DELETE', '/me/schedule'));

  static Future<bool> pushLog(PerformanceLog log) => _guard(
      'log',
      () => ApiClient.call('PUT', '/me/logs/${Uri.encodeComponent(log.dateKey)}',
          body: {'data': log.toJson()}));

  static Future<bool> deleteLog(String dateKey) => _guard(
      'log delete',
      () => ApiClient.call(
          'DELETE', '/me/logs/${Uri.encodeComponent(dateKey)}'));

  static Future<bool> pushSession(WorkoutSession s) => _guard(
      'session',
      () => ApiClient.call('PUT', '/me/sessions/${Uri.encodeComponent(s.id)}',
          body: {'session_at': s.date.toIso8601String(), 'data': s.toJson()}));

  // ---------------- pull ----------------

  /// Everything the signed-in user has on the server. Null when signed out or
  /// unreachable, so the caller keeps its local data untouched.
  static Future<RemoteSnapshot?> pull() async {
    final uid = _uid;
    if (uid == null) return null;
    try {
      final r = await ApiClient.call('GET', '/me/all') as Map;
      Map<String, dynamic>? obj(Object? v) =>
          v == null ? null : Map<String, dynamic>.from(v as Map);
      final profile = obj(r['profile']);
      final schedule = obj(r['schedule']);
      final prefs = obj(r['prefs']);
      return RemoteSnapshot(
        profile: profile == null ? null : UserProfile.fromJson(profile),
        schedule: schedule == null ? null : TrainingSchedule.fromJson(schedule),
        prefs: prefs == null ? null : ExercisePrefs.fromJson(prefs),
        logs: [
          for (final v in r['logs'] as List) PerformanceLog.fromJson(obj(v)!)
        ],
        sessions: [
          for (final v in r['sessions'] as List)
            WorkoutSession.fromJson(obj(v)!)
        ],
      );
    } catch (e) {
      debugPrint('[sync] pull failed: $e');
      await _dropDeadToken(e);
      return null;
    }
  }
}

class RemoteSnapshot {
  final UserProfile? profile;
  final TrainingSchedule? schedule;
  final ExercisePrefs? prefs;
  final List<PerformanceLog> logs;
  final List<WorkoutSession> sessions;

  const RemoteSnapshot({
    required this.profile,
    required this.schedule,
    this.prefs,
    required this.logs,
    required this.sessions,
  });

  bool get isEmpty =>
      profile == null &&
      schedule == null &&
      prefs == null &&
      logs.isEmpty &&
      sessions.isEmpty;
}
