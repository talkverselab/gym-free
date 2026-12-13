import 'dart:io';

import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../data/storage.dart';
import '../services/pose_engine.dart';
import '../services/pose_upload.dart';
import 'motion_test_screen.dart';
import 'update_screen.dart';

/// Things for the people building the app, kept out of the user's settings
/// (review 3.2): test builds, the stack, the pocket count test, sending
/// joint recordings. Opened by tapping the app version seven times.
class DeveloperScreen extends StatefulWidget {
  const DeveloperScreen({super.key});

  @override
  State<DeveloperScreen> createState() => _DeveloperScreenState();
}

class _DeveloperScreenState extends State<DeveloperScreen> {
  String? _poseNote;
  bool _poseBusy = false;
  bool _engineTrial = false;

  @override
  void initState() {
    super.initState();
    Storage.loadPoseEngineTrial().then((on) {
      if (mounted) setState(() => _engineTrial = on);
    });
  }

  /// Sends the joint recordings on this phone to the server (research data
  /// for the counting algorithms). Nothing is sent unless this is tapped.
  Future<void> _sendPoses() async {
    setState(() {
      _poseBusy = true;
      _poseNote = S
          .t('poseSending')
          .replaceFirst('{d}', '0')
          .replaceFirst('{t}', '…');
    });
    final res = await PoseUpload.sendAll(
      onProgress: (d, t) {
        if (!mounted) return;
        setState(
          () => _poseNote = S
              .t('poseSending')
              .replaceFirst('{d}', '$d')
              .replaceFirst('{t}', '$t'),
        );
      },
    );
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

  Future<void> _turnOff() async {
    await Storage.saveDevMenu(false);
    if (mounted) Navigator.of(context).pop(true);
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) => ListTile(
    onTap: onTap,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    leading: Icon(icon, color: GfColors.textDim),
    title: Text(title, style: GfType.body),
    subtitle: Text(
      subtitle,
      style: GfType.caption.copyWith(color: GfColors.textDim),
    ),
    trailing: onTap == null
        ? null
        : const Icon(Icons.chevron_right, color: GfColors.textDim),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(S.t('devMenu'))),
      body: ListView(
        children: [
          // Android installs test builds itself; on iOS builds come from
          // TestFlight, so the tile only says where they come from.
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
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const UpdateScreen())),
            ),
          _tile(
            icon: Icons.code,
            title: S.t('infoStack'),
            subtitle: S.t('infoStackSub'),
          ),
          _tile(
            icon: Icons.vibration,
            title: S.t('mtTitle'),
            subtitle: S.t('mtSub'),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const MotionTestScreen())),
          ),
          _tile(
            icon: Icons.cloud_upload_outlined,
            title: S.t('poseSend'),
            subtitle: _poseNote ?? S.t('poseSendSub'),
            onTap: _poseBusy ? null : _sendPoses,
          ),
          if (PoseEngine.supported)
            SwitchListTile.adaptive(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 6,
              ),
              secondary: const Icon(
                Icons.accessibility_new,
                color: GfColors.textDim,
              ),
              title: Text(S.t('devPoseEngine'), style: GfType.body),
              subtitle: Text(
                S.t('devPoseEngineSub'),
                style: GfType.caption.copyWith(color: GfColors.textDim),
              ),
              value: _engineTrial,
              onChanged: (on) {
                setState(() => _engineTrial = on);
                Storage.savePoseEngineTrial(on);
              },
            ),
          const Divider(height: 32),
          _tile(
            icon: Icons.visibility_off_outlined,
            title: S.t('devMenuOff'),
            subtitle: S.t('devMenuOffSub'),
            onTap: _turnOff,
          ),
        ],
      ),
    );
  }
}
