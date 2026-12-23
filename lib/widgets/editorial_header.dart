import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';

/// Clean Figma-styled header with RTL back button, white typography, and optional search bar.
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

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTheme.pageMargin,
        14,
        AppTheme.pageMargin,
        12,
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
                    borderRadius: BorderRadius.circular(14),
                    onTap: onBack ?? () => Navigator.of(context).maybePop(),
                    child: Container(
                      width: 38,
                      height: 38,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: p.glassFill,
                        border: Border.all(color: p.glassBorder, width: 1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: CopticIcon(
                        CopticSvgs.backRtl,
                        size: 20,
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
                        style: textTheme.labelSmall?.copyWith(
                          color: p.cyanAccent,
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
            const SizedBox(height: 14),
            bottom!,
          ],
        ],
      ),
    );
  }
}
