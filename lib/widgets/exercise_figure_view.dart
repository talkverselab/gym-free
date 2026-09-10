import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../core/theme.dart';
import '../data/pose_figures.dart';
import 'skeleton_painter.dart';

/// The little neon stick figure in the exercise guide: it eases between the
/// key poses of the movement so you can see the shape of the rep, drawn with
/// the same painter as the live session and the replay.
class ExerciseFigureView extends StatefulWidget {
  final ExerciseFigure figure;
  final double height;

  /// One full pose-to-pose transition.
  final Duration phase;

  const ExerciseFigureView({
    super.key,
    required this.figure,
    this.height = 190,
    this.phase = const Duration(milliseconds: 1100),
  });

  @override
  State<ExerciseFigureView> createState() => _ExerciseFigureViewState();
}

class _ExerciseFigureViewState extends State<ExerciseFigureView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.phase,
  );

  @override
  void initState() {
    super.initState();
    if (widget.figure.animated) {
      // reverse rather than repeat, so a rep goes down and back up
      _c.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final poses = widget.figure.poses;
    return Container(
      height: widget.height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: GfColors.bg,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final pose = poses.length == 1
              ? poses.first
              : _poseAt(poses, Curves.easeInOutCubic.transform(_c.value));
          return CustomPaint(
            painter: _FigurePainter(
              points: pose.toLandmarks(),
              groundY: widget.figure.groundY,
              barY: widget.figure.barY,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }

  /// Walks [t] (0..1) across the whole pose list, not just the first pair.
  static FigurePose _poseAt(List<FigurePose> poses, double t) {
    final span = poses.length - 1;
    final scaled = (t * span).clamp(0.0, span.toDouble());
    final i = scaled.floor().clamp(0, span - 1);
    return FigurePose.lerp(poses[i], poses[i + 1], scaled - i);
  }
}

class _FigurePainter extends CustomPainter {
  final List<Offset?> points;
  final double? groundY;
  final double? barY;

  _FigurePainter({required this.points, this.groundY, this.barY});

  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()
      ..color = GfColors.textDim.withValues(alpha: 0.35)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    if (groundY != null) {
      final y = groundY! * size.height;
      canvas.drawLine(
          Offset(size.width * 0.06, y), Offset(size.width * 0.94, y), line);
    }
    if (barY != null) {
      final y = barY! * size.height;
      canvas.drawLine(
        Offset(size.width * 0.22, y),
        Offset(size.width * 0.78, y),
        line..color = GfColors.cyan.withValues(alpha: 0.5),
      );
    }

    SkeletonPainter(points: points, strokeWidth: 4).paint(canvas, size);
    _drawHead(canvas, size);
  }

  /// Seen from the side both shoulders sit almost on top of each other, so the
  /// painter's shoulder-width head shrinks to a dot and there is no neck bone
  /// to attach it. Draw both from the torso length instead.
  void _drawHead(Canvas canvas, Size size) {
    Offset? at(PoseLandmarkType t) {
      final p = points.length > t.index ? points[t.index] : null;
      return p == null ? null : Offset(p.dx * size.width, p.dy * size.height);
    }

    final nose = at(PoseLandmarkType.nose);
    final ls = at(PoseLandmarkType.leftShoulder);
    final rs = at(PoseLandmarkType.rightShoulder);
    final lh = at(PoseLandmarkType.leftHip);
    final rh = at(PoseLandmarkType.rightHip);
    if (nose == null || ls == null || rs == null || lh == null || rh == null) {
      return;
    }
    final neck = (ls + rs) / 2;
    final pelvis = (lh + rh) / 2;
    final radius = ((neck - pelvis).distance * 0.26).clamp(9.0, 26.0);

    final paint = Paint()
      ..color = GfColors.neon
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    final glow = Paint()
      ..color = GfColors.neon.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 11
      ..strokeCap = StrokeCap.round
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 7);

    // neck: from the shoulders up to the edge of the skull
    final toHead = nose - neck;
    if (toHead.distance > radius) {
      final edge = neck + toHead * ((toHead.distance - radius) / toHead.distance);
      canvas.drawLine(neck, edge, glow);
      canvas.drawLine(neck, edge, paint);
    }
    canvas.drawCircle(nose, radius, glow);
    canvas.drawCircle(nose, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _FigurePainter old) =>
      old.points != points || old.groundY != groundY || old.barY != barY;
}
