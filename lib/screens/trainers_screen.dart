import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../models/trainer.dart';
import '../services/auth_service.dart';
import '../services/trainer_service.dart';
import 'login_screen.dart';
import 'trainer_common.dart';
import 'trainer_detail_screen.dart';

/// "트레이너 찾기" — the paid tier's shop window.
///
/// Active trainers only, ordered master → good reputation → basic and by
/// score inside a tier, filterable by specialty. Everything the marketplace
/// needs lives on the server, so this screen has three empty-handed states and
/// each of them has to look deliberate: signed out, backend not there yet,
/// and nobody registered yet.
class TrainersScreen extends StatefulWidget {
  const TrainersScreen({super.key});

  @override
  State<TrainersScreen> createState() => TrainersScreenState();
}

class TrainersScreenState extends State<TrainersScreen> {
  List<TrainerListing> _all = const [];
  bool _loading = true;
  bool _failed = false;
  String? _specialty;

  @override
  void initState() {
    super.initState();
    reload();
  }

  Future<void> reload() async {
    if (!AuthService.signedIn) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    if (mounted) setState(() => _loading = true);
    final res = await TrainerService.activeTrainers();
    if (!mounted) return;
    setState(() {
      _loading = false;
      _failed = !res.ok;
      _all = res.value ?? const [];
    });
  }

  /// Tags actually in use, so the filter row never offers an empty result.
  List<String> get _tags {
    final seen = <String>{};
    for (final l in _all) {
      seen.addAll(l.trainer.specialties);
    }
    return [for (final id in kTrainerSpecialties) if (seen.contains(id)) id];
  }

  List<TrainerListing> get _visible {
    final tag = _specialty;
    // RLS already limits the rows to active trainers; filtering again here is
    // the belt to that pair of braces — a pending or hidden trainer is never
    // one server-side mistake away from being listed.
    final active =
        _all.where((l) => l.trainer.status == TrainerStatus.active).toList();
    if (tag == null) return active;
    return active.where((l) => l.trainer.specialties.contains(tag)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('trFindTitle'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: SafeArea(top: false, child: _body()),
    );
  }

  Widget _body() {
    if (!AuthService.signedIn) {
      return TrainerStateView(
        icon: Icons.lock_outline,
        title: S.t('trSignInNeeded'),
        body: S.t('trSignInSub'),
        actionLabel: S.t('loginTitle'),
        onAction: () async {
          final ok = await Navigator.of(context)
              .push<bool>(MaterialPageRoute(builder: (_) => const LoginScreen()));
          if (ok == true) await reload();
        },
      );
    }
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_failed) {
      return TrainerStateView(
        icon: Icons.cloud_off,
        title: S.t('trNotReady'),
        body: S.t('trNotReadySub'),
        actionLabel: S.t('trRetry'),
        onAction: reload,
      );
    }
    if (_all.isEmpty) {
      return TrainerStateView(
        icon: Icons.people_alt_outlined,
        title: S.t('trEmpty'),
        body: S.t('trEmptySub'),
        actionLabel: S.t('trRetry'),
        onAction: reload,
      );
    }
    final tags = _tags;
    final list = _visible;
    return RefreshIndicator(
      onRefresh: reload,
      color: GfColors.neon,
      backgroundColor: GfColors.surface,
      child: ListView(
        padding: const EdgeInsets.only(bottom: 28),
        children: [
          if (tags.isNotEmpty) _filterRow(tags),
          for (final l in list) _card(l),
          if (list.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 48),
              child: Text(S.t('trEmpty'),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: GfColors.textDim)),
            ),
        ],
      ),
    );
  }

  Widget _filterRow(List<String> tags) => SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
        child: Row(
          children: [
            ChoiceChip(
              label: Text(S.t('trFilterAll')),
              selected: _specialty == null,
              onSelected: (_) => setState(() => _specialty = null),
            ),
            for (final id in tags) ...[
              const SizedBox(width: 8),
              ChoiceChip(
                label: Text(specialtyLabel(id)),
                selected: _specialty == id,
                onSelected: (on) =>
                    setState(() => _specialty = on ? id : null),
              ),
            ],
          ],
        ),
      );

  Widget _card(TrainerListing l) {
    final t = l.trainer;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () async {
          await Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => TrainerDetailScreen(trainerId: t.userId)));
          if (mounted) await reload();
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TrainerPhotoBox(url: l.photoUrl, width: 82, height: 96),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            t.displayName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                                fontSize: 17, fontWeight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 8),
                        TierBadge(t.tier, small: true),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded,
                            size: 16, color: GfColors.neon),
                        const SizedBox(width: 3),
                        Text(scoreText(l.score.score),
                            style: const TextStyle(
                                fontSize: 14, fontWeight: FontWeight.w800)),
                        const SizedBox(width: 8),
                        Text(
                          S
                              .t('trReviewCount')
                              .replaceFirst('{n}', '${l.score.countedReviews}'),
                          style: const TextStyle(
                              color: GfColors.textDim, fontSize: 12),
                        ),
                      ],
                    ),
                    if (t.specialties.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          for (final id in t.specialties.take(3))
                            _tagChip(specialtyLabel(id)),
                        ],
                      ),
                    ],
                    const SizedBox(height: 8),
                    Text(
                      l.lowestPriceKrw == null
                          ? S.t('trNoPrice')
                          : '${S.t('trFrom')} ${wonText(l.lowestPriceKrw!)}',
                      style: TextStyle(
                        color: l.lowestPriceKrw == null
                            ? GfColors.textDim
                            : GfColors.neon,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tagChip(String label) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        decoration: BoxDecoration(
          color: GfColors.surfaceHi,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(label,
            style: const TextStyle(color: GfColors.textDim, fontSize: 11)),
      );
}
