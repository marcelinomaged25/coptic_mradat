import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';

/// Full-bleed editorial section header with a thin gold rule underneath.
/// Replaces Material AppBar completely to maintain the printed-book aesthetic.
class EditorialHeader extends StatelessWidget {
  const EditorialHeader({
    super.key,
    required this.title,
    this.kicker,
    this.showBack = false,
    this.onBack,
    this.trailing,
    this.bottom,
    this.showGoldRule = true,
  });

  final String title;
  final String? kicker;
  final bool showBack;
  final VoidCallback? onBack;
  final Widget? trailing;
  final Widget? bottom;
  final bool showGoldRule;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.pageMargin,
            16,
            AppTheme.pageMargin,
            14,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  if (showBack) ...[
                    Semantics(
                      button: true,
                      label: 'رجوع',
                      child: InkWell(
                        onTap: onBack ?? () => Navigator.of(context).maybePop(),
                        child: Padding(
                          padding: const EdgeInsets.only(
                            left: 12,
                            top: 6,
                            bottom: 6,
                          ),
                          child: CopticIcon(
                            CopticSvgs.backRtl,
                            size: 22,
                            color: p.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (kicker != null) ...[
                          Text(
                            kicker!,
                            style: textTheme.labelSmall?.copyWith(
                              color: p.gold,
                              fontWeight: FontWeight.w600,
                            ),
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
        ),
        Container(
          height: showGoldRule ? 1.5 : 1.0,
          color: showGoldRule ? p.gold : p.hairline,
        ),
      ],
    );
  }
}
