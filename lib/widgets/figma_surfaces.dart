import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Warm parchment canvas (#F5F1E8 in light mode, warm dark church-night in dark mode).
class FigmaBackdrop extends StatelessWidget {
  const FigmaBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ColoredBox(
      color: p.bgCanvas,
      child: child,
    );
  }
}

/// Clean elevated white card matching the Coptic Learning Figma design (rounded 22-24px, soft shadow).
class FigmaGlassCard extends StatelessWidget {
  const FigmaGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 22,
    this.highlighted = false,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final bool highlighted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    final box = Container(
      decoration: BoxDecoration(
        color: highlighted ? p.gold.withValues(alpha: 0.12) : p.cardSurface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: highlighted ? p.gold : p.border.withValues(alpha: 0.65),
          width: highlighted ? 1.4 : 0.8,
        ),
        boxShadow: [
          BoxShadow(
            color: p.shadowColor,
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          borderRadius: BorderRadius.circular(borderRadius),
          onTap: onTap,
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );

    return box;
  }
}

/// Featured white module card with gold accent border/elevation used for primary books & rites.
class FigmaSlopedCard extends StatelessWidget {
  const FigmaSlopedCard({
    super.key,
    required this.child,
    this.onTap,
    this.height,
    this.highlighted = false,
    this.accentColor,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double? height;
  final bool highlighted;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final tint = accentColor ?? p.gold;

    return Container(
      height: height,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: highlighted
              ? [p.gold, p.goldDark]
              : [tint, Color.lerp(tint, p.ink, 0.12)!],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: tint.withValues(alpha: 0.28),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(24),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 18),
            child: child,
          ),
        ),
      ),
    );
  }
}
