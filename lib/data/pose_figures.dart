import 'dart:ui';

import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// Hand-authored key poses that drive the little stick figure in the guide.
///
/// Every exercise is drawn from the side, so one set of joints describes the
/// near limbs and the far limbs are copied a hair behind — except where the
/// two sides genuinely differ (a lunge, a bird dog), which is what the `far*`
/// overrides are for. Coordinates are normalized 0..1 inside the drawing box,
/// x to the right and y downwards, and feed the same [SkeletonPainter] the
/// camera session and the replay screen use.
class FigurePose {
  final Offset head;
  final Offset shoulder;
  final Offset elbow;
  final Offset wrist;
  final Offset hip;
  final Offset knee;
  final Offset ankle;
  final Offset toe;

  /// Far-side overrides for asymmetric positions.
  final Offset? farElbow;
  final Offset? farWrist;
  final Offset? farKnee;
  final Offset? farAnkle;
  final Offset? farToe;

  const FigurePose({
    required this.head,
    required this.shoulder,
    required this.elbow,
    required this.wrist,
    required this.hip,
    required this.knee,
    required this.ankle,
    required this.toe,
    this.farElbow,
    this.farWrist,
    this.farKnee,
    this.farAnkle,
    this.farToe,
  });

  static Offset _lerp(Offset a, Offset b, double t) => Offset.lerp(a, b, t)!;

  static Offset? _lerpN(Offset? a, Offset? b, double t, Offset fa, Offset fb) =>
      (a == null && b == null) ? null : _lerp(a ?? fa, b ?? fb, t);

  static FigurePose lerp(FigurePose a, FigurePose b, double t) => FigurePose(
        head: _lerp(a.head, b.head, t),
        shoulder: _lerp(a.shoulder, b.shoulder, t),
        elbow: _lerp(a.elbow, b.elbow, t),
        wrist: _lerp(a.wrist, b.wrist, t),
        hip: _lerp(a.hip, b.hip, t),
        knee: _lerp(a.knee, b.knee, t),
        ankle: _lerp(a.ankle, b.ankle, t),
        toe: _lerp(a.toe, b.toe, t),
        farElbow: _lerpN(a.farElbow, b.farElbow, t, a.elbow, b.elbow),
        farWrist: _lerpN(a.farWrist, b.farWrist, t, a.wrist, b.wrist),
        farKnee: _lerpN(a.farKnee, b.farKnee, t, a.knee, b.knee),
        farAnkle: _lerpN(a.farAnkle, b.farAnkle, t, a.ankle, b.ankle),
        farToe: _lerpN(a.farToe, b.farToe, t, a.toe, b.toe),
      );

  /// How far the far-side limbs sit behind the near ones.
  static const _depth = Offset(0.022, 0);

  /// Expands to the 33-slot landmark list [SkeletonPainter] expects.
  List<Offset?> toLandmarks() {
    final pts = List<Offset?>.filled(PoseLandmarkType.values.length, null);
    void set(PoseLandmarkType t, Offset? v) => pts[t.index] = v;

    Offset heel(Offset ankle, Offset toe) =>
        ankle + (ankle - toe) * 0.28;

    set(PoseLandmarkType.nose, head);
    set(PoseLandmarkType.leftShoulder, shoulder + _depth);
    set(PoseLandmarkType.rightShoulder, shoulder - _depth);
    set(PoseLandmarkType.leftElbow, elbow + _depth);
    set(PoseLandmarkType.rightElbow, (farElbow ?? elbow) - _depth);
    set(PoseLandmarkType.leftWrist, wrist + _depth);
    set(PoseLandmarkType.rightWrist, (farWrist ?? wrist) - _depth);
    set(PoseLandmarkType.leftHip, hip + _depth);
    set(PoseLandmarkType.rightHip, hip - _depth);
    set(PoseLandmarkType.leftKnee, knee + _depth);
    set(PoseLandmarkType.rightKnee, (farKnee ?? knee) - _depth);
    set(PoseLandmarkType.leftAnkle, ankle + _depth);
    set(PoseLandmarkType.rightAnkle, (farAnkle ?? ankle) - _depth);
    set(PoseLandmarkType.leftFootIndex, toe + _depth);
    set(PoseLandmarkType.rightFootIndex, (farToe ?? toe) - _depth);
    set(PoseLandmarkType.leftHeel, heel(ankle, toe) + _depth);
    set(PoseLandmarkType.rightHeel,
        heel(farAnkle ?? ankle, farToe ?? toe) - _depth);
    return pts;
  }
}

/// One exercise's animation: the poses it cycles through, plus where the floor
/// or the bar sits so the figure has something to push against.
class ExerciseFigure {
  final List<FigurePose> poses;

  /// y of the faint floor line, null for none.
  final double? groundY;

  /// y of a horizontal bar drawn above the figure (pull-ups).
  final double? barY;

  const ExerciseFigure({required this.poses, this.groundY, this.barY});

  bool get animated => poses.length > 1;
}

// Common building blocks -----------------------------------------------------

const _standTall = FigurePose(
  head: Offset(0.50, 0.10),
  shoulder: Offset(0.50, 0.22),
  elbow: Offset(0.50, 0.34),
  wrist: Offset(0.50, 0.45),
  hip: Offset(0.50, 0.50),
  knee: Offset(0.50, 0.70),
  ankle: Offset(0.50, 0.90),
  toe: Offset(0.58, 0.92),
);

const _plankHigh = FigurePose(
  head: Offset(0.80, 0.40),
  shoulder: Offset(0.70, 0.46),
  elbow: Offset(0.72, 0.63),
  wrist: Offset(0.70, 0.80),
  hip: Offset(0.44, 0.56),
  knee: Offset(0.27, 0.64),
  ankle: Offset(0.12, 0.72),
  toe: Offset(0.07, 0.80),
);

/// Stick figures per exercise id. Anything missing simply shows no drawing.
const Map<String, ExerciseFigure> kFigures = {
  'squat': ExerciseFigure(
    groundY: 0.93,
    poses: [
      FigurePose(
        head: Offset(0.50, 0.10),
        shoulder: Offset(0.50, 0.22),
        elbow: Offset(0.59, 0.28),
        wrist: Offset(0.68, 0.27),
        hip: Offset(0.50, 0.50),
        knee: Offset(0.50, 0.70),
        ankle: Offset(0.50, 0.90),
        toe: Offset(0.58, 0.92),
      ),
      FigurePose(
        head: Offset(0.43, 0.25),
        shoulder: Offset(0.45, 0.36),
        elbow: Offset(0.57, 0.38),
        wrist: Offset(0.66, 0.36),
        hip: Offset(0.37, 0.61),
        knee: Offset(0.56, 0.69),
        ankle: Offset(0.50, 0.90),
        toe: Offset(0.58, 0.92),
      ),
    ],
  ),
  'pushup': ExerciseFigure(
    groundY: 0.84,
    poses: [
      _plankHigh,
      FigurePose(
        head: Offset(0.81, 0.60),
        shoulder: Offset(0.70, 0.66),
        elbow: Offset(0.61, 0.74),
        wrist: Offset(0.70, 0.80),
        hip: Offset(0.44, 0.71),
        knee: Offset(0.27, 0.75),
        ankle: Offset(0.12, 0.79),
        toe: Offset(0.07, 0.84),
      ),
    ],
  ),
  'plank': ExerciseFigure(
    groundY: 0.84,
    poses: [
      FigurePose(
        head: Offset(0.80, 0.46),
        shoulder: Offset(0.70, 0.52),
        elbow: Offset(0.70, 0.80),
        wrist: Offset(0.82, 0.81),
        hip: Offset(0.44, 0.61),
        knee: Offset(0.27, 0.68),
        ankle: Offset(0.12, 0.75),
        toe: Offset(0.07, 0.82),
      ),
    ],
  ),
  'lunge': ExerciseFigure(
    groundY: 0.93,
    poses: [
      _standTall,
      FigurePose(
        head: Offset(0.46, 0.31),
        shoulder: Offset(0.46, 0.42),
        elbow: Offset(0.46, 0.53),
        wrist: Offset(0.46, 0.62),
        hip: Offset(0.46, 0.68),
        knee: Offset(0.67, 0.73),
        ankle: Offset(0.64, 0.93),
        toe: Offset(0.72, 0.95),
        farKnee: Offset(0.29, 0.90),
        farAnkle: Offset(0.20, 0.95),
        farToe: Offset(0.13, 0.92),
      ),
    ],
  ),
  'burpee': ExerciseFigure(
    groundY: 0.90,
    poses: [
      FigurePose(
        head: Offset(0.50, 0.20),
        shoulder: Offset(0.50, 0.31),
        elbow: Offset(0.50, 0.20),
        wrist: Offset(0.50, 0.09),
        hip: Offset(0.50, 0.55),
        knee: Offset(0.50, 0.72),
        ankle: Offset(0.50, 0.88),
        toe: Offset(0.58, 0.90),
      ),
      _plankHigh,
    ],
  ),
  'situp': ExerciseFigure(
    groundY: 0.78,
    poses: [
      FigurePose(
        head: Offset(0.16, 0.66),
        shoulder: Offset(0.27, 0.68),
        elbow: Offset(0.28, 0.60),
        wrist: Offset(0.22, 0.57),
        hip: Offset(0.55, 0.72),
        knee: Offset(0.75, 0.56),
        ankle: Offset(0.86, 0.74),
        toe: Offset(0.92, 0.76),
      ),
      FigurePose(
        head: Offset(0.46, 0.40),
        shoulder: Offset(0.51, 0.50),
        elbow: Offset(0.46, 0.46),
        wrist: Offset(0.41, 0.42),
        hip: Offset(0.58, 0.72),
        knee: Offset(0.75, 0.56),
        ankle: Offset(0.86, 0.74),
        toe: Offset(0.92, 0.76),
      ),
    ],
  ),
  'legraise': ExerciseFigure(
    groundY: 0.78,
    poses: [
      FigurePose(
        head: Offset(0.12, 0.66),
        shoulder: Offset(0.23, 0.68),
        elbow: Offset(0.19, 0.74),
        wrist: Offset(0.12, 0.75),
        hip: Offset(0.52, 0.71),
        knee: Offset(0.71, 0.72),
        ankle: Offset(0.90, 0.73),
        toe: Offset(0.95, 0.69),
      ),
      FigurePose(
        head: Offset(0.12, 0.66),
        shoulder: Offset(0.23, 0.68),
        elbow: Offset(0.19, 0.74),
        wrist: Offset(0.12, 0.75),
        hip: Offset(0.52, 0.71),
        knee: Offset(0.56, 0.47),
        ankle: Offset(0.60, 0.24),
        toe: Offset(0.68, 0.20),
      ),
    ],
  ),
  'pullup': ExerciseFigure(
    barY: 0.08,
    poses: [
      FigurePose(
        head: Offset(0.50, 0.30),
        shoulder: Offset(0.50, 0.40),
        elbow: Offset(0.38, 0.24),
        wrist: Offset(0.35, 0.08),
        hip: Offset(0.50, 0.63),
        knee: Offset(0.53, 0.79),
        ankle: Offset(0.56, 0.93),
        toe: Offset(0.63, 0.95),
        farElbow: Offset(0.62, 0.24),
        farWrist: Offset(0.65, 0.08),
      ),
      FigurePose(
        head: Offset(0.50, 0.16),
        shoulder: Offset(0.50, 0.27),
        elbow: Offset(0.33, 0.20),
        wrist: Offset(0.35, 0.08),
        hip: Offset(0.50, 0.50),
        knee: Offset(0.56, 0.67),
        ankle: Offset(0.61, 0.82),
        toe: Offset(0.68, 0.84),
        farElbow: Offset(0.67, 0.20),
        farWrist: Offset(0.65, 0.08),
      ),
    ],
  ),
  'glute_bridge': ExerciseFigure(
    groundY: 0.82,
    poses: [
      FigurePose(
        head: Offset(0.14, 0.72),
        shoulder: Offset(0.26, 0.74),
        elbow: Offset(0.34, 0.79),
        wrist: Offset(0.42, 0.79),
        hip: Offset(0.55, 0.76),
        knee: Offset(0.76, 0.60),
        ankle: Offset(0.86, 0.78),
        toe: Offset(0.92, 0.80),
      ),
      FigurePose(
        head: Offset(0.14, 0.72),
        shoulder: Offset(0.26, 0.74),
        elbow: Offset(0.34, 0.79),
        wrist: Offset(0.42, 0.79),
        hip: Offset(0.57, 0.58),
        knee: Offset(0.76, 0.58),
        ankle: Offset(0.86, 0.78),
        toe: Offset(0.92, 0.80),
      ),
    ],
  ),
  'incline_pushup': ExerciseFigure(
    groundY: 0.90,
    poses: [
      FigurePose(
        head: Offset(0.78, 0.28),
        shoulder: Offset(0.68, 0.34),
        elbow: Offset(0.70, 0.46),
        wrist: Offset(0.72, 0.58),
        hip: Offset(0.44, 0.52),
        knee: Offset(0.28, 0.68),
        ankle: Offset(0.14, 0.86),
        toe: Offset(0.09, 0.90),
      ),
      FigurePose(
        head: Offset(0.80, 0.44),
        shoulder: Offset(0.70, 0.50),
        elbow: Offset(0.62, 0.55),
        wrist: Offset(0.72, 0.58),
        hip: Offset(0.46, 0.62),
        knee: Offset(0.29, 0.74),
        ankle: Offset(0.14, 0.87),
        toe: Offset(0.09, 0.91),
      ),
    ],
  ),
  'pike_pushup': ExerciseFigure(
    groundY: 0.88,
    poses: [
      FigurePose(
        head: Offset(0.62, 0.44),
        shoulder: Offset(0.56, 0.36),
        elbow: Offset(0.62, 0.60),
        wrist: Offset(0.68, 0.84),
        hip: Offset(0.36, 0.18),
        knee: Offset(0.24, 0.52),
        ankle: Offset(0.14, 0.84),
        toe: Offset(0.09, 0.88),
      ),
      FigurePose(
        head: Offset(0.76, 0.71),
        shoulder: Offset(0.58, 0.52),
        elbow: Offset(0.74, 0.66),
        wrist: Offset(0.68, 0.84),
        hip: Offset(0.36, 0.24),
        knee: Offset(0.24, 0.55),
        ankle: Offset(0.14, 0.84),
        toe: Offset(0.09, 0.88),
      ),
    ],
  ),
  'inverted_row': ExerciseFigure(
    barY: 0.20,
    groundY: 0.86,
    poses: [
      FigurePose(
        head: Offset(0.73, 0.58),
        shoulder: Offset(0.62, 0.60),
        elbow: Offset(0.61, 0.40),
        wrist: Offset(0.60, 0.20),
        hip: Offset(0.38, 0.70),
        knee: Offset(0.23, 0.77),
        ankle: Offset(0.08, 0.84),
        toe: Offset(0.06, 0.74),
      ),
      FigurePose(
        head: Offset(0.73, 0.40),
        shoulder: Offset(0.62, 0.42),
        elbow: Offset(0.70, 0.32),
        wrist: Offset(0.60, 0.20),
        hip: Offset(0.38, 0.60),
        knee: Offset(0.23, 0.72),
        ankle: Offset(0.08, 0.84),
        toe: Offset(0.06, 0.74),
      ),
    ],
  ),
  'wall_sit': ExerciseFigure(
    groundY: 0.93,
    poses: [
      FigurePose(
        head: Offset(0.30, 0.24),
        shoulder: Offset(0.30, 0.36),
        elbow: Offset(0.34, 0.50),
        wrist: Offset(0.40, 0.60),
        hip: Offset(0.30, 0.62),
        knee: Offset(0.62, 0.62),
        ankle: Offset(0.62, 0.90),
        toe: Offset(0.70, 0.92),
      ),
    ],
  ),
  'side_plank': ExerciseFigure(
    groundY: 0.84,
    poses: [
      FigurePose(
        head: Offset(0.78, 0.44),
        shoulder: Offset(0.68, 0.50),
        elbow: Offset(0.68, 0.78),
        wrist: Offset(0.80, 0.80),
        hip: Offset(0.42, 0.60),
        knee: Offset(0.26, 0.68),
        ankle: Offset(0.10, 0.78),
        toe: Offset(0.05, 0.82),
        farElbow: Offset(0.66, 0.32),
        farWrist: Offset(0.64, 0.16),
      ),
    ],
  ),
};

ExerciseFigure? figureFor(String exerciseId) => kFigures[exerciseId];
