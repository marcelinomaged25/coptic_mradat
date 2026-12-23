import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';

/// Translucent glassy 2-tab bottom dock matching the Dark Mode NFT app aesthetic.
class EditorialBottomNav extends StatelessWidget {
  const EditorialBottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelect,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: p.isDark
              ? [const Color(0xE62E1B4E), const Color(0xFF190E2D)]
              : [const Color(0xF5FFFFFF), const Color(0xFFF1EBF9)],
        ),
        border: Border(
          top: BorderSide(
            color: p.isDark
                ? const Color(0x38FFFFFF)
                : p.border,
            width: 1,
          ),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        AppTheme.pageMargin,
        10,
        AppTheme.pageMargin,
        bottomInset + 10,
      ),
      child: Container(
        height: 54,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: p.isDark
              ? const Color(0x4D140A26)
              : const Color(0xFFEBE4F5),
          borderRadius: BorderRadius.circular(28),
          border: Border.all(
            color: p.isDark ? const Color(0x28FFFFFF) : p.border,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Expanded(
              child: _NavTab(
                label: 'الرئيسية',
                svg: CopticSvgs.copticCross,
                selected: currentIndex == 0,
                p: p,
                onTap: () => onSelect(0),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _NavTab(
                label: 'الإعدادات',
                svg: CopticSvgs.settings,
                selected: currentIndex == 1,
                p: p,
                onTap: () => onSelect(1),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NavTab extends StatelessWidget {
  const _NavTab({
    required this.label,
    required this.svg,
    required this.selected,
    required this.p,
    required this.onTap,
  });

  final String label;
  final String svg;
  final bool selected;
  final AppPalette p;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected
        ? Colors.white
        : (p.isDark ? const Color(0xFFC5B8DC) : p.inkSecondary);
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppTheme.fadeDuration,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  colors: [p.primaryDark, p.skyBlue],
                )
              : null,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CopticIcon(svg, size: 19, color: fg),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTheme.uiFont,
                fontSize: 13.5,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
