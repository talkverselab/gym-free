import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/exercise_catalog.dart';
import '../data/storage.dart';
import '../models/models.dart';
import 'replay_screen.dart';
import 'session_review_screen.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => HistoryScreenState();
}

class HistoryScreenState extends State<HistoryScreen> {
  List<WorkoutSession> _sessions = [];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    final s = await Storage.loadSessions();
    if (!mounted) return;
    setState(() {
      _sessions = s;
      _loaded = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final ko = S.isKo;
    final df = DateFormat(ko ? 'M월 d일 (E) HH:mm' : 'MMM d (E) HH:mm',
        ko ? 'ko' : 'en');
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('tabHistory'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : _sessions.isEmpty
              ? Center(
                  child: Text(S.t('noHistory'),
                      style: const TextStyle(color: GfColors.textDim)))
              : RefreshIndicator(
                  onRefresh: reload,
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 24),
                    itemCount: _sessions.length,
                    itemBuilder: (ctx, i) {
                      final s = _sessions[i];
                      return Card(
                        child: ExpansionTile(
                          shape: const Border(),
                          title: Text(df.format(s.date),
                              style: const TextStyle(
                                  fontWeight: FontWeight.w700)),
                          subtitle: Text(
                            '${s.totalDurationSec ~/ 60}${S.t('minutes')} · '
                            '${S.t('totalReps')} ${s.totalReps} · '
                            '${S.t('avgRest')} ${s.avgRestSec.toStringAsFixed(0)}${S.t('seconds')}',
                            style: const TextStyle(
                                color: GfColors.textDim, fontSize: 13),
                          ),
                          childrenPadding:
                              const EdgeInsets.fromLTRB(16, 0, 16, 12),
                          children: [
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton.icon(
                                icon: const Icon(Icons.edit_note,
                                    size: 18, color: GfColors.cyan),
                                label: Text(S.t('reviewRecords'),
                                    style: const TextStyle(
                                        color: GfColors.cyan)),
                                onPressed: () async {
                                  final changed = await Navigator.of(context)
                                      .push<bool>(
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          SessionReviewScreen(session: s),
                                    ),
                                  );
                                  if (changed == true) reload();
                                },
                              ),
                            ),
                            for (final e in s.exercises)
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                          exerciseById(e.exerciseId).name(ko)),
                                    ),
                                    Text(
                                      e.sets
                                          .map((x) => '${x.reps}')
                                          .join(' / '),
                                      style: const TextStyle(
                                          color: GfColors.textDim),
                                    ),
                                    const SizedBox(width: 8),
                                    if (e.poseFile != null)
                                      IconButton(
                                        icon: const Icon(Icons.play_circle,
                                            color: GfColors.neon),
                                        tooltip: S.t('replay'),
                                        onPressed: () =>
                                            Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (_) => ReplayScreen(
                                                poseFile: e.poseFile!),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}
