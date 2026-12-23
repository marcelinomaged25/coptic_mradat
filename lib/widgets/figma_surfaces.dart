import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Clean pure white (#FFFFFF) canvas matching the Figma eCommerce template.
class FigmaBackdrop extends StatelessWidget {
  const FigmaBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.palette.bgCanvas,
      child: child,
    );
  }
}

/// Crisp minimalist bordered card (#FFFFFF with 1px #EAEAEA hairline) from the Figma eCommerce UI.
class FigmaGlassCard extends StatelessWidget {
  const FigmaGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 16,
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

    return Container(
      decoration: BoxDecoration(
        color: highlighted ? p.creamTint : p.cardSurface,
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(
          color: highlighted ? p.primaryDark : p.border,
          width: highlighted ? 1.3 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: p.shadowColor,
            blurRadius: 10,
            offset: const Offset(0, 3),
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
  }
}

/// High-contrast #292526 dark card matching the Figma primary action buttons & dark accents.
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
    final fill = accentColor ?? (p.isDark ? p.cardSurface : p.primaryDark);

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: p.border, width: p.isDark ? 1 : 0),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
            child: child,
          ),
        ),
      ),
    );
  }
}
