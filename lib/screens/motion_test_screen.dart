import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/motion_fit.dart';
import '../data/storage.dart';
import '../logic/motion_rep_counter.dart';
import '../models/models.dart';
import '../services/count_voice.dart';
import 'exercise_picker_screen.dart';

/// Measures the pocket counter against the truth: pick a move, do a set
/// with the phone in the pocket, then say how many reps it really was.
///
/// Each run is kept as a line in the list here and as a raw sensor trace
/// (`<time>_motion_<id>.gfpose`, gzip JSON) next to the joint recordings, so
/// "Send joint recordings" in Profile uploads it for tuning the counter.
class MotionTestScreen extends StatefulWidget {
  const MotionTestScreen({super.key});

  @override
  State<MotionTestScreen> createState() => _MotionTestScreenState();
}

enum _Step { idle, countdown, running, asking }

class _MotionTestScreenState extends State<MotionTestScreen> {
  static const _kResults = 'motion.tests';

  ExerciseDef _exercise = exerciseById('squat');
  _Step _step = _Step.idle;
  int _countdown = 0;
  int _actual = 0;
  Timer? _timer;
  MotionRepCounter _counter = MotionRepCounter();
  StreamSubscription<AccelerometerEvent>? _accel;
  StreamSubscription<GyroscopeEvent>? _gyro;
  DateTime? _startedAt;
  final List<List<num>> _a = [];
  final List<List<num>> _g = [];
  List<Map<String, dynamic>> _results = [];

  MotionFit get _fit => motionFitOf(_exercise);

  @override
  void initState() {
    super.initState();
    CountVoice.load();
    SharedPreferences.getInstance().then((sp) {
      final raw = sp.getStringList(_kResults) ?? const [];
      if (!mounted) return;
      setState(() => _results = [
            for (final r in raw) jsonDecode(r) as Map<String, dynamic>
          ]);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _accel?.cancel();
    _gyro?.cancel();
    WakelockPlus.disable();
    super.dispose();
  }

  Future<void> _pick() async {
    final ids = await ExercisePickerScreen.open(context);
    if (ids == null || ids.isEmpty || !mounted) return;
    final def = exerciseByIdOrNull(ids.last);
    if (def != null) setState(() => _exercise = def);
  }

  void _start() {
    WakelockPlus.enable();
    setState(() {
      _step = _Step.countdown;
      _countdown = 5;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      HapticFeedback.lightImpact();
      setState(() => _countdown--);
      if (_countdown <= 0) {
        t.cancel();
        _run();
      }
    });
  }

  int _ms() => DateTime.now().difference(_startedAt!).inMilliseconds;
  double _r(double v) => (v * 1000).round() / 1000;

  void _run() {
    // an arms-only move is run with every signal on, to see what the
    // pocket feels of it anyway
    _counter = MotionRepCounter(
        fit: _fit == MotionFit.body ? MotionFit.body : MotionFit.limb);
    _a.clear();
    _g.clear();
    _startedAt = DateTime.now();
    HapticFeedback.heavyImpact();
    _accel = accelerometerEventStream(
            samplingPeriod: SensorInterval.gameInterval)
        .listen((e) {
      _a.add([_ms(), _r(e.x), _r(e.y), _r(e.z)]);
      if (_counter.add(e.x, e.y, e.z)) _onRep();
    });
    _gyro = gyroscopeEventStream(samplingPeriod: SensorInterval.gameInterval)
        .listen((e) {
      _g.add([_ms(), _r(e.x), _r(e.y), _r(e.z)]);
      if (_counter.addGyro(e.x, e.y, e.z)) _onRep();
    }, onError: (_) {});
    setState(() => _step = _Step.running);
  }

  void _onRep() {
    HapticFeedback.mediumImpact();
    CountVoice.rep(_counter.reps, 0);
    if (mounted) setState(() {});
  }

  Future<void> _stop() async {
    await _accel?.cancel();
    await _gyro?.cancel();
    _accel = null;
    _gyro = null;
    WakelockPlus.disable();
    HapticFeedback.heavyImpact();
    setState(() {
      _actual = _counter.reps;
      _step = _Step.asking;
    });
  }

  Future<void> _save() async {
    final now = DateTime.now();
    final row = <String, dynamic>{
      'at': now.toIso8601String(),
      'id': _exercise.id,
      'fit': _fit.name,
      'channel': _counter.channel,
      'counted': _counter.reps,
      'actual': _actual,
    };
    try {
      final dir = await Storage.posesDir();
      final name = '${now.millisecondsSinceEpoch}_motion_${_exercise.id}.gfpose';
      final body = jsonEncode({
        'kind': 'motion',
        'platform': Platform.operatingSystem,
        ...row,
        'accel': _a,
        'gyro': _g,
      });
      await File('${dir.path}${Platform.pathSeparator}$name')
          .writeAsBytes(gzip.encode(utf8.encode(body)));
    } catch (_) {
      // the result line is still worth keeping without its trace
    }
    _results.insert(0, row);
    final sp = await SharedPreferences.getInstance();
    await sp.setStringList(
        _kResults, [for (final r in _results.take(200)) jsonEncode(r)]);
    if (mounted) setState(() => _step = _Step.idle);
  }

  String _fitLabel(MotionFit f) => S.t(switch (f) {
        MotionFit.body => 'mtFitBody',
        MotionFit.limb => 'mtFitLimb',
        MotionFit.still => 'mtFitStill',
      });

  @override
  Widget build(BuildContext context) {
    final ko = S.isKo;
    return Scaffold(
      appBar: AppBar(
          title: Text(S.t('mtTitle'),
              style: const TextStyle(fontWeight: FontWeight.w800))),
      body: SafeArea(
        child: switch (_step) {
          _Step.idle => _idle(ko),
          _Step.countdown => _big('$_countdown', S.t('pocketPutAway')),
          _Step.running => GestureDetector(
              behavior: HitTestBehavior.opaque,
              onLongPress: _stop,
              child: _big('${_counter.reps}',
                  '${_exercise.name(ko)}\n${S.t('mtStop')}'),
            ),
          _Step.asking => _ask(),
        },
      ),
    );
  }

  Widget _big(String number, String label) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(number,
                style: const TextStyle(
                    color: GfColors.neon,
                    fontSize: 140,
                    fontWeight: FontWeight.w900,
                    height: 1)),
            const SizedBox(height: 16),
            Text(label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: GfColors.textDim,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    height: 1.5)),
          ],
        ),
      );

  Widget _ask() => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(S.t('mtActual'),
                style:
                    const TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                IconButton.filledTonal(
                    iconSize: 32,
                    onPressed: () =>
                        setState(() => _actual = (_actual - 1).clamp(0, 999)),
                    icon: const Icon(Icons.remove)),
                SizedBox(
                  width: 130,
                  child: Text('$_actual',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          color: GfColors.neon,
                          fontSize: 72,
                          fontWeight: FontWeight.w900)),
                ),
                IconButton.filledTonal(
                    iconSize: 32,
                    onPressed: () =>
                        setState(() => _actual = (_actual + 1).clamp(0, 999)),
                    icon: const Icon(Icons.add)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
                S
                    .t('mtCounted')
                    .replaceFirst('{c}', '${_counter.reps}')
                    .replaceFirst('{a}', '$_actual'),
                style: const TextStyle(color: GfColors.textDim)),
            const SizedBox(height: 28),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(onPressed: _save, child: Text(S.t('mtSave'))),
            ),
          ],
        ),
      );

  Widget _idle(bool ko) => ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text(S.t('mtSub'),
              style: const TextStyle(
                  color: GfColors.textDim, fontSize: 13, height: 1.5)),
          const SizedBox(height: 14),
          Card(
            color: GfColors.surface,
            child: ListTile(
              onTap: _pick,
              title: Text(_exercise.name(ko),
                  style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(_fitLabel(_fit),
                  style:
                      const TextStyle(color: GfColors.textDim, fontSize: 12)),
              trailing: Text(S.t('mtPick'),
                  style: const TextStyle(
                      color: GfColors.neon, fontWeight: FontWeight.w800)),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 56,
            child: FilledButton.icon(
                onPressed: _start,
                icon: const Icon(Icons.vibration),
                label: Text(S.t('mtStart'))),
          ),
          const SizedBox(height: 22),
          if (_results.isEmpty)
            Text(S.t('mtNone'), style: const TextStyle(color: GfColors.textDim))
          else ...[
            for (final r in _results) _resultRow(r, ko),
            const SizedBox(height: 10),
            Text(S.t('mtSendHint'),
                style: const TextStyle(color: GfColors.textDim, fontSize: 12)),
          ],
        ],
      );

  Widget _resultRow(Map<String, dynamic> r, bool ko) {
    final c = (r['counted'] ?? 0) as int, a = (r['actual'] ?? 0) as int;
    final ok = c == a;
    final def = exerciseByIdOrNull('${r['id']}');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(ok ? Icons.check_circle : Icons.error_outline,
              color: ok ? GfColors.neon : Colors.orangeAccent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(def?.name(ko) ?? '${r['id']}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w700)),
          ),
          Text(
              S
                  .t('mtCounted')
                  .replaceFirst('{c}', '$c')
                  .replaceFirst('{a}', '$a'),
              style: const TextStyle(color: GfColors.textDim, fontSize: 13)),
        ],
      ),
    );
  }
}
