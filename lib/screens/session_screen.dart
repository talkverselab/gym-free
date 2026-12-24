import 'dart:async';
import 'dart:io';
import 'dart:ui' show ImageFilter;

import 'package:camera/camera.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';
import 'package:sensors_plus/sensors_plus.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../core/adaptive.dart';
import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/motion_fit.dart';
import '../data/storage.dart';
import '../logic/acsm_scheduler.dart';
import '../logic/coach_script.dart';
import '../logic/form_analyzer.dart';
import '../logic/pose_stabilizer.dart';
import '../logic/motion_rep_counter.dart';
import '../logic/pose_math.dart';
import '../logic/pose_recorder.dart';
import '../logic/rep_counter.dart';
import '../logic/rest_detector.dart';
import '../models/body_profile.dart';
import '../models/coach_card.dart';
import '../models/models.dart';
import '../services/coach_voice.dart';
import '../services/count_voice.dart';
import '../services/pose_engine.dart';
import '../widgets/body_silhouette_painter.dart';
import '../widgets/pose_motion.dart';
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
  /// true = pocket, false = camera, null = the last choice saved on this
  /// phone (the briefing saves it). The session never asks again.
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
  int _lastInferMs = 0;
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

  /// What is painted: [_overlay] carried between samples on every display
  /// frame, so the figure moves instead of jumping.
  final PoseMotion _poseMotion = PoseMotion();

  /// Developer menu is on: show how fast the pose model answers.
  bool _showPoseRate = false;

  /// Developer trial: the native MediaPipe engine answers instead of ML Kit.
  /// Falls back to ML Kit for good if it cannot start or fails on a frame.
  bool _trialEngine = false;

  /// Landmarks jitter a few pixels every frame even when the body is still.
  /// The overlay is smoothed adaptively: tiny changes are damped hard, big
  /// moves pass almost straight through, so the figure holds still between
  /// reps without lagging behind a real movement.
  List<Offset?> _smoothed = const [];
  List<int> _missed = const [];
  static const _holdSamples = 5;

  /// The set starts only after the body has stayed in view and nearly still
  /// for a moment, so walking back from the phone or propping it up is not
  /// counted as reps.
  DateTime? _steadySince;
  Offset? _steadyAt;
  static const _steadyFor = Duration(milliseconds: 1500);

  /// Privacy mode: the camera keeps feeding the pose model, but the screen
  /// shows only a silhouette built from the joints — no camera image at all.
  /// Nothing else changes; no pixels were ever stored either way.
  bool _privacy = true;

  /// Framing. Phones differ a lot in field of view, and the front camera on
  /// most cannot zoom out below 1x — the reliable way to get a whole body in
  /// frame is the rear camera, which usually has a 0.5x ultra-wide. So the
  /// user gets zoom in/out within what the current lens allows, plus a flip.
  double _zoom = 1.0;
  bool _zoomTouched = false;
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

  // ------------------------------------------------------------ coach
  /// The move's coach card: check items, cues and the faults to watch.
  CoachCard? get _card => CoachCards.of(_exercise.id);
  FormAnalyzer? _form;
  CoachScript? _script;
  late final Future<void> _coachReady;

  /// The member's measured body (or the average for their sex) and the
  /// frame repair that leans on it, so other clothes do not shift the joints.
  BodyProfile? _body;
  PoseStabilizer? _poseFix;

  /// How each move was self-rated the last time it was done.
  final Map<String, Map<String, int>> _lastSelf = {};

  /// Faults counted when the current set began, to tell a set's own apart.
  Map<FormCheck, int> _formAtSetStart = const {};

  /// The fault being corrected right now, shown under the guide line.
  FormCheck? _formNow;
  DateTime? _formNowAt;

  /// Open while the after-exercise check is on screen; nothing is counted.
  Completer<void>? _selfCheck;
  final Map<CheckKey, SelfRating> _selfAnswers = {};

  Future<void> _loadCoach() async {
    await CoachCards.load();
    await CoachVoice.load();
    try {
      _body =
          await BodyProfile.load() ??
          BodyProfile.standard((await Storage.loadProfile())?.sex ?? 'm');
      _poseFix = PoseStabilizer(_body!);
    } catch (_) {}
    try {
      for (final s in await Storage.loadSessions()) {
        for (final e in s.exercises) {
          if (e.selfCheck != null) _lastSelf[e.exerciseId] = e.selfCheck!;
        }
      }
    } catch (_) {}
  }

  void _coachNewSet() {
    final now = DateTime.now();
    _form?.startSet(now);
    _script?.startSet();
    _formAtSetStart = Map.of(_form?.counts ?? const {});
    _formNow = null;
  }

  /// After a counted rep: a correction if the camera saw one, else a cue.
  void _coachRep(int n) {
    final now = DateTime.now();
    final form = _form, script = _script;
    if (script == null) return;
    form?.onRep(now);
    final faults = form?.take() ?? const <FormCheck>[];
    final fix = script.onFaults(faults, now);
    if (fix != null) {
      _formNow = faults.last;
      _formNowAt = now;
      CoachVoice.say(fix, interrupt: true);
      return;
    }
    CoachVoice.say(script.onRep(n, form?.cleanStreak ?? 0, now));
  }

  /// Between reps and during holds: posture that stays wrong, hold cues.
  void _coachFrame(Pose pose) {
    final now = DateTime.now();
    final form = _form, script = _script;
    if (form == null || script == null) return;
    form.onFrame(_poseFix?.apply(pose, now) ?? pose, now);
    if (_isTimeMode || _repCounter == null) {
      final faults = form.take();
      final fix = script.onFaults(faults, now);
      if (fix != null) {
        _formNow = faults.last;
        _formNowAt = now;
        CoachVoice.say(fix, interrupt: true);
      } else if (_isTimeMode) {
        CoachVoice.say(script.onHold(now));
      }
    }
    if (_formNowAt != null && now.difference(_formNowAt!).inSeconds >= 5) {
      _formNow = null;
    }
  }

  void _coachSetEnd({required bool lastSet}) {
    final script = _script;
    if (script == null) return;
    final seen = <FormCheck, int>{};
    (_form?.counts ?? const <FormCheck, int>{}).forEach((c, n) {
      final d = n - (_formAtSetStart[c] ?? 0);
      if (d > 0) seen[c] = d;
    });
    CoachVoice.say(script.setEnd(seen, lastSet: lastSet), interrupt: true);
  }

  /// Asks how the four check items went; resolves when answered or skipped.
  Future<void> _askSelfCheck() async {
    final card = _card;
    if (card == null || card.check.isEmpty || !mounted) return;
    _selfAnswers.clear();
    _locked = false;
    final c = _selfCheck = Completer<void>();
    setState(() {});
    await c.future;
  }

  void _closeSelfCheck({required bool save}) {
    final c = _selfCheck;
    if (c == null) return;
    if (_results.isNotEmpty) {
      final answers = save && _selfAnswers.isNotEmpty
          ? {for (final e in _selfAnswers.entries) e.key.name: e.value.index}
          : null;
      if (answers != null) _lastSelf[_results.last.exerciseId] = answers;
      _results[_results.length - 1] = _results.last.withChecks(
        selfCheck: answers,
        form: _form?.countsByKey,
      );
    }
    _selfCheck = null;
    c.complete();
  }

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
    _coachReady = _loadCoach();
    if (PoseEngine.supported) {
      Storage.loadPoseEngineTrial().then((on) async {
        if (!on) return;
        final d = await PoseEngine.start();
        if (mounted && d != null) setState(() => _trialEngine = true);
      });
    }
    Storage.loadDevMenu().then((on) {
      if (mounted && on) setState(() => _showPoseRate = true);
    });
    _detector = _makeDetector(accurate: true);
    WakelockPlus.enable();
    _initCamera();
    _uiTick = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!mounted || _phase == _Phase.done) return;
      // pocket holds are timed by the clock, not by the pose
      if (_pocket &&
          _selfCheck == null &&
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
      if (widget.startPocket == null) {
        _lastCountWith = await Storage.loadCountPocket()
            ? _CountWith.pocket
            : _CountWith.camera;
      }
      await _openCamera(zoomHint: saved);
      await _coachReady;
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
    // Widest view first (2026-12-13): the whole body has to fit, and stepping
    // back is harder than zooming in. A zoom the user set is kept.
    _zoom = (zoomHint ?? (_zoomTouched ? _zoom : _minZoom)).clamp(
      _minZoom,
      _maxZoom,
    );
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
    _zoomTouched = true;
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
    if (!_startApplied) {
      _startApplied = true;
      _countChosen = true;
      if (widget.startPocket != null) {
        _lastCountWith = widget.startPocket!
            ? _CountWith.pocket
            : _CountWith.camera;
      }
    }
    final spec = _exercise.repSpec;
    _repCounter = spec == null ? null : RepCounter(spec);
    _holdCounter.reset();
    _rest.reset();
    _currentSets.clear();
    _setIdx = 0;
    _recorder = null; // created lazily once we know image dims
    final card = _card;
    _form = card == null
        ? null
        : FormAnalyzer(
            checks: card.faults.keys.toSet(),
            spec: spec,
            hold: _isTimeMode,
            kneeNeutral: _body?.kneeRatio,
          );
    _script = card == null
        ? null
        : CoachScript(
            card: card,
            ko: S.isKo,
            lastSelf: _lastSelf[_exercise.id],
          );
    _formNow = null;
    CoachVoice.say(
      _script?.intro(S.isKo ? _exercise.nameKo : _exercise.nameEn),
      interrupt: true,
    );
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

  /// Swaps camera and pocket for the exercise about to start (and the ones
  /// after it) without asking again: the choice was made in the briefing.
  void _switchCountWith() {
    _pocketTimer?.cancel();
    _pocketCountdown = 0;
    final toPocket = _countWith != _CountWith.pocket;
    Storage.saveCountPocket(toPocket);
    toPocket ? _choosePocket() : _chooseCamera();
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
    _poseMotion.clear();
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
    _coachNewSet();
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
        _coachRep(_motion.reps);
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
  List<Offset?> _smoothOverlay(List<Offset?> prev, List<Offset?> raw) {
    if (raw.isEmpty) {
      _missed = const [];
      return raw;
    }
    if (prev.length != raw.length) {
      _missed = List<int>.filled(raw.length, 0);
      return List<Offset?>.of(raw);
    }
    if (_missed.length != raw.length) _missed = List<int>.filled(raw.length, 0);
    final out = List<Offset?>.filled(raw.length, null);
    for (var i = 0; i < raw.length; i++) {
      final r = raw[i], p = prev[i];
      if (r == null) {
        // a joint the model lost for a moment stays where it was for a few
        // samples, so limbs do not blink out in the middle of a movement
        if (p != null && _missed[i] < _holdSamples) {
          _missed[i]++;
          out[i] = p;
        }
        continue;
      }
      _missed[i] = 0;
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

  /// True once the middle of the torso has moved less than 3 % of the frame
  /// for [_steadyFor].
  bool _steady(Pose pose, double w, double h) {
    final pts = [
      PoseLandmarkType.leftShoulder,
      PoseLandmarkType.rightShoulder,
      PoseLandmarkType.leftHip,
      PoseLandmarkType.rightHip,
    ].map((t) => pose.landmarks[t]).whereType<PoseLandmark>().toList();
    if (pts.isEmpty) return false;
    final c = Offset(
      pts.map((p) => p.x).reduce((a, b) => a + b) / pts.length / w,
      pts.map((p) => p.y).reduce((a, b) => a + b) / pts.length / h,
    );
    final now = DateTime.now();
    final at = _steadyAt;
    if (_steadySince == null || at == null || (c - at).distance > 0.03) {
      _steadySince = now;
      _steadyAt = c;
      return false;
    }
    return now.difference(_steadySince!) >= _steadyFor;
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
    _lastInferMs = ms;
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
    if (_busy || _phase == _Phase.done || _selfCheck != null) return;
    _busy = true;
    try {
      final input = _toInputImage(image);
      if (input == null) {
        _poseError ??= 'image format ${image.format.raw}';
        return;
      }
      final t0 = DateTime.now();
      final Pose? pose;
      if (_trialEngine) {
        Pose? p;
        try {
          p = await PoseEngine.detect(image, input.metadata!.rotation.rawValue);
        } catch (e) {
          // the trial engine failed: ML Kit takes over from the next frame
          _trialEngine = false;
          debugPrint('[pose] trial engine failed: $e');
          return;
        }
        pose = p;
        _lastInferMs = DateTime.now().difference(t0).inMilliseconds;
      } else {
        final poses = await _detector.processImage(input);
        _noteInference(DateTime.now().difference(t0).inMilliseconds);
        pose = poses.isEmpty ? null : poses.first;
      }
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
      _poseMotion.push(_overlay);

      final restFlipped = _rest.update(pose);

      switch (_phase) {
        case _Phase.ready:
          if (_countWith == _CountWith.camera &&
              pose != null &&
              bodyInFrame(pose) &&
              _steady(pose, w.toDouble(), h.toDouble())) {
            _phase = _Phase.working;
            _setStartedAt = DateTime.now();
            _steadySince = null;
            _coachNewSet();
            // whatever happened while getting into place is not a rep
            _repCounter?.reset();
            _holdCounter.reset();
          } else if (pose == null || !bodyInFrame(pose)) {
            _steadySince = null;
          }
        case _Phase.working:
          if (pose != null) {
            _recorder ??= PoseRecorder(
              imageW: w,
              imageH: h,
              exerciseId: _exercise.id,
            );
            _recorder!.addFrame(pose, resting: false);
            _coachFrame(pose);
            if (_isTimeMode) {
              _holdCounter.update(pose);
              if (_holdCounter.heldSec >= _planned.targetTimeSec) {
                _completeSet();
              }
            } else if (_repCounter != null) {
              final before = _repCounter!.reps;
              _repCounter!.update(pose);
              if (_repCounter!.reps > before) {
                _sayRep(_repCounter!.reps);
                _coachRep(_repCounter!.reps);
              }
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
    if (_selfCheck != null) return;
    final now = DateTime.now();
    _coachSetEnd(lastSet: _setIdx + 1 >= _planned.sets);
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
    _coachNewSet();
    _rest.reset();
  }

  Future<void> _finishExercise() async {
    await _recordExercise();
    await _askSelfCheck();
    if (!mounted) return;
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

  /// The move under way, as done so far, into the results.
  Future<void> _recordExercise() async {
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
        form: _form?.countsByKey,
      ),
    );
    _currentSets.clear();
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
    _poseMotion.dispose();
    if (_trialEngine) PoseEngine.stop();
    _uiTick?.cancel();
    _pocketTimer?.cancel();
    _accel?.cancel();
    _gyro?.cancel();
    CountVoice.stop();
    CoachVoice.stop();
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

    // Four tiers that never overlap (review 3.4, 42): the bar on top, one
    // line of guidance, the camera (or the pocket count), the controls at
    // the bottom where the thumb is.
    return Scaffold(
      backgroundColor: GfColors.bg,
      body: Stack(
        fit: StackFit.expand,
        children: [
          Column(
            children: [
              SafeArea(bottom: false, child: _topBar()),
              _guide(),
              if (_phase == _Phase.ready) _preCheck(),
              const SizedBox(height: 8),
              Expanded(child: _pocket ? _pocketCount() : _cameraArea(_camera)),
              _pocket ? _pocketControls() : _hud(),
            ],
          ),
          if (_phase == _Phase.resting) _restOverlay(),
          if (_pocket && _locked) _lockOverlay(),
          if (_selfCheck != null) _selfCheckOverlay(),
        ],
      ),
    );
  }

  Widget _barButton(
    IconData icon,
    VoidCallback? onPressed, {
    String? tooltip,
  }) => IconButton(
    tooltip: tooltip,
    style: IconButton.styleFrom(backgroundColor: GfColors.surface),
    icon: Icon(icon, color: GfColors.text),
    onPressed: onPressed,
  );

  /// Tier 1: leave, what the screen shows, and where we are in the session.
  Widget _topBar() {
    final ready = _phase == _Phase.ready;
    final items = widget.day.items;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
      child: Row(
        children: [
          _barButton(Icons.close, _confirmExit, tooltip: S.t('exitTitle')),
          const SizedBox(width: 4),
          if (_pocket)
            _barButton(
              Icons.lock_outline,
              ready ? null : () => setState(() => _locked = true),
              tooltip: S.t('lockScreen'),
            )
          else
            _viewSwitch(),
          if (ready && _countWith != null) ...[
            const SizedBox(width: 4),
            _barButton(
              Icons.swap_horiz,
              _switchCountWith,
              tooltip: S.t('countWithChange'),
            ),
          ],
          const SizedBox(width: 12),
          // one segment per move
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_exerciseIdx + 1} / ${items.length}  ·  ${_exercise.name(S.isKo)}',
                  style: GfType.label.copyWith(color: GfColors.text),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    for (var i = 0; i < items.length; i++)
                      Expanded(
                        child: Container(
                          height: 4,
                          margin: const EdgeInsets.only(right: 3),
                          decoration: BoxDecoration(
                            color: i < _exerciseIdx
                                ? GfColors.action
                                : i == _exerciseIdx
                                ? GfColors.text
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
        ],
      ),
    );
  }

  /// Tier 2: the one thing to know right now.
  (String, Color, IconData) get _guideLine {
    if (_pocket) {
      if (_phase == _Phase.ready) {
        return (S.t('pocketPutAway'), GfColors.action, Icons.vibration);
      }
      return (
        S.t(
          _isTimeMode
              ? 'pocketTiming'
              : _pocketStill
              ? 'pocketStill'
              : 'pocketCounting',
        ),
        GfColors.textDim,
        Icons.vibration,
      );
    }
    if (_poseError != null) {
      return (S.t('poseErr'), GfColors.warn, Icons.error_outline);
    }
    if (_phase == _Phase.ready) {
      return (S.t('getInFrame'), GfColors.camera, Icons.accessibility_new);
    }
    if (_privacy && _overlay.isEmpty) {
      return (S.t('noBodyTitle'), GfColors.warn, Icons.accessibility_new);
    }
    final fault = _formNow;
    if (fault != null && _phase == _Phase.working) {
      final fix = _card?.faults[fault]?.of(S.isKo);
      if (fix != null) return (fix, GfColors.warn, Icons.record_voice_over);
    }
    if (_repCounter == null && !_isTimeMode) {
      return (S.t('manualCountHint'), GfColors.textDim, Icons.touch_app);
    }
    return (_nextLine, GfColors.textDim, Icons.arrow_forward);
  }

  Widget _guide() {
    final (text, color, icon) = _guideLine;
    return Container(
      constraints: const BoxConstraints(minHeight: 44),
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: const BoxDecoration(
        color: GfColors.surface,
        borderRadius: GfRadius.smAll,
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GfType.label.copyWith(color: color),
            ),
          ),
        ],
      ),
    );
  }

  /// Tier 3 (camera): the picture at its own shape, never cropped, so what
  /// you see is what the counter sees. The joints are drawn on the same box,
  /// so they sit on the body.
  Widget _cameraArea(CameraController? cam) {
    if (cam == null || !cam.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    final ps = cam.value.previewSize;
    // upright phone: the sensor's long side runs down the screen
    final aspect = ps == null
        ? 3 / 4
        : (ps.width < ps.height ? ps.width / ps.height : ps.height / ps.width);
    final picture = Stack(
      fit: StackFit.expand,
      children: [
        // Silhouette mode shows the same camera picture, frosted: shapes
        // and light come through (so you can tell where you stand), faces
        // and details do not. A dark wash keeps the figure readable.
        if (_privacy) ...[
          ClipRect(
            child: ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: 28,
                sigmaY: 28,
                tileMode: TileMode.clamp,
              ),
              child: CameraPreview(cam),
            ),
          ),
          const ColoredBox(color: Color(0x660A0C10)),
        ] else
          CameraPreview(cam),
        // privacy mode: a solid human figure drawn from the same joints
        // figure and skeleton follow [_poseMotion], repainted every display frame
        if (_overlay.isNotEmpty)
          ListenableBuilder(
            listenable: _poseMotion,
            builder: (context, _) {
              final pts = _poseMotion.points.isEmpty
                  ? _overlay
                  : _poseMotion.points;
              return Stack(
                fit: StackFit.expand,
                children: [
                  // privacy mode: a solid human figure drawn from the joints
                  if (_privacy)
                    CustomPaint(painter: BodySilhouettePainter(points: pts)),
                  // skeleton (thinner over the silhouette so the body reads)
                  CustomPaint(
                    painter: SkeletonPainter(
                      points: pts,
                      strokeWidth: _privacy ? 2.5 : 4,
                      glow: !_privacy,
                    ),
                  ),
                ],
              );
            },
          ),
        if (_showPoseRate)
          Positioned(
            left: 8,
            bottom: 8,
            child: ListenableBuilder(
              listenable: _poseMotion,
              builder: (context, _) => Text(
                '${_trialEngine ? 'mediapipe-${PoseEngine.delegate} '
                          '(${PoseEngine.convertMs}+${PoseEngine.inferMs}ms)' : (_accurate ? 'mlkit-accurate' : 'mlkit-base')} · '
                '${_poseMotion.samplesPerSecond.toStringAsFixed(1)}/s · '
                '${_lastInferMs}ms',
                style: const TextStyle(
                  color: Color(0xFFFFFFFF),
                  fontSize: 11,
                  height: 1,
                ),
              ),
            ),
          ),
      ],
    );
    return ClipRect(
      child: Stack(
        fit: StackFit.expand,
        children: [
          LayoutBuilder(
            builder: (context, c) {
              var w = c.maxWidth;
              var h = w / aspect;
              if (h > c.maxHeight) {
                h = c.maxHeight;
                w = h * aspect;
              }
              return Center(
                child: SizedBox(
                  width: w,
                  height: h,
                  child: ClipRRect(
                    borderRadius: GfRadius.mdAll,
                    child: picture,
                  ),
                ),
              );
            },
          ),
          if (_privacy && _overlay.isEmpty && _phase != _Phase.resting)
            _noBodyHint(),
          // zoom rail: always there, so its limits can be explained
          Positioned(
            right: 12,
            top: 0,
            bottom: 0,
            child: Center(child: _zoomRail()),
          ),
        ],
      ),
    );
  }

  Widget _zoomRail() => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      _zoomButton(
        Icons.add,
        _canZoomIn ? () => _setZoom(_zoom + _zoomStep) : _explainZoomLimit,
        dim: !_canZoomIn,
      ),
      Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: const BoxDecoration(
          color: Colors.black54,
          borderRadius: GfRadius.smAll,
        ),
        child: Text(
          '${_zoom.toStringAsFixed(1)}x',
          style: GfType.caption.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      _zoomButton(
        Icons.remove,
        _canZoomOut ? () => _setZoom(_zoom - _zoomStep) : _explainZoomLimit,
        dim: !_canZoomOut,
      ),
      const SizedBox(height: 10),
      if (_cameras.length >= 2) _zoomButton(Icons.cameraswitch, _flipCamera),
    ],
  );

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

  /// The count against the target: "7 / 12 회", or "18 / 30 초" for holds.
  (int, int, String) get _count {
    if (_isTimeMode) {
      return (
        _pocket ? _pocketHeldSec : _holdCounter.heldSec.floor(),
        _planned.targetTimeSec,
        S.t('seconds'),
      );
    }
    return (
      _pocket ? _motion.reps : (_repCounter?.reps ?? 0),
      _planned.targetReps,
      S.t('reps'),
    );
  }

  /// "세트 2 / 3" with one dot per set.
  Widget _setRow() => Row(
    children: [
      Text(
        '${S.t('set')} ${_setIdx + 1} / ${_planned.sets}',
        style: GfType.label.copyWith(color: GfColors.textDim),
      ),
      const Spacer(),
      _setDots(),
    ],
  );

  Widget _controlsPanel(List<Widget> children) => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      color: GfColors.surface,
      borderRadius: GfRadius.sheetTop,
    ),
    child: SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    ),
  );

  /// Counted to the target, or nothing counts for us: then the button is
  /// the main action and says so.
  Widget _setDoneButton({required bool strong}) => SizedBox(
    height: 52,
    child: FilledButton(
      onPressed: _phase == _Phase.working ? _completeSet : null,
      style: FilledButton.styleFrom(
        backgroundColor: strong ? GfColors.action : GfColors.surfaceHi,
        foregroundColor: strong ? GfColors.onAction : GfColors.text,
        shape: const RoundedRectangleBorder(borderRadius: GfRadius.mdAll),
        textStyle: GfType.title2,
      ),
      child: Text(S.t('setDone')),
    ),
  );

  /// Tier 4 (camera): the count you read from across the room, the sets,
  /// and one wide button for the thumb.
  Widget _hud() {
    final ready = _phase == _Phase.ready;
    final (current, target, unit) = _count;
    final progress = target <= 0 ? 0.0 : (current / target).clamp(0.0, 1.0);
    final hit = !ready && target > 0 && current >= target;
    final accent = ready
        ? GfColors.textDim
        : hit
        ? GfColors.camera
        : GfColors.action;
    final manual = _repCounter == null && !_isTimeMode;

    return _controlsPanel([
      _setRow(),
      const SizedBox(height: 4),
      Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text('$current', style: GfType.numberL.copyWith(color: accent)),
          const SizedBox(width: 8),
          Text(
            '/ $target',
            style: GfType.title1.copyWith(color: GfColors.textDim),
          ),
          const SizedBox(width: 6),
          Text(unit, style: GfType.label.copyWith(color: GfColors.textDim)),
        ],
      ),
      const SizedBox(height: 8),
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: progress,
          minHeight: 6,
          backgroundColor: Colors.white12,
          valueColor: AlwaysStoppedAnimation(accent),
        ),
      ),
      const SizedBox(height: 12),
      _setDoneButton(strong: hit || manual),
    ]);
  }

  /// Tier 3 (pocket): one number, big. While the phone goes into the
  /// pocket it is the countdown; then it is the count.
  Widget _pocketCount() {
    final ready = _phase == _Phase.ready;
    final (current, target, unit) = _count;
    final hit = !ready && target > 0 && current >= target;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FittedBox(
              child: Text(
                ready ? '$_pocketCountdown' : '$current',
                style: GfType.numberL.copyWith(
                  fontSize: 144,
                  height: 1.05,
                  color: hit ? GfColors.camera : GfColors.action,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              ready ? S.t('pocketCountdownUnit') : '/ $target $unit',
              style: GfType.title2.copyWith(color: GfColors.textDim),
            ),
            const SizedBox(height: 24),
            // what the buzzes mean, one per line
            for (final line in S.t('pocketDoneHint').split(' · '))
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  line,
                  textAlign: TextAlign.center,
                  style: GfType.caption.copyWith(color: GfColors.textDim),
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Tier 4 (pocket): the button sits where the thumb is. While locked it
  /// says how to unlock instead.
  Widget _pocketControls() {
    if (_locked) {
      return _controlsPanel([
        SizedBox(
          height: 52,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock, color: GfColors.textDim, size: 18),
              const SizedBox(width: 8),
              Text(
                S.t('holdToUnlock'),
                style: GfType.label.copyWith(color: GfColors.textDim),
              ),
            ],
          ),
        ),
      ]);
    }
    final ready = _phase == _Phase.ready;
    return _controlsPanel([
      _setRow(),
      const SizedBox(height: 12),
      _setDoneButton(strong: _pocketStill),
      if (!ready) ...[
        const SizedBox(height: 8),
        Text(
          S.t(_pocketStill ? 'pocketStillHint' : 'pocketMissedHint'),
          textAlign: TextAlign.center,
          style: GfType.caption.copyWith(color: GfColors.textDim),
        ),
      ],
    ]);
  }

  /// Rest: a ring that fills toward the three-minute default, what is next,
  /// and one button to go again.
  static const _checkIcons = {
    CheckKey.posture: Icons.accessibility_new,
    CheckKey.force: Icons.bolt,
    CheckKey.breath: Icons.air,
    CheckKey.muscle: Icons.fitness_center,
  };

  /// Before the first rep: the four things to keep in mind for this move.
  Widget _preCheck() {
    final card = _card;
    if (card == null || card.check.isEmpty) return const SizedBox.shrink();
    final ko = S.isKo;
    final focus = _script?.focus;
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      decoration: const BoxDecoration(
        color: GfColors.surface,
        borderRadius: GfRadius.smAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            S.t('chkPre'),
            style: GfType.caption.copyWith(color: GfColors.textDim),
          ),
          for (final k in CheckKey.values)
            if (card.check[k] != null)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      _checkIcons[k],
                      size: 16,
                      color: k == focus ? GfColors.action : GfColors.textDim,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '${CoachScript.label(k, ko)} · ${card.check[k]!.of(ko)}',
                        style: GfType.label.copyWith(
                          color: k == focus ? GfColors.action : GfColors.text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }

  /// After the move: how did each of the four go? Three answers each.
  Widget _selfCheckOverlay() {
    final card = _card;
    if (card == null) return const SizedBox.shrink();
    final ko = S.isKo;
    final seen = _form?.ranked ?? const <MapEntry<FormCheck, int>>[];
    Widget choice(CheckKey k, SelfRating r, String label) {
      final on = _selfAnswers[k] == r;
      return Expanded(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: Material(
            color: on ? GfColors.action : GfColors.surfaceHi,
            borderRadius: GfRadius.smAll,
            child: InkWell(
              borderRadius: GfRadius.smAll,
              onTap: () => setState(() => _selfAnswers[k] = r),
              child: Container(
                constraints: const BoxConstraints(minHeight: 44),
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: GfType.label.copyWith(
                    color: on ? GfColors.onAction : GfColors.text,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    return ColoredBox(
      color: GfColors.bg,
      child: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
                children: [
                  Text(
                    S.t('chkTitle').replaceAll('{t}', _exercise.name(ko)),
                    style: GfType.title1,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    S.t('chkSub'),
                    style: GfType.label.copyWith(color: GfColors.textDim),
                  ),
                  for (final k in CheckKey.values)
                    if (card.check[k] != null) ...[
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Icon(
                            _checkIcons[k],
                            size: 18,
                            color: GfColors.camera,
                          ),
                          const SizedBox(width: 6),
                          Text(CoachScript.label(k, ko), style: GfType.title2),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        card.check[k]!.of(ko),
                        style: GfType.body.copyWith(color: GfColors.textDim),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          choice(k, SelfRating.minded, S.t('chkMinded')),
                          choice(k, SelfRating.missed, S.t('chkMissed')),
                          choice(k, SelfRating.unsure, S.t('chkUnsure')),
                        ],
                      ),
                    ],
                  if (!_pocket && _form != null) ...[
                    const SizedBox(height: 22),
                    Text(S.t('chkSeen'), style: GfType.title2),
                    const SizedBox(height: 6),
                    if (seen.isEmpty)
                      Text(
                        S.t('chkSeenNone'),
                        style: GfType.body.copyWith(color: GfColors.textDim),
                      )
                    else
                      for (final e in seen.take(3))
                        if (card.faults[e.key] != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${e.value}${S.t('chkTimes')}',
                                  style: GfType.label.copyWith(
                                    color: GfColors.warn,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    card.faults[e.key]!.of(ko),
                                    style: GfType.body,
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ],
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
              child: Row(
                children: [
                  TextButton(
                    onPressed: () => _closeSelfCheck(save: false),
                    child: Text(
                      S.t('chkSkip'),
                      style: GfType.label.copyWith(color: GfColors.textDim),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SizedBox(
                      height: 56,
                      child: FilledButton(
                        onPressed: _selfAnswers.isEmpty
                            ? null
                            : () => _closeSelfCheck(save: true),
                        child: Text(S.t('chkSave')),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _restOverlay() {
    final restSec = _rest.restStartedAt == null
        ? 0
        : DateTime.now().difference(_rest.restStartedAt!).inSeconds;
    // the default rest is 3 min (see AcsmScheduler.prescribe): the ring fills
    // up to it and turns green once the full rest is in
    const target = AcsmScheduler.defaultRestSec;
    final rested = restSec >= target;
    final color = rested ? GfColors.neon : GfColors.cyan;
    // opaque: the count behind it must not show through
    return ColoredBox(
      color: GfColors.bg,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Transform.translate(
                  offset: const Offset(-16, 0),
                  child: _barButton(
                    Icons.close,
                    _confirmExit,
                    tooltip: S.t('exitTitle'),
                  ),
                ),
              ),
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
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${S.t('set')} ${_setIdx + 1} / ${_planned.sets}',
                    style: const TextStyle(
                      color: GfColors.textDim,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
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
                      borderRadius: BorderRadius.circular(20),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                    ),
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

  /// Silhouette mode with nobody found: the guide line says so; here is how
  /// to fix it, inside the camera box.
  Widget _noBodyHint() {
    return Center(
      child: Padding(
        // clear of the zoom rail on the right
        padding: const EdgeInsets.fromLTRB(72, 0, 72, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.accessibility_new,
              size: 48,
              color: GfColors.textDim,
            ),
            const SizedBox(height: 10),
            Text(
              _poseError == null ? S.t('noBodySub') : '$_poseError',
              textAlign: TextAlign.center,
              style: GfType.label.copyWith(color: GfColors.text),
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

  /// Swallows every tap while the phone is in a pocket; a long press brings
  /// the controls back (the bottom panel says so).
  Widget _lockOverlay() => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onLongPress: () => setState(() => _locked = false),
    child: const SizedBox.expand(),
  );

  bool get _anythingDone => _results.isNotEmpty || _currentSets.isNotEmpty;

  /// Leaving keeps what was done: "save what I did and end" is the main
  /// button (review 4.5). With nothing done there is nothing to save.
  Future<void> _confirmExit() async {
    final done = _anythingDone;
    final title = S.t('exitTitle');
    final sub = S.t(done ? 'exitSub' : 'exitSubNone');
    final leaveLabel = S.t(done ? 'exitSave' : 'exitNoSave');
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        if (isCupertino(ctx)) {
          return CupertinoAlertDialog(
            title: Text(title),
            content: Text(sub),
            actions: [
              CupertinoDialogAction(
                isDefaultAction: true,
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(leaveLabel),
              ),
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(S.t('keepGoing')),
              ),
            ],
          );
        }
        return AlertDialog(
          backgroundColor: GfColors.surface,
          title: Text(title),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(sub, style: GfType.body.copyWith(color: GfColors.textDim)),
              const SizedBox(height: 20),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: Text(leaveLabel),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: Text(S.t('keepGoing')),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (leave != true || !mounted) return;
    if (!done) {
      // nothing to keep: no empty session in the records
      Navigator.of(context).pop();
      return;
    }
    // keep the sets of the move under way, then end here
    if (_currentSets.isNotEmpty) await _recordExercise();
    if (_phase != _Phase.done) await _finishWorkout();
    if (mounted) setState(() {});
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
                  _summaryTile(
                    S.t('totalTime'),
                    '$min:${sec.toString().padLeft(2, '0')}',
                  ),
                  const SizedBox(width: 10),
                  _summaryTile(S.t('totalReps'), '$totalReps'),
                  const SizedBox(width: 10),
                  _summaryTile(S.t('avgRest'), durationText(avgRest)),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                S.t('sumByMove'),
                style: const TextStyle(
                  color: GfColors.textDim,
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                ),
              ),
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
                                exerciseByIdOrNull(
                                      r.exerciseId,
                                    )?.name(S.isKo) ??
                                    r.exerciseId,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                            Text(
                              r.sets.map((x) => '${x.reps}').join(' · '),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                                color: GfColors.neon,
                              ),
                            ),
                            if (r.targetReps > 0)
                              Text(
                                '  / ${r.targetReps}',
                                style: const TextStyle(
                                  color: GfColors.textDim,
                                  fontSize: 13,
                                ),
                              ),
                          ],
                        ),
                      ),
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '${S.t('motionDataSize')} $kb KB',
                        style: const TextStyle(
                          color: GfColors.textDim,
                          fontSize: 12,
                        ),
                      ),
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
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: GfColors.textDim, fontSize: 12),
          ),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
                color: GfColors.neon,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
