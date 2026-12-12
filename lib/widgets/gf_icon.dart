import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../core/strings.dart';
import '../models/models.dart';

part 'gf_icon_shapes.dart';

/// The app's own line icons (review 5.5): 24 grid, 2 px stroke, round ends.
/// The shapes are generated from design/tools/uiicons.py, the same source as
/// design/icons-ui/*.svg, so no SVG package is needed.
enum GfIcon {
  today,
  plan,
  workout,
  records,
  dumbbell,
  kettlebell,
  band,
  barbell,
  pullupBar,
  mat,
  machine,
  bodyweight,
  cameraCountable,
}

/// The icon for a piece of equipment.
GfIcon gearIcon(Equipment e) => switch (e) {
  Equipment.none => GfIcon.bodyweight,
  Equipment.band => GfIcon.band,
  Equipment.dumbbell => GfIcon.dumbbell,
  Equipment.mat => GfIcon.mat,
  Equipment.bar => GfIcon.pullupBar,
  Equipment.kettlebell => GfIcon.kettlebell,
  Equipment.machine => GfIcon.machine,
};

sealed class GfShape {
  const GfShape();
}

class GfLine extends GfShape {
  final List<Offset> points;
  final double width;
  const GfLine(this.points, this.width);
}

class GfDot extends GfShape {
  final Offset center;
  final double radius;
  const GfDot(this.center, this.radius);
}

class GfCircle extends GfShape {
  final Offset center;
  final double radius;
  final double width;
  const GfCircle(this.center, this.radius, this.width);
}

class GfRect extends GfShape {
  final Rect rect;
  final double radius;
  final double width;
  const GfRect(this.rect, this.radius, this.width);
}

/// Angles in degrees, clockwise from 12 o'clock.
class GfArc extends GfShape {
  final Offset center;
  final double radius;
  final double from;
  final double to;
  final double width;
  const GfArc(this.center, this.radius, this.from, this.to, this.width);
}

/// One of the app's line icons. Colour and size follow the surrounding
/// [IconTheme] unless given.
class GfIconView extends StatelessWidget {
  final GfIcon icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;
  const GfIconView(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final c = color ?? theme.color ?? const Color(0xFFFFFFFF);
    final paint = CustomPaint(
      size: Size.square(s),
      painter: _ShapesPainter([(_kShapes[icon]!, c)]),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: paint);
    return Semantics(label: semanticLabel, child: paint);
  }
}

/// Difficulty as three bars (review 5.5). The catalog rates 1 to 5; 1–2 is
/// easy, 3 medium, 4–5 hard.
class GfDifficulty extends StatelessWidget {
  final int difficulty;
  final double size;
  final Color color;
  const GfDifficulty({
    super.key,
    required this.difficulty,
    this.size = 16,
    required this.color,
  });

  static int bars(int difficulty) => difficulty <= 2
      ? 1
      : difficulty == 3
      ? 2
      : 3;

  static String label(int difficulty) =>
      S.t(const ['diffEasy', 'diffMid', 'diffHard'][bars(difficulty) - 1]);

  @override
  Widget build(BuildContext context) {
    final n = bars(difficulty);
    final dim = color.withValues(alpha: 0.3);
    return Semantics(
      label: '${S.t('difficulty')} ${label(difficulty)}',
      child: CustomPaint(
        size: Size.square(size),
        painter: _ShapesPainter([
          for (var i = 0; i < _kLevelBars.length; i++)
            ([_kLevelBars[i]], i < n ? color : dim),
        ]),
      ),
    );
  }
}

class _ShapesPainter extends CustomPainter {
  final List<(List<GfShape>, Color)> layers;
  _ShapesPainter(this.layers);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 24, size.height / 24);
    for (final (shapes, color) in layers) {
      final stroke = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true;
      final fill = Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..isAntiAlias = true;
      for (final s in shapes) {
        switch (s) {
          case GfLine(:final points, :final width):
            final path = Path()..moveTo(points.first.dx, points.first.dy);
            for (final p in points.skip(1)) {
              path.lineTo(p.dx, p.dy);
            }
            canvas.drawPath(path, stroke..strokeWidth = width);
          case GfDot(:final center, :final radius):
            canvas.drawCircle(center, radius, fill);
          case GfCircle(:final center, :final radius, :final width):
            canvas.drawCircle(center, radius, stroke..strokeWidth = width);
          case GfRect(:final rect, :final radius, :final width):
            canvas.drawRRect(
              RRect.fromRectAndRadius(rect, Radius.circular(radius)),
              stroke..strokeWidth = width,
            );
          case GfArc(
            :final center,
            :final radius,
            :final from,
            :final to,
            :final width,
          ):
            final sweep = ((to - from) % 360) * math.pi / 180;
            canvas.drawArc(
              Rect.fromCircle(center: center, radius: radius),
              (from - 90) * math.pi / 180,
              sweep,
              false,
              stroke..strokeWidth = width,
            );
        }
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_ShapesPainter old) => old.layers != layers;
}
