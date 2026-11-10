import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../core/strings.dart';
import '../core/theme.dart';
import '../models/trainer.dart';

/// Small pieces the three trainer screens share — the tier badge, the money
/// formatting, and the full-screen "nothing to show" states. Kept here rather
/// than in `lib/widgets/` because they are marketplace-only.

/// Gold is not in [GfColors] because nothing else in the app is gold: it
/// exists so a master trainer reads as different at a glance.
const _gold = Color(0xFFFFC24A);

Color tierColor(TrainerTier t) => switch (t) {
      TrainerTier.master => _gold,
      TrainerTier.reputable => GfColors.neon,
      TrainerTier.basic => GfColors.textDim,
    };

String tierLabel(TrainerTier t) => switch (t) {
      TrainerTier.master => S.t('trTierMaster'),
      TrainerTier.reputable => S.t('trTierReputable'),
      TrainerTier.basic => S.t('trTierBasic'),
    };

String statusLabel(TrainerStatus s) => switch (s) {
      TrainerStatus.active => S.t('trStatusActive'),
      TrainerStatus.hidden => S.t('trStatusHidden'),
      TrainerStatus.pending => S.t('trStatusPending'),
    };

String statusSub(TrainerStatus s) => switch (s) {
      TrainerStatus.active => S.t('trStatusActiveSub'),
      TrainerStatus.hidden => S.t('trStatusHiddenSub'),
      TrainerStatus.pending => S.t('trStatusPendingSub'),
    };

String specialtyLabel(String id) {
  final label = S.t('trSpec_$id');
  // an unknown tag from the server shows as itself rather than as a key
  return label == 'trSpec_$id' ? id : label;
}

final _won = NumberFormat('#,###');

String wonText(int krw) => S.t('trPrice').replaceFirst('{n}', _won.format(krw));

/// One decimal, the way the `trainer_scores` view rounds it.
String scoreText(double score) => score.toStringAsFixed(1);

/// Grey / lime / gold pill next to a trainer's name.
class TierBadge extends StatelessWidget {
  final TrainerTier tier;
  final bool small;

  const TierBadge(this.tier, {super.key, this.small = false});

  @override
  Widget build(BuildContext context) {
    final c = tierColor(tier);
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: small ? 8 : 10, vertical: small ? 3 : 5),
      decoration: BoxDecoration(
        color: c.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: c.withValues(alpha: 0.65), width: 1),
      ),
      child: Text(
        tierLabel(tier),
        style: TextStyle(
            color: c,
            fontSize: small ? 11 : 12,
            fontWeight: FontWeight.w800),
      ),
    );
  }
}

/// Signed out, backend not deployed, or simply nothing there yet — all three
/// have to look like a normal screen, never like a crash.
class TrainerStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;

  const TrainerStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 44, color: GfColors.textDim),
              const SizedBox(height: 16),
              Text(title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(body,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                      color: GfColors.textDim, fontSize: 14, height: 1.5)),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: 20),
                OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      );
}

/// Rounded photo with a placeholder for "no photo" and for a URL that will not
/// load — a trainer card must still be readable without its picture.
class TrainerPhotoBox extends StatelessWidget {
  final String? url;
  final double width;
  final double height;
  final BorderRadius radius;

  const TrainerPhotoBox({
    super.key,
    required this.url,
    required this.width,
    required this.height,
    BorderRadius? radius,
  }) : radius = radius ?? const BorderRadius.all(Radius.circular(14));

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: GfColors.surfaceHi, borderRadius: radius),
      child: const Icon(Icons.person, color: GfColors.textDim, size: 32),
    );
    if (url == null || url!.isEmpty) return placeholder;
    return ClipRRect(
      borderRadius: radius,
      child: Image.network(
        url!,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => placeholder,
      ),
    );
  }
}

String thumbLabel(int thumb) => switch (thumb) {
      2 => S.t('trThumbUp2'),
      1 => S.t('trThumbUp1'),
      -1 => S.t('trThumbDown1'),
      _ => S.t('trThumbDown2'),
    };

String contractLabel(ContractStatus s) => switch (s) {
      ContractStatus.requested => S.t('trCsRequested'),
      ContractStatus.active => S.t('trCsActive'),
      ContractStatus.ended => S.t('trCsEnded'),
      ContractStatus.declined => S.t('trCsDeclined'),
      ContractStatus.cancelled => S.t('trCsCancelled'),
    };

/// One or two thumbs, up (lime) or down (red) — the review scale as a picture.
class ThumbIcons extends StatelessWidget {
  final int thumb;
  final double size;

  const ThumbIcons(this.thumb, {super.key, this.size = 18});

  @override
  Widget build(BuildContext context) {
    final up = thumb > 0;
    final icon = Icon(up ? Icons.thumb_up_alt : Icons.thumb_down_alt,
        size: size, color: up ? GfColors.neon : GfColors.danger);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [icon, if (thumb.abs() == 2) ...[const SizedBox(width: 2), icon]],
    );
  }
}
