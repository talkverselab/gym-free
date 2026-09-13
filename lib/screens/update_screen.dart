import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../services/update_service.dart';

enum _Stage { idle, checking, upToDate, available, downloading, ready }

/// Check the GitHub release, download the APK, hand it to the installer.
///
/// The download runs in the system DownloadManager, so leaving this screen
/// (or the app) does not stop it. Coming back picks the job up where it is;
/// a finished job shows the Install button straight away.
class UpdateScreen extends StatefulWidget {
  const UpdateScreen({super.key});

  @override
  State<UpdateScreen> createState() => _UpdateScreenState();
}

class _UpdateScreenState extends State<UpdateScreen> {
  final _svc = UpdateService.instance;

  _Stage _stage = _Stage.idle;
  UpdateInfo? _latest;
  String? _error;
  String? _apkPath;
  int _received = 0;
  int _total = -1;
  int? _jobId;
  Timer? _poll;

  @override
  void initState() {
    super.initState();
    _init();
  }

  @override
  void dispose() {
    _poll?.cancel();
    super.dispose();
  }

  Future<void> _init() async {
    await _svc.loadCurrent();
    if (!mounted) return;
    setState(() {});
    await _check();
    await _resumePending();
  }

  Future<void> _check() async {
    setState(() {
      _stage = _Stage.checking;
      _error = null;
    });
    try {
      final info = await _svc.fetchLatest();
      if (!mounted) return;
      setState(() {
        _latest = info;
        _stage = UpdateService.isNewer(
                current: _svc.currentBuild, latest: info.build)
            ? _Stage.available
            : _Stage.upToDate;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = _Stage.idle;
        _error = _message(e);
      });
    }
  }

  /// A job started on an earlier visit: still running → keep showing its
  /// progress; finished → offer Install; for an older build → drop it.
  Future<void> _resumePending() async {
    final pending = await _svc.pendingBackgroundDownload();
    if (pending == null || !mounted) return;
    final (id, build) = pending;
    if (_latest != null && build != _latest!.build) {
      await _svc.cancelBackgroundDownload(id);
      return;
    }
    final s = await _svc.backgroundStatus(id);
    if (!mounted) return;
    _apply(s);
  }

  Future<void> _download() async {
    final info = _latest;
    if (info == null) return;
    setState(() {
      _stage = _Stage.downloading;
      _error = null;
      _received = 0;
      _total = info.size;
    });
    try {
      final s = await _svc.startBackgroundDownload(info,
          title: 'Gym Free ${info.version} · ${S.t('updateBuild')} ${info.build}',
          description: S.t('updateDownloading'));
      if (!mounted) return;
      _apply(s);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _stage = _Stage.available;
        _error = _message(e);
      });
    }
  }

  /// Reflect one DownloadManager status; keeps polling while it runs.
  void _apply(BackgroundDownload s) {
    _jobId = s.id;
    setState(() {
      if (s.inProgress) {
        _stage = _Stage.downloading;
        _received = s.received;
        if (s.total > 0) _total = s.total;
        _error = null;
        _startPolling();
      } else if (s.status == DownloadStatus.done &&
          s.path != null &&
          File(s.path!).existsSync()) {
        _stopPolling();
        _apkPath = s.path;
        _received = s.total > 0 ? s.total : _received;
        _stage = _Stage.ready;
        _error = null;
      } else if (s.status == DownloadStatus.failed) {
        _stopPolling();
        _svc.forgetBackgroundDownload();
        _stage = _Stage.available;
        _error = S.t('updateDownloadFailed');
      } else {
        // unknown / removed by the user from the notification
        _stopPolling();
        _svc.forgetBackgroundDownload();
        _stage = _latest == null ? _Stage.idle : _Stage.available;
      }
    });
  }

  void _startPolling() {
    if (_poll != null) return;
    _poll = Timer.periodic(const Duration(milliseconds: 700), (_) async {
      final id = _jobId;
      if (id == null) return;
      final s = await _svc.backgroundStatus(id);
      if (!mounted) return;
      _apply(s);
    });
  }

  void _stopPolling() {
    _poll?.cancel();
    _poll = null;
  }

  Future<void> _cancel() async {
    final id = _jobId;
    _stopPolling();
    if (id != null) await _svc.cancelBackgroundDownload(id);
    if (!mounted) return;
    setState(() {
      _stage = _Stage.available;
      _received = 0;
    });
  }

  Future<void> _install() async {
    final path = _apkPath;
    if (path == null) return;
    final r = await _svc.install(path);
    if (!mounted) return;
    setState(() {
      _error = switch (r) {
        InstallResult.needPermission => S.t('updateNeedPermission'),
        InstallResult.missing => S.t('updateMissingFile'),
        InstallResult.started => null,
      };
    });
  }

  String _message(Object e) {
    if (e is SocketException) return S.t('updateNoNetwork');
    if (e is HttpException) return '${S.t('updateFetchFailed')} — ${e.message}';
    return '$e';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('updateTitle'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _installedCard(),
          if (_latest != null) _latestCard(_latest!),
          if (_error != null) _errorCard(_error!),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(width: double.infinity, child: _action()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Text(
                _stage == _Stage.downloading
                    ? S.t('updateBgHint')
                    : S.t('updateHint'),
                style: const TextStyle(
                    color: GfColors.textDim, fontSize: 12, height: 1.5)),
          ),
        ],
      ),
    );
  }

  Widget _action() {
    switch (_stage) {
      case _Stage.checking:
        return const Padding(
          padding: EdgeInsets.all(12),
          child: Center(child: CircularProgressIndicator()),
        );
      case _Stage.downloading:
        final pct = _total > 0 ? _received / _total : null;
        return Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: pct,
                minHeight: 8,
                backgroundColor: GfColors.surfaceHi,
                valueColor: const AlwaysStoppedAnimation(GfColors.neon),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              '${S.t('updateDownloading')}  '
              '${_mb(_received)}${_total > 0 ? ' / ${_mb(_total)}' : ''}'
              '${pct != null ? '  (${(pct * 100).round()}%)' : ''}',
              style: const TextStyle(color: GfColors.textDim, fontSize: 13),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _cancel,
              child: Text(S.t('updateCancel'),
                  style: const TextStyle(color: GfColors.textDim)),
            ),
          ],
        );
      case _Stage.available:
        return FilledButton.icon(
          icon: const Icon(Icons.download),
          label: Text(S.t('updateDownload')),
          onPressed: _download,
        );
      case _Stage.ready:
        return FilledButton.icon(
          icon: const Icon(Icons.install_mobile),
          label: Text(S.t('updateInstall')),
          onPressed: _install,
        );
      case _Stage.upToDate:
      case _Stage.idle:
        return OutlinedButton.icon(
          icon: const Icon(Icons.refresh),
          label: Text(_error == null ? S.t('updateCheck') : S.t('updateRetry')),
          onPressed: _check,
        );
    }
  }

  static String _mb(int bytes) =>
      '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';

  Widget _installedCard() => Card(
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(S.t('updateInstalled'),
                  style: const TextStyle(
                      color: GfColors.textDim, fontSize: 13)),
              const SizedBox(height: 6),
              Text(_svc.currentText,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
            ],
          ),
        ),
      );

  Widget _latestCard(UpdateInfo info) {
    final fresh = UpdateService.isNewer(
        current: _svc.currentBuild, latest: info.build);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(S.t('updateLatest'),
                    style: const TextStyle(
                        color: GfColors.textDim, fontSize: 13)),
                const Spacer(),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: (fresh ? GfColors.neon : GfColors.textDim)
                        .withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    fresh ? S.t('updateAvailable') : S.t('updateUpToDate'),
                    style: TextStyle(
                        color: fresh ? GfColors.neon : GfColors.textDim,
                        fontSize: 11,
                        fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('${info.version} · ${S.t('updateBuild')} ${info.build}',
                style:
                    const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            if (info.sha.isNotEmpty) _row(S.t('updateCommit'), info.sha),
            if (info.builtAt != null)
              _row(S.t('updateBuiltAt'),
                  DateFormat('yyyy-MM-dd HH:mm').format(info.builtAt!)),
            if (info.sizeText.isNotEmpty)
              _row(S.t('updateSize'), info.sizeText),
            if (info.notes.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(S.t('updateNotes'),
                  style: const TextStyle(
                      color: GfColors.textDim, fontSize: 12)),
              const SizedBox(height: 4),
              Text(info.notes,
                  style: const TextStyle(fontSize: 13.5, height: 1.4)),
            ],
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            SizedBox(
              width: 80,
              child: Text(label,
                  style: const TextStyle(
                      color: GfColors.textDim, fontSize: 12.5)),
            ),
            Expanded(
              child: Text(value, style: const TextStyle(fontSize: 13.5)),
            ),
          ],
        ),
      );

  Widget _errorCard(String message) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.error_outline, color: GfColors.danger, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Text(message,
                    style: const TextStyle(
                        color: GfColors.danger, fontSize: 13, height: 1.4)),
              ),
            ],
          ),
        ),
      );
}
