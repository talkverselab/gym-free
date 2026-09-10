import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/theme.dart';

/// The anatomical illustration in the exercise guide.
///
/// Each exercise ships three frames of the same figure through the movement;
/// cycling them shows the rep the way a flip-book would.
///
/// The art is one silhouette path, so it is tinted to sit on the dark theme
/// but individual muscles cannot be coloured separately — the trained muscles
/// are named in red under the drawing instead.
///
/// Art: Everkinetic via Bryl Lim's workout-guide, CC BY-SA 4.0.
class ExerciseIllustration extends StatefulWidget {
  final String exerciseId;
  final double height;

  /// Time each frame is held.
  final Duration frameDuration;

  const ExerciseIllustration({
    super.key,
    required this.exerciseId,
    this.height = 220,
    this.frameDuration = const Duration(milliseconds: 620),
  });

  /// Every exercise in the catalog ships artwork; this guards against a typo
  /// or a newly added exercise whose frames have not been fetched yet.
  static String framePath(String exerciseId, int frame) =>
      'assets/exercises/$exerciseId/frame-$frame.svg';

  @override
  State<ExerciseIllustration> createState() => _ExerciseIllustrationState();
}

class _ExerciseIllustrationState extends State<ExerciseIllustration>
    with SingleTickerProviderStateMixin {
  static const _frames = 3;

  late final AnimationController _c = AnimationController(
    vsync: this,
    // one pass down the frames and back up again
    duration: widget.frameDuration * (_frames * 2 - 2),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// 1 → 2 → 3 → 2 → 1, so the movement reverses instead of snapping back.
  int _frameAt(double t) {
    final steps = _frames * 2 - 2; // 4 for three frames
    final i = (t * steps).floor() % steps;
    return (i < _frames ? i : steps - i) + 1;
  }

  @override
  Widget build(BuildContext context) {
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
          final frame = _frameAt(_c.value);
          return Padding(
            padding: const EdgeInsets.all(10),
            child: SvgPicture.asset(
              ExerciseIllustration.framePath(widget.exerciseId, frame),
              fit: BoxFit.contain,
              colorFilter:
                  const ColorFilter.mode(GfColors.text, BlendMode.srcIn),
              placeholderBuilder: (_) => const SizedBox.shrink(),
            ),
          );
        },
      ),
    );
  }
}
