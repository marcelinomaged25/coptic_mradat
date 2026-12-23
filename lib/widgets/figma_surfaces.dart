import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Clean flat liturgical canvas — zero gradients, zero shadows.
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

/// Hairline-bordered rounded card surface (no shadows, no gradients).
class FigmaGlassCard extends StatelessWidget {
  const FigmaGlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.onTap,
    this.borderColor,
    this.backgroundColor,
    this.highlighted = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;
  final Color? borderColor;
  final Color? backgroundColor;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = BorderRadius.circular(borderRadius);

    return Container(
      decoration: BoxDecoration(
        color: backgroundColor ?? (highlighted ? p.activeTint : p.cardSurface),
        borderRadius: radius,
        border: Border.all(
          color: borderColor ?? (highlighted ? p.gold : p.border),
          width: highlighted ? 1.4 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Hairline dark or gold action container (no shadows, no gradients).
class FigmaGradientCard extends StatelessWidget {
  const FigmaGradientCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
    this.borderRadius = 22,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final radius = BorderRadius.circular(borderRadius);

    return Container(
      decoration: BoxDecoration(
        color: p.cardStart,
        borderRadius: radius,
        border: Border.all(
          color: p.isDark ? p.gold.withValues(alpha: 0.45) : p.cardStart,
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: radius,
        child: onTap != null
            ? InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Padding(padding: padding, child: child),
              )
            : Padding(padding: padding, child: child),
      ),
    );
  }
}
