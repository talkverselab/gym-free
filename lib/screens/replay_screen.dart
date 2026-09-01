import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../logic/pose_recorder.dart';
import '../widgets/skeleton_painter.dart';

/// Plays back a recorded motion file as a stick-figure animation.
class ReplayScreen extends StatefulWidget {
  final String poseFile;
  const ReplayScreen({super.key, required this.poseFile});

  @override
  State<ReplayScreen> createState() => _ReplayScreenState();
}

class _ReplayScreenState extends State<ReplayScreen> {
  PoseRecording? _rec;
  bool _missing = false;
  Timer? _timer;
  int _tMs = 0;
  bool _playing = true;
  static const _tickMs = 33;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final rec = await PoseRecording.load(widget.poseFile);
    if (!mounted) return;
    setState(() {
      _rec = rec;
      _missing = rec == null;
    });
    if (rec != null) _start();
  }

  void _start() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(milliseconds: _tickMs), (_) {
      if (!_playing || _rec == null) return;
      setState(() {
        _tMs += _tickMs;
        if (_tMs > _rec!.durationMs) _tMs = 0;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  List<Offset?> _pointsAt(int tMs) {
    final rec = _rec!;
    final row = rec.frames[rec.frameIndexAt(tMs)];
    final out =
        List<Offset?>.filled(PoseLandmarkType.values.length, null);
    for (var i = 0; i < PoseLandmarkType.values.length; i++) {
      final x = row[1 + i * 3], y = row[2 + i * 3], lk = row[3 + i * 3];
      if (lk < 30) continue;
      out[i] = Offset(x / 4095, y / 4095);
    }
    return out;
  }

  @override
  Widget build(BuildContext context) {
    final rec = _rec;
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('motionReplay'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: _missing
          ? Center(child: Text(S.t('noHistory')))
          : rec == null
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        exerciseById(rec.exerciseId).name(S.isKo),
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF060709),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: GfColors.surfaceHi),
                        ),
                        child: AspectRatio(
                          aspectRatio: rec.w / rec.h,
                          child: CustomPaint(
                            painter: SkeletonPainter(
                                points: _pointsAt(_tMs), strokeWidth: 5),
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                      child: Row(
                        children: [
                          IconButton.filled(
                            style: IconButton.styleFrom(
                                backgroundColor: GfColors.neon,
                                foregroundColor: Colors.black),
                            icon: Icon(
                                _playing ? Icons.pause : Icons.play_arrow),
                            onPressed: () =>
                                setState(() => _playing = !_playing),
                          ),
                          Expanded(
                            child: Slider(
                              value: _tMs
                                  .toDouble()
                                  .clamp(0.0, rec.durationMs.toDouble()),
                              max: rec.durationMs
                                  .toDouble()
                                  .clamp(1.0, double.maxFinite),
                              activeColor: GfColors.neon,
                              onChanged: (v) =>
                                  setState(() => _tMs = v.round()),
                            ),
                          ),
                          Text(
                            '${(_tMs / 1000).toStringAsFixed(0)}s',
                            style: const TextStyle(color: GfColors.textDim),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}
