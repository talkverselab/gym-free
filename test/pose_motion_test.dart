import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/widgets/pose_motion.dart';

void main() {
  test('blend moves each joint part of the way', () {
    final a = <Offset?>[const Offset(0, 0), null, const Offset(1, 1)];
    final b = <Offset?>[const Offset(1, 0), const Offset(.5, .5), null];
    final m = PoseMotion.blend(a, b, .25);
    expect(m[0], const Offset(.25, 0));
    expect(m[1], const Offset(.5, .5)); // just appeared: at its new place
    expect(m[2], isNull); // vanished
    expect(identical(PoseMotion.blend(a, b, 1), b), isTrue);
  });

  testWidgets('glides to a new sample instead of jumping', (t) async {
    final m = PoseMotion();
    addTearDown(m.dispose);
    await t.runAsync(() async {
      m.push([const Offset(0, 0)]);
      expect(m.points.single, const Offset(0, 0));
      await Future<void>.delayed(const Duration(milliseconds: 60));
      m.push([const Offset(1, 0)]);
      // the new sample is a target, not where the figure is drawn yet
      expect(m.points.single!.dx, lessThan(.2));
    });
    m.clear();
    expect(m.points, isEmpty);
  });
}

// (trial engine) flat landmark list -> ML Kit pose, in upright-image pixels
