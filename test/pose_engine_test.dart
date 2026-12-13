import 'package:flutter_test/flutter_test.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:gym_free/services/pose_engine.dart';

void main() {
  test('flat landmarks become an ML Kit pose in image pixels', () {
    final flat = List<double>.filled(33 * 4, 0);
    const i = 11 * 4; // left shoulder
    flat[i] = .5;
    flat[i + 1] = .25;
    flat[i + 3] = .9;
    final pose = PoseEngine.poseFromFlat(flat, 480, 720)!;
    final l = pose.landmarks[PoseLandmarkType.leftShoulder]!;
    expect(l.x, 240);
    expect(l.y, 180);
    expect(l.likelihood, .9);
    expect(pose.landmarks.length, 33);
    expect(PoseEngine.poseFromFlat(const [], 480, 720), isNull);
  });
}
