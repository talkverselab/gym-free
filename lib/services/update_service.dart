import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Self-update over GitHub releases.
///
/// CI pushes two files to a rolling `latest` tag: the signed APK and a small
/// `latest.json` describing it. The app compares its own build number (set by
/// CI to the workflow run number, so it only ever grows) against the one in
/// that JSON, downloads the APK, and hands it to the system installer.
///
/// The source repo is private, so builds are published to a separate public
/// repo that holds nothing but the artifacts: the app fetches release assets
/// with no credentials, and shipping a token inside the APK would leak it.
class UpdateInfo {
  final String version;

  /// CI run number — higher means newer.
  final int build;
  final String sha;
  final String notes;
  final DateTime? builtAt;
  final int size;

  const UpdateInfo({
    required this.version,
    required this.build,
    this.sha = '',
    this.notes = '',
    this.builtAt,
    this.size = 0,
  });

  static UpdateInfo parse(String raw) {
    final j = json.decode(raw) as Map<String, dynamic>;
    return UpdateInfo(
      version: '${j['version'] ?? ''}',
      build: (j['build'] as num?)?.toInt() ?? 0,
      sha: '${j['sha'] ?? ''}',
      notes: '${j['notes'] ?? ''}',
      builtAt: DateTime.tryParse('${j['date'] ?? ''}')?.toLocal(),
      size: (j['size'] as num?)?.toInt() ?? 0,
    );
  }

  String get sizeText =>
      size <= 0 ? '' : '${(size / 1024 / 1024).toStringAsFixed(1)} MB';
}

enum InstallResult { started, needPermission, missing }

enum DownloadStatus { pending, running, paused, done, failed, unknown }

/// One DownloadManager job as the platform reports it.
class BackgroundDownload {
  final int id;
  final DownloadStatus status;
  final int received;
  final int total;
  final String? path;

  const BackgroundDownload({
    required this.id,
    required this.status,
    this.received = 0,
    this.total = -1,
    this.path,
  });

  static BackgroundDownload fromMap(Map<String, dynamic> m) => BackgroundDownload(
        id: (m['id'] as num?)?.toInt() ?? -1,
        status: switch (m['status']) {
          'pending' => DownloadStatus.pending,
          'running' => DownloadStatus.running,
          'paused' => DownloadStatus.paused,
          'done' => DownloadStatus.done,
          'failed' => DownloadStatus.failed,
          _ => DownloadStatus.unknown,
        },
        received: (m['received'] as num?)?.toInt() ?? 0,
        total: (m['total'] as num?)?.toInt() ?? -1,
        path: m['path'] as String?,
      );

  bool get inProgress =>
      status == DownloadStatus.pending ||
      status == DownloadStatus.running ||
      status == DownloadStatus.paused;
}

class UpdateService {
  UpdateService._();

  static final UpdateService instance = UpdateService._();

  /// Artifacts only — the source lives in the private `gym-free` repo.
  static const repo = 'talkverselab/gym-free-releases';
  static const _base = 'https://github.com/$repo/releases/download/latest';
  static const apkName = 'app-latest.apk';
  static const _channel = MethodChannel('gymfree/installer');

  static bool isNewer({required int current, required int latest}) =>
      latest > current;

  int _currentBuild = 0;
  String _currentVersion = '';

  int get currentBuild => _currentBuild;

  String get currentVersion => _currentVersion;

  String get currentText =>
      _currentVersion.isEmpty ? '—' : '$_currentVersion · build $_currentBuild';

  Future<void> loadCurrent() async {
    final info = await PackageInfo.fromPlatform();
    _currentVersion = info.version;
    _currentBuild = int.tryParse(info.buildNumber) ?? 0;
  }

  Future<UpdateInfo> fetchLatest() async {
    final raw = await _get(Uri.parse('$_base/latest.json'));
    return UpdateInfo.parse(utf8.decode(raw));
  }

  Future<List<int>> _get(Uri url) async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final res = await (await client.getUrl(url)).close();
      if (res.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${res.statusCode}', uri: url);
      }
      final out = <int>[];
      await for (final chunk in res) {
        out.addAll(chunk);
      }
      return out;
    } finally {
      client.close(force: true);
    }
  }

  /// Downloads the APK into the cache directory.
  /// [onProgress] reports (received, total) — total is -1 when unknown.
  Future<File> download({
    void Function(int received, int total)? onProgress,
  }) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}${Platform.pathSeparator}$apkName');
    if (await file.exists()) await file.delete();

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final res =
          await (await client.getUrl(Uri.parse('$_base/$apkName'))).close();
      if (res.statusCode != HttpStatus.ok) {
        throw HttpException('HTTP ${res.statusCode}');
      }
      final total = res.contentLength;
      var received = 0;
      final sink = file.openWrite();
      try {
        await for (final chunk in res) {
          received += chunk.length;
          sink.add(chunk);
          onProgress?.call(received, total);
        }
      } finally {
        await sink.close();
      }
      return file;
    } finally {
      client.close(force: true);
    }
  }

  // ---------------------------------------------------------------------
  // Background download (Android DownloadManager)
  //
  // The system does the transfer, so the user can leave this screen, switch
  // apps or lock the phone and the APK still arrives; a system notification
  // shows progress. We remember the job id so the update screen can pick the
  // job back up, and the activity forwards the "complete" broadcast so a
  // "ready to install" bar can appear on whatever screen is open.

  static const _prefKey = 'update.downloadId';
  static const _prefBuildKey = 'update.downloadBuild';

  /// Set when a background download finishes while the app is open.
  final ValueNotifier<BackgroundDownload?> completed = ValueNotifier(null);

  bool _channelBound = false;

  /// Hook the native → Dart callback once.
  void bindChannel() {
    if (_channelBound) return;
    _channelBound = true;
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'downloadComplete') {
        final s = BackgroundDownload.fromMap(
            Map<String, dynamic>.from(call.arguments as Map));
        if (s.status == DownloadStatus.done) completed.value = s;
      }
    });
  }

  /// Starts the system download and remembers its id. Returns the status
  /// right after enqueueing (usually pending).
  Future<BackgroundDownload> startBackgroundDownload(UpdateInfo info,
      {required String title, required String description}) async {
    final id = await _channel.invokeMethod<num>('startDownload', {
      'url': '$_base/$apkName',
      'fileName': apkName,
      'title': title,
      'description': description,
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_prefKey, id!.toInt());
    await prefs.setInt(_prefBuildKey, info.build);
    return backgroundStatus(id.toInt());
  }

  /// The job started earlier, if any — (id, build it was for).
  Future<(int, int)?> pendingBackgroundDownload() async {
    final prefs = await SharedPreferences.getInstance();
    final id = prefs.getInt(_prefKey);
    if (id == null) return null;
    return (id, prefs.getInt(_prefBuildKey) ?? 0);
  }

  Future<void> forgetBackgroundDownload() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefKey);
    await prefs.remove(_prefBuildKey);
  }

  Future<BackgroundDownload> backgroundStatus(int id) async {
    final m = await _channel
        .invokeMethod<Map<Object?, Object?>>('downloadStatus', {'id': id});
    return BackgroundDownload.fromMap(Map<String, dynamic>.from(m ?? {}));
  }

  Future<void> cancelBackgroundDownload(int id) async {
    await _channel.invokeMethod<void>('cancelDownload', {'id': id});
    await forgetBackgroundDownload();
  }

  Future<InstallResult> install(String path) async {
    final r = await _channel.invokeMethod<String>('installApk', {'path': path});
    return switch (r) {
      'need_permission' => InstallResult.needPermission,
      'missing' => InstallResult.missing,
      _ => InstallResult.started,
    };
  }
}
