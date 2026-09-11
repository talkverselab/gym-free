import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/models.dart';
import '../models/schedule.dart';
import 'auth_service.dart';

/// Mirrors the local records to Supabase, per signed-in user.
///
/// The device stays the working copy — every screen reads local storage, so
/// the app keeps working offline. Supabase is the durable copy:
///
/// * **push** — every local save is also written up. Each call reports
///   whether it arrived; [Storage] keeps the change in an outbox until it
///   does, so a save made offline is sent later rather than lost.
/// * **pull** — on launch and right after sign-in, the outbox is flushed
///   first and only then do the user's rows come down and replace the local
///   copies. While the app is in development Supabase is the source of truth;
///   once real users are on it this becomes a merge.
///
/// Nothing is sent while nobody is signed in; those changes wait in the
/// outbox and go up at the next sign-in.
class SyncService {
  SyncService._();

  static SupabaseClient get _db => Supabase.instance.client;

  static String? get _uid => AuthService.currentUser?.id;

  static bool get signedIn => _uid != null;

  /// Runs one upload. True only when it reached Supabase — the caller keeps
  /// the change queued otherwise, so nothing is lost to a dropped connection.
  static Future<bool> _guard(String what, Future<void> Function() job) async {
    if (_uid == null) return false;
    try {
      await job();
      return true;
    } catch (e) {
      debugPrint('[sync] $what failed: $e');
      return false;
    }
  }

  // ---------------- push ----------------

  static Future<bool> pushProfile(UserProfile p) => _guard('profile', () async {
        await _db.from('profiles').upsert({
          'user_id': _uid,
          'data': p.toJson(),
          'updated_at': DateTime.now().toIso8601String(),
        });
      });

  /// Saves the schedule in effect and appends it to the change history with a
  /// short [reason] ("created", "swapped today", "makeup added", ...).
  static Future<bool> pushSchedule(TrainingSchedule s, {required String reason}) =>
      _guard('schedule', () async {
        final data = s.toJson();
        await _db.from('schedules').upsert({
          'user_id': _uid,
          'data': data,
          'updated_at': DateTime.now().toIso8601String(),
        });
        await _db.from('schedule_changes').insert({
          'user_id': _uid,
          'reason': reason,
          'data': data,
        });
      });

  static Future<bool> pushPrefs(ExercisePrefs p) => _guard('prefs', () async {
        await _db.from('exercise_prefs').upsert({
          'user_id': _uid,
          'data': p.toJson(),
          'updated_at': DateTime.now().toIso8601String(),
        });
      });

  static Future<bool> deleteSchedule() => _guard('schedule delete', () async {
        await _db.from('schedules').delete().eq('user_id', _uid!);
      });

  static Future<bool> pushLog(PerformanceLog log) => _guard('log', () async {
        await _db.from('performance_logs').upsert({
          'user_id': _uid,
          'date_key': log.dateKey,
          'data': log.toJson(),
          'updated_at': DateTime.now().toIso8601String(),
        });
      });

  static Future<bool> deleteLog(String dateKey) => _guard('log delete', () async {
        await _db
            .from('performance_logs')
            .delete()
            .eq('user_id', _uid!)
            .eq('date_key', dateKey);
      });

  static Future<bool> pushSession(WorkoutSession s) => _guard('session', () async {
        await _db.from('workout_sessions').upsert({
          'user_id': _uid,
          'id': s.id,
          'session_at': s.date.toIso8601String(),
          'data': s.toJson(),
          'updated_at': DateTime.now().toIso8601String(),
        });
      });

  // ---------------- pull ----------------

  /// Everything the signed-in user has in Supabase. Null when signed out or
  /// unreachable, so the caller keeps its local data untouched.
  static Future<RemoteSnapshot?> pull() async {
    final uid = _uid;
    if (uid == null) return null;
    try {
      final profile = await _db
          .from('profiles')
          .select('data')
          .eq('user_id', uid)
          .maybeSingle();
      final schedule = await _db
          .from('schedules')
          .select('data')
          .eq('user_id', uid)
          .maybeSingle();
      // the prefs table may not exist yet on an older project: not fatal
      Map<String, dynamic>? prefs;
      try {
        prefs = await _db
            .from('exercise_prefs')
            .select('data')
            .eq('user_id', uid)
            .maybeSingle();
      } catch (e) {
        debugPrint('[sync] prefs pull skipped: $e');
      }
      final logs =
          await _db.from('performance_logs').select('data').eq('user_id', uid);
      final sessions =
          await _db.from('workout_sessions').select('data').eq('user_id', uid);

      return RemoteSnapshot(
        profile: profile == null
            ? null
            : UserProfile.fromJson(profile['data'] as Map<String, dynamic>),
        schedule: schedule == null
            ? null
            : TrainingSchedule.fromJson(
                schedule['data'] as Map<String, dynamic>),
        prefs: prefs == null
            ? null
            : ExercisePrefs.fromJson(prefs['data'] as Map<String, dynamic>),
        logs: [
          for (final r in logs)
            PerformanceLog.fromJson(r['data'] as Map<String, dynamic>)
        ],
        sessions: [
          for (final r in sessions)
            WorkoutSession.fromJson(r['data'] as Map<String, dynamic>)
        ],
      );
    } catch (e) {
      debugPrint('[sync] pull failed: $e');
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
