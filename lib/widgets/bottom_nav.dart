import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';

/// Frosted glass 2-tab curved bottom navigation dock inspired by the Figma Weather App TabBar:
/// الرئيسية & الإعدادات only.
class EditorialBottomNav extends StatelessWidget {
  const EditorialBottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelect,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;

  static const _tabs = [
    (label: 'الرئيسية', svg: CopticSvgs.copticCross),
    (label: 'الإعدادات', svg: CopticSvgs.settings),
  ];

  @override
  Widget build(BuildContext context) {
    final p = context.palette;

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: p.isDark
                  ? [
                      const Color(0xD9323763),
                      const Color(0xF01C1B33),
                    ]
                  : [
                      Colors.white.withValues(alpha: 0.88),
                      const Color(0xFFE6E0FA),
                    ],
            ),
            border: Border(
              top: BorderSide(color: p.glassBorder, width: 1),
            ),
          ),
          child: SafeArea(
            top: false,
            child: SizedBox(
              height: 66,
              child: Row(
                children: [
                  for (int i = 0; i < _tabs.length; i++)
                    Expanded(
                      child: _NavTabButton(
                        label: _tabs[i].label,
                        svg: _tabs[i].svg,
                        selected: i == currentIndex,
                        onTap: () => onSelect(i),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTabButton extends StatelessWidget {
  const _NavTabButton({
    required this.label,
    required this.svg,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final String svg;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final activeColor = p.isDark ? Colors.white : p.activeAccent;
    final color = selected ? activeColor : p.inkSecondary;

    return InkWell(
      onTap: onTap,
      child: Center(
        child: AnimatedContainer(
          duration: AppTheme.fadeDuration,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            color: selected
                ? p.activeAccent.withValues(alpha: p.isDark ? 0.55 : 0.14)
                : Colors.transparent,
            border: Border.all(
              color: selected
                  ? (p.isDark
                      ? Colors.white.withValues(alpha: 0.25)
                      : p.activeAccent.withValues(alpha: 0.3))
                  : Colors.transparent,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CopticIcon(svg, size: 19, color: color),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppTheme.uiFont,
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
