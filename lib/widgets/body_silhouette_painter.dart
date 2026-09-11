import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../core/theme.dart';

/// A filled human shape built from the pose landmarks — what privacy mode
/// shows instead of the camera image.
///
/// Every part is sized from the torso length rather than the shoulder width,
/// because seen from the side the shoulders sit on top of each other and
/// anything scaled by their distance collapses to nothing. The result is a
/// solid, readable body from any angle: a head, a neck, a torso with real
/// width, limbs that taper toward hands and feet.
class BodySilhouettePainter extends CustomPainter {
  /// Normalized (0..1) landmark positions indexed by [PoseLandmarkType.index].
  final List<Offset?> points;
  final Color color;

  const BodySilhouettePainter({required this.points, this.color = _bodyColor});

  static const _bodyColor = Color(0xFF6C8A2E); // neon lime, dimmed to a body

  @override
  void paint(Canvas canvas, Size size) {
    Offset? at(PoseLandmarkType t) {
      final p = points.length > t.index ? points[t.index] : null;
      return p == null ? null : Offset(p.dx * size.width, p.dy * size.height);
    }

    final ls = at(PoseLandmarkType.leftShoulder);
    final rs = at(PoseLandmarkType.rightShoulder);
    final lh = at(PoseLandmarkType.leftHip);
    final rh = at(PoseLandmarkType.rightHip);
    if (ls == null || rs == null || lh == null || rh == null) return;

    final neck = (ls + rs) / 2;
    final pelvis = (lh + rh) / 2;
    final torso = math.max(24.0, (neck - pelvis).distance);

    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final edge = Paint()
      ..color = GfColors.neon.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    Paint limb(double width) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;

    void bone(PoseLandmarkType a, PoseLandmarkType b, double width) {
      final pa = at(a), pb = at(b);
      if (pa == null || pb == null) return;
      canvas.drawLine(pa, pb, limb(width));
    }

    void blob(PoseLandmarkType t, double radius) {
      final p = at(t);
      if (p != null) canvas.drawCircle(p, radius, fill);
    }

    // legs: thigh thicker than shin, then a foot
    for (final (hip, knee, ankle, foot) in [
      (PoseLandmarkType.leftHip, PoseLandmarkType.leftKnee, PoseLandmarkType.leftAnkle, PoseLandmarkType.leftFootIndex),
      (PoseLandmarkType.rightHip, PoseLandmarkType.rightKnee, PoseLandmarkType.rightAnkle, PoseLandmarkType.rightFootIndex),
    ]) {
      bone(hip, knee, torso * 0.34);
      bone(knee, ankle, torso * 0.26);
      bone(ankle, foot, torso * 0.18);
      blob(knee, torso * 0.15);
    }

    // arms: upper arm thicker than forearm, then a hand
    for (final (sh, el, wr) in [
      (PoseLandmarkType.leftShoulder, PoseLandmarkType.leftElbow, PoseLandmarkType.leftWrist),
      (PoseLandmarkType.rightShoulder, PoseLandmarkType.rightElbow, PoseLandmarkType.rightWrist),
    ]) {
      bone(sh, el, torso * 0.24);
      bone(el, wr, torso * 0.19);
      blob(wr, torso * 0.11);
    }

    // torso: the shoulder–hip quad, widened so it reads as a chest and hips
    // even edge-on. Stroke width gives the volume; fill closes the middle.
    final body = Path()
      ..moveTo(ls.dx, ls.dy)
      ..lineTo(rs.dx, rs.dy)
      ..lineTo(rh.dx, rh.dy)
      ..lineTo(lh.dx, lh.dy)
      ..close();
    canvas.drawPath(body, limb(torso * 0.42));
    canvas.drawPath(body, fill);

    // neck and head, sized from the torso
    final nose = at(PoseLandmarkType.nose);
    final headR = torso * 0.24;
    if (nose != null) {
      final toHead = nose - neck;
      if (toHead.distance > 1) {
        final chin = neck + toHead * ((toHead.distance - headR * 0.6) / toHead.distance);
        canvas.drawLine(neck, chin, limb(torso * 0.2));
      }
      canvas.drawCircle(nose, headR, fill);
      canvas.drawCircle(nose, headR, edge);
    } else {
      // head out of frame: cap the neck so the body is not decapitated
      canvas.drawCircle(neck, torso * 0.12, fill);
    }
  }

  @override
  bool shouldRepaint(covariant BodySilhouettePainter old) =>
      old.points != points || old.color != color;
}
