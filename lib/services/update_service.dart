import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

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

  Future<InstallResult> install(String path) async {
    final r = await _channel.invokeMethod<String>('installApk', {'path': path});
    return switch (r) {
      'need_permission' => InstallResult.needPermission,
      'missing' => InstallResult.missing,
      _ => InstallResult.started,
    };
  }
}
