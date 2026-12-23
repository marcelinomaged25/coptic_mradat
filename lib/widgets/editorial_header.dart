import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';

enum HeaderBannerTone {
  sky,
  gold,
  goldSky,
  sandstone,
}

/// Minimalist crisp white top header matching the Figma eCommerce Detail & Checkout screens:
/// Circular 40x40 bordered back button, bold #121111 title, subtle #787676 kicker, hairline bottom.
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

    return Container(
      decoration: BoxDecoration(
        color: p.glassFill,
        border: Border(bottom: BorderSide(color: p.glassBorder, width: 1)),
      ),
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pageMargin,
        12,
        AppTheme.pageMargin,
        14,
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
                        color: p.cardSurface,
                        border: Border.all(color: p.border, width: 1),
                      ),
                      child: CopticIcon(
                        CopticSvgs.backRtl,
                        size: 19,
                        color: p.ink,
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
                        style: textTheme.labelSmall,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      title,
                      style: textTheme.headlineMedium,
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
            const SizedBox(height: 12),
            bottom!,
          ],
        ],
      ),
    );
  }
}
