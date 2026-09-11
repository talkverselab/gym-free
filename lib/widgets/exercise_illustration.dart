import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/theme.dart';

/// The anatomical illustration in the exercise guide.
///
/// Each exercise ships a few frames of the same figure through the movement;
/// cycling them shows the rep the way a flip-book would.
///
/// Two kinds of art:
/// - **Drawn plates** (`frame-N.jpg`, in [rasterFrames]): the app's own
///   anatomical line art — a capped woman on a light paper background, the
///   working muscles in red, a red vertical line at the toes. Frames
///   crossfade so the movement reads as motion.
/// - **Silhouette SVGs** (`frame-N.svg`) for everything else, tinted to sit
///   on the dark theme. One path per frame, so muscles cannot be coloured;
///   the guide names them in red under the drawing instead.
///   Art: Everkinetic via Bryl Lim's workout-guide, CC BY-SA 4.0.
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

  /// Exercises with drawn plates, and how many frames each has. Everything
  /// else falls back to the three silhouette SVGs.
  static const rasterFrames = <String, int>{
    'squat': 5,
    'pullup': 3,
    'm_chest_press': 3,
  };

  /// The paper colour of the drawn plates, so the card edge matches.
  static const paper = Color(0xFFE8E7E4);

  static bool isRaster(String exerciseId) =>
      rasterFrames.containsKey(exerciseId);

  static int frameCount(String exerciseId) => rasterFrames[exerciseId] ?? 3;

  /// Every exercise in the catalog ships artwork; this guards against a typo
  /// or a newly added exercise whose frames have not been fetched yet.
  static String framePath(String exerciseId, int frame) =>
      'assets/exercises/$exerciseId/frame-$frame.svg';

  static String rasterPath(String exerciseId, int frame) =>
      'assets/exercises/$exerciseId/frame-$frame.jpg';

  @override
  State<ExerciseIllustration> createState() => _ExerciseIllustrationState();
}

class _ExerciseIllustrationState extends State<ExerciseIllustration>
    with SingleTickerProviderStateMixin {
  int get _frames => ExerciseIllustration.frameCount(widget.exerciseId);
  bool get _raster => ExerciseIllustration.isRaster(widget.exerciseId);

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
        color: _raster ? ExerciseIllustration.paper : GfColors.bg,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final frame = _frameAt(_c.value);
          if (_raster) return _plates(frame);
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

  /// All plates stacked, the current one faded in — a crossfade rather than
  /// a cut, and no flash while the next image decodes.
  Widget _plates(int current) => Stack(
        fit: StackFit.expand,
        children: [
          for (var n = 1; n <= _frames; n++)
            AnimatedOpacity(
              opacity: n == current ? 1 : 0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              child: Image.asset(
                ExerciseIllustration.rasterPath(widget.exerciseId, n),
                fit: BoxFit.contain,
                alignment: Alignment.bottomCenter,
                gaplessPlayback: true,
              ),
            ),
        ],
      );
}
