import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../models/trainer.dart';
import '../services/auth_service.dart';
import '../services/trainer_service.dart';
import 'login_screen.dart';
import 'trainer_common.dart';

/// "트레이너로 활동하기" — the other side of the marketplace.
///
/// The same account grows a trainer role: one `trainers` row, its photos and
/// its price list. Activation is not in here on purpose — a new row starts
/// `pending` and an admin flips it, so the screen explains the wait instead
/// of offering a switch that would not work.
///
/// Reviews are equally absent. A trainer sees the score, the tier and how
/// many reviews counted; the text belongs to the customer who wrote it.
class TrainerProfileScreen extends StatefulWidget {
  const TrainerProfileScreen({super.key});

  @override
  State<TrainerProfileScreen> createState() => _TrainerProfileScreenState();
}

class _TrainerProfileScreenState extends State<TrainerProfileScreen> {
  final _name = TextEditingController();
  final _bio = TextEditingController();

  Trainer? _trainer;
  TrainerScore? _score;
  List<TrainerPhoto> _photos = const [];
  List<TrainerPlan> _plans = const [];
  List<TrainerContract> _contracts = const [];
  final _specialties = <String>{};
  final _certs = <TrainerCert>[];

  bool _loading = true;
  bool _failed = false;
  bool _saving = false;
  bool _busyPhoto = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _bio.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!AuthService.signedIn) {
      if (mounted) setState(() => _loading = false);
      return;
    }
    final res = await TrainerService.myProfile();
    if (!mounted) return;
    if (!res.ok) {
      setState(() {
        _loading = false;
        _failed = true;
      });
      return;
    }
    final t = res.value;
    if (t != null) {
      _name.text = t.displayName;
      _bio.text = t.bio;
      _specialties
        ..clear()
        ..addAll(t.specialties);
      _certs
        ..clear()
        ..addAll(t.certs);
      final photos = await TrainerService.photos(t.userId);
      final plans = await TrainerService.plans(t.userId);
      final score = await TrainerService.scoreOf(t.userId);
      final contracts = await TrainerService.myContracts();
      if (!mounted) return;
      _contracts = contracts.value ?? const [];
      _photos = photos.value ?? const [];
      _plans = plans.value ?? const [];
      _score = score.value;
    }
    setState(() {
      _trainer = t;
      _loading = false;
      _failed = false;
    });
  }

  Future<void> _save() async {
    final name = _name.text.trim();
    if (name.isEmpty) {
      _say(S.t('trNameRequired'));
      return;
    }
    setState(() => _saving = true);
    final ok = await TrainerService.saveMyProfile(
      displayName: name,
      bio: _bio.text.trim(),
      specialties: _specialties.toList(),
      certs: _certs,
    );
    if (!mounted) return;
    setState(() => _saving = false);
    _say(ok ? S.t('trSaved') : S.t('trSaveFailed'));
    if (ok) await _load();
  }

  void _say(String text) => ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(text), backgroundColor: GfColors.surfaceHi),
      );

  // ---------------- customers ----------------

  Future<void> _moveContract(TrainerContract c, String action) async {
    final ok = await TrainerService.moveContract(c.id, action);
    if (!mounted) return;
    if (!ok) {
      _say(S.t('trSaveFailed'));
      return;
    }
    final res = await TrainerService.myContracts();
    if (!mounted) return;
    setState(() => _contracts = res.value ?? _contracts);
  }

  Widget _contractTile(TrainerContract c) {
    final open = c.status == ContractStatus.requested;
    final live = c.status == ContractStatus.active;
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${c.customer} · ${c.planTitle}',
                      style: const TextStyle(fontWeight: FontWeight.w800)),
                  const SizedBox(height: 4),
                  Text('${contractLabel(c.status)} · ${wonText(c.priceKrw)}',
                      style: TextStyle(
                          color: open ? GfColors.neon : GfColors.textDim,
                          fontSize: 13)),
                ],
              ),
            ),
            if (open) ...[
              TextButton(
                onPressed: () => _moveContract(c, 'decline'),
                child: Text(S.t('trDecline'),
                    style: const TextStyle(color: GfColors.textDim)),
              ),
              FilledButton(
                onPressed: () => _moveContract(c, 'accept'),
                child: Text(S.t('trAccept')),
              ),
              const SizedBox(width: 8),
            ] else if (live)
              TextButton(
                onPressed: () => _moveContract(c, 'end'),
                child: Text(S.t('trEndContract')),
              ),
          ],
        ),
      ),
    );
  }

  // ---------------- photos ----------------

  Future<void> _addPhoto() async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1440,
      imageQuality: 85,
    );
    if (picked == null || !mounted) return;
    setState(() => _busyPhoto = true);
    final row =
        await TrainerService.addPhoto(File(picked.path), position: _photos.length);
    if (!mounted) return;
    setState(() {
      _busyPhoto = false;
      if (row != null) _photos = [..._photos, row];
    });
    if (row == null) _say(S.t('trPhotoFailed'));
  }

  Future<void> _deletePhoto(TrainerPhoto p) async {
    if (!await _confirm(S.t('trPhotoDelete'))) return;
    final ok = await TrainerService.deletePhoto(p);
    if (!mounted) return;
    if (ok) {
      setState(() => _photos = [..._photos]..removeWhere((x) => x.id == p.id));
    } else {
      _say(S.t('trSaveFailed'));
    }
  }

  // ---------------- plans ----------------

  Future<void> _editPlan(TrainerPlan? plan) async {
    final uid = _trainer?.userId;
    if (uid == null) return;
    final result = await Navigator.of(context).push<TrainerPlan>(
      MaterialPageRoute(
        builder: (_) => _PlanEditor(
            plan: plan ?? TrainerPlan(id: 0, trainerId: uid, title: '')),
      ),
    );
    if (result == null || !mounted) return;
    final ok = await TrainerService.savePlan(result);
    if (!mounted) return;
    if (!ok) {
      _say(S.t('trSaveFailed'));
      return;
    }
    final plans = await TrainerService.plans(uid);
    if (!mounted) return;
    setState(() => _plans = plans.value ?? _plans);
  }

  Future<void> _deletePlan(TrainerPlan p) async {
    if (!await _confirm(S.t('trPlanDelete'))) return;
    final ok = await TrainerService.deletePlan(p.id);
    if (!mounted) return;
    if (ok) {
      setState(() => _plans = [..._plans]..removeWhere((x) => x.id == p.id));
    } else {
      _say(S.t('trSaveFailed'));
    }
  }

  // ---------------- certs ----------------

  Future<void> _addCert() async {
    final name = TextEditingController();
    final issuer = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: GfColors.surface,
        title: Text(S.t('trCertAdd')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: name,
              decoration: InputDecoration(labelText: S.t('trCertName')),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: issuer,
              decoration: InputDecoration(labelText: S.t('trCertIssuer')),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(S.t('cancel'))),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(S.t('save'))),
        ],
      ),
    );
    if (ok == true && name.text.trim().isNotEmpty && mounted) {
      // `verified` is an admin's word, never the trainer's own
      setState(() => _certs.add(TrainerCert(
          name: name.text.trim(), issuer: issuer.text.trim())));
    }
    name.dispose();
    issuer.dispose();
  }

  Future<bool> _confirm(String question) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        backgroundColor: GfColors.surface,
        title: Text(question),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(S.t('cancel'))),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(S.t('delete'))),
        ],
      ),
    );
    return ok == true;
  }

  // ---------------- build ----------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('trProfileTitle'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: _body(),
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
          if (ok == true) {
            setState(() => _loading = true);
            await _load();
          }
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
        onAction: () {
          setState(() => _loading = true);
          _load();
        },
      );
    }

    final registered = _trainer != null;
    return ListView(
      padding: const EdgeInsets.only(bottom: 36),
      children: [
        if (registered) _statusCard(_trainer!) else _registerNote(),
        _sectionTitle(S.t('trDisplayName')),
        _field(_name, hint: S.t('trDisplayNameHint')),
        _sectionTitle(S.t('trBio')),
        _field(_bio, hint: S.t('trBioHint'), lines: 5),
        _sectionTitle(S.t('trSpecialties')),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final id in kTrainerSpecialties)
                FilterChip(
                  label: Text(specialtyLabel(id)),
                  selected: _specialties.contains(id),
                  onSelected: (on) => setState(
                      () => on ? _specialties.add(id) : _specialties.remove(id)),
                ),
            ],
          ),
        ),
        _sectionTitle(S.t('trCerts')),
        if (_certs.isEmpty)
          _dimLine(S.t('trCertNone'))
        else
          for (var i = 0; i < _certs.length; i++) _certRow(i),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
          child: OutlinedButton.icon(
            onPressed: _addCert,
            icon: const Icon(Icons.add, size: 18),
            label: Text(S.t('trCertAdd')),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 0),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(registered ? S.t('save') : S.t('trRegister')),
            ),
          ),
        ),
        // Photos and plans hang off the trainer row by foreign key, so they
        // only make sense once the row exists.
        if (registered) ...[
          _sectionTitle(S.t('trPhotos')),
          _photoStrip(),
          _sectionTitle(S.t('trPlans')),
          _dimLine(S.t('trPlansSub')),
          if (_plans.isEmpty) _dimLine(S.t('trPlanNone')),
          for (final p in _plans) _planTile(p),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
            child: OutlinedButton.icon(
              onPressed: () => _editPlan(null),
              icon: const Icon(Icons.add, size: 18),
              label: Text(S.t('trPlanAdd')),
            ),
          ),
          _sectionTitle(S.t('trCustomers')),
          if (_contracts.isEmpty)
            _dimLine(S.t('trCustomersNone'))
          else
            for (final c in _contracts) _contractTile(c),
        ],
      ],
    );
  }

  Widget _registerNote() => Container(
        margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: GfColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: GfColors.neon.withValues(alpha: 0.35)),
        ),
        child: Text(S.t('trRegisterNote'),
            style: const TextStyle(fontSize: 14, height: 1.55)),
      );

  /// Status, tier and the three numbers a trainer is allowed to see.
  Widget _statusCard(Trainer t) {
    final s = _score;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: GfColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
            color: tierColor(t.tier).withValues(alpha: 0.5), width: 1.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(statusLabel(t.status),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(width: 10),
              TierBadge(t.tier),
            ],
          ),
          const SizedBox(height: 6),
          Text(statusSub(t.status),
              style: const TextStyle(color: GfColors.textDim, fontSize: 13)),
          const SizedBox(height: 14),
          Row(
            children: [
              const Icon(Icons.star_rounded, size: 20, color: GfColors.neon),
              const SizedBox(width: 4),
              Text(scoreText(s?.score ?? 7.5),
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w900)),
              const SizedBox(width: 12),
              Text(
                S
                    .t('trReviewCount')
                    .replaceFirst('{n}', '${s?.countedReviews ?? 0}'),
                style: const TextStyle(color: GfColors.textDim, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(S.t('trReviewBodyHidden'),
              style: const TextStyle(
                  color: GfColors.textDim, fontSize: 12, height: 1.5)),
        ],
      ),
    );
  }

  Widget _photoStrip() => SizedBox(
        height: 132,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          children: [
            for (final p in _photos)
              Padding(
                padding: const EdgeInsets.only(right: 10),
                child: Stack(
                  children: [
                    TrainerPhotoBox(
                        url: TrainerService.publicUrl(p.storagePath),
                        width: 100,
                        height: 128),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: InkWell(
                        onTap: () => _deletePhoto(p),
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                              color: Colors.black54, shape: BoxShape.circle),
                          child: const Icon(Icons.close,
                              size: 15, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            InkWell(
              onTap: _busyPhoto ? null : _addPhoto,
              child: Container(
                width: 100,
                height: 128,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: GfColors.surfaceHi, width: 1.4),
                ),
                child: _busyPhoto
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2))
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.add_a_photo_outlined,
                              color: GfColors.neon),
                          const SizedBox(height: 6),
                          Text(S.t('trPhotoAdd'),
                              style: const TextStyle(
                                  color: GfColors.textDim, fontSize: 11)),
                        ],
                      ),
              ),
            ),
          ],
        ),
      );

  Widget _planTile(TrainerPlan p) => Card(
        child: ListTile(
          onTap: () => _editPlan(p),
          contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          title: Text(p.title,
              style: const TextStyle(fontWeight: FontWeight.w800)),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              '${wonText(p.priceKrw)} · ${S.t('trWeeks').replaceFirst('{n}', '${p.weeks}')}'
              '${p.active ? '' : ' · ${S.t('trStatusHidden')}'}',
              style: const TextStyle(color: GfColors.textDim, fontSize: 13),
            ),
          ),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, color: GfColors.textDim),
            onPressed: () => _deletePlan(p),
          ),
        ),
      );

  Widget _certRow(int i) {
    final c = _certs[i];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 12, 6),
      child: Row(
        children: [
          Icon(c.verified ? Icons.verified : Icons.workspace_premium_outlined,
              size: 18, color: c.verified ? GfColors.neon : GfColors.textDim),
          const SizedBox(width: 8),
          Expanded(
            child: Text(c.issuer.isEmpty ? c.name : '${c.name} · ${c.issuer}',
                style: const TextStyle(fontSize: 14)),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18, color: GfColors.textDim),
            onPressed: () => setState(() => _certs.removeAt(i)),
          ),
        ],
      ),
    );
  }

  Widget _field(TextEditingController c, {required String hint, int lines = 1}) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: TextField(
          controller: c,
          maxLines: lines,
          decoration: InputDecoration(hintText: hint),
        ),
      );

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
        child: Text(text,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      );

  Widget _dimLine(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
        child: Text(text,
            style: const TextStyle(color: GfColors.textDim, fontSize: 13)),
      );
}

/// One plan on its own page — a dialog is too cramped for five fields, and a
/// page gets the keyboard behaviour right on both phones.
class _PlanEditor extends StatefulWidget {
  final TrainerPlan plan;

  const _PlanEditor({required this.plan});

  @override
  State<_PlanEditor> createState() => _PlanEditorState();
}

class _PlanEditorState extends State<_PlanEditor> {
  late final _title = TextEditingController(text: widget.plan.title);
  late final _desc = TextEditingController(text: widget.plan.description);
  late final _price = TextEditingController(
      text: widget.plan.priceKrw == 0 ? '' : '${widget.plan.priceKrw}');
  late final _weeks = TextEditingController(text: '${widget.plan.weeks}');
  late final _sessions =
      TextEditingController(text: widget.plan.sessions?.toString() ?? '');
  late bool _active = widget.plan.active;

  @override
  void dispose() {
    _title.dispose();
    _desc.dispose();
    _price.dispose();
    _weeks.dispose();
    _sessions.dispose();
    super.dispose();
  }

  void _submit() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(S.t('trNameRequired')),
            backgroundColor: GfColors.surfaceHi),
      );
      return;
    }
    final sessions = int.tryParse(_sessions.text.trim());
    Navigator.pop(
      context,
      widget.plan.copyWith(
        title: title,
        description: _desc.text.trim(),
        priceKrw: int.tryParse(_price.text.trim()) ?? 0,
        weeks: int.tryParse(_weeks.text.trim()) ?? 4,
        sessions: sessions,
        clearSessions: sessions == null,
        active: _active,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.plan.id == 0 ? S.t('trPlanAdd') : S.t('trPlans'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          TextField(
            controller: _title,
            decoration: InputDecoration(
                labelText: S.t('trPlanTitle'),
                hintText: S.t('trPlanTitleHint')),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _desc,
            maxLines: 4,
            decoration: InputDecoration(labelText: S.t('trPlanDesc')),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _price,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: InputDecoration(labelText: S.t('trPlanPrice')),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _weeks,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: S.t('trPlanWeeks')),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _sessions,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration:
                      InputDecoration(labelText: S.t('trPlanSessions')),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          SwitchListTile.adaptive(
            value: _active,
            onChanged: (v) => setState(() => _active = v),
            title: Text(S.t('trPlanActive')),
            activeThumbColor: GfColors.neon,
            contentPadding: EdgeInsets.zero,
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
                onPressed: _submit, child: Text(S.t('save'))),
          ),
        ],
      ),
    );
  }
}
