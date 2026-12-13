import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Turns pose samples that arrive 8–20 times a second into motion drawn on
/// every display frame.
///
/// The pose model answers far slower than the screen refreshes, so drawing a
/// sample only when it arrives makes the figure jump from pose to pose. Here
/// each new sample becomes a target and the figure glides to it over one
/// sample interval, at constant speed, from wherever it is now. The cost is a
/// delay of about one sample; in exchange the drawing never jumps.
///
/// Counting, recording and rest detection keep using the raw samples — this
/// only affects what is painted.
class PoseMotion extends ChangeNotifier {
  PoseMotion() {
    _ticker = Ticker(_onTick);
  }

  late final Ticker _ticker;
  final Stopwatch _clock = Stopwatch()..start();

  List<Offset?> _from = const [];
  List<Offset?> _to = const [];
  List<Offset?> _now = const [];
  int _arrivedUs = 0;

  /// Smoothed time between samples, in microseconds.
  double _intervalUs = 80000;
  int _samples = 0;

  /// Points to paint right now (normalized 0..1, null = joint not visible).
  List<Offset?> get points => _now;

  /// Pose samples per second, averaged over the last few (0 until measured).
  double get samplesPerSecond => _samples < 3 ? 0 : 1e6 / _intervalUs;

  /// A new sample from the pose model. An empty list clears the figure.
  void push(List<Offset?> sample) {
    final t = _clock.elapsedMicroseconds;
    if (sample.isEmpty) {
      clear();
      return;
    }
    if (_to.isNotEmpty) {
      final gap = (t - _arrivedUs).toDouble();
      // a pause (rest, lost body) is not a frame interval
      if (gap < 500000) {
        _intervalUs = _samples < 3 ? gap : _intervalUs * 0.8 + gap * 0.2;
        _samples++;
      }
    }
    _from = _now.length == sample.length ? _now : sample;
    _to = sample;
    _arrivedUs = t;
    if (!_ticker.isActive) _ticker.start();
    _onTick(Duration.zero);
  }

  void clear() {
    if (_ticker.isActive) _ticker.stop();
    _from = _to = _now = const [];
    _samples = 0;
    notifyListeners();
  }

  void _onTick(Duration _) {
    if (_to.isEmpty) return;
    final span = _intervalUs.clamp(16000.0, 250000.0);
    final k = ((_clock.elapsedMicroseconds - _arrivedUs) / span).clamp(0.0, 1.0);
    _now = blend(_from, _to, k);
    notifyListeners();
    // arrived and nothing new: stop burning frames until the next sample
    if (k >= 1.0 && _ticker.isActive) _ticker.stop();
  }

  /// Point-by-point mix of two poses. A joint that just appeared shows up at
  /// its new place; one that vanished disappears.
  static List<Offset?> blend(List<Offset?> a, List<Offset?> b, double k) {
    if (a.length != b.length || k >= 1.0) return b;
    final out = List<Offset?>.filled(b.length, null);
    for (var i = 0; i < b.length; i++) {
      final q = b[i];
      if (q == null) continue;
      final p = a[i];
      out[i] = p == null ? q : p + (q - p) * k;
    }
    return out;
  }

  @override
  void dispose() {
    _ticker.dispose();
    super.dispose();
  }
}
