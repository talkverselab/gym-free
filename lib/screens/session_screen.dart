import 'dart:async';
import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/motion_fit.dart';
import '../data/storage.dart';
import '../logic/acsm_scheduler.dart';
import '../logic/motion_rep_counter.dart';
import '../logic/pose_math.dart';
import '../logic/pose_recorder.dart';
import '../logic/rep_counter.dart';
import '../logic/rest_detector.dart';
import '../models/models.dart';
import '../services/count_voice.dart';
import '../widgets/body_silhouette_painter.dart';
import '../widgets/skeleton_painter.dart';
import 'workout_log_screen.dart';

enum _Phase { ready, working, resting, done }

/// How one exercise gets counted. Chosen per exercise: the camera watches
/// form and records the silhouette; pocket mode turns the camera off and
/// counts from the accelerometer, buzzing so the phone can stay put.
enum _CountWith { camera, pocket }

class SessionScreen extends StatefulWidget {
  final PlanDay day;

  /// Counting method picked before the session (the briefing screen):
  /// true = pocket, false = camera, null = ask on the first exercise.
  final bool? startPocket;
  const SessionScreen({super.key, required this.day, this.startPocket});

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  CameraController? _camera;
  CameraDescription? _cameraDesc;
  late PoseDetector _detector;

  /// The accurate model gives noticeably steadier landmarks — that matters
  /// more for form than frame rate does. It costs ~2x the compute, so if this
  /// phone cannot keep it near 15 fps we drop to the base model mid-session.
  bool _accurate = true;
  final List<int> _inferMs = [];
  static const _fallbackAfterFrames = 24;
  static const _fallbackAboveMs = 90;
  bool _busy = false;
  String? _error;

  /// Why the last camera frame could not be read by the pose model, if it could not.
  String? _poseError;

  _Phase _phase = _Phase.ready;
  int _exerciseIdx = 0;
  int _setIdx = 0;

  RepCounter? _repCounter;
  final HoldCounter _holdCounter = HoldCounter();
  final RestDetector _rest = RestDetector();
  PoseRecorder? _recorder;

  final Stopwatch _sessionWatch = Stopwatch();
  DateTime? _setStartedAt;

  final List<ExerciseResult> _results = [];
  final List<SetRecord> _currentSets = [];
  int _motionBytes = 0;
  WorkoutSession? _savedSession;

  List<Offset?> _overlay = const [];

  /// Landmarks jitter a few pixels every frame even when the body is still.
  /// The overlay is smoothed adaptively: tiny changes are damped hard, big
  /// moves pass almost straight through, so the figure holds still between
  /// reps without lagging behind a real movement.
  List<Offset?> _smoothed = const [];

  /// Privacy mode: the camera keeps feeding the pose model, but the screen
  /// shows only a silhouette built from the joints — no camera image at all.
  /// Nothing else changes; no pixels were ever stored either way.
  bool _privacy = true;

  /// Framing. Phones differ a lot in field of view, and the front camera on
  /// most cannot zoom out below 1x — the reliable way to get a whole body in
  /// frame is the rear camera, which usually has a 0.5x ultra-wide. So the
  /// user gets zoom in/out within what the current lens allows, plus a flip.
  double _zoom = 1.0;
  double _minZoom = 1.0;
  double _maxZoom = 1.0;
  bool _useFront = true;
  List<CameraDescription> _cameras = const [];
  Timer? _uiTick;

  /// Per-exercise counting choice. Null until the user picks for the
  /// exercise on screen; the previous pick is offered first.
  _CountWith? _countWith;
  _CountWith _lastCountWith = _CountWith.camera;
  // asked once per session; later exercises reuse the pick (the top bar
  // has a button to change it while an exercise is still in "ready")
  bool _countChosen = false;
  final MotionRepCounter _motion = MotionRepCounter();
  StreamSubscription<AccelerometerEvent>? _accel;
  StreamSubscription<GyroscopeEvent>? _gyro;

  /// Seconds left before pocket counting starts — time to put the phone
  /// away and get into position.
  int _pocketCountdown = 0;
  Timer? _pocketTimer;

  /// Pocket mode locks the screen so a thigh cannot tap "set done".
  bool _locked = false;

  bool get _pocket => _countWith == _CountWith.pocket;

  /// Pocket mode on a move the pocket cannot feel (arms only): nothing is
  /// counted, the screen stays unlocked and the set ends with a tap.
  bool get _pocketStill =>
      _pocket && !_isTimeMode && motionFitOf(_exercise) == MotionFit.still;

  /// Says the count when the voice setting covers this rep.
  void _sayRep(int n) => CountVoice.rep(n, _planned.targetReps);

  PlannedExercise get _planned => widget.day.items[_exerciseIdx];
  ExerciseDef get _exercise => exerciseById(_planned.exerciseId);
  bool get _isTimeMode => _exercise.countMode == CountMode.time;

  @override
  void initState() {
    super.initState();
    Storage.loadPrivacyMode().then((on) {
      if (mounted) setState(() => _privacy = on);
    });
    CountVoice.load();
    _detector = _makeDetector(accurate: true);
    WakelockPlus.enable();
    _initCamera();
    _uiTick = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!mounted || _phase == _Phase.done) return;
      // pocket holds are timed by the clock, not by the pose
      if (_pocket &&
          _isTimeMode &&
          _phase == _Phase.working &&
          _pocketHeldSec >= _planned.targetTimeSec) {
        _completeSet();
        return;
      }
      setState(() {});
    });
  }

  Future<void> _initCamera() async {
    try {
      _cameras = await availableCameras();
      _useFront = await Storage.loadFrontCamera();
      final saved = await Storage.loadZoom();
      await _openCamera(zoomHint: saved);
      _startExercise();
    } catch (e) {
      if (mounted) setState(() => _error = S.t('cameraDenied'));
    }
  }

  CameraDescription _pickLens() {
    final want = _useFront
        ? CameraLensDirection.front
        : CameraLensDirection.back;
    return _cameras.firstWhere(
      (c) => c.lensDirection == want,
      orElse: () => _cameras.first,
    );
  }

  /// (Re)opens the camera on the chosen lens and applies the zoom, clamped to
  /// what this lens supports.
  Future<void> _openCamera({double? zoomHint}) async {
    final old = _camera;
    _camera = null;
    if (old != null) {
      try {
        await old.stopImageStream();
      } catch (_) {}
      await old.dispose();
    }
    final desc = _pickLens();
    _cameraDesc = desc;
    final controller = CameraController(
      desc,
      ResolutionPreset.medium,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.nv21
          : ImageFormatGroup.bgra8888,
    );
    await controller.initialize();
    _minZoom = await controller.getMinZoomLevel();
    _maxZoom = await controller.getMaxZoomLevel();
    _zoom = (zoomHint ?? _zoom).clamp(_minZoom, _maxZoom);
    await controller.setZoomLevel(_zoom);
    await controller.startImageStream(_onImage);
    if (!mounted) {
      await controller.dispose();
      return;
    }
    setState(() => _camera = controller);
  }

  bool get _canZoomIn => _zoom < _maxZoom - 0.01;

  bool get _canZoomOut => _zoom > _minZoom + 0.01;

  /// The front lens on most phones stops at 1x; the way to get more of the
  /// body in is the rear ultra-wide.
  void _explainZoomLimit() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 3),
        content: Text(
          _useFront && _cameras.length >= 2
              ? S.t('zoomLimitFront')
              : S.t('zoomLimit'),
        ),
        action: _useFront && _cameras.length >= 2
            ? SnackBarAction(label: S.t('flipShort'), onPressed: _flipCamera)
            : null,
      ),
    );
  }

  Future<void> _setZoom(double z) async {
    final cam = _camera;
    if (cam == null) return;
    final next = z.clamp(_minZoom, _maxZoom);
    if ((next - _zoom).abs() < 0.01) return;
    await cam.setZoomLevel(next);
    setState(() => _zoom = next);
    Storage.saveZoom(next);
  }

  /// One step is a quarter of the way between 1x and the lens limit, so both
  /// a 0.5x ultra-wide and an 8x telephoto take a sensible number of taps.
  double get _zoomStep => _zoom < 1.0
      ? ((1.0 - _minZoom) / 4).clamp(0.1, 0.5)
      : ((_maxZoom - 1.0) / 8).clamp(0.1, 1.0);

  Future<void> _flipCamera() async {
    if (_cameras.length < 2) return;
    _useFront = !_useFront;
    Storage.saveFrontCamera(_useFront);
    // start the other lens at its widest: that is what a flip is for
    await _openCamera(zoomHint: 0);
  }

  bool _startApplied = false;

  void _startExercise() {
    if (!_startApplied && widget.startPocket != null) {
      _startApplied = true;
      _countChosen = true;
      _lastCountWith =
          widget.startPocket! ? _CountWith.pocket : _CountWith.camera;
    }
    final spec = _exercise.repSpec;
    _repCounter = spec == null ? null : RepCounter(spec);
    _holdCounter.reset();
    _rest.reset();
    _currentSets.clear();
    _setIdx = 0;
    _recorder = null; // created lazily once we know image dims
    _phase = _Phase.ready;
    _countWith = null;
    _pocketTimer?.cancel();
    _pocketCountdown = 0;
    _motion.reset();
    _stopMotion();
    if (!_sessionWatch.isRunning) _sessionWatch.start();
    if (_countChosen) {
      _lastCountWith == _CountWith.pocket ? _choosePocket() : _chooseCamera();
    }
  }

  /// Back to the camera / pocket question for the exercise about to start.
  void _reaskCountWith() {
    _pocketTimer?.cancel();
    _pocketCountdown = 0;
    setState(() => _countWith = null);
  }

  // ------------------------------------------------------------ pocket mode

  int get _pocketHeldSec => _setStartedAt == null
      ? 0
      : DateTime.now().difference(_setStartedAt!).inSeconds;

  Future<void> _chooseCamera() async {
    _countWith = _CountWith.camera;
    _lastCountWith = _CountWith.camera;
    _countChosen = true;
    setState(() {});
    // the previous exercise may have switched the camera off
    if (_camera == null) {
      try {
        await _openCamera();
      } catch (_) {
        if (mounted) setState(() => _error = S.t('cameraDenied'));
      }
    }
  }

  Future<void> _choosePocket() async {
    _countWith = _CountWith.pocket;
    _lastCountWith = _CountWith.pocket;
    _countChosen = true;
    _pocketCountdown = 5;
    setState(() {});
    // camera off: nothing to see, and it saves the battery
    final cam = _camera;
    _camera = null;
    _overlay = const [];
    _smoothed = const [];
    if (cam != null) {
      try {
        await cam.stopImageStream();
      } catch (_) {}
      await cam.dispose();
    }
    _pocketTimer?.cancel();
    _pocketTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || !_pocket) {
        t.cancel();
        return;
      }
      _pocketCountdown--;
      HapticFeedback.lightImpact();
      if (_pocketCountdown <= 0) {
        t.cancel();
        _beginPocketSet();
      }
      setState(() {});
    });
  }

  void _beginPocketSet() {
    _phase = _Phase.working;
    _setStartedAt = DateTime.now();
    _locked = !_pocketStill;
    _motion.fit = motionFitOf(_exercise);
    _motion.reset();
    _buzz(1);
    _accel ??= accelerometerEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen(_onAccel);
    // a thigh that only turns (leg extension) shows up in the gyroscope
    _gyro ??= gyroscopeEventStream(
      samplingPeriod: SensorInterval.gameInterval,
    ).listen(_onGyro, onError: (_) {});
  }

  void _onAccel(AccelerometerEvent e) {
    if (!_pocket || _isTimeMode || _pocketStill) return;
    if (_motion.add(e.x, e.y, e.z)) _onMotionRep();
  }

  void _onGyro(GyroscopeEvent e) {
    if (!_pocket || _isTimeMode || _pocketStill) return;
    if (_motion.addGyro(e.x, e.y, e.z)) _onMotionRep();
  }

  void _onMotionRep() {
    switch (_phase) {
      case _Phase.working:
        HapticFeedback.mediumImpact();
        _sayRep(_motion.reps);
        if (_motion.reps >= _planned.targetReps) _completeSet();
      case _Phase.resting:
        // moving again after a real pause means the next set has begun —
        // and that first movement was its first rep
        final restedSec = _rest.restStartedAt == null
            ? 0
            : DateTime.now().difference(_rest.restStartedAt!).inSeconds;
        if (restedSec < 5) return;
        _resumeFromRest();
        _motion.reps = 1;
        HapticFeedback.mediumImpact();
        _sayRep(1);
      case _Phase.ready:
      case _Phase.done:
        break;
    }
    if (mounted) setState(() {});
  }

  Future<void> _stopMotion() async {
    await _accel?.cancel();
    _accel = null;
    await _gyro?.cancel();
    _gyro = null;
  }

  /// Long buzzes the pocket can feel: one per rep is a tap, two means the
  /// set is done, three the exercise.
  Future<void> _buzz(int times) async {
    for (var i = 0; i < times; i++) {
      HapticFeedback.heavyImpact();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      HapticFeedback.vibrate();
      if (i < times - 1) {
        await Future<void>.delayed(const Duration(milliseconds: 380));
      }
    }
  }

  static const _orientations = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  InputImage? _toInputImage(CameraImage image) {
    final camera = _cameraDesc!;
    final sensorOrientation = camera.sensorOrientation;
    InputImageRotation? rotation;
    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(sensorOrientation);
    } else {
      var comp = _orientations[_camera!.value.deviceOrientation];
      if (comp == null) return null;
      if (camera.lensDirection == CameraLensDirection.front) {
        comp = (sensorOrientation + comp) % 360;
      } else {
        comp = (sensorOrientation - comp + 360) % 360;
      }
      rotation = InputImageRotationValue.fromRawValue(comp);
    }
    if (rotation == null) return null;

    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (format == null || image.planes.isEmpty) return null;
    final plane = image.planes.first;
    return InputImage.fromBytes(
      bytes: plane.bytes,
      metadata: InputImageMetadata(
        size: Size(image.width.toDouble(), image.height.toDouble()),
        rotation: rotation,
        format: format,
        bytesPerRow: plane.bytesPerRow,
      ),
    );
  }

  /// One-Euro-style smoothing on normalized points. Movement under about
  /// 0.4 % of the frame is treated as noise and mostly ignored; movement over
  /// ~4 % is followed at nearly full speed.
  static List<Offset?> _smoothOverlay(List<Offset?> prev, List<Offset?> raw) {
    if (raw.isEmpty) return raw;
    if (prev.length != raw.length) return List<Offset?>.of(raw);
    final out = List<Offset?>.filled(raw.length, null);
    for (var i = 0; i < raw.length; i++) {
      final r = raw[i], p = prev[i];
      if (r == null) continue;
      if (p == null) {
        out[i] = r;
        continue;
      }
      final d = (r - p).distance;
      final alpha = ((d - 0.004) / 0.036).clamp(0.12, 0.9);
      out[i] = p + (r - p) * alpha;
    }
    return out;
  }

  PoseDetector _makeDetector({required bool accurate}) => PoseDetector(
    options: PoseDetectorOptions(
      model: accurate ? PoseDetectionModel.accurate : PoseDetectionModel.base,
      mode: PoseDetectionMode.stream,
    ),
  );

  /// Rolling check of inference time; swaps to the base model once it is
  /// clear the accurate one is too slow here.
  void _noteInference(int ms) {
    if (!_accurate) return;
    _inferMs.add(ms);
    if (_inferMs.length < _fallbackAfterFrames) return;
    final avg = _inferMs.reduce((a, b) => a + b) / _inferMs.length;
    _inferMs.clear();
    if (avg > _fallbackAboveMs) {
      _accurate = false;
      final old = _detector;
      _detector = _makeDetector(accurate: false);
      old.close();
      debugPrint(
        '[pose] accurate model averaged ${avg.round()} ms, '
        'switching to base',
      );
    }
  }

  Future<void> _onImage(CameraImage image) async {
    if (_busy || _phase == _Phase.done) return;
    _busy = true;
    try {
      final input = _toInputImage(image);
      if (input == null) {
        _poseError ??= 'image format ${image.format.raw}';
        return;
      }
      final t0 = DateTime.now();
      final poses = await _detector.processImage(input);
      _noteInference(DateTime.now().difference(t0).inMilliseconds);
      final pose = poses.isEmpty ? null : poses.first;
      _poseError = null;

      final rotDeg = input.metadata!.rotation.rawValue;
      final rotated = rotDeg == 90 || rotDeg == 270;
      final w = rotated ? image.height : image.width;
      final h = rotated ? image.width : image.height;

      // overlay points
      final rawPoints = pose == null
          ? const <Offset?>[]
          : normalizedPoints(
              pose: pose,
              imageSize: Size(image.width.toDouble(), image.height.toDouble()),
              rotationDegrees: rotDeg,
              mirror: _cameraDesc!.lensDirection == CameraLensDirection.front,
            );
      _smoothed = _smoothOverlay(_smoothed, rawPoints);
      _overlay = _smoothed;

      final restFlipped = _rest.update(pose);

      switch (_phase) {
        case _Phase.ready:
          if (_countWith == _CountWith.camera &&
              pose != null &&
              bodyInFrame(pose)) {
            _phase = _Phase.working;
            _setStartedAt = DateTime.now();
          }
        case _Phase.working:
          if (pose != null) {
            _recorder ??= PoseRecorder(
              imageW: w,
              imageH: h,
              exerciseId: _exercise.id,
            );
            _recorder!.addFrame(pose, resting: false);
            if (_isTimeMode) {
              _holdCounter.update(pose);
              if (_holdCounter.heldSec >= _planned.targetTimeSec) {
                _completeSet();
              }
            } else if (_repCounter != null) {
              final before = _repCounter!.reps;
              _repCounter!.update(pose);
              if (_repCounter!.reps > before) _sayRep(_repCounter!.reps);
              if (_repCounter!.reps >= _planned.targetReps) {
                _completeSet();
              }
            }
          }
        case _Phase.resting:
          if (restFlipped && !_rest.resting) {
            _resumeFromRest();
          }
        case _Phase.done:
          break;
      }
      if (mounted) setState(() {});
    } catch (e) {
      // drop the frame, but keep the reason: a detector that fails on every
      // frame otherwise looks exactly like "nobody in view"
      if (_poseError == null && mounted) {
        setState(() => _poseError = e.toString().split('\n').first);
      }
    } finally {
      _busy = false;
    }
  }

  void _completeSet() {
    final now = DateTime.now();
    final dur = _setStartedAt == null
        ? 0.0
        : now.difference(_setStartedAt!).inMilliseconds / 1000.0;
    final int reps;
    if (_pocket) {
      reps = _isTimeMode
          ? _pocketHeldSec
          : (_pocketStill ? _planned.targetReps : _motion.reps);
    } else {
      reps = _isTimeMode
          ? _holdCounter.heldSec.round()
          : (_repCounter?.reps ?? _planned.targetReps);
    }
    _currentSets.add(
      SetRecord(reps: reps, durationSec: dur, restAfterSec: 0),
    ); // rest patched later
    _repCounter?.reset();
    _holdCounter.reset();
    _motion.reset();

    if (_setIdx + 1 >= _planned.sets) {
      if (_pocket) _buzz(3);
      _finishExercise();
    } else {
      if (_pocket) _buzz(2);
      _setIdx++;
      _phase = _Phase.resting;
      _rest.reset();
      _rest.resting = true;
      _rest.restStartedAt = now;
    }
    if (mounted) setState(() {});
  }

  void _resumeFromRest() {
    // patch rest time into the previous set record
    final restSec = _rest.restStartedAt == null
        ? 0.0
        : DateTime.now().difference(_rest.restStartedAt!).inMilliseconds /
              1000.0;
    if (_currentSets.isNotEmpty) {
      final last = _currentSets.removeLast();
      _currentSets.add(
        SetRecord(
          reps: last.reps,
          durationSec: last.durationSec,
          restAfterSec: restSec,
        ),
      );
    }
    _phase = _Phase.working;
    _setStartedAt = DateTime.now();
    _rest.reset();
  }

  Future<void> _finishExercise() async {
    String? poseFile;
    final saved = await _recorder?.save();
    if (saved != null) {
      poseFile = saved.$1;
      _motionBytes += saved.$2;
    }
    _results.add(
      ExerciseResult(
        exerciseId: _exercise.id,
        targetReps: _isTimeMode ? _planned.targetTimeSec : _planned.targetReps,
        sets: List.of(_currentSets),
        poseFile: poseFile,
      ),
    );

    if (_exerciseIdx + 1 >= widget.day.items.length) {
      await _finishWorkout();
    } else {
      _exerciseIdx++;
      _startExercise();
    }
    // a pocket exercise ends with the camera off; the next choice needs
    // the phone in hand anyway, so the screen unlocks here
    _locked = false;
    if (mounted) setState(() {});
  }

  Future<void> _finishWorkout() async {
    _phase = _Phase.done;
    _sessionWatch.stop();
    await _stopMotion();
    WakelockPlus.disable();
    try {
      await _camera?.stopImageStream();
    } catch (_) {}
    final session = WorkoutSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      exercises: _results,
      totalDurationSec: _sessionWatch.elapsed.inSeconds,
    );
    await Storage.saveSession(session);
    _savedSession = session;
  }

  Widget _zoomButton(IconData icon, VoidCallback onTap, {bool dim = false}) =>
      IconButton(
        style: IconButton.styleFrom(backgroundColor: Colors.black54),
        icon: Icon(icon, color: dim ? Colors.white38 : Colors.white),
        onPressed: onTap,
      );

  @override
  void dispose() {
    _uiTick?.cancel();
    _pocketTimer?.cancel();
    _accel?.cancel();
    _gyro?.cancel();
    CountVoice.stop();
    WakelockPlus.disable();
    _camera?.dispose();
    _detector.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text(_error!, textAlign: TextAlign.center),
          ),
        ),
      );
    }
    if (_phase == _Phase.done) return _summary();

    final cam = _camera;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (_pocket)
            _pocketPanel()
          else if (cam == null || !cam.value.isInitialized)
            const Center(child: CircularProgressIndicator())
          else ...[
            // Silhouette mode shows the same camera picture, frosted: shapes
            // and light come through (so you can tell where you stand), faces
            // and details do not. A dark wash keeps the figure readable.
            if (_privacy) ...[
              ClipRect(
                child: ImageFiltered(
                  imageFilter: ImageFilter.blur(
                      sigmaX: 28, sigmaY: 28, tileMode: TileMode.clamp),
                  child: Center(child: CameraPreview(cam)),
                ),
              ),
              const ColoredBox(color: Color(0x660A0C10)),
            ] else
              Center(child: CameraPreview(cam)),
          ],
          // privacy mode: a solid human figure drawn from the same joints
          if (_privacy && _overlay.isNotEmpty)
            CustomPaint(painter: BodySilhouettePainter(points: _overlay)),
          if (_privacy &&
              !_pocket &&
              cam != null &&
              _overlay.isEmpty &&
              _phase != _Phase.resting)
            _noBodyHint(),
          // skeleton overlay (thinner over the silhouette so the body reads)
          if (_overlay.isNotEmpty)
            CustomPaint(
              painter: SkeletonPainter(
                points: _overlay,
                strokeWidth: _privacy ? 2.5 : 4,
                glow: !_privacy,
              ),
            ),
          // zoom rail — always there, so its limits can be explained
          if (_camera != null && !_pocket)
            Positioned(
              right: 12,
              top: MediaQuery.of(context).size.height * 0.34,
              child: Column(
                children: [
                  _zoomButton(
                    Icons.add,
                    _canZoomIn
                        ? () => _setZoom(_zoom + _zoomStep)
                        : _explainZoomLimit,
                    dim: !_canZoomIn,
                  ),
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${_zoom.toStringAsFixed(1)}x',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  _zoomButton(
                    Icons.remove,
                    _canZoomOut
                        ? () => _setZoom(_zoom - _zoomStep)
                        : _explainZoomLimit,
                    dim: !_canZoomOut,
                  ),
                  const SizedBox(height: 10),
                  if (_cameras.length >= 2)
                    _zoomButton(Icons.cameraswitch, _flipCamera),
                ],
              ),
            ),
          // top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  IconButton(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black54,
                    ),
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: _confirmExit,
                  ),
                  const SizedBox(width: 8),
                  if (_pocket)
                    IconButton(
                      tooltip: S.t('lockScreen'),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                      ),
                      icon: const Icon(Icons.lock_outline, color: Colors.white),
                      onPressed: _phase == _Phase.ready
                          ? null
                          : () => setState(() => _locked = true),
                    )
                  else
                    _viewSwitch(),
                  if (_phase == _Phase.ready && _countWith != null) ...[
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: S.t('countWithChange'),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black54,
                      ),
                      icon: const Icon(Icons.swap_horiz, color: Colors.white),
                      onPressed: _reaskCountWith,
                    ),
                  ],
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      // where we are in the session: one segment per move
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_exerciseIdx + 1} / ${widget.day.items.length}  ·  ${_exercise.name(S.isKo)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              for (var i = 0; i < widget.day.items.length; i++)
                                Expanded(
                                  child: Container(
                                    height: 4,
                                    margin: const EdgeInsets.only(right: 3),
                                    decoration: BoxDecoration(
                                      color: i < _exerciseIdx
                                          ? GfColors.neon
                                          : i == _exerciseIdx
                                              ? Colors.white
                                              : Colors.white24,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // main HUD
          Align(alignment: Alignment.bottomCenter, child: _hud()),
          if (_phase == _Phase.resting) _restOverlay(),
          if (_phase == _Phase.ready && _countWith == null) _countWithSheet(),
          if (_pocket && _locked) _lockOverlay(),
        ],
      ),
    );
  }

  /// Live count against the target, big enough to read from across the room:
  /// "7 / 12" for reps, "18 / 30s" for holds, with the set you are on and a
  /// bar that fills as you go.
  /// What comes after the set on screen: the next set, or the next move.
  String get _nextLine {
    final lastSet = _setIdx + 1 >= _planned.sets;
    if (!lastSet) {
      return '${S.t('sxNext')} · ${S.t('set')} ${_setIdx + 2} / ${_planned.sets}';
    }
    final items = widget.day.items;
    if (_exerciseIdx + 1 >= items.length) return S.t('sxLast');
    final next = exerciseByIdOrNull(items[_exerciseIdx + 1].exerciseId);
    return '${S.t('sxNext')} · ${next?.name(S.isKo) ?? ''}';
  }

  /// One dot per set: done, current, to come.
  Widget _setDots({int? current}) {
    final cur = current ?? _setIdx;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < _planned.sets; i++)
          Container(
            width: i == cur ? 18 : 8,
            height: 8,
            margin: const EdgeInsets.only(left: 5),
            decoration: BoxDecoration(
              color: i < cur
                  ? GfColors.neon
                  : i == cur
                      ? Colors.white
                      : Colors.white24,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }

  /// The bottom panel: a count you can read from across the room, the sets as
  /// dots, and one wide button for the thumb.
  Widget _hud() {
    final ready = _phase == _Phase.ready;
    final ko = S.isKo;
    int current;
    int target;
    String unit;
    if (_isTimeMode) {
      current = _pocket ? _pocketHeldSec : _holdCounter.heldSec.floor();
      target = _planned.targetTimeSec;
      unit = S.t('seconds');
    } else {
      current = _pocket ? _motion.reps : (_repCounter?.reps ?? 0);
      target = _planned.targetReps;
      unit = S.t('reps');
    }
    final progress = target <= 0 ? 0.0 : (current / target).clamp(0.0, 1.0);
    final hit = !ready && target > 0 && current >= target;
    final accent = hit ? GfColors.cyan : GfColors.neon;
    final manual =
        _pocketStill || (!_pocket && _repCounter == null && !_isTimeMode);

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.74),
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    _exercise.name(ko),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                    ),
                  ),
                ),
                _setDots(),
              ],
            ),
            const SizedBox(height: 8),
            if (ready)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Text(
                  _pocket
                      ? S
                          .t('pocketStartsIn')
                          .replaceFirst('{n}', '$_pocketCountdown')
                      : S.t('getInFrame'),
                  style: const TextStyle(
                    color: GfColors.neon,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              )
            else
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    '$current',
                    style: TextStyle(
                      color: accent,
                      fontSize: 92,
                      fontWeight: FontWeight.w900,
                      height: 1,
                      letterSpacing: -2,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '/ $target',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      height: 1,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    unit,
                    style: const TextStyle(
                      color: GfColors.textDim,
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: ready ? 0 : progress,
                minHeight: 6,
                backgroundColor: Colors.white12,
                valueColor: AlwaysStoppedAnimation(accent),
              ),
            ),
            if (!ready && (_pocket || manual)) ...[
              const SizedBox(height: 8),
              Text(
                _pocketStill
                    ? S.t('pocketStillHint')
                    : _pocket
                        ? S.t('pocketMissedHint')
                        : S.t('manualCountHint'),
                style: const TextStyle(color: GfColors.textDim, fontSize: 12),
              ),
            ],
            if (!ready) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 54,
                child: FilledButton(
                  onPressed: _phase == _Phase.working ? _completeSet : null,
                  style: FilledButton.styleFrom(
                    // counted to the target, or nothing counts for us: the
                    // button is the main action and says so
                    backgroundColor:
                        (hit || manual) ? accent : Colors.white12,
                    foregroundColor:
                        (hit || manual) ? Colors.black : Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18)),
                    textStyle: const TextStyle(
                        fontSize: 17, fontWeight: FontWeight.w900),
                  ),
                  child: Text(S.t('setDone')),
                ),
              ),
            ],
            const SizedBox(height: 8),
            Text(
              _nextLine,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: GfColors.textDim, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  /// Rest: a ring that fills toward the three-minute default, what is next,
  /// and one button to go again.
  Widget _restOverlay() {
    final restSec = _rest.restStartedAt == null
        ? 0
        : DateTime.now().difference(_rest.restStartedAt!).inSeconds;
    // the default rest is 3 min (see AcsmScheduler.prescribe): the ring fills
    // up to it and turns green once the full rest is in
    const target = AcsmScheduler.defaultRestSec;
    final rested = restSec >= target;
    final color = rested ? GfColors.neon : GfColors.cyan;
    return Container(
      color: Colors.black.withValues(alpha: 0.82),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
          child: Column(
            children: [
              const Spacer(),
              SizedBox(
                width: 230,
                height: 230,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 230,
                      height: 230,
                      child: CircularProgressIndicator(
                        value: (restSec / target).clamp(0.0, 1.0),
                        strokeWidth: 10,
                        strokeCap: StrokeCap.round,
                        backgroundColor: Colors.white12,
                        color: color,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          S.t('resting'),
                          style: TextStyle(
                            color: color,
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          '${restSec ~/ 60}:${(restSec % 60).toString().padLeft(2, '0')}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 64,
                            fontWeight: FontWeight.w900,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          rested ? S.t('restReady') : S.t('restTarget'),
                          style: TextStyle(
                            color: rested ? GfColors.neon : GfColors.textDim,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 28),
              Text(
                _exercise.name(S.isKo),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('${S.t('set')} ${_setIdx + 1} / ${_planned.sets}',
                      style: const TextStyle(
                          color: GfColors.textDim,
                          fontWeight: FontWeight.w700)),
                  const SizedBox(width: 6),
                  _setDots(),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                _pocket ? S.t('pocketRestHint') : S.t('restKeepGoing'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: GfColors.textDim, fontSize: 12),
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                height: 60,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: rested ? GfColors.neon : Colors.white12,
                    foregroundColor: rested ? Colors.black : Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    textStyle: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                  onPressed: () {
                    _resumeFromRest();
                    if (_pocket) _buzz(1);
                  },
                  child: Text(S.t('sxGoAgain')),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _setPrivacy(bool on) {
    if (_privacy == on) return;
    setState(() => _privacy = on);
    Storage.savePrivacyMode(on);
  }

  /// 「카메라 | 실루엣」 — what the screen shows. Counting and recording are the
  /// same in both; nothing but joint positions is ever stored.
  Widget _viewSwitch() {
    Widget seg(bool privacy, IconData icon, String label) {
      final on = _privacy == privacy;
      return GestureDetector(
        onTap: () => _setPrivacy(privacy),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: on ? GfColors.neon : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: on ? Colors.black : Colors.white70),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: on ? Colors.black : Colors.white70,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          seg(false, Icons.videocam, S.t('cameraOn')),
          seg(true, Icons.accessibility_new, S.t('silhouetteOn')),
        ],
      ),
    );
  }

  /// Silhouette mode with nobody found: say so instead of a blank screen.
  Widget _noBodyHint() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.accessibility_new,
              size: 56,
              color: GfColors.textDim,
            ),
            const SizedBox(height: 12),
            Text(
              S.t('noBodyTitle'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              _poseError == null
                  ? S.t('noBodySub')
                  : '${S.t('poseErr')}\n$_poseError',
              textAlign: TextAlign.center,
              style: const TextStyle(color: GfColors.textDim, fontSize: 13),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => _setPrivacy(false),
              icon: const Icon(Icons.videocam),
              label: Text(S.t('noBodyShowCamera')),
            ),
          ],
        ),
      ),
    );
  }

  /// Bottom sheet-style card at the start of every exercise: camera, or
  /// phone in the pocket. The previous pick is listed first.
  Widget _countWithSheet() {
    final ko = S.isKo;
    Widget option(_CountWith w) {
      final pocket = w == _CountWith.pocket;
      return Card(
        color: GfColors.surfaceHi,
        child: ListTile(
          onTap: pocket ? _choosePocket : _chooseCamera,
          leading: Icon(
            pocket ? Icons.vibration : Icons.videocam,
            color: GfColors.neon,
            size: 30,
          ),
          title: Text(
            S.t(pocket ? 'countWithPocket' : 'countWithCamera'),
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
          subtitle: Text(
            S.t(pocket ? 'countWithPocketSub' : 'countWithCameraSub'),
            style: const TextStyle(color: GfColors.textDim, fontSize: 12),
          ),
          trailing: const Icon(Icons.chevron_right, color: GfColors.textDim),
        ),
      );
    }

    final order = _lastCountWith == _CountWith.pocket
        ? [_CountWith.pocket, _CountWith.camera]
        : [_CountWith.camera, _CountWith.pocket];
    return Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          decoration: BoxDecoration(
            color: GfColors.surface.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: GfColors.neon, width: 1.5),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _exercise.name(ko),
                style: const TextStyle(
                  color: GfColors.textDim,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                S.t('countWithTitle'),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 10),
              for (final w in order) option(w),
            ],
          ),
        ),
      ),
    );
  }

  /// Pocket mode has nothing to show but the count, so make it huge.
  Widget _pocketPanel() {
    final ready = _phase == _Phase.ready;
    final ko = S.isKo;
    final current = _isTimeMode ? _pocketHeldSec : _motion.reps;
    final target = _isTimeMode ? _planned.targetTimeSec : _planned.targetReps;
    return ColoredBox(
      color: GfColors.bg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 90, 24, 24),
          child: Column(
            children: [
              Icon(
                Icons.vibration,
                color: ready ? GfColors.neon : GfColors.textDim,
                size: 40,
              ),
              const SizedBox(height: 10),
              Text(
                ready
                    ? S.t('pocketPutAway')
                    : S.t(_isTimeMode
                        ? 'pocketTiming'
                        : _pocketStill
                            ? 'pocketStill'
                            : 'pocketCounting'),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: GfColors.textDim,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 24),
              if (ready)
                Text(
                  '$_pocketCountdown',
                  style: const TextStyle(
                    color: GfColors.neon,
                    fontSize: 120,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                )
              else
                Text(
                  '$current',
                  style: TextStyle(
                    color: current >= target ? GfColors.cyan : GfColors.neon,
                    fontSize: 120,
                    fontWeight: FontWeight.w900,
                    height: 1,
                  ),
                ),
              const SizedBox(height: 8),
              Text(
                '${_exercise.name(ko)} · ${S.t('target')} $target'
                '${_isTimeMode ? S.t('seconds') : ''}',
                style: const TextStyle(color: GfColors.textDim),
              ),
              const SizedBox(height: 16),
              Text(
                S.t('pocketDoneHint'),
                textAlign: TextAlign.center,
                style: const TextStyle(color: GfColors.textDim, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Swallows every tap while the phone is in a pocket; a long press
  /// brings the controls back.
  Widget _lockOverlay() => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onLongPress: () => setState(() => _locked = false),
    child: Align(
      alignment: Alignment.bottomCenter,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.lock, color: GfColors.textDim, size: 16),
              const SizedBox(width: 6),
              Text(
                S.t('holdToUnlock'),
                style: const TextStyle(
                  color: GfColors.textDim,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Future<void> _confirmExit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        backgroundColor: GfColors.surface,
        title: Text(S.t('finishWorkout')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(S.t('back')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(S.t('finishWorkout')),
          ),
        ],
      ),
    );
    if (leave == true) {
      // save whatever was completed so far
      if (_currentSets.isNotEmpty) {
        await _finishExercise();
      }
      if (_phase != _Phase.done) await _finishWorkout();
      if (mounted) setState(() {});
    }
  }

  Widget _summary() {
    final totalReps = _results.fold(
      0,
      (a, e) => a + e.sets.fold(0, (b, s) => b + s.reps),
    );
    final rests = _results
        .expand((e) => e.sets)
        .map((s) => s.restAfterSec)
        .where((r) => r > 0)
        .toList();
    final avgRest = rests.isEmpty
        ? 0.0
        : rests.reduce((a, b) => a + b) / rests.length;
    final min = _sessionWatch.elapsed.inMinutes;
    final sec = _sessionWatch.elapsed.inSeconds % 60;
    final kb = (_motionBytes / 1024).toStringAsFixed(0);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 12),
              Text(
                S.t('workoutComplete'),
                style: const TextStyle(
                  fontSize: 34,
                  height: 1.15,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _summaryTile(S.t('totalTime'),
                      '$min:${sec.toString().padLeft(2, '0')}'),
                  const SizedBox(width: 10),
                  _summaryTile(S.t('totalReps'), '$totalReps'),
                  const SizedBox(width: 10),
                  _summaryTile(S.t('avgRest'),
                      '${avgRest.toStringAsFixed(0)}${S.t('seconds')}'),
                ],
              ),
              const SizedBox(height: 22),
              Text(S.t('sumByMove'),
                  style: const TextStyle(
                      color: GfColors.textDim,
                      fontSize: 13,
                      fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Expanded(
                child: ListView(
                  children: [
                    for (final r in _results)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                  exerciseByIdOrNull(r.exerciseId)
                                          ?.name(S.isKo) ??
                                      r.exerciseId,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w800)),
                            ),
                            Text(r.sets.map((x) => '${x.reps}').join(' · '),
                                style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    color: GfColors.neon)),
                            if (r.targetReps > 0)
                              Text('  / ${r.targetReps}',
                                  style: const TextStyle(
                                      color: GfColors.textDim, fontSize: 13)),
                          ],
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text('${S.t('motionDataSize')} $kb KB',
                          style: const TextStyle(
                              color: GfColors.textDim, fontSize: 12)),
                    ),
                  ],
                ),
              ),
              if (_savedSession != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.edit_note),
                    label: Text(S.t('reviewRecords')),
                    onPressed: () async {
                      final changed = await Navigator.of(context).push<bool>(
                        MaterialPageRoute(
                          builder: (_) =>
                              WorkoutLogScreen.session(session: _savedSession!),
                        ),
                      );
                      if (changed == true && mounted) {
                        final all = await Storage.loadSessions();
                        _savedSession = all
                            .where((s) => s.id == _savedSession!.id)
                            .firstOrNull;
                        setState(() {});
                      }
                    },
                  ),
                ),
              FilledButton(
                // the launcher gets the session, so a schedule day can be
                // marked as done from what the camera counted
                onPressed: () => Navigator.of(context).pop(_savedSession),
                child: Text(S.t('sumDone')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryTile(String label, String value) => Expanded(
    child: Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color: GfColors.surface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: GfColors.textDim, fontSize: 12)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(value,
                style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                    color: GfColors.neon)),
          ),
        ],
      ),
    ),
  );
}
