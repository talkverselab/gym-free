import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:gym_free/logic/cycle_rep_counter.dart';

// Same synthetic movers as tools/research/cycle_count.py --selftest.
// They show the port behaves like the research script, not real-world accuracy.
int run(String kind, int reps, double period,
    {int fps = 15, double noise = 0.004, double pause = 0, int seed = 1}) {
  const base = {
    0: [.5, .15], 11: [.44, .28], 12: [.56, .28], 13: [.40, .40], 14: [.60, .40],
    15: [.40, .52], 16: [.60, .52], 23: [.46, .52], 24: [.54, .52],
    25: [.46, .70], 26: [.54, .70], 27: [.46, .88], 28: [.54, .88],
  };
  final rnd = math.Random(seed);
  double gauss() {
    final u = 1 - rnd.nextDouble(), w = rnd.nextDouble();
    return math.sqrt(-2 * math.log(u)) * math.cos(2 * math.pi * w);
  }

  final c = CycleRepCounter();
  final total = 1.5 + reps * (period + pause) + 1.5;
  var last = 0;
  for (var t = 0.0; t < total; t += 1 / fps) {
    final u = t - 1.5, k = u / (period + pause);
    var ph = 0.0;
    if (k >= 0 && k < reps) {
      final f = math.min((u % (period + pause)) / period, 1.0);
      ph = (1 - math.cos(2 * math.pi * f)) / 2;
    }
    final x = List<double>.filled(33, .5), y = List<double>.filled(33, .5);
    final l = List<double>.filled(33, .1);
    for (final e in base.entries) {
      final i = e.key;
      var px = e.value[0], py = e.value[1];
      if (kind == 'squat' && i != 27 && i != 28) py += ph * (i == 25 || i == 26 ? .05 : .18);
      if (kind == 'curl' && (i == 15 || i == 16)) py -= ph * .22;
      x[i] = (px + gauss() * noise) * 720;
      y[i] = (py + gauss() * noise) * 720 * 1280 / 720;
      l[i] = .95;
    }
    c.add(t, x, y, l);
    expect(c.reps, greaterThanOrEqualTo(last)); // never goes down
    last = c.reps;
  }
  return c.reps;
}

void main() {
  test('squat-like: whole body travels', () {
    expect(run('squat', 10, 2.5), 10);
    expect(run('squat', 12, 1.2, fps: 30), 12);
    expect(run('squat', 8, 4.0, noise: .008, pause: 1), 8);
  });
  test('curl-like: only the wrists move', () {
    expect(run('curl', 15, 2.0, pause: .3), 15);
    expect(run('curl', 10, 3.0, noise: .012), 10);
  });
  test('standing still counts nothing', () {
    // 'idle' ignores the phase, so reps × period is just how long the person stands
    for (var seed = 1; seed <= 8; seed++) {
      expect(run('idle', 10, 2.0, noise: .006, seed: seed), 0, reason: 'seed $seed');
      expect(run('idle', 4, 1.0, noise: .012, fps: 30, seed: seed), 0, reason: 'short, seed $seed');
    }
  });
  test('reset starts a new set', () {
    final c = CycleRepCounter()..reps = 3;
    c.reset();
    expect(c.reps, 0);
  });
}
