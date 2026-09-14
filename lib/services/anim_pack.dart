import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'update_service.dart';

/// The exercise animations (`anim.webp` loops) are not bundled with the app —
/// 80 of them weigh 30-odd MB — but downloaded one exercise at a time from the
/// public releases repo the first time its big illustration is shown, then
/// kept in the app's support directory. `tools/art/publish_anims.py` uploads
/// them as `anim-<id>.webp` next to an `anim-manifest.json` whose `rev` goes
/// up on every publish; a newer rev clears the cache so re-drawn exercises are
/// fetched again.
///
/// Everything here degrades to "show the still thumbnail": no network, no
/// pack, a failed download — the guide still works.
class AnimPack {
  AnimPack._();
  static final AnimPack instance = AnimPack._();

  static const _base =
      'https://github.com/${UpdateService.repo}/releases/download/latest';
  static const _revFile = 'rev';

  Directory? _dir;
  final Set<String> _local = {};
  final Set<String> _inFlight = {};
  final Set<String> _failed = {};
  int _rev = 0;
  Future<void>? _revCheck;

  /// Bumps whenever a file lands or the cache is cleared; widgets listen to it.
  final ValueNotifier<int> revision = ValueNotifier(0);

  /// (done, total) while [fetchAll] runs; null otherwise.
  final ValueNotifier<(int, int)?> bulkProgress = ValueNotifier(null);

  bool get ready => _dir != null;
  int get localCount => _local.length;
  int get rev => _rev;

  /// Scans the cache directory. Cheap; call once at startup.
  Future<void> init() async {
    if (_dir != null) return;
    final root = await getApplicationSupportDirectory();
    final dir = Directory('${root.path}${Platform.pathSeparator}anim');
    await dir.create(recursive: true);
    _dir = dir;
    final revFile = File('${dir.path}${Platform.pathSeparator}$_revFile');
    if (await revFile.exists()) {
      _rev = int.tryParse((await revFile.readAsString()).trim()) ?? 0;
    }
    await for (final f in dir.list()) {
      final name = f.uri.pathSegments.last;
      if (f is File && name.endsWith('.webp')) {
        _local.add(name.substring(0, name.length - 5));
      }
    }
    revision.value++;
    // in the background: a re-published pack wipes the stale loops, and the
    // widgets showing them re-fetch on the revision bump
    _revCheck = refreshRev();
  }

  File _fileFor(String exerciseId) =>
      File('${_dir!.path}${Platform.pathSeparator}$exerciseId.webp');

  /// The cached loop, or null when it has not been downloaded (yet).
  File? local(String exerciseId) =>
      _dir != null && _local.contains(exerciseId) ? _fileFor(exerciseId) : null;

  bool isFetching(String exerciseId) => _inFlight.contains(exerciseId);
  bool hasFailed(String exerciseId) => _failed.contains(exerciseId);

  static Uri fileUrl(String exerciseId) =>
      Uri.parse('$_base/anim-$exerciseId.webp');

  /// Downloads one loop if it is not cached. Concurrent calls for the same
  /// exercise collapse into one request. Returns the file, or null on failure.
  Future<File?> fetch(String exerciseId) async {
    if (_dir == null) return null;
    final have = local(exerciseId);
    if (have != null) return have;
    if (_inFlight.contains(exerciseId)) return null;
    _inFlight.add(exerciseId);
    _failed.remove(exerciseId);
    revision.value++;
    try {
      // once per app session: a re-published pack invalidates what we hold
      await (_revCheck ??= refreshRev());
      final again = local(exerciseId);
      if (again != null) return again;
      final bytes = await _get(fileUrl(exerciseId));
      if (!_looksLikeWebp(bytes)) throw const FormatException('not a WebP');
      final tmp = File('${_fileFor(exerciseId).path}.part');
      await tmp.writeAsBytes(bytes, flush: true);
      await tmp.rename(_fileFor(exerciseId).path);
      _local.add(exerciseId);
      return _fileFor(exerciseId);
    } catch (_) {
      _failed.add(exerciseId);
      return null;
    } finally {
      _inFlight.remove(exerciseId);
      revision.value++;
    }
  }

  /// Fetches the manifest and, when its rev is newer than the cache's, wipes
  /// the cache; then downloads every listed loop that is missing.
  /// Reports progress through [bulkProgress]. Returns the number of failures.
  Future<int> fetchAll(Iterable<String> exerciseIds) async {
    if (_dir == null || bulkProgress.value != null) return 0;
    final ids = exerciseIds.toList();
    bulkProgress.value = (0, ids.length);
    var failures = 0;
    try {
      _revCheck = refreshRev();
      await _revCheck;
      for (var i = 0; i < ids.length; i++) {
        if (local(ids[i]) == null && await fetch(ids[i]) == null) failures++;
        bulkProgress.value = (i + 1, ids.length);
      }
    } finally {
      bulkProgress.value = null;
    }
    return failures;
  }

  /// Reads the published manifest; clears the cache when the pack was
  /// re-published since these files were downloaded.
  Future<void> refreshRev() async {
    if (_dir == null) return;
    try {
      final raw = await _get(Uri.parse('$_base/anim-manifest.json'));
      final m = json.decode(utf8.decode(raw)) as Map<String, dynamic>;
      final rev = (m['rev'] as num?)?.toInt() ?? 0;
      if (rev > _rev) {
        await clear();
        _rev = rev;
        await File('${_dir!.path}${Platform.pathSeparator}$_revFile')
            .writeAsString('$rev');
      }
    } catch (_) {
      // offline: keep what we have
    }
  }

  Future<void> clear() async {
    if (_dir == null) return;
    await for (final f in _dir!.list()) {
      if (f is File && f.path.endsWith('.webp')) await f.delete();
    }
    _local.clear();
    _failed.clear();
    revision.value++;
  }

  static bool _looksLikeWebp(List<int> b) =>
      b.length > 16 &&
      b[0] == 0x52 && b[1] == 0x49 && b[2] == 0x46 && b[3] == 0x46 && // RIFF
      b[8] == 0x57 && b[9] == 0x45 && b[10] == 0x42 && b[11] == 0x50; // WEBP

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
}
