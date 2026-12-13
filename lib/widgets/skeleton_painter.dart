import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../core/theme.dart';

/// Bone connections as landmark enum pairs (BlazePose 33-point topology).
const List<(PoseLandmarkType, PoseLandmarkType)> kBones = [
  (PoseLandmarkType.leftShoulder, PoseLandmarkType.rightShoulder),
  (PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow),
  (PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist),
  (PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow),
  (PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist),
  (PoseLandmarkType.leftShoulder, PoseLandmarkType.leftHip),
  (PoseLandmarkType.rightShoulder, PoseLandmarkType.rightHip),
  (PoseLandmarkType.leftHip, PoseLandmarkType.rightHip),
  (PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee),
  (PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle),
  (PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee),
  (PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle),
  (PoseLandmarkType.leftAnkle, PoseLandmarkType.leftHeel),
  (PoseLandmarkType.leftHeel, PoseLandmarkType.leftFootIndex),
  (PoseLandmarkType.rightAnkle, PoseLandmarkType.rightHeel),
  (PoseLandmarkType.rightHeel, PoseLandmarkType.rightFootIndex),
];

/// Draws a skeleton from normalized (0..1) landmark positions.
/// `points` is indexed by PoseLandmarkType.index; null = not visible.
class SkeletonPainter extends CustomPainter {
  final List<Offset?> points;
  final Color color;
  final double strokeWidth;
  final bool glow;

  SkeletonPainter({
    required this.points,
    this.color = GfColors.neon,
    this.strokeWidth = 4,
    this.glow = true,
  });

  @override
  void paint(Canvas canvas, Size size) {
    Offset? at(PoseLandmarkType t) {
      final p = points.length > t.index ? points[t.index] : null;
      if (p == null) return null;
      return Offset(p.dx * size.width, p.dy * size.height);
    }

    void drawPass(Paint paint) {
      for (final (a, b) in kBones) {
        final pa = at(a), pb = at(b);
        if (pa != null && pb != null) canvas.drawLine(pa, pb, paint);
      }
      // head: circle at nose
      final nose = at(PoseLandmarkType.nose);
      final ls = at(PoseLandmarkType.leftShoulder);
      final rs = at(PoseLandmarkType.rightShoulder);
      if (nose != null && ls != null && rs != null) {
        final shoulderW = (ls - rs).distance;
        canvas.drawCircle(nose, shoulderW * 0.22, paint..style = PaintingStyle.stroke);
        paint.style = PaintingStyle.stroke;
      }
      // joints
      final dot = Paint()
        ..color = paint.color
        ..style = PaintingStyle.fill;
      for (final t in [
        PoseLandmarkType.leftShoulder,
        PoseLandmarkType.rightShoulder,
        PoseLandmarkType.leftElbow,
        PoseLandmarkType.rightElbow,
        PoseLandmarkType.leftWrist,
        PoseLandmarkType.rightWrist,
        PoseLandmarkType.leftHip,
        PoseLandmarkType.rightHip,
        PoseLandmarkType.leftKnee,
        PoseLandmarkType.rightKnee,
        PoseLandmarkType.leftAnkle,
        PoseLandmarkType.rightAnkle,
      ]) {
        final p = at(t);
        if (p != null) canvas.drawCircle(p, strokeWidth * 0.9, dot);
      }
    }

    if (glow) {
      drawPass(Paint()
        ..color = color.withValues(alpha: 0.45)
        ..strokeWidth = strokeWidth * 2.6
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6));
    }
    drawPass(Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke);
  }

  @override
  bool shouldRepaint(SkeletonPainter old) =>
      old.points != points || old.color != color;
}

/// Converts ML Kit pose landmarks (image coordinates) into normalized 0..1
/// points for SkeletonPainter, handling rotation and front-camera mirroring.
List<Offset?> normalizedPoints({
  required Pose pose,
  required Size imageSize,
  required int rotationDegrees,
  required bool mirror,
}) {
  final rotated = rotationDegrees == 90 || rotationDegrees == 270;
  final w = rotated ? imageSize.height : imageSize.width;
  final h = rotated ? imageSize.width : imageSize.height;
  final out = List<Offset?>.filled(PoseLandmarkType.values.length, null);
  for (final t in PoseLandmarkType.values) {
    final l = pose.landmarks[t];
    // Low bar on purpose: a fast-moving limb blurs and its confidence dips,
    // but its position is still close. Counting uses its own stricter bar.
    if (l == null || l.likelihood < 0.15) continue;
    var x = (l.x / w).clamp(0.0, 1.0);
    final y = (l.y / h).clamp(0.0, 1.0);
    if (mirror) x = 1 - x;
    out[t.index] = Offset(x, y);
  }
  return out;
}
