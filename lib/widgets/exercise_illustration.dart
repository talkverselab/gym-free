import 'package:flutter/material.dart';

import '../core/theme.dart';

/// The anatomical illustration in the exercise guide.
///
/// Every plate is the app's own art: the same capped figure on a light
/// paper background, the working muscles in red, a red reference line at
/// the toes. An exercise ships a few frames through the movement and the
/// widget crossfades them, so the rep reads as motion.
///
/// Frames live in `assets/exercises/<id>/frame-N.jpg` with a 160 px
/// `thumb-N.jpg` beside each for list rows. Exercises whose plates have not
/// been drawn yet ([rasterFrames] has no entry) show a placeholder instead.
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

  /// Exercises with plates, and how many frames each has.
  static const rasterFrames = <String, int>{
    'band_press': 3,
    'band_pullapart': 3,
    'band_row': 3,
    'bicycle_crunch': 3,
    'bird_dog': 3,
    'bulgarian_split_squat': 3,
    'burpee': 3,
    'calf_raise_bw': 3,
    'chair_dip': 3,
    'db_curl': 3,
    'db_goblet_squat': 3,
    'db_press': 3,
    'db_row': 3,
    'dead_bug': 3,
    'diamond_pushup': 2,
    'glute_bridge': 3,
    'good_morning_bw': 3,
    'hollow_hold': 3,
    'incline_pushup': 3,
    'inverted_row': 3,
    'legraise': 3,
    'lunge': 3,
    'm_ab_crunch': 3,
    'm_abductor': 3,
    'm_assisted_dip': 3,
    'm_assisted_pullup': 3,
    'm_back_extension': 3,
    'm_bench_press': 3,
    'm_biceps_curl': 3,
    'm_cable_crossover': 3,
    'm_cable_woodchop': 3,
    'm_calf_raise': 3,
    'm_chest_press': 3,
    'm_deadlift': 3,
    'm_decline_press': 3,
    'm_dip_machine': 3,
    'm_glute_kickback': 3,
    'm_hack_squat': 3,
    'm_high_row': 3,
    'm_hip_thrust': 3,
    'm_incline_press': 3,
    'm_lat_pulldown': 3,
    'm_lateral_raise': 3,
    'm_leg_curl': 3,
    'm_leg_extension': 3,
    'm_leg_press': 3,
    'm_low_row': 3,
    'm_pec_deck': 3,
    'm_preacher_curl': 3,
    'm_rdl': 3,
    'm_rear_delt': 3,
    'm_reverse_hyper': 3,
    'm_seated_calf': 3,
    'm_seated_row': 3,
    'm_seated_row_machine': 3,
    'm_shoulder_press': 3,
    'm_smith_bench': 3,
    'm_smith_deadlift': 3,
    'm_smith_incline_press': 3,
    'm_smith_lunge': 3,
    'm_smith_overhead_press': 3,
    'm_smith_row': 3,
    'm_smith_shrug': 2,
    'm_smith_squat': 3,
    'm_tbar_row': 3,
    'm_triceps_extension': 3,
    'm_triceps_pushdown': 3,
    'mountain_climber': 3,
    'pike_pushup': 3,
    'plank': 3,
    'pullup': 3,
    'pushup': 3,
    'side_plank': 3,
    'single_leg_bridge': 3,
    'situp': 3,
    'squat': 5,
    'superman': 3,
    'towel_row': 3,
    'underhand_row': 3,
    'wall_sit': 3,
  };

  /// The paper colour of the plates, so the card edge matches.
  static const paper = Color(0xFFE8E7E4);

  /// At or under this height the thumbnails are used.
  static const thumbMaxHeight = 96.0;

  static bool hasArt(String exerciseId) =>
      rasterFrames.containsKey(exerciseId);

  static int frameCount(String exerciseId) => rasterFrames[exerciseId] ?? 0;

  static String framePath(String exerciseId, int frame,
          {bool thumb = false}) =>
      'assets/exercises/$exerciseId/${thumb ? 'thumb' : 'frame'}-$frame.jpg';

  @override
  State<ExerciseIllustration> createState() => _ExerciseIllustrationState();
}

class _ExerciseIllustrationState extends State<ExerciseIllustration>
    with SingleTickerProviderStateMixin {
  int get _frames => ExerciseIllustration.frameCount(widget.exerciseId);
  bool get _hasArt => _frames > 0;

  /// Only exercises with plates get a ticker; a placeholder is static.
  AnimationController? _c;

  @override
  void initState() {
    super.initState();
    if (_hasArt) {
      _c = AnimationController(
        vsync: this,
        // one pass down the frames and back up again
        duration: widget.frameDuration * (_frames * 2 - 2),
      )..repeat();
    }
  }

  @override
  void dispose() {
    _c?.dispose();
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
        color: _hasArt ? ExerciseIllustration.paper : GfColors.surfaceHi,
        borderRadius: BorderRadius.circular(14),
      ),
      clipBehavior: Clip.antiAlias,
      child: _c == null
          ? _placeholder()
          : AnimatedBuilder(
              animation: _c!,
              builder: (context, _) => _plates(_frameAt(_c!.value)),
            ),
    );
  }

  /// All plates stacked, the current one faded in — a crossfade rather than
  /// a cut, and no flash while the next image decodes.
  Widget _plates(int current) {
    final thumb = widget.height <= ExerciseIllustration.thumbMaxHeight;
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var n = 1; n <= _frames; n++)
          AnimatedOpacity(
            opacity: n == current ? 1 : 0,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
            child: Image.asset(
              ExerciseIllustration.framePath(widget.exerciseId, n,
                  thumb: thumb),
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              gaplessPlayback: true,
            ),
          ),
      ],
    );
  }

  /// Until the plates for this exercise are drawn.
  Widget _placeholder() => Center(
        child: Icon(Icons.accessibility_new,
            color: GfColors.textDim,
            size: (widget.height * 0.45).clamp(20.0, 72.0)),
      );
}
