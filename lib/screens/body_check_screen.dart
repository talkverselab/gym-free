import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/storage.dart';
import '../logic/body_calibration.dart';
import '../logic/body_map.dart';
import '../models/body_profile.dart';
import '../services/coach_voice.dart';
import '../widgets/skeleton_painter.dart';

typedef _T = PoseLandmarkType;

/// One captured pose: the still (kept only until the check is saved) and
/// the joints found on it, in the still's own pixels.
class _Shot {
  final String? path;
  final Size size;
  final Map<_T, Offset> joints;
  _Shot(this.path, this.size, this.joints);
}

enum _Stage { intro, capture, review }

/// The first body check: a short guide, three poses in front of the camera,
/// then every found point laid over the stills for the member to correct.
/// The result is a [BodyProfile] that the live analysis leans on.
class BodyCheckScreen extends StatefulWidget {
  const BodyCheckScreen({super.key});

  @override
  State<BodyCheckScreen> createState() => _BodyCheckScreenState();
}

class _BodyCheckScreenState extends State<BodyCheckScreen>
    with SingleTickerProviderStateMixin {
  _Stage _stage = _Stage.intro;
  String _sex = 'm';
  double _heightCm = 170;
  BodyProfile? _saved;

  // capture
  List<CameraDescription> _cameras = const [];
  CameraController? _camera;
  CameraDescription? _desc;
  bool _front = true;
  final _stream = PoseDetector(
    options: PoseDetectorOptions(mode: PoseDetectionMode.stream),
  );
  final _single = PoseDetector(
    options: PoseDetectorOptions(
      model: PoseDetectionModel.accurate,
      mode: PoseDetectionMode.single,
    ),
  );
  bool _busy = false;
  bool _shooting = false;
  int _step = 0;
  List<Offset?> _overlay = const [];
  List<Offset?> _plain = const [];
  String _hint = 'bodyHintWhole';
  DateTime? _readySince;
  String? _error;

  // review
  final Map<BodyStep, _Shot> _shots = {};
  Map<String, (double, double)> _adjust = {};
  final Set<String> _moved = {};
  BodyStep _tab = BodyStep.front;
  BodyLayer _layer = BodyLayer.joint;
  String? _picked;

  late final AnimationController _demo = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 9),
  )..repeat();

  BodyStep get _current => BodyStep.values[_step];

  @override
  void initState() {
    super.initState();
    CoachVoice.load();
    Storage.loadProfile().then((p) {
      if (!mounted || p == null) return;
      setState(() {
        _sex = p.sex == 'f' ? 'f' : 'm';
        _heightCm = p.heightCm;
      });
    });
    BodyProfile.load().then((b) {
      if (!mounted || b == null) return;
      setState(() {
        _saved = b;
        _sex = b.sex;
        _adjust = Map.of(b.adjust);
      });
    });
  }

  @override
  void dispose() {
    _demo.dispose();
    _closeCamera();
    _stream.close();
    _single.close();
    _dropStills();
    CoachVoice.stop();
    super.dispose();
  }

  void _dropStills() {
    for (final s in _shots.values) {
      final p = s.path;
      if (p == null) continue;
      try {
        File(p).deleteSync();
      } catch (_) {}
    }
  }

  Future<void> _closeCamera() async {
    final c = _camera;
    _camera = null;
    if (c == null) return;
    try {
      if (c.value.isStreamingImages) await c.stopImageStream();
    } catch (_) {}
    await c.dispose();
  }

  // ------------------------------------------------------------ capture
  Future<void> _begin({int from = 0}) async {
    setState(() {
      _stage = _Stage.capture;
      _step = from;
      _error = null;
    });
    try {
      if (_cameras.isEmpty) _cameras = await availableCameras();
      await _openCamera();
      _announce();
    } catch (e) {
      if (mounted) setState(() => _error = '$e');
    }
  }

  Future<void> _openCamera() async {
    await _closeCamera();
    final want = _front ? CameraLensDirection.front : CameraLensDirection.back;
    final desc = _cameras.firstWhere(
      (c) => c.lensDirection == want,
      orElse: () => _cameras.first,
    );
    _desc = desc;
    final c = CameraController(
      desc,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: Platform.isAndroid
          ? ImageFormatGroup.nv21
          : ImageFormatGroup.bgra8888,
    );
    await c.initialize();
    try {
      await c.setZoomLevel(await c.getMinZoomLevel());
    } catch (_) {}
    await c.startImageStream(_onImage);
    if (!mounted) {
      await c.dispose();
      return;
    }
    setState(() => _camera = c);
  }

  void _announce() {
    _readySince = null;
    _hint = 'bodyHintWhole';
    CoachVoice.say(S.t('bodySay${_current.name}'), interrupt: true);
  }

  static const _orientations = {
    DeviceOrientation.portraitUp: 0,
    DeviceOrientation.landscapeLeft: 90,
    DeviceOrientation.portraitDown: 180,
    DeviceOrientation.landscapeRight: 270,
  };

  InputImage? _input(CameraImage image) {
    final camera = _desc!;
    InputImageRotation? rotation;
    if (Platform.isIOS) {
      rotation = InputImageRotationValue.fromRawValue(camera.sensorOrientation);
    } else {
      var comp = _orientations[_camera!.value.deviceOrientation];
      if (comp == null) return null;
      comp = camera.lensDirection == CameraLensDirection.front
          ? (camera.sensorOrientation + comp) % 360
          : (camera.sensorOrientation - comp + 360) % 360;
      rotation = InputImageRotationValue.fromRawValue(comp);
    }
    final format = InputImageFormatValue.fromRawValue(image.format.raw);
    if (rotation == null || format == null || image.planes.isEmpty) return null;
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

  /// What still keeps this pose from being measured, or null when ready.
  String? _blocker(Pose pose, List<Offset?> norm) {
    final l = pose.landmarks;
    for (final t in kStepNeeds[_current]!) {
      final p = norm.length > t.index ? norm[t.index] : null;
      if ((l[t]?.likelihood ?? 0) < 0.5 || p == null) return 'bodyHintWhole';
      if (p.dx < 0.02 || p.dx > 0.98 || p.dy < 0.02 || p.dy > 0.98) {
        return 'bodyHintWhole';
      }
    }
    Offset at(_T t) => Offset(l[t]!.x, l[t]!.y);
    final ls = at(_T.leftShoulder), rs = at(_T.rightShoulder);
    final torso =
        ((ls + rs) / 2 - (at(_T.leftHip) + at(_T.rightHip)) / 2).distance;
    if (torso < 1) return 'bodyHintWhole';
    final wide = (ls - rs).distance / torso;
    switch (_current) {
      case BodyStep.front:
        if (wide < 0.55) return 'bodyHintFront';
      case BodyStep.arms:
        if (wide < 0.55) return 'bodyHintFront';
        final lw = l[_T.leftWrist], rw = l[_T.rightWrist];
        if (lw == null || rw == null) return 'bodyHintArms';
        if ((lw.y - ls.dy).abs() > torso * 0.3 ||
            (rw.y - rs.dy).abs() > torso * 0.3) {
          return 'bodyHintArms';
        }
      case BodyStep.side:
        if (wide > 0.32) return 'bodyHintSide';
    }
    return null;
  }

  Future<void> _onImage(CameraImage image) async {
    if (_busy || _shooting || _stage != _Stage.capture) return;
    _busy = true;
    try {
      final input = _input(image);
      if (input == null) return;
      final poses = await _stream.processImage(input);
      if (!mounted || _shooting) return;
      if (poses.isEmpty) {
        setState(() {
          _overlay = const [];
          _hint = 'bodyHintWhole';
          _readySince = null;
        });
        return;
      }
      final pose = poses.first;
      final size = Size(image.width.toDouble(), image.height.toDouble());
      final rot = input.metadata!.rotation.rawValue;
      final mirror = _desc!.lensDirection == CameraLensDirection.front;
      final plain = normalizedPoints(
        pose: pose,
        imageSize: size,
        rotationDegrees: rot,
        mirror: false,
      );
      final shown = mirror
          ? [for (final p in plain) p == null ? null : Offset(1 - p.dx, p.dy)]
          : plain;
      // still enough? the largest move of any needed joint since last frame
      var moved = 0.0;
      for (final t in kStepNeeds[_current]!) {
        final a = _plain.length > t.index ? _plain[t.index] : null;
        final b = plain.length > t.index ? plain[t.index] : null;
        if (a != null && b != null) {
          moved = math.max(moved, (a - b).distance);
        }
      }
      final block =
          _blocker(pose, plain) ?? (moved > 0.02 ? 'bodyHintHold' : null);
      final now = DateTime.now();
      _plain = plain;
      setState(() {
        _overlay = shown;
        _hint = block ?? 'bodyHintHold';
        _readySince = block == null ? (_readySince ?? now) : null;
      });
      if (_readySince != null &&
          now.difference(_readySince!).inMilliseconds >= 1800) {
        _shoot();
      }
    } catch (e) {
      debugPrint('[body] $e');
    } finally {
      _busy = false;
    }
  }

  /// Takes the still, finds the joints on it and moves on.
  Future<void> _shoot() async {
    final c = _camera;
    if (c == null || _shooting) return;
    setState(() => _shooting = true);
    final step = _current;
    final fallback = _plain;
    try {
      HapticFeedback.mediumImpact();
      if (c.value.isStreamingImages) await c.stopImageStream();
      final file = await c.takePicture();
      final still = await decodeImageFromList(await file.readAsBytes());
      final size = Size(still.width.toDouble(), still.height.toDouble());
      still.dispose();
      var joints = <_T, Offset>{};
      try {
        final found = await _single.processImage(
          InputImage.fromFilePath(file.path),
        );
        if (found.isNotEmpty) {
          found.first.landmarks.forEach((t, l) {
            if (kJointNames.containsKey(t) && l.likelihood >= 0.3) {
              joints[t] = Offset(l.x, l.y);
            }
          });
        }
      } catch (e) {
        debugPrint('[body] still: $e');
      }
      if (BodyCalibration.missing(step, joints).isNotEmpty) {
        // the still could not be read: use what the live view last saw
        joints = {
          for (final t in kJointNames.keys)
            if (fallback.length > t.index && fallback[t.index] != null)
              t: Offset(
                fallback[t.index]!.dx * size.width,
                fallback[t.index]!.dy * size.height,
              ),
        };
      }
      final old = _shots[step]?.path;
      if (old != null) {
        try {
          File(old).deleteSync();
        } catch (_) {}
      }
      _shots[step] = _Shot(file.path, size, joints);
      if (!mounted) return;
      final next = BodyStep.values.indexWhere((s) => !_shots.containsKey(s));
      if (next < 0) {
        await _closeCamera();
        CoachVoice.say(S.t('bodySayReview'), interrupt: true);
        setState(() {
          _stage = _Stage.review;
          _tab = step;
          _shooting = false;
        });
      } else {
        setState(() {
          _step = next;
          _shooting = false;
          _overlay = const [];
        });
        _announce();
        await c.startImageStream(_onImage);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _shooting = false;
          _error = '$e';
        });
      }
    }
  }

  // ------------------------------------------------------------- review
  BodyProfile get _draft => BodyCalibration.measure(
    {for (final e in _shots.entries) e.key: e.value.joints},
    sex: _sex,
    adjust: _adjust,
    edited: _moved.length,
  );

  Future<void> _save() async {
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    await _draft.save();
    _dropStills();
    _shots.clear();
    messenger.showSnackBar(SnackBar(content: Text(S.t('bodySaved'))));
    nav.pop(true);
  }

  Future<void> _retake(BodyStep s) async {
    final p = _shots.remove(s)?.path;
    if (p != null) {
      try {
        File(p).deleteSync();
      } catch (_) {}
    }
    await _begin(from: s.index);
  }

  // -------------------------------------------------------------- build
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: GfColors.bg,
    appBar: AppBar(title: Text(S.t('bodyTitle'))),
    body: SafeArea(
      child: switch (_stage) {
        _Stage.intro => _intro(),
        _Stage.capture => _capture(),
        _Stage.review => _review(),
      },
    ),
  );

  Widget _intro() {
    final saved = _saved;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
      children: [
        // the moving guide: the three poses, one after another
        AspectRatio(
          aspectRatio: 1.25,
          child: DecoratedBox(
            decoration: const BoxDecoration(
              color: GfColors.surface,
              borderRadius: GfRadius.mdAll,
            ),
            child: AnimatedBuilder(
              animation: _demo,
              builder: (_, _) {
                final (points, step) = _demoFrame(_demo.value, _sex);
                return Stack(
                  children: [
                    Positioned.fill(
                      child: CustomPaint(
                        painter: SkeletonPainter(
                          points: points,
                          color: GfColors.camera,
                          strokeWidth: 5,
                        ),
                      ),
                    ),
                    Positioned(
                      left: 14,
                      top: 12,
                      child: Text(
                        '${step.index + 1}/3  ${S.t('bodyStep${step.name}')}',
                        style: GfType.label.copyWith(color: GfColors.text),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(S.t('bodyLead'), style: GfType.body),
        const SizedBox(height: 16),
        Text(S.t('bodyPrep'), style: GfType.title2),
        for (final k in ['bodyPrep1', 'bodyPrep2', 'bodyPrep3', 'bodyPrep4'])
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 9, right: 10),
                  child: Icon(Icons.circle, size: 5, color: GfColors.action),
                ),
                Expanded(child: Text(S.t(k), style: GfType.body)),
              ],
            ),
          ),
        const SizedBox(height: 18),
        Text(S.t('bodySteps'), style: GfType.title2),
        for (final s in BodyStep.values)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              '${s.index + 1}. ${S.t('bodyStep${s.name}')} — ${S.t('bodyDo${s.name}')}',
              style: GfType.body,
            ),
          ),
        const SizedBox(height: 18),
        Text(S.t('bodySex'), style: GfType.title2),
        const SizedBox(height: 4),
        Text(
          S.t('bodySexSub'),
          style: GfType.label.copyWith(color: GfColors.textDim),
        ),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: [
            ButtonSegment(value: 'm', label: Text(S.t('bodyMale'))),
            ButtonSegment(value: 'f', label: Text(S.t('bodyFemale'))),
          ],
          selected: {_sex},
          onSelectionChanged: (v) => setState(() => _sex = v.first),
        ),
        const SizedBox(height: 14),
        Text(
          S.t('bodyPrivacy'),
          style: GfType.label.copyWith(color: GfColors.textDim),
        ),
        if (saved != null && saved.measured) ...[
          const SizedBox(height: 18),
          Text(S.t('bodyLast'), style: GfType.title2),
          const SizedBox(height: 6),
          _measures(saved),
        ],
        const SizedBox(height: 20),
        Row(
          children: [
            OutlinedButton.icon(
              onPressed: () => CoachVoice.say(
                '${S.t('bodyLead')} ${S.t('bodyPrep1')} ${S.t('bodyPrep2')} '
                '${S.t('bodyPrep3')}',
                interrupt: true,
              ),
              icon: const Icon(Icons.volume_up_outlined),
              label: Text(S.t('bodyListen')),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 56,
                child: FilledButton(
                  onPressed: () {
                    _dropStills();
                    _shots.clear();
                    _begin();
                  },
                  child: Text(S.t('bodyStart')),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _capture() {
    final c = _camera;
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            '${S.t('bodyCamError')}\n$_error',
            textAlign: TextAlign.center,
            style: GfType.body,
          ),
        ),
      );
    }
    if (c == null || !c.value.isInitialized) {
      return const Center(child: CircularProgressIndicator());
    }
    final ready = _readySince != null;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_step + 1}/3  ${S.t('bodyStep${_current.name}')}',
                      style: GfType.title2,
                    ),
                    Text(
                      S.t('bodyDo${_current.name}'),
                      style: GfType.label.copyWith(color: GfColors.textDim),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: S.t('bodyFlip'),
                onPressed: _shooting
                    ? null
                    : () async {
                        _front = !_front;
                        await _openCamera();
                      },
                icon: const Icon(Icons.cameraswitch_outlined),
              ),
            ],
          ),
        ),
        Expanded(
          child: Center(
            child: AspectRatio(
              aspectRatio: 1 / c.value.aspectRatio,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  CameraPreview(c),
                  CustomPaint(
                    painter: SkeletonPainter(
                      points: _overlay,
                      color: ready ? GfColors.action : GfColors.camera,
                    ),
                  ),
                  if (_shooting)
                    const ColoredBox(
                      color: Color(0x88000000),
                      child: Center(child: CircularProgressIndicator()),
                    ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: Row(
            children: [
              Icon(
                ready ? Icons.check_circle : Icons.info_outline,
                color: ready ? GfColors.action : GfColors.warn,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  S.t(ready ? 'bodyHintHold' : _hint),
                  style: GfType.body,
                ),
              ),
              TextButton(
                onPressed: _shooting ? null : _shoot,
                child: Text(S.t('bodyShootNow')),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _review() {
    final shot = _shots[_tab];
    final draft = _draft;
    final ko = S.isKo;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: Row(
            children: [
              for (final s in BodyStep.values)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(S.t('bodyStep${s.name}')),
                    selected: _tab == s,
                    onSelected: (_) => setState(() {
                      _tab = s;
                      _picked = null;
                    }),
                  ),
                ),
              const Spacer(),
              TextButton(
                onPressed: () => _retake(_tab),
                child: Text(S.t('bodyRetake')),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
          child: Row(
            children: [
              for (final l in BodyLayer.values)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(S.t('bodyLayer${l.name}')),
                    selected: _layer == l,
                    onSelected: (_) => setState(() {
                      _layer = l;
                      _picked = null;
                    }),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: shot == null
              ? const SizedBox.shrink()
              : _ShotEditor(
                  shot: shot,
                  profile: draft,
                  layer: _layer,
                  picked: _picked,
                  onPick: (id) => setState(() => _picked = id),
                  onJoint: (t, at) => setState(() {
                    shot.joints[t] = at;
                    _moved.add('${_tab.name}.${t.name}');
                  }),
                  onAdjust: (id, d) => setState(() {
                    final a = _adjust[id] ?? (0.0, 0.0);
                    _adjust = {..._adjust, id: (a.$1 + d.$1, a.$2 + d.$2)};
                    _moved.add(id);
                  }),
                ),
        ),
        Container(
          color: GfColors.surface,
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _picked == null
                    ? S.t('bodyEditHint')
                    : _pickedName(shot, draft, ko),
                style: GfType.label.copyWith(
                  color: _picked == null ? GfColors.textDim : GfColors.action,
                ),
              ),
              const SizedBox(height: 6),
              _measures(draft),
              const SizedBox(height: 8),
              Row(
                children: [
                  if (_moved.isNotEmpty)
                    TextButton(
                      onPressed: () => setState(() {
                        _adjust = {};
                        _moved.removeWhere((m) => !m.contains('.'));
                      }),
                      child: Text(S.t('bodyResetPoints')),
                    ),
                  const Spacer(),
                  SizedBox(
                    height: 52,
                    child: FilledButton(
                      onPressed: _save,
                      child: Text(S.t('bodySave')),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _pickedName(_Shot? shot, BodyProfile draft, bool ko) {
    final id = _picked!;
    for (final e in kJointNames.entries) {
      if (e.key.name == id) return ko ? e.value.$1 : e.value.$2;
    }
    if (shot == null) return id;
    for (final p in BodyMap.place(shot.joints, draft)) {
      if (p.id == id) return p.name(ko);
    }
    return id;
  }

  /// The measured lengths in cm, with the ones worth a second look marked.
  Widget _measures(BodyProfile b) {
    final doubt = b.doubtful.toSet();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 2,
          children: [
            for (final s in Seg.values)
              Text(
                '${S.t('bodySeg${s.name}')} ${b.cm(s, _heightCm).round()}cm',
                style: GfType.label.copyWith(
                  color: doubt.contains(s) ? GfColors.warn : GfColors.text,
                ),
              ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          doubt.isEmpty
              ? S
                    .t('bodyPointCount')
                    .replaceAll('{n}', '${BodyMap.total}')
                    .replaceAll('{e}', '${b.edited}')
              : S.t('bodyDoubt'),
          style: GfType.caption.copyWith(
            color: doubt.isEmpty ? GfColors.textDim : GfColors.warn,
          ),
        ),
      ],
    );
  }
}

/// The still with every point of the chosen layer as a handle to drag.
class _ShotEditor extends StatelessWidget {
  final _Shot shot;
  final BodyProfile profile;
  final BodyLayer layer;
  final String? picked;
  final ValueChanged<String?> onPick;
  final void Function(_T, Offset) onJoint;
  final void Function(String, (double, double)) onAdjust;

  const _ShotEditor({
    required this.shot,
    required this.profile,
    required this.layer,
    required this.picked,
    required this.onPick,
    required this.onJoint,
    required this.onAdjust,
  });

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final k = math.min(
        box.maxWidth / shot.size.width,
        box.maxHeight / shot.size.height,
      );
      final w = shot.size.width * k, h = shot.size.height * k;
      final points = BodyMap.place(shot.joints, profile);
      final handles = <String, Offset>{
        if (layer == BodyLayer.joint)
          for (final e in shot.joints.entries) e.key.name: e.value
        else
          for (final p in points)
            if (p.def.layer == layer) p.id: p.at,
      };
      String? nearest(Offset local) {
        final at = local / k;
        String? best;
        var bestD = 34 / k;
        handles.forEach((id, p) {
          final d = (p - at).distance;
          if (d < bestD) {
            bestD = d;
            best = id;
          }
        });
        return best;
      }

      return Center(
        child: SizedBox(
          width: w,
          height: h,
          child: GestureDetector(
            onTapDown: (d) => onPick(nearest(d.localPosition)),
            onPanStart: (d) => onPick(nearest(d.localPosition)),
            onPanUpdate: (d) {
              final id = picked;
              if (id == null) return;
              final delta = d.delta / k;
              if (layer == BodyLayer.joint) {
                for (final t in shot.joints.keys) {
                  if (t.name == id) {
                    onJoint(t, shot.joints[t]! + delta);
                    return;
                  }
                }
              } else {
                for (final p in points) {
                  if (p.id == id) {
                    onAdjust(id, p.dragToAdjust(delta));
                    return;
                  }
                }
              }
            },
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (shot.path != null)
                  Image.file(File(shot.path!), fit: BoxFit.fill)
                else
                  const ColoredBox(color: GfColors.surface),
                CustomPaint(
                  painter: _PointsPainter(
                    joints: shot.joints,
                    points: points,
                    layer: layer,
                    picked: picked,
                    scale: k,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
}

class _PointsPainter extends CustomPainter {
  final Map<_T, Offset> joints;
  final List<BodyPoint> points;
  final BodyLayer layer;
  final String? picked;
  final double scale;

  _PointsPainter({
    required this.joints,
    required this.points,
    required this.layer,
    required this.picked,
    required this.scale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final bone = Paint()
      ..color = GfColors.camera.withValues(alpha: 0.75)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (final (a, b) in kBones) {
      final pa = joints[a], pb = joints[b];
      if (pa != null && pb != null) {
        canvas.drawLine(pa * scale, pb * scale, bone);
      }
    }
    void dot(Offset at, Color c, bool on, bool active) {
      final p = at * scale;
      if (on) {
        canvas.drawCircle(p, 15, Paint()..color = c.withValues(alpha: 0.30));
      }
      canvas.drawCircle(
        p,
        active ? 6 : 3,
        Paint()..color = active ? c : c.withValues(alpha: 0.45),
      );
      if (active) {
        canvas.drawCircle(
          p,
          6,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.5
            ..color = const ui.Color(0xCC000000),
        );
      }
    }

    for (final p in points) {
      final c = p.def.layer == BodyLayer.muscle
          ? GfColors.error
          : GfColors.text;
      dot(p.at, c, p.id == picked, p.def.layer == layer);
    }
    joints.forEach((t, at) {
      dot(at, GfColors.camera, t.name == picked, layer == BodyLayer.joint);
    });
  }

  @override
  bool shouldRepaint(_PointsPainter old) => true;
}

/// The guide figure: front, arms out, side — eased from one to the next.
(List<Offset?>, BodyStep) _demoFrame(double v, String sex) {
  final b = BodyProfile.standard(sex);
  Map<_T, Offset> pose(BodyStep s) {
    const cx = 0.5, top = 0.12, u = 0.78;
    final sw = b.of(Seg.shoulderW) * u / 2, hw = b.of(Seg.hipW) * u / 2;
    final sy = top + 0.14 * u;
    final hy = sy + b.of(Seg.torso) * u;
    final ky = hy + b.of(Seg.thigh) * u;
    final ay = top + u;
    final ua = b.of(Seg.upperArm) * u, fa = b.of(Seg.forearm) * u;
    // side-on the two halves fall on one line and the feet point forward
    final side = s == BodyStep.side;
    final k = side ? 0.08 : 1.0;
    // arm direction: down and slightly out, or straight out
    final ang = s == BodyStep.arms ? 0.0 : (side ? 1.5 : 1.25);
    final dx = math.cos(ang), dy = math.sin(ang);
    Offset arm(double sgn, double len) => Offset(
      cx + sgn * (sw * k + dx * len * (side ? 0.2 : 1)),
      sy + dy * len,
    );
    return {
      _T.nose: Offset(cx + (side ? 0.03 : 0), top),
      _T.leftShoulder: Offset(cx + sw * k, sy),
      _T.rightShoulder: Offset(cx - sw * k, sy),
      _T.leftElbow: arm(1, ua),
      _T.rightElbow: arm(-1, ua),
      _T.leftWrist: arm(1, ua + fa),
      _T.rightWrist: arm(-1, ua + fa),
      _T.leftHip: Offset(cx + hw * k, hy),
      _T.rightHip: Offset(cx - hw * k, hy),
      _T.leftKnee: Offset(cx + hw * k * 1.2, ky),
      _T.rightKnee: Offset(cx - hw * k * 1.2, ky),
      _T.leftAnkle: Offset(cx + hw * k * 1.4, ay),
      _T.rightAnkle: Offset(cx - hw * k * 1.4, ay),
      _T.leftHeel: Offset(cx + hw * k * 1.4 - (side ? 0.02 : 0), ay + 0.02),
      _T.rightHeel: Offset(cx - hw * k * 1.4 - (side ? 0.02 : 0), ay + 0.02),
      _T.leftFootIndex: Offset(
        cx + hw * k * 1.4 + (side ? 0.07 : 0.02),
        ay + 0.03,
      ),
      _T.rightFootIndex: Offset(
        cx - hw * k * 1.4 + (side ? 0.07 : -0.02),
        ay + 0.03,
      ),
    };
  }

  // each pose: hold for most of its third, then ease into the next
  final x = v * 3;
  final i = x.floor() % 3;
  final f = x - x.floor();
  final from = pose(BodyStep.values[i]);
  final to = pose(BodyStep.values[(i + 1) % 3]);
  final t = Curves.easeInOut.transform(((f - 0.7) / 0.3).clamp(0.0, 1.0));
  final out = List<Offset?>.filled(_T.values.length, null);
  from.forEach((k, a) => out[k.index] = Offset.lerp(a, to[k], t));
  return (out, BodyStep.values[i]);
}
