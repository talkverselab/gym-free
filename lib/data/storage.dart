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
/// Every save also goes up to the server (see [SyncService]). A change is first
/// written to an outbox and only crossed off once the upload succeeds, so a
/// save made offline — or before signing in — is sent the next time the app
/// can reach the server, and is never overwritten by an older copy coming down.
/// `sync: false` is for data that just came *down*, so it is not echoed back.
class Storage {
  static const _kProfile = 'profile';
  static const _kPlan = 'plan';
  static const _kLang = 'lang';
  static const _kSchedule = 'acsmSchedule';
  static const _kOutbox = 'syncOutbox';
  static const _kPrivacy = 'sessionPrivacy';
  static const _kPrefs = 'exercisePrefs';
  static const _kFront = 'sessionFrontCamera';
  static const _kZoom = 'sessionZoom';
  static const _kCountPocket = 'sessionCountPocket';

  static Future<bool> loadFrontCamera() async =>
      (await SharedPreferences.getInstance()).getBool(_kFront) ?? true;

  static Future<void> saveFrontCamera(bool front) async =>
      (await SharedPreferences.getInstance()).setBool(_kFront, front);

  /// How the last session counted: false = camera (the first-run default),
  /// true = phone in the pocket. The briefing offers it first.
  static const _kDevMenu = 'devMenu';

  /// The hidden developer menu, once opened from the app version.
  static Future<bool> loadDevMenu() async =>
      (await SharedPreferences.getInstance()).getBool(_kDevMenu) ?? false;

  static Future<void> saveDevMenu(bool on) async =>
      (await SharedPreferences.getInstance()).setBool(_kDevMenu, on);

  /// Developer trial: run the MediaPipe pose engine instead of ML Kit.
  static Future<bool> loadPoseEngineTrial() async =>
      (await SharedPreferences.getInstance()).getBool('poseEngineTrial') ??
      false;

  static Future<void> savePoseEngineTrial(bool on) async =>
      (await SharedPreferences.getInstance()).setBool('poseEngineTrial', on);

  static Future<bool> loadCountPocket() async =>
      (await SharedPreferences.getInstance()).getBool(_kCountPocket) ?? false;

  static Future<void> saveCountPocket(bool pocket) async =>
      (await SharedPreferences.getInstance()).setBool(_kCountPocket, pocket);

  /// Null until the user has touched the zoom.
  static Future<double?> loadZoom() async =>
      (await SharedPreferences.getInstance()).getDouble(_kZoom);

  static Future<void> saveZoom(double z) async =>
      (await SharedPreferences.getInstance()).setDouble(_kZoom, z);

  static Future<ExercisePrefs> loadExercisePrefs() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kPrefs);
    if (raw == null) return const ExercisePrefs();
    try {
      return ExercisePrefs.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const ExercisePrefs();
    }
  }

  static Future<void> saveExercisePrefs(ExercisePrefs p,
      {bool sync = true}) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kPrefs, jsonEncode(p.toJson()));
    if (sync) unawaited(_send('prefs', () => SyncService.pushPrefs(p)));
  }

  /// Session preview shows a body silhouette instead of the camera image.
  /// On by default: the app never keeps video, so the silhouette is the
  /// honest default and the camera image is the thing you opt into.
  static Future<bool> loadPrivacyMode() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getBool(_kPrivacy) ?? true;
  }

  static Future<void> savePrivacyMode(bool on) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setBool(_kPrivacy, on);
  }

  // ---------- outbox ----------

  static Future<List<String>> _outbox() async {
    final sp = await SharedPreferences.getInstance();
    return sp.getStringList(_kOutbox) ?? const [];
  }

  static Future<void> _queue(String key) async {
    final sp = await SharedPreferences.getInstance();
    final keys = {...(sp.getStringList(_kOutbox) ?? const <String>[]), key};
    // a delete supersedes a pending upload of the same log, and vice versa
    if (key.startsWith('log:')) keys.remove('dellog:${key.substring(4)}');
    if (key.startsWith('dellog:')) keys.remove('log:${key.substring(7)}');
    await sp.setStringList(_kOutbox, keys.toList());
  }

  static Future<void> _done(String key) async {
    final sp = await SharedPreferences.getInstance();
    final keys = (sp.getStringList(_kOutbox) ?? const <String>[]).toList()
      ..remove(key);
    await sp.setStringList(_kOutbox, keys);
  }

  /// Queue the change, try to send it, cross it off if it arrived.
  static Future<void> _send(String key, Future<bool> Function() push) async {
    await _queue(key);
    if (await push()) await _done(key);
  }

  /// Changes still waiting to reach the server.
  static Future<int> pendingSyncCount() async => (await _outbox()).length;

  /// Re-sends everything queued, from the current local copy. True when the
  /// outbox is empty afterwards.
  static Future<bool> flushOutbox() async {
    for (final key in await _outbox()) {
      bool ok;
      if (key == 'profile') {
        final p = await loadProfile();
        ok = p == null || await SyncService.pushProfile(p);
      } else if (key == 'schedule') {
        final sch = await loadSchedule();
        ok = sch == null
            ? await SyncService.deleteSchedule()
            : await SyncService.pushSchedule(sch, reason: 'offline sync');
      } else if (key.startsWith('log:')) {
        final dk = key.substring(4);
        final log = await _loadLogByKey(dk);
        ok = log == null
            ? await SyncService.deleteLog(dk)
            : await SyncService.pushLog(log);
      } else if (key.startsWith('dellog:')) {
        ok = await SyncService.deleteLog(key.substring(7));
      } else if (key == 'prefs') {
        ok = await SyncService.pushPrefs(await loadExercisePrefs());
      } else if (key.startsWith('session:')) {
        final id = key.substring(8);
        final match = (await loadSessions()).where((x) => x.id == id);
        ok = match.isEmpty || await SyncService.pushSession(match.first);
      } else {
        ok = true; // unknown key from an older build: drop it
      }
      if (ok) await _done(key);
    }
    return (await _outbox()).isEmpty;
  }

  static Future<UserProfile?> loadProfile() async {
    final sp = await SharedPreferences.getInstance();
    final raw = sp.getString(_kProfile);
    if (raw == null) return null;
    return UserProfile.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  static Future<void> saveProfile(UserProfile p, {bool sync = true}) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kProfile, jsonEncode(p.toJson()));
    if (sync) unawaited(_send('profile', () => SyncService.pushProfile(p)));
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

  /// The saved language, or [fallback] (the phone's language at first run).
  static Future<String> loadLang({String fallback = 'ko'}) async {
    final sp = await SharedPreferences.getInstance();
    return sp.getString(_kLang) ?? fallback;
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
    if (sync) {
      unawaited(_send('session:${s.id}', () => SyncService.pushSession(s)));
    }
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

  /// [reason] is recorded in the schedule change history on the server.
  static Future<void> saveSchedule(
    TrainingSchedule s, {
    String reason = 'updated',
    bool sync = true,
  }) async {
    final sp = await SharedPreferences.getInstance();
    await sp.setString(_kSchedule, jsonEncode(s.toJson()));
    if (sync) {
      unawaited(_send(
          'schedule', () => SyncService.pushSchedule(s, reason: reason)));
    }
  }

  static Future<void> clearSchedule({bool sync = true}) async {
    final sp = await SharedPreferences.getInstance();
    await sp.remove(_kSchedule);
    if (sync) unawaited(_send('schedule', SyncService.deleteSchedule));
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
    if (sync) {
      unawaited(_send('log:${log.dateKey}', () => SyncService.pushLog(log)));
    }
  }

  static Future<PerformanceLog?> loadLog(DateTime date) =>
      _loadLogByKey(PerformanceLog.keyFor(date));

  static Future<PerformanceLog?> _loadLogByKey(String dateKey) async {
    final dir = await _logsDir();
    final f = File('${dir.path}${Platform.pathSeparator}$dateKey.json');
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
    unawaited(_send('dellog:$key', () => SyncService.deleteLog(key)));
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

  // ---------- server sync ----------

  /// Pulls the signed-in user's records and makes them the local copy.
  ///
  /// During development the server wins: whatever it holds replaces what is on
  /// the device. The one exception is a first sign-in against an empty
  /// account — then the device's records are pushed *up* instead of being
  /// wiped, so nothing collected so far is lost.
  ///
  /// Returns false when signed out or offline; local data is left untouched.
  static Future<bool> syncDown() async {
    if (!SyncService.signedIn) return false;
    // Send anything saved offline first. If that fails, pulling would replace
    // those changes with an older copy, so keep the device's data instead.
    if (!await flushOutbox()) return false;

    final remote = await SyncService.pull();
    if (remote == null) return false;

    if (remote.isEmpty) {
      await _seedRemoteFromLocal();
      return true;
    }

    if (remote.profile != null) {
      await saveProfile(remote.profile!, sync: false);
    }
    if (remote.prefs != null) {
      await saveExercisePrefs(remote.prefs!, sync: false);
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
    final prefs = await loadExercisePrefs();
    if (prefs.score.isNotEmpty) await SyncService.pushPrefs(prefs);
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
