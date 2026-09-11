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
/// * **push** — every local save is also written up. Failures are swallowed
///   (and logged): a dropped connection must never lose the local save.
/// * **pull** — on launch and right after sign-in, the user's rows come down
///   and replace the local copies. While the app is in development Supabase
///   is treated as the source of truth; once real users are on it this
///   becomes a merge.
///
/// Nothing happens when nobody is signed in.
class SyncService {
  SyncService._();

  static SupabaseClient get _db => Supabase.instance.client;

  static String? get _uid => AuthService.currentUser?.id;

  static Future<void> _guard(String what, Future<void> Function() job) async {
    if (_uid == null) return;
    try {
      await job();
    } catch (e) {
      debugPrint('[sync] $what failed: $e');
    }
  }

  // ---------------- push ----------------

  static Future<void> pushProfile(UserProfile p) => _guard('profile', () async {
        await _db.from('profiles').upsert({
          'user_id': _uid,
          'data': p.toJson(),
          'updated_at': DateTime.now().toIso8601String(),
        });
      });

  /// Saves the schedule in effect and appends it to the change history with a
  /// short [reason] ("created", "swapped today", "makeup added", ...).
  static Future<void> pushSchedule(TrainingSchedule s, {required String reason}) =>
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

  static Future<void> deleteSchedule() => _guard('schedule delete', () async {
        await _db.from('schedules').delete().eq('user_id', _uid!);
      });

  static Future<void> pushLog(PerformanceLog log) => _guard('log', () async {
        await _db.from('performance_logs').upsert({
          'user_id': _uid,
          'date_key': log.dateKey,
          'data': log.toJson(),
          'updated_at': DateTime.now().toIso8601String(),
        });
      });

  static Future<void> deleteLog(String dateKey) => _guard('log delete', () async {
        await _db
            .from('performance_logs')
            .delete()
            .eq('user_id', _uid!)
            .eq('date_key', dateKey);
      });

  static Future<void> pushSession(WorkoutSession s) => _guard('session', () async {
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
  final List<PerformanceLog> logs;
  final List<WorkoutSession> sessions;

  const RemoteSnapshot({
    required this.profile,
    required this.schedule,
    required this.logs,
    required this.sessions,
  });

  bool get isEmpty =>
      profile == null && schedule == null && logs.isEmpty && sessions.isEmpty;
}
