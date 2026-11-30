import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/data/exercise_catalog.dart';
import 'package:gym_free/data/motion_fit.dart';
import 'package:gym_free/services/count_voice.dart';

void main() {
  List<int> said(VoiceCount m, int target) =>
      [for (var n = 1; n <= target; n++) if (CountVoice.speaks(m, n, target)) n];

  test('voice modes pick the right numbers', () {
    expect(said(VoiceCount.off, 12), isEmpty);
    expect(said(VoiceCount.all, 5), [1, 2, 3, 4, 5]);
    expect(said(VoiceCount.lastThree, 12), [10, 11, 12]);
    expect(said(VoiceCount.lastOnly, 12), [12]);
    // a short set: never more numbers than there are reps
    expect(said(VoiceCount.lastThree, 2), [1, 2]);
    // past the target nothing more is said
    expect(CountVoice.speaks(VoiceCount.lastThree, 13, 12), false);
    expect(CountVoice.speaks(VoiceCount.lastOnly, 13, 12), false);
  });

  test('every exercise is sorted, and the obvious ones land right', () {
    MotionFit fit(String id) => motionFitOf(exerciseById(id));
    expect(fit('squat'), MotionFit.body);
    expect(fit('pushup'), MotionFit.body);
    expect(fit('pullup'), MotionFit.body);
    expect(fit('m_smith_squat'), MotionFit.body);
    expect(fit('m_deadlift'), MotionFit.body);
    expect(fit('m_leg_extension'), MotionFit.limb);
    expect(fit('m_leg_curl'), MotionFit.limb);
    expect(fit('legraise'), MotionFit.limb);
    expect(fit('m_lat_pulldown'), MotionFit.still);
    expect(fit('m_chest_press'), MotionFit.still);
    expect(fit('db_curl'), MotionFit.still);
    // holds are timed, so the pocket always "counts" them
    expect(pocketCounts(exerciseById('plank')), true);
    expect(pocketCounts(exerciseById('db_curl')), false);
  });
}
