import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../models/trainer.dart';
import '../services/auth_service.dart';
import '../services/trainer_service.dart';
import 'trainer_common.dart';

/// One trainer, everything a customer needs to decide: photos, who they are,
/// what they charge, and the score.
///
/// What is *not* here is deliberate — review bodies belong to the customer
/// who wrote them, so no screen in the app renders them for anyone else.
class TrainerDetailScreen extends StatefulWidget {
  final String trainerId;

  const TrainerDetailScreen({super.key, required this.trainerId});

  @override
  State<TrainerDetailScreen> createState() => _TrainerDetailScreenState();
}

class _TrainerDetailScreenState extends State<TrainerDetailScreen> {
  TrainerDetail? _detail;
  bool _loading = true;
  bool _failed = false;
  bool _starting = false;
  int _photo = 0;
  int? _planId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final res = await TrainerService.detail(widget.trainerId);
    if (!mounted) return;
    setState(() {
      _loading = false;
      _failed = !res.ok || res.value == null;
      _detail = res.value;
      // the cheapest plan is pre-selected; the list comes back price-ordered
      _planId = res.value?.plans.isNotEmpty == true
          ? res.value!.plans.first.id
          : null;
    });
  }

  /// Phase 1 goes exactly this far: a `pending_payment` contract row and a
  /// note saying so. The PG hand-off is phase 2.
  Future<void> _start() async {
    final d = _detail;
    TrainerPlan? plan;
    for (final p in d?.plans ?? const <TrainerPlan>[]) {
      if (p.id == _planId) plan = p;
    }
    if (d == null || plan == null) {
      _say(S.t('trPickPlan'));
      return;
    }
    setState(() => _starting = true);
    final ok = await TrainerService.startContract(
      trainerId: d.trainer.userId,
      plan: plan,
      commissionPct: d.trainer.commissionPct,
    );
    if (!mounted) return;
    setState(() => _starting = false);
    _say(ok ? S.t('trStartMade') : S.t('trStartFailed'));
  }

  void _say(String text) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text), backgroundColor: GfColors.surfaceHi),
      );

  @override
  Widget build(BuildContext context) {
    final d = _detail;
    return Scaffold(
      appBar: AppBar(
        title: Text(d?.trainer.displayName ?? S.t('trDetailTitle'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: _body(d),
      bottomNavigationBar: d == null ? null : _startBar(d),
    );
  }

  Widget _body(TrainerDetail? d) {
    if (!AuthService.signedIn) {
      return TrainerStateView(
        icon: Icons.lock_outline,
        title: S.t('trSignInNeeded'),
        body: S.t('trSignInSub'),
      );
    }
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_failed || d == null) {
      return TrainerStateView(
        icon: Icons.cloud_off,
        title: S.t('trNotReady'),
        body: S.t('trNotReadySub'),
        actionLabel: S.t('trRetry'),
        onAction: () {
          setState(() => _loading = true);
          _load();
        },
      );
    }
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        _carousel(d),
        _header(d),
        if (d.trainer.bio.trim().isNotEmpty) ...[
          _sectionTitle(S.t('trAbout')),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(d.trainer.bio,
                style: const TextStyle(fontSize: 15, height: 1.6)),
          ),
        ],
        if (d.trainer.specialties.isNotEmpty) ...[
          _sectionTitle(S.t('trSpecialties')),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final id in d.trainer.specialties)
                  Chip(
                    label: Text(specialtyLabel(id)),
                    backgroundColor: GfColors.surfaceHi,
                    side: BorderSide.none,
                  ),
              ],
            ),
          ),
        ],
        if (d.trainer.certs.isNotEmpty) ...[
          _sectionTitle(S.t('trCerts')),
          for (final c in d.trainer.certs) _certRow(c),
        ],
        _sectionTitle(S.t('trPlans')),
        if (d.plans.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Text(S.t('trPlanNone'),
                style: const TextStyle(color: GfColors.textDim)),
          )
        else
          for (final p in d.plans) _planTile(p),
      ],
    );
  }

  Widget _carousel(TrainerDetail d) {
    if (d.photoUrls.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
        child: TrainerPhotoBox(url: null, width: double.infinity, height: 220),
      );
    }
    return Column(
      children: [
        SizedBox(
          height: 280,
          child: PageView.builder(
            itemCount: d.photoUrls.length,
            onPageChanged: (i) => setState(() => _photo = i),
            itemBuilder: (_, i) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: TrainerPhotoBox(
                  url: d.photoUrls[i],
                  width: double.infinity,
                  height: 268,
                  radius: const BorderRadius.all(Radius.circular(18))),
            ),
          ),
        ),
        if (d.photoUrls.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < d.photoUrls.length; i++)
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i == _photo ? GfColors.neon : GfColors.surfaceHi,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _header(TrainerDetail d) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Flexible(
                  child: Text(d.trainer.displayName,
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.w900)),
                ),
                const SizedBox(width: 10),
                TierBadge(d.trainer.tier),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.star_rounded, size: 20, color: GfColors.neon),
                const SizedBox(width: 4),
                Text(scoreText(d.score.score),
                    style: const TextStyle(
                        fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(width: 10),
                Text(
                  S
                      .t('trReviewCount')
                      .replaceFirst('{n}', '${d.score.countedReviews}'),
                  style:
                      const TextStyle(color: GfColors.textDim, fontSize: 13),
                ),
              ],
            ),
          ],
        ),
      );

  Widget _certRow(TrainerCert c) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        child: Row(
          children: [
            Icon(
              c.verified ? Icons.verified : Icons.workspace_premium_outlined,
              size: 18,
              color: c.verified ? GfColors.neon : GfColors.textDim,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                c.issuer.isEmpty ? c.name : '${c.name} · ${c.issuer}',
                style: const TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
      );

  Widget _planTile(TrainerPlan p) {
    final selected = p.id == _planId;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
            color: selected ? GfColors.neon : Colors.transparent, width: 1.4),
      ),
      child: InkWell(
        onTap: () => setState(() => _planId = p.id),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(p.title,
                        style: const TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w800)),
                  ),
                  Text(wonText(p.priceKrw),
                      style: const TextStyle(
                          color: GfColors.neon,
                          fontSize: 16,
                          fontWeight: FontWeight.w900)),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '${S.t('trWeeks').replaceFirst('{n}', '${p.weeks}')}'
                ' · ${p.sessions == null ? S.t('trUnlimited') : S.t('trSessions').replaceFirst('{n}', '${p.sessions}')}',
                style: const TextStyle(color: GfColors.textDim, fontSize: 13),
              ),
              if (p.description.trim().isNotEmpty) ...[
                const SizedBox(height: 8),
                Text(p.description,
                    style: const TextStyle(fontSize: 14, height: 1.5)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _startBar(TrainerDetail d) => SafeArea(
        minimum: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _starting || d.plans.isEmpty ? null : _start,
                child: Text(S.t('trStart')),
              ),
            ),
            const SizedBox(height: 6),
            Text(S.t('trStartPending'),
                style:
                    const TextStyle(color: GfColors.textDim, fontSize: 12)),
          ],
        ),
      );

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
        child: Text(text,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      );
}
