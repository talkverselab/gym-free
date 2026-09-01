import 'dart:convert';
import 'dart:io';

import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../data/storage.dart';

/// Ultra-compact motion recording: no video, no color, no face — only the
/// 33 pose landmarks, quantized, throttled to ~15fps, gzip-compressed.
/// Roughly 2–4 MB per hour of continuous recording; rest frames are skipped.
class PoseRecorder {
  static const int targetFps = 15;
  static const _minIntervalMs = 1000 ~/ targetFps;

  final int imageW;
  final int imageH;
  final String exerciseId;
  final DateTime startedAt = DateTime.now();
  final List<List<int>> _frames = [];
  int _lastMs = -1 << 30;

  PoseRecorder({required this.imageW, required this.imageH, required this.exerciseId});

  int get frameCount => _frames.length;

  /// Landmark order is PoseLandmarkType.values (33 entries).
  void addFrame(Pose pose, {bool resting = false}) {
    if (resting) return; // skip rest frames — nothing moves worth keeping
    final nowMs = DateTime.now().difference(startedAt).inMilliseconds;
    if (nowMs - _lastMs < _minIntervalMs) return;
    _lastMs = nowMs;

    final row = <int>[nowMs];
    for (final t in PoseLandmarkType.values) {
      final l = pose.landmarks[t];
      if (l == null) {
        row..add(0)..add(0)..add(0);
      } else {
        // x,y quantized to 0..4095 of frame size; likelihood 0..100
        row
          ..add(((l.x / imageW).clamp(0.0, 1.0) * 4095).round())
          ..add(((l.y / imageH).clamp(0.0, 1.0) * 4095).round())
          ..add((l.likelihood * 100).round());
      }
    }
    _frames.add(row);
  }

  /// Writes `<name>.gfpose` (gzip json) into the poses dir; returns filename
  /// and byte size, or null when nothing was recorded.
  Future<(String, int)?> save() async {
    if (_frames.isEmpty) return null;
    final dir = await Storage.posesDir();
    final name = '${startedAt.millisecondsSinceEpoch}_$exerciseId.gfpose';
    final payload = {
      'v': 1,
      'exercise': exerciseId,
      'started': startedAt.toIso8601String(),
      'w': imageW,
      'h': imageH,
      'fps': targetFps,
      'frames': _frames,
    };
    final bytes = gzip.encode(utf8.encode(jsonEncode(payload)));
    final f = File('${dir.path}${Platform.pathSeparator}$name');
    await f.writeAsBytes(bytes);
    return (name, bytes.length);
  }
}

/// Decoded recording for replay.
class PoseRecording {
  final String exerciseId;
  final int w;
  final int h;
  final List<List<int>> frames; // [tMs, x0,y0,l0, x1,y1,l1, ...]

  PoseRecording({required this.exerciseId, required this.w, required this.h, required this.frames});

  int get durationMs => frames.isEmpty ? 0 : frames.last[0];

  static Future<PoseRecording?> load(String fileName) async {
    final dir = await Storage.posesDir();
    final f = File('${dir.path}${Platform.pathSeparator}$fileName');
    if (!await f.exists()) return null;
    try {
      final json = jsonDecode(utf8.decode(gzip.decode(await f.readAsBytes())))
          as Map<String, dynamic>;
      return PoseRecording(
        exerciseId: json['exercise'] as String,
        w: json['w'] as int,
        h: json['h'] as int,
        frames: (json['frames'] as List)
            .map((r) => (r as List).cast<int>())
            .toList(),
      );
    } catch (_) {
      return null;
    }
  }

  /// Frame index at time t (ms), clamped.
  int frameIndexAt(int tMs) {
    if (frames.isEmpty) return 0;
    var lo = 0, hi = frames.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (frames[mid][0] <= tMs) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo;
  }
}
