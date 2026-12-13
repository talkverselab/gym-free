import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// Trial pose engine on Android: MediaPipe Pose Landmarker run natively
/// (android/.../PoseEngine.kt), on the phone's GPU where it can.
///
/// It answers with the same 33 joints as ML Kit, wrapped in ML Kit's [Pose]
/// so the counters, the recorder and the painters take it unchanged. Picked
/// in the developer menu; ML Kit stays the default until this has been
/// compared on real phones.
class PoseEngine {
  static const _channel = MethodChannel('gymfree/pose');

  static bool get supported => Platform.isAndroid;

  /// 'gpu', 'cpu', or null when it could not start.
  static String? delegate;

  /// Milliseconds of the last frame: NV21 to bitmap, and the model itself.
  static int convertMs = 0, inferMs = 0;

  static Future<String?> start() async {
    try {
      delegate = await _channel.invokeMethod<String>('start', {'gpu': true});
    } catch (_) {
      delegate = null;
    }
    return delegate;
  }

  static Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>('stop');
    } catch (_) {}
    delegate = null;
  }

  /// One NV21 frame in, one pose out (null = nobody found). Landmarks are in
  /// pixels of the upright image, like ML Kit's.
  static Future<Pose?> detect(CameraImage image, int rotationDegrees) async {
    final plane = image.planes.first;
    final res = await _channel.invokeMapMethod<String, dynamic>('detect', {
      'bytes': plane.bytes,
      'width': image.width,
      'height': image.height,
      'stride': plane.bytesPerRow,
      'rotation': rotationDegrees,
    });
    if (res == null) return null;
    delegate = res['delegate'] as String?;
    convertMs = (res['convertMs'] as int?) ?? 0;
    inferMs = (res['inferMs'] as int?) ?? 0;
    final rotated = rotationDegrees == 90 || rotationDegrees == 270;
    final w = (rotated ? image.height : image.width).toDouble();
    final h = (rotated ? image.width : image.height).toDouble();
    return poseFromFlat(res['points'] as List?, w, h);
  }

  /// 33 x (x, y, z, visibility), normalized, into an ML Kit [Pose].
  static Pose? poseFromFlat(List? flat, double w, double h) {
    const types = PoseLandmarkType.values;
    if (flat == null || flat.length < types.length * 4) return null;
    final map = <PoseLandmarkType, PoseLandmark>{};
    for (var i = 0; i < types.length; i++) {
      final o = i * 4;
      map[types[i]] = PoseLandmark(
        type: types[i],
        x: (flat[o] as num) * w,
        y: (flat[o + 1] as num) * h,
        z: (flat[o + 2] as num) * w,
        likelihood: (flat[o + 3] as num).toDouble(),
      );
    }
    return Pose(landmarks: map);
  }
}
