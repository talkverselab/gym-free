import '../logic/motion_rep_counter.dart';
import '../models/models.dart';

export '../logic/motion_rep_counter.dart' show MotionFit;

/// What a phone in a trouser pocket can feel of each exercise.
///
/// A first sorting from how each movement works, not from measurements:
/// the pocket-count test in Profile is there to check it on a real phone.

/// The thigh with the pocket swings or slides while the body stays put.
const _limb = {
  'legraise', 'reverse_crunch', 'v_up', 'toes_to_bar', 'hanging_knee_raise',
  'hanging_leg_raise', 'bicycle_crunch', 'dead_bug', 'mountain_climber',
  'fire_hydrant', 'glute_kickback_bw', 'bird_dog', 'bird_dog_crunch',
  'bridge_march', 'plank_leg_lift', 'toe_touch_crunch',
  'm_leg_extension', 'm_leg_curl', 'm_leg_press', 'm_abductor',
  'm_glute_kickback', 'm_reverse_hyper',
};

/// Upper-body or core moves where the hips still travel.
const _bodyWords = [
  'pushup', 'dip', 'pullup', 'chin_up', 'muscle_up', 'inverted_row',
  'towel_row', 'underhand_row', 'deadlift', 'rdl', 'thruster', 'renegade',
  'snatch', 'clean', 'swing', 'high_pull', 'burpee', 'inchworm', 'getup',
  'windmill', 'hip_dip', 'plank_updown', 'back_extension', 'good_morning',
  'pull_through',
];

/// Leg moves the pocket still does not feel.
const _stillLegs = {'m_seated_calf'};

MotionFit motionFitOf(ExerciseDef e) {
  if (_limb.contains(e.id)) return MotionFit.limb;
  if (_stillLegs.contains(e.id)) return MotionFit.still;
  if (_bodyWords.any(e.id.contains)) return MotionFit.body;
  switch (e.part) {
    case BodyPart.legs:
    case BodyPart.glutes:
    case BodyPart.cardio:
      return MotionFit.body;
    case BodyPart.chest:
    case BodyPart.back:
    case BodyPart.shoulders:
    case BodyPart.biceps:
    case BodyPart.triceps:
    case BodyPart.core:
      return MotionFit.still;
  }
}

/// Whether the pocket can count this one (holds are timed, so always).
bool pocketCounts(ExerciseDef e) =>
    e.countMode == CountMode.time || motionFitOf(e) != MotionFit.still;
