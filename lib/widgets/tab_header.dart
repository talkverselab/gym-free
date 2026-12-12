import 'package:flutter/material.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../screens/profile_screen.dart';

/// The top of a main tab: the tab's name and, at the right, the one way to
/// profile & settings (review 4.2 — settings are not a tab of their own).
class TabHeader extends StatelessWidget {
  const TabHeader({
    super.key,
    required this.title,
    this.onReturn,
    this.trailing,
  });

  final String title;

  /// Called after the profile screen closes (settings may have changed).
  final VoidCallback? onReturn;

  /// Something to put before the profile button.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 8, 4),
      child: Row(
        children: [
          Expanded(child: Text(title, style: GfType.title1)),
          ?trailing,
          ProfileButton(onReturn: onReturn),
        ],
      ),
    );
  }
}

/// The person icon at the top right of every main tab.
class ProfileButton extends StatelessWidget {
  const ProfileButton({super.key, this.onReturn});

  final VoidCallback? onReturn;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: S.t('profileOpen'),
      icon: const Icon(Icons.account_circle_outlined, size: 26),
      color: GfColors.text,
      onPressed: () async {
        await Navigator.of(
          context,
        ).push(MaterialPageRoute(builder: (_) => const ProfileScreen()));
        onReturn?.call();
      },
    );
  }
}
