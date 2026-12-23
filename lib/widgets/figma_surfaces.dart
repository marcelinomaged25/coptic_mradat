import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Deep starry-indigo gradient backdrop with soft ambient purple glow orbs,
/// directly matching the Figma Weather App UI Design template.
class FigmaBackdrop extends StatelessWidget {
  const FigmaBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.bgTop, p.bgBottom],
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Top ambient purple orb
          Positioned(
            top: -40,
            right: -60,
            child: IgnorePointer(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      p.orbPrimary,
                      p.orbPrimary.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Lower ambient violet orb
          Positioned(
            bottom: 80,
            left: -80,
            child: IgnorePointer(
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      p.orbSecondary,
                      p.orbSecondary.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

/// Signature sloped-top trapezoid purple gradient card from the Figma Weather List screen.
class FigmaSlopedCard extends StatelessWidget {
  const FigmaSlopedCard({
    super.key,
    required this.child,
    this.onTap,
    this.height,
    this.highlighted = false,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double? height;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return GestureDetector(
      onTap: onTap,
      child: CustomPaint(
        painter: _SlopedCardPainter(
          startColor: highlighted
              ? const Color(0xFF6B48D6)
              : p.cardStart,
          endColor: highlighted
              ? const Color(0xFF42319E)
              : p.cardEnd,
          borderColor: highlighted
              ? p.cyanAccent.withValues(alpha: 0.7)
              : Colors.white.withValues(alpha: 0.22),
        ),
        child: ClipPath(
          clipper: _SlopedCardClipper(),
          child: Container(
            height: height,
            padding: const EdgeInsets.fromLTRB(22, 26, 22, 20),
            child: child,
          ),
        ),
      ),
    );
  }
}

Path _buildSlopedPath(Size size) {
  final w = size.width;
  final h = size.height;
  const r = 24.0;
  // RTL-adapted slope: higher on the start (right) edge, gently sloping down to the left edge
  const leftDrop = 22.0;

  final path = Path()
    ..moveTo(r, leftDrop)
    ..lineTo(w - r, 0)
    ..quadraticBezierTo(w, 0, w, r)
    ..lineTo(w, h - r)
    ..quadraticBezierTo(w, h, w - r, h)
    ..lineTo(r, h)
    ..quadraticBezierTo(0, h, 0, h - r)
    ..lineTo(0, leftDrop + r)
    ..quadraticBezierTo(0, leftDrop, r, leftDrop)
    ..close();
  return path;
}

class _SlopedCardClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) => _buildSlopedPath(size);

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class _SlopedCardPainter extends CustomPainter {
  _SlopedCardPainter({
    required this.startColor,
    required this.endColor,
    required this.borderColor,
  });

  final Color startColor;
  final Color endColor;
  final Color borderColor;

  @override
  void paint(Canvas canvas, Size size) {
    final path = _buildSlopedPath(size);
    final rect = Offset.zero & size;

    // Subtle soft drop shadow
    canvas.drawShadow(path, const Color(0x55120D29), 12, false);

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topRight,
        end: Alignment.bottomLeft,
        colors: [startColor, endColor],
      ).createShader(rect);
    canvas.drawPath(path, fillPaint);

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.1
      ..color = borderColor;
    canvas.drawPath(path, strokePaint);
  }

  @override
  bool shouldRepaint(covariant _SlopedCardPainter oldDelegate) {
    return oldDelegate.startColor != startColor ||
        oldDelegate.endColor != endColor ||
        oldDelegate.borderColor != borderColor;
  }
}

/// Frosted glass container matching the Figma modal sheet & translucent cards.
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

    final content = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(borderRadius),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: highlighted
                  ? [
                      p.activeAccent.withValues(alpha: 0.72),
                      p.cardEnd.withValues(alpha: 0.85),
                    ]
                  : [
                      p.glassFill,
                      p.bgBottom.withValues(alpha: p.isDark ? 0.45 : 0.7),
                    ],
            ),
            border: Border.all(
              color: highlighted
                  ? Colors.white.withValues(alpha: 0.35)
                  : p.glassBorder,
              width: 1,
            ),
          ),
          child: child,
        ),
      ),
    );

    if (onTap == null) return content;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(borderRadius),
        onTap: onTap,
        child: content,
      ),
    );
  }
}
