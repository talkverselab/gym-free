import 'dart:io';

import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/storage.dart';
import '../models/models.dart';
import '../services/pose_upload.dart';
import '../services/auth_service.dart';
import '../services/count_voice.dart';
import '../services/update_service.dart';
import '../widgets/count_settings.dart';
import 'login_screen.dart';
import 'onboarding_screen.dart';
import 'motion_test_screen.dart';
import 'schedule_setup_screen.dart';
import 'trainer_profile_screen.dart';
import 'trainers_screen.dart';
import 'update_screen.dart';

/// Profile card on top, then the settings the user can actually change and
/// the facts about this build. Everything that used to clutter the home app
/// bar lives here.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  UserProfile? _profile;
  int _sessions = 0;
  int _logs = 0;
  String _version = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final profile = await Storage.loadProfile();
    final sessions = await Storage.loadSessions();
    await CountVoice.load();
    final logs = await Storage.loadLogs();
    await UpdateService.instance.loadCurrent();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _sessions = sessions.length;
      _logs = logs.length;
      _version = UpdateService.instance.currentText;
      _loading = false;
    });
  }

  Future<void> _redoProfile() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog.adaptive(
        backgroundColor: GfColors.surface,
        title: Text(S.t('profileEdit')),
        content: Text(S.t('profileEditWarn')),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(S.t('cancel'))),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(S.t('next'))),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    await Navigator.of(context).push(MaterialPageRoute(
      builder: (ctx) => OnboardingScreen(onDone: () => Navigator.pop(ctx)),
    ));
    await _load();
  }

  String _goalLabel(Goal g) => switch (g) {
        Goal.strength => S.t('goalStrength'),
        Goal.weightLoss => S.t('goalWeightLoss'),
        Goal.endurance => S.t('goalEndurance'),
        Goal.habit => S.t('goalHabit'),
      };

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return Scaffold(
        appBar: AppBar(title: Text(S.t('profileTitle'))),
        body: const Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(S.t('profileTitle'),
            style: const TextStyle(fontWeight: FontWeight.w800)),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _profileCard(),
          _sectionTitle(S.t('accountTitle')),
          _group([_accountTile()]),
          _sectionTitle(S.t('sectionSettings')),
          _group([
            _tile(
              icon: Icons.person_outline,
              title: S.t('profileEdit'),
              subtitle: S.t('profileEditSub'),
              onTap: _redoProfile,
            ),
            _tile(
              icon: Icons.record_voice_over_outlined,
              title: S.t('countSettings'),
              subtitle:
                  '${S.t('countSettingsSub')} · ${voiceLabel(CountVoice.mode)}',
              onTap: () async {
                await showCountSettings(context);
                if (mounted) setState(() {});
              },
            ),
            _tile(
              icon: Icons.tune,
              title: S.t('remakeSchedule'),
              subtitle: S.t('remakeScheduleSub'),
              onTap: () async {
                final nav = Navigator.of(context);
                final s = await Storage.loadSchedule();
                if (!mounted) return;
                await nav.push(MaterialPageRoute(
                    builder: (_) => ScheduleSetupScreen(initial: s?.config)));
              },
            ),
            // paid tier: the marketplace list lives here until it opens
            // (it was a fifth bottom tab that showed "coming soon")
            _tile(
              icon: Icons.people_alt_outlined,
              title: S.t('trFindTitle'),
              subtitle: S.t('trFindSub'),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const TrainersScreen())),
            ),
            // paid tier: the same account can grow a trainer role
            _tile(
              icon: Icons.sports_gymnastics,
              title: S.t('trBecomeTitle'),
              subtitle: S.t('trBecomeSub'),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const TrainerProfileScreen())),
            ),
            _languageTile(),
            // Android installs release APKs itself; on iOS the update path is
            // TestFlight, so the tile only explains where builds come from.
            if (Platform.isIOS)
              _tile(
                icon: Icons.system_update_alt,
                title: S.t('updateTitle'),
                subtitle: S.t('updateIosSub'),
              )
            else
              _tile(
                icon: Icons.system_update_alt,
                title: S.t('updateTitle'),
                subtitle: S.t('updateSub'),
                onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const UpdateScreen())),
              ),
          ]),
          _sectionTitle(S.t('sectionInfo')),
          _group([
            _tile(
              icon: Icons.info_outline,
              title: S.t('infoVersion'),
              subtitle: _version,
            ),
            _tile(
              icon: Icons.code,
              title: S.t('infoStack'),
              subtitle: S.t('infoStackSub'),
            ),
            _tile(
              icon: Icons.visibility_off_outlined,
              title: S.t('infoPrivacy'),
              subtitle: S.t('infoPrivacySub'),
              onTap: _showPrivacy,
            ),
            _tile(
              icon: Icons.folder_outlined,
              title: S.t('infoData'),
              subtitle: S
                  .t('infoDataSub')
                  .replaceFirst('{s}', '$_sessions')
                  .replaceFirst('{l}', '$_logs'),
            ),
            _tile(
              icon: Icons.vibration,
              title: S.t('mtTitle'),
              subtitle: S.t('mtSub'),
              onTap: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const MotionTestScreen())),
            ),
            _tile(
              icon: Icons.cloud_upload_outlined,
              title: S.t('poseSend'),
              subtitle: _poseNote ?? S.t('poseSendSub'),
              onTap: _poseBusy ? null : _sendPoses,
            ),
          ]),
        ],
      ),
    );
  }

  String? _poseNote;
  bool _poseBusy = false;

  /// Sends the joint recordings on this phone to the server (research data
  /// for the counting algorithms). Nothing is sent unless this is tapped.
  Future<void> _sendPoses() async {
    setState(() {
      _poseBusy = true;
      _poseNote = S.t('poseSending').replaceFirst('{d}', '0').replaceFirst('{t}', '…');
    });
    final res = await PoseUpload.sendAll(onProgress: (d, t) {
      if (!mounted) return;
      setState(() => _poseNote =
          S.t('poseSending').replaceFirst('{d}', '$d').replaceFirst('{t}', '$t'));
    });
    if (!mounted) return;
    setState(() {
      _poseBusy = false;
      _poseNote = res == null
          ? S.t('poseSendFailed')
          : S
              .t('poseSent')
              .replaceFirst('{n}', '${res.$1}')
              .replaceFirst('{t}', '${res.$2}');
    });
  }

  Widget _accountTile() {
    final id = AuthService.currentId;
    if (id == null) {
      // auto sign-in is meant to be on during development: say why it isn't
      final err = AuthService.devLoginError;
      if (AuthService.devAutoLogin && err != null) {
        return _tile(
          icon: Icons.cloud_off,
          title: S.t('devLoginFailed'),
          subtitle: err,
          onTap: () async {
            await AuthService.signInAsDeveloper();
            if (AuthService.signedIn) await Storage.syncDown();
            if (mounted) setState(() {});
          },
        );
      }
      return _tile(
        icon: Icons.login,
        title: S.t('loginTitle'),
        subtitle: S.t('accountSignedOut'),
        onTap: () async {
          final ok = await Navigator.of(context).push<bool>(
              MaterialPageRoute(builder: (_) => const LoginScreen()));
          if (ok == true && mounted) setState(() {});
        },
      );
    }
    return _tile(
      icon: Icons.verified_user_outlined,
      title: S.t('accountSignedIn').replaceFirst('{id}', id),
      subtitle: AuthService.currentUser?.email ?? '',
      trailing: TextButton(
        onPressed: () async {
          await AuthService.signOut();
          if (mounted) setState(() {});
        },
        child: Text(S.t('logout'),
            style: const TextStyle(color: GfColors.textDim)),
      ),
    );
  }

  void _showPrivacy() => showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog.adaptive(
          backgroundColor: GfColors.surface,
          title: Text(S.t('infoPrivacy')),
          content: Text(S.t('infoPrivacyBody'),
              style: const TextStyle(height: 1.6)),
          actions: [
            FilledButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(S.t('close'))),
          ],
        ),
      );

  // ---------------- pieces ----------------

  Widget _profileCard() {
    final p = _profile;
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1E2A12), GfColors.surface],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: GfColors.neon.withValues(alpha: 0.5), width: 1.4),
      ),
      child: Row(
        children: [
          Container(
            width: 68,
            height: 68,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: GfColors.neon,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              p == null ? '—' : 'Lv.${p.level}',
              style: const TextStyle(
                  color: Colors.black, fontSize: 20, fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  p == null ? S.t('appName') : _goalLabel(p.goal),
                  style: const TextStyle(
                      fontSize: 22, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 6),
                if (p != null)
                  Text(
                    '${p.daysPerWeek}${S.t('sessions')}/${S.t('weeklyGoal')}'
                    ' · ${p.minutesPerSession}${S.t('minutes')}'
                    // 0 = skipped in onboarding: show nothing rather than 0
                    '${p.heightCm > 0 ? ' · ${p.heightCm.round()}cm' : ''}'
                    '${p.weightKg > 0 ? ' · ${p.weightKg.round()}kg' : ''}',
                    style: const TextStyle(
                        color: GfColors.neon,
                        fontSize: 13,
                        fontWeight: FontWeight.w600),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
        child: Text(text,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800)),
      );

  /// A Material — not a plain DecoratedBox — so the tiles' tap ripples are
  /// painted on top of the group background instead of behind it.
  Widget _group(List<Widget> tiles) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Material(
          color: GfColors.surface,
          borderRadius: BorderRadius.circular(18),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < tiles.length; i++) ...[
                if (i > 0)
                  const Divider(
                      height: 1, thickness: 1, color: GfColors.surfaceHi),
                tiles[i],
              ],
            ],
          ),
        ),
      );

  Widget _tile({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
    Widget? trailing,
  }) =>
      ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 42,
          height: 42,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: GfColors.neon.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: GfColors.neon, size: 21),
        ),
        title: Text(title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 3),
          child: Text(subtitle,
              style: const TextStyle(color: GfColors.textDim, fontSize: 13)),
        ),
        trailing: trailing ??
            (onTap == null
                ? null
                : const Icon(Icons.chevron_right,
                    color: GfColors.textDim, size: 22)),
      );

  Widget _languageTile() => _tile(
        icon: Icons.translate,
        title: S.t('settingLanguage'),
        subtitle: S.isKo ? '한국어' : 'English',
        trailing: SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'ko', label: Text('한국어')),
            ButtonSegment(value: 'en', label: Text('EN')),
          ],
          selected: {S.lang.value},
          showSelectedIcon: false,
          style: ButtonStyle(
            visualDensity: VisualDensity.compact,
            textStyle: WidgetStatePropertyAll(
                const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
          ),
          onSelectionChanged: (v) {
            final next = v.first;
            S.lang.value = next;
            Storage.saveLang(next);
            setState(() {});
          },
        ),
      );
}
