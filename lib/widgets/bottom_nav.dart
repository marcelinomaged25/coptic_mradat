import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';

/// Sleek 2-tab Coptic capsule dock inspired by the attached ToyCad layout (zero shadows/gradients).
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
      color: p.bgCanvas,
      padding: EdgeInsets.fromLTRB(
        AppTheme.pageMargin,
        8,
        AppTheme.pageMargin,
        bottomInset + 10,
      ),
      child: Container(
        height: 58,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: const Color(0xFF14161B),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: p.isDark ? p.border : const Color(0xFF14161B),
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
                gold: p.gold,
                onTap: () => onSelect(0),
              ),
            ),
            const SizedBox(width: 6),
            Expanded(
              child: _NavTab(
                label: 'الإعدادات',
                svg: CopticSvgs.settings,
                selected: currentIndex == 1,
                gold: p.gold,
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
    required this.gold,
    required this.onTap,
  });

  final String label;
  final String svg;
  final bool selected;
  final Color gold;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = selected ? const Color(0xFF14161B) : const Color(0xFFA6AEBC);
    return InkWell(
      borderRadius: BorderRadius.circular(24),
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppTheme.fadeDuration,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? gold : Colors.transparent,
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
