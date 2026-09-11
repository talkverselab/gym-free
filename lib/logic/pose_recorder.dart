import 'dart:convert';
import 'dart:io';

import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../data/exercise_catalog.dart';
import '../data/storage.dart';
import '../models/models.dart';

/// Ultra-compact motion recording: no video, no color, no face — only the
/// 33 pose landmarks, quantized and gzip-compressed.
///
/// Format v2 stores x, y, z and likelihood per landmark. z is BlazePose's
/// depth relative to the hips, which is what lets a replay tell a forward
/// lean from a side lean; v1 files (x, y, likelihood) still load.
///
/// Frame rate follows the exercise: slow strength work is fully described at
/// 15 fps (15–60 samples per rep), while explosive moves — burpees, jump rope,
/// mountain climbers — get 30 so the fast transitions are not lost. Even the
/// heavier setting stays around 5–11 MB per hour, a rounding error next to
/// video.
class PoseRecorder {
  static const int version = 2;
  static const int slowFps = 15;
  static const int fastFps = 30;

  /// Depth is quantized around the hip origin: ±1 frame-width maps to 0..4095.
  static const _zScale = 2047.5;

  final int imageW;
  final int imageH;
  final String exerciseId;
  final int targetFps;
  final int _minIntervalMs;
  final DateTime startedAt = DateTime.now();
  final List<List<int>> _frames = [];
  int _lastMs = -1 << 30;

  PoseRecorder({
    required this.imageW,
    required this.imageH,
    required this.exerciseId,
  })  : targetFps = fpsFor(exerciseId),
        _minIntervalMs = 1000 ~/ fpsFor(exerciseId);

  /// Fast movements get twice the sample rate.
  static int fpsFor(String exerciseId) {
    final e = exerciseByIdOrNull(exerciseId);
    if (e == null) return slowFps;
    const fast = {'burpee', 'mountain_climber', 'jumprope', 'jumping_jack'};
    return e.pattern == MovementPattern.cardio || fast.contains(e.id)
        ? fastFps
        : slowFps;
  }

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
        row..add(0)..add(0)..add(2048)..add(0);
      } else {
        // x,y: 0..4095 of frame size; z: hip-relative, ±1 frame width;
        // likelihood 0..100
        row
          ..add(((l.x / imageW).clamp(0.0, 1.0) * 4095).round())
          ..add(((l.y / imageH).clamp(0.0, 1.0) * 4095).round())
          ..add(((l.z / imageW).clamp(-1.0, 1.0) * _zScale + _zScale).round())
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
      'v': version,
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

/// Decoded recording for replay. Handles both on-disk formats.
class PoseRecording {
  final String exerciseId;
  final int w;
  final int h;
  final int fps;

  /// v1: [tMs, x,y,l ×33]  ·  v2: [tMs, x,y,z,l ×33]
  final List<List<int>> frames;
  final int version;

  PoseRecording({
    required this.exerciseId,
    required this.w,
    required this.h,
    required this.frames,
    this.fps = PoseRecorder.slowFps,
    this.version = 1,
  });

  /// Ints per landmark in a frame row.
  int get stride => version >= 2 ? 4 : 3;

  bool get hasDepth => version >= 2;

  int get durationMs => frames.isEmpty ? 0 : frames.last[0];

  /// Normalized (0..1) x, y and likelihood of landmark [i] in [row]; z is
  /// hip-relative in frame widths, 0 when the file has none.
  ({double x, double y, double z, int likelihood}) landmark(List<int> row, int i) {
    final base = 1 + i * stride;
    if (stride == 4) {
      return (
        x: row[base] / 4095,
        y: row[base + 1] / 4095,
        z: (row[base + 2] - 2047.5) / 2047.5,
        likelihood: row[base + 3],
      );
    }
    return (
      x: row[base] / 4095,
      y: row[base + 1] / 4095,
      z: 0,
      likelihood: row[base + 2],
    );
  }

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
        fps: (json['fps'] ?? PoseRecorder.slowFps) as int,
        version: (json['v'] ?? 1) as int,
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
