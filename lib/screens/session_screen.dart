import 'dart:async';
import 'dart:io';

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/storage.dart';
import '../logic/pose_math.dart';
import '../logic/pose_recorder.dart';
import '../logic/rep_counter.dart';
import '../logic/rest_detector.dart';
import '../models/models.dart';
import '../widgets/skeleton_painter.dart';
import 'session_review_screen.dart';

enum _Phase { ready, working, resting, done }

class SessionScreen extends StatefulWidget {
  final PlanDay day;
  const SessionScreen({super.key, required this.day});

  @override
  State<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends State<SessionScreen> {
  CameraController? _camera;
  CameraDescription? _cameraDesc;
  late final PoseDetector _detector;
  bool _busy = false;
  String? _error;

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

  /// Privacy mode: the camera keeps feeding the pose model, but the screen
  /// shows only a silhouette built from the joints — no camera image at all.
  /// Nothing else changes; no pixels were ever stored either way.
  bool _privacy = false;
  Timer? _uiTick;

  PlannedExercise get _planned => widget.day.items[_exerciseIdx];
  ExerciseDef get _exercise => exerciseById(_planned.exerciseId);
  bool get _isTimeMode => _exercise.countMode == CountMode.time;

  @override
  void initState() {
    super.initState();
    Storage.loadPrivacyMode().then((on) {
      if (mounted && on) setState(() => _privacy = true);
    });
    _detector = PoseDetector(
      options: PoseDetectorOptions(
        model: PoseDetectionModel.base,
        mode: PoseDetectionMode.stream,
      ),
    );
    _initCamera();
    _uiTick = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (mounted && _phase != _Phase.done) setState(() {});
    });
  }

  Future<void> _initCamera() async {
    try {
      final cameras = await availableCameras();
      final front = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cameras.first,
      );
      _cameraDesc = front;
      final controller = CameraController(
        front,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: Platform.isAndroid
            ? ImageFormatGroup.nv21
            : ImageFormatGroup.bgra8888,
      );
      await controller.initialize();
      await controller.startImageStream(_onImage);
      if (!mounted) return;
      setState(() => _camera = controller);
      _startExercise();
    } catch (e) {
      if (mounted) setState(() => _error = S.t('cameraDenied'));
    }
  }

  void _startExercise() {
    final spec = _exercise.repSpec;
    _repCounter = spec == null ? null : RepCounter(spec);
    _holdCounter.reset();
    _rest.reset();
    _currentSets.clear();
    _setIdx = 0;
    _recorder = null; // created lazily once we know image dims
    _phase = _Phase.ready;
    if (!_sessionWatch.isRunning) _sessionWatch.start();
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

  Future<void> _onImage(CameraImage image) async {
    if (_busy || _phase == _Phase.done) return;
    _busy = true;
    try {
      final input = _toInputImage(image);
      if (input == null) return;
      final poses = await _detector.processImage(input);
      final pose = poses.isEmpty ? null : poses.first;

      final rotDeg = input.metadata!.rotation.rawValue;
      final rotated = rotDeg == 90 || rotDeg == 270;
      final w = rotated ? image.height : image.width;
      final h = rotated ? image.width : image.height;

      // overlay points
      _overlay = pose == null
          ? const []
          : normalizedPoints(
              pose: pose,
              imageSize: Size(image.width.toDouble(), image.height.toDouble()),
              rotationDegrees: rotDeg,
              mirror: _cameraDesc!.lensDirection == CameraLensDirection.front,
            );

      final restFlipped = _rest.update(pose);

      switch (_phase) {
        case _Phase.ready:
          if (pose != null && bodyInFrame(pose)) {
            _phase = _Phase.working;
            _setStartedAt = DateTime.now();
          }
        case _Phase.working:
          if (pose != null) {
            _recorder ??= PoseRecorder(
                imageW: w, imageH: h, exerciseId: _exercise.id);
            _recorder!.addFrame(pose, resting: false);
            if (_isTimeMode) {
              _holdCounter.update(pose);
              if (_holdCounter.heldSec >= _planned.targetTimeSec) {
                _completeSet();
              }
            } else if (_repCounter != null) {
              _repCounter!.update(pose);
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
    } catch (_) {
      // drop frame
    } finally {
      _busy = false;
    }
  }

  void _completeSet() {
    final now = DateTime.now();
    final dur = _setStartedAt == null
        ? 0.0
        : now.difference(_setStartedAt!).inMilliseconds / 1000.0;
    final reps = _isTimeMode
        ? _holdCounter.heldSec.round()
        : (_repCounter?.reps ?? _planned.targetReps);
    _currentSets.add(SetRecord(
        reps: reps, durationSec: dur, restAfterSec: 0)); // rest patched later
    _repCounter?.reset();
    _holdCounter.reset();

    if (_setIdx + 1 >= _planned.sets) {
      _finishExercise();
    } else {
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
        : DateTime.now().difference(_rest.restStartedAt!).inMilliseconds / 1000.0;
    if (_currentSets.isNotEmpty) {
      final last = _currentSets.removeLast();
      _currentSets.add(SetRecord(
          reps: last.reps,
          durationSec: last.durationSec,
          restAfterSec: restSec));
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
    _results.add(ExerciseResult(
      exerciseId: _exercise.id,
      targetReps: _isTimeMode ? _planned.targetTimeSec : _planned.targetReps,
      sets: List.of(_currentSets),
      poseFile: poseFile,
    ));

    if (_exerciseIdx + 1 >= widget.day.items.length) {
      await _finishWorkout();
    } else {
      _exerciseIdx++;
      _startExercise();
    }
    if (mounted) setState(() {});
  }

  Future<void> _finishWorkout() async {
    _phase = _Phase.done;
    _sessionWatch.stop();
    await _camera?.stopImageStream();
    final session = WorkoutSession(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      exercises: _results,
      totalDurationSec: _sessionWatch.elapsed.inSeconds,
    );
    await Storage.saveSession(session);
    _savedSession = session;
  }

  @override
  void dispose() {
    _uiTick?.cancel();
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
        )),
      );
    }
    if (_phase == _Phase.done) return _summary();

    final cam = _camera;
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        fit: StackFit.expand,
        children: [
          if (cam == null || !cam.value.isInitialized)
            const Center(child: CircularProgressIndicator())
          else if (_privacy)
            const ColoredBox(color: GfColors.bg)
          else
            Center(child: CameraPreview(cam)),
          // privacy mode: a soft body mass drawn from the same joints
          if (_privacy && _overlay.isNotEmpty)
            CustomPaint(
                painter: SkeletonPainter(
                    points: _overlay,
                    color: GfColors.neon.withValues(alpha: 0.16),
                    strokeWidth: 42,
                    glow: false)),
          // skeleton overlay
          if (_overlay.isNotEmpty)
            CustomPaint(painter: SkeletonPainter(points: _overlay)),
          // top bar
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  IconButton(
                    style: IconButton.styleFrom(backgroundColor: Colors.black54),
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: _confirmExit,
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: S.t('privacyMode'),
                    style: IconButton.styleFrom(
                        backgroundColor:
                            _privacy ? GfColors.neon : Colors.black54),
                    icon: Icon(
                        _privacy ? Icons.visibility_off : Icons.visibility,
                        color: _privacy ? Colors.black : Colors.white),
                    onPressed: () {
                      setState(() => _privacy = !_privacy);
                      Storage.savePrivacyMode(_privacy);
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                          duration: const Duration(seconds: 2),
                          content: Text(_privacy
                              ? S.t('privacyOn')
                              : S.t('privacyOff'))));
                    },
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${_exercise.name(S.isKo)}  ·  ${S.t('sets')} ${_setIdx + 1}/${_planned.sets}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15),
                        overflow: TextOverflow.ellipsis,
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
        ],
      ),
    );
  }

  Widget _hud() {
    final String big;
    final String label;
    if (_phase == _Phase.ready) {
      big = '···';
      label = S.t('getInFrame');
    } else if (_isTimeMode) {
      big = '${_holdCounter.heldSec.floor()}';
      label =
          '${S.t('holdSeconds')} · ${S.t('target')} ${_planned.targetTimeSec}${S.t('seconds')}';
    } else if (_repCounter != null) {
      big = '${_repCounter!.reps}';
      label = '${S.t('target')} ${_planned.targetReps}${S.t('reps')}';
    } else {
      big = '-';
      label = '${S.t('target')} ${_planned.targetReps}${S.t('reps')}';
    }

    return SafeArea(
      child: Container(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          color: Colors.black.withValues(alpha: 0.65),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: _phase == _Phase.working
                  ? GfColors.neon
                  : GfColors.textDim,
              width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              big,
              style: const TextStyle(
                  color: GfColors.neon,
                  fontSize: 64,
                  fontWeight: FontWeight.w900,
                  height: 1),
            ),
            const SizedBox(width: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _phase == _Phase.ready ? S.t('getReady') : S.t('working'),
                  style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                      fontSize: 16),
                ),
                const SizedBox(height: 4),
                Text(label,
                    style:
                        const TextStyle(color: GfColors.textDim, fontSize: 13)),
                const SizedBox(height: 10),
                OutlinedButton(
                  onPressed: _phase == _Phase.working ? _completeSet : null,
                  style: OutlinedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    side: const BorderSide(color: GfColors.cyan),
                    foregroundColor: GfColors.cyan,
                  ),
                  child: Text(S.t('setDone')),
                ),
              ],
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
    return Container(
      color: Colors.black.withValues(alpha: 0.75),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(S.t('resting'),
                style: const TextStyle(
                    color: GfColors.cyan,
                    fontSize: 22,
                    fontWeight: FontWeight.w800)),
            const SizedBox(height: 12),
            Text(
              '${restSec ~/ 60}:${(restSec % 60).toString().padLeft(2, '0')}',
              style: const TextStyle(
                  color: Colors.white,
                  fontSize: 72,
                  fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(
              '${_exercise.name(S.isKo)} · ${S.t('sets')} ${_setIdx + 1}/${_planned.sets}',
              style: const TextStyle(color: GfColors.textDim),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _resumeFromRest,
              child: Text(S.t('working')),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmExit() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: GfColors.surface,
        title: Text(S.t('finishWorkout')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(S.t('back'))),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(S.t('finishWorkout'))),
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
    final totalReps =
        _results.fold(0, (a, e) => a + e.sets.fold(0, (b, s) => b + s.reps));
    final rests = _results
        .expand((e) => e.sets)
        .map((s) => s.restAfterSec)
        .where((r) => r > 0)
        .toList();
    final avgRest =
        rests.isEmpty ? 0.0 : rests.reduce((a, b) => a + b) / rests.length;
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
              const Spacer(),
              const Icon(Icons.emoji_events, color: GfColors.neon, size: 72),
              const SizedBox(height: 16),
              Text(S.t('workoutComplete'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 28, fontWeight: FontWeight.w900)),
              const SizedBox(height: 32),
              _summaryRow(S.t('totalTime'), '$min:${sec.toString().padLeft(2, '0')}'),
              _summaryRow(S.t('totalReps'), '$totalReps'),
              _summaryRow(
                  S.t('avgRest'), '${avgRest.toStringAsFixed(0)}${S.t('seconds')}'),
              _summaryRow(S.t('motionDataSize'), '$kb KB'),
              const Spacer(),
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
                              SessionReviewScreen(session: _savedSession!),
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
                onPressed: () => Navigator.of(context).pop(),
                child: Text(S.t('backToHome')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: GfColors.textDim, fontSize: 16)),
            Text(value,
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.w800, color: GfColors.neon)),
          ],
        ),
      );
}
