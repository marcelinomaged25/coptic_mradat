import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';

enum HeaderBannerTone {
  sky,
  gold,
  goldSky,
  sandstone,
}

/// Signature curved-bottom header banner (rounded-b-[32px]) from the Coptic Figma design,
/// with circular translucent back button and optional search bar inside.
class EditorialHeader extends StatelessWidget {
  const EditorialHeader({
    super.key,
    required this.title,
    this.kicker,
    this.showBack = false,
    this.onBack,
    this.trailing,
    this.bottom,
    this.showGoldRule = false,
    this.tone = HeaderBannerTone.sky,
  });

  final String title;
  final String? kicker;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;
  final Widget? bottom;
  final bool showGoldRule;
  final HeaderBannerTone tone;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    final List<Color> gradientColors = switch (tone) {
      HeaderBannerTone.gold => [p.gold, p.goldDark],
      HeaderBannerTone.goldSky => [p.skyBlue, p.gold],
      HeaderBannerTone.sandstone => [p.sandstone, p.sandstoneDark],
      HeaderBannerTone.sky => [p.skyBlue, p.skyBlueDark],
    };

    final bool lightText =
        tone != HeaderBannerTone.sandstone || p.isDark;
    final fgColor = lightText ? Colors.white : p.ink;
    final subColor = lightText
        ? Colors.white.withValues(alpha: 0.88)
        : p.inkSecondary;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: gradientColors,
        ),
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(30)),
        boxShadow: [
          BoxShadow(
            color: p.shadowColor,
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pageMargin,
        14,
        AppTheme.pageMargin,
        18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              if (showBack) ...[
                Semantics(
                  button: true,
                  label: 'رجوع',
                  child: InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: onBack ?? () => Navigator.of(context).maybePop(),
                    child: Container(
                      width: 40,
                      height: 40,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: lightText
                            ? Colors.white.withValues(alpha: 0.24)
                            : p.cardSurface.withValues(alpha: 0.65),
                      ),
                      child: CopticIcon(
                        CopticSvgs.backRtl,
                        size: 20,
                        color: fgColor,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (kicker != null) ...[
                      Text(
                        kicker!,
                        style: textTheme.labelSmall?.copyWith(
                          color: subColor,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      title,
                      style: textTheme.headlineMedium?.copyWith(color: fgColor),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 12),
                trailing!,
              ],
            ],
          ),
          if (bottom != null) ...[
            const SizedBox(height: 14),
            bottom!,
          ],
        ],
      ),
    );
  }
}
