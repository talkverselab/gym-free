import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/logic/motion_rep_counter.dart';

/// Plays a synthetic accelerometer stream into the counter.
///
/// The phone is tilted in a pocket (gravity split across axes) and each rep
/// is one sinusoidal vertical push of [amp] m/s^2 lasting [repMs].
int simulate({
  required int reps,
  double amp = 3.0,
  int repMs = 2000,
  int restMs = 800,
  int hz = 50,
  double noise = 0.15,
}) {
  final c = MotionRepCounter();
  final rnd = math.Random(7);
  // gravity leaning 30 degrees off one axis, like a phone in a trouser pocket
  final gx = 9.81 * math.sin(math.pi / 6), gz = 9.81 * math.cos(math.pi / 6);
  var t = DateTime(2026, 1, 1);
  final dt = Duration(milliseconds: 1000 ~/ hz);

  void feed(double push) {
    // push is along gravity; add jitter on every axis
    double n() => (rnd.nextDouble() - 0.5) * 2 * noise;
    final ux = gx / 9.81, uz = gz / 9.81;
    c.add(gx + push * ux + n(), n(), gz + push * uz + n(), at: t);
    t = t.add(dt);
  }

  // settle gravity
  for (var i = 0; i < hz; i++) {
    feed(0);
  }
  for (var r = 0; r < reps; r++) {
    final n = repMs * hz ~/ 1000;
    for (var i = 0; i < n; i++) {
      // descend (negative), then ascend (positive)
      feed(-amp * math.sin(2 * math.pi * i / n));
    }
    for (var i = 0; i < restMs * hz ~/ 1000; i++) {
      feed(0);
    }
  }
  return c.reps;
}

void main() {
  test('counts a clean set of squats', () {
    expect(simulate(reps: 10), 10);
  });

  test('gentle movers still get counted', () {
    expect(simulate(reps: 8, amp: 1.4), 8);
    expect(simulate(reps: 8, amp: 1.0), 8);
  });

  test('fast reps and slow reps both count once each', () {
    expect(simulate(reps: 6, repMs: 1100), 6);
    expect(simulate(reps: 4, repMs: 4000, restMs: 300), 4);
  });

  test('jiggling in the pocket is not a rep', () {
    expect(simulate(reps: 0, noise: 0.4), 0);
    // sustained buzz without a real swing
    final c = MotionRepCounter();
    final rnd = math.Random(3);
    var t = DateTime(2026, 1, 1);
    for (var i = 0; i < 500; i++) {
      c.add(0.3 * (rnd.nextDouble() - 0.5), 0.3 * (rnd.nextDouble() - 0.5),
          9.81 + 0.5 * (rnd.nextDouble() - 0.5),
          at: t);
      t = t.add(const Duration(milliseconds: 20));
    }
    expect(c.reps, 0);
  });

  test('a slow change of posture is not a rep', () {
    final c = MotionRepCounter();
    var t = DateTime(2026, 1, 1);
    for (var i = 0; i < 50; i++) {
      c.add(0, 0, 9.81, at: t);
      t = t.add(const Duration(milliseconds: 20));
    }
    // lean down over 8 s and stay there: one long one-way swing
    for (var i = 0; i < 400; i++) {
      c.add(0, 0, 9.81 - 1.5, at: t);
      t = t.add(const Duration(milliseconds: 20));
    }
    expect(c.reps, 0);
  });
}
