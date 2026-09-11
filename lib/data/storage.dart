import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../models/schedule.dart';
import '../services/sync_service.dart';

/// Local persistence: profile + plan in SharedPreferences, sessions and pose
/// recordings as files under app documents.
///
/// Every save also goes up to Supabase when someone is signed in (see
/// [SyncService]); `sync: false` is used when applying data that just came
/// *down* from Supabase, so it is not echoed straight back.
class Storage {
  static const _kProfile = 'profile';
  static const _kPlan = 'plan';
  static const _kLang = 'lang';
  static const _kSchedule = 'acsmSchedule';

  static Future<UserProfile?> loadProfile() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kProfile);
    if (raw == null) return null;
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<void> saveProfile(UserProfile p, {bool sync = true}) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kProfile, jsonEncode(p.toJson()));
    if (sync) unawaited(SyncService.pushProfile(p));
  }

  static Future<WorkoutPlan?> loadPlan() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kPlan);
    if (raw == null) return null;
    return WorkoutPlan.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<void> savePlan(WorkoutPlan plan) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kPlan, jsonEncode(plan.toJson()));
  }

  static Future<String> loadLang() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kLang) ?? 'ko';
  }

  static Future<void> saveLang(String lang) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kLang, lang);
  }

  // ---------- sessions ----------

  static Future<Directory> _sessionsDir() async {
    final doc = await getApplicationDocumentsDirectory();
    final dir = Directory('${doc.path}${Platform.pathSeparator}sessions');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<Directory> posesDir() async {
    final doc = await getApplicationDocumentsDirectory();
    final dir = Directory('${doc.path}${Platform.pathSeparator}poses');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<void> saveSession(WorkoutSession s, {bool sync = true}) async {
    final dir = await _sessionsDir();
    final f = File('${dir.path}${Platform.pathSeparator}${s.id}.json');
    await f.writeAsString(jsonEncode(s.toJson()));
    if (sync) unawaited(SyncService.pushSession(s));
  }

  static Future<List<WorkoutSession>> loadSessions() async {
    final dir = await _sessionsDir();
    final out = <WorkoutSession>[];
    await for (final e in dir.list()) {
      if (e is File && e.path.endsWith('.json')) {
        try {
          out.add(WorkoutSession.fromJson(
              jsonDecode(await e.readAsString()) as Map<String, dynamic>));
        } catch (_) {
          // skip corrupt file
        }
      }
    }
    out.sort((a, b) => b.date.compareTo(a.date));
    return out;
  }

  /// Recent sessions (newest first) within [days].
  static Future<List<WorkoutSession>> recentSessions({int days = 14}) async {
    final all = await loadSessions();
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return all.where((s) => s.date.isAfter(cutoff)).toList();
  }

  // ---------- ACSM schedule ----------

  static Future<TrainingSchedule?> loadSchedule() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kSchedule);
    if (raw == null) return null;
    try {
      return TrainingSchedule.fromJson(
          jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  /// [reason] is recorded in the schedule change history on Supabase.
  static Future<void> saveSchedule(
    TrainingSchedule s, {
    String reason = 'updated',
    bool sync = true,
  }) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kSchedule, jsonEncode(s.toJson()));
    if (sync) unawaited(SyncService.pushSchedule(s, reason: reason));
  }

  static Future<void> clearSchedule({bool sync = true}) async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kSchedule);
    if (sync) unawaited(SyncService.deleteSchedule());
  }

  // ---------- performance logs ----------

  static Future<Directory> _logsDir() async {
    final doc = await getApplicationDocumentsDirectory();
    final dir = Directory('${doc.path}${Platform.pathSeparator}schedule_logs');
    if (!await dir.exists()) await dir.create(recursive: true);
    return dir;
  }

  static Future<void> saveLog(PerformanceLog log, {bool sync = true}) async {
    final dir = await _logsDir();
    final f = File('${dir.path}${Platform.pathSeparator}${log.dateKey}.json');
    await f.writeAsString(jsonEncode(log.toJson()));
    if (sync) unawaited(SyncService.pushLog(log));
  }

  static Future<PerformanceLog?> loadLog(DateTime date) async {
    final dir = await _logsDir();
    final f = File(
        '${dir.path}${Platform.pathSeparator}${PerformanceLog.keyFor(date)}.json');
    if (!await f.exists()) return null;
    try {
      return PerformanceLog.fromJson(
          jsonDecode(await f.readAsString()) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> deleteLog(DateTime date) async {
    final dir = await _logsDir();
    final key = PerformanceLog.keyFor(date);
    final f = File('${dir.path}${Platform.pathSeparator}$key.json');
    if (await f.exists()) await f.delete();
    unawaited(SyncService.deleteLog(key));
  }

  /// All performance logs, newest first.
  static Future<List<PerformanceLog>> loadLogs() async {
    final dir = await _logsDir();
    final out = <PerformanceLog>[];
    await for (final e in dir.list()) {
      if (e is File && e.path.endsWith('.json')) {
        try {
          out.add(PerformanceLog.fromJson(
              jsonDecode(await e.readAsString()) as Map<String, dynamic>));
        } catch (_) {
          // skip corrupt file
        }
      }
    }
    out.sort((a, b) => b.date.compareTo(a.date));
    return out;
  }

  static Future<List<PerformanceLog>> recentLogs({int days = 28}) async {
    final all = await loadLogs();
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return all.where((l) => l.date.isAfter(cutoff)).toList();
  }

  // ---------- Supabase ----------

  /// Pulls the signed-in user's records and makes them the local copy.
  ///
  /// During development Supabase wins: whatever it holds replaces what is on
  /// the device. The one exception is a first sign-in against an empty
  /// account — then the device's records are pushed *up* instead of being
  /// wiped, so nothing collected so far is lost.
  ///
  /// Returns false when signed out or offline; local data is left untouched.
  static Future<bool> syncDown() async {
    final remote = await SyncService.pull();
    if (remote == null) return false;

    if (remote.isEmpty) {
      await _seedRemoteFromLocal();
      return true;
    }

    if (remote.profile != null) {
      await saveProfile(remote.profile!, sync: false);
    }
    if (remote.schedule != null) {
      await saveSchedule(remote.schedule!, sync: false);
    } else {
      await clearSchedule(sync: false);
    }

    final logsDir = await _logsDir();
    await for (final e in logsDir.list()) {
      if (e is File && e.path.endsWith('.json')) await e.delete();
    }
    for (final log in remote.logs) {
      await saveLog(log, sync: false);
    }

    final sessionsDir = await _sessionsDir();
    await for (final e in sessionsDir.list()) {
      if (e is File && e.path.endsWith('.json')) await e.delete();
    }
    for (final s in remote.sessions) {
      await saveSession(s, sync: false);
    }
    return true;
  }

  static Future<void> _seedRemoteFromLocal() async {
    final profile = await loadProfile();
    if (profile != null) await SyncService.pushProfile(profile);
    final schedule = await loadSchedule();
    if (schedule != null) {
      await SyncService.pushSchedule(schedule, reason: 'first sync');
    }
    for (final log in await loadLogs()) {
      await SyncService.pushLog(log);
    }
    for (final s in await loadSessions()) {
      await SyncService.pushSession(s);
    }
  }
}
