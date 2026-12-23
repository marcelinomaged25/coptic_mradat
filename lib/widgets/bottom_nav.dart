import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';

/// Signature floating dark capsule Bottom Navigation Bar (#292526, rounded-full)
/// directly matching `ecom_home.png`, with ONLY 2 tabs: الرئيسية & الإعدادات.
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

    return ColoredBox(
      color: p.bgCanvas,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 6, 24, 12),
          child: Container(
            height: 60,
            decoration: BoxDecoration(
              color: const Color(0xFF292526),
              borderRadius: BorderRadius.circular(40),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x28121111),
                  blurRadius: 18,
                  offset: Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                for (int i = 0; i < _tabs.length; i++)
                  Expanded(
                    child: _CapsuleTabButton(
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
    );
  }
}

class _CapsuleTabButton extends StatelessWidget {
  const _CapsuleTabButton({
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
    final fg = selected ? Colors.white : const Color(0xFFA3A1A2);

    return InkWell(
      borderRadius: BorderRadius.circular(40),
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              CopticIcon(svg, size: 19, color: fg),
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontFamily: AppTheme.uiFont,
                  fontSize: 13,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  color: fg,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          AnimatedContainer(
            duration: AppTheme.fadeDuration,
            width: selected ? 5 : 0,
            height: selected ? 5 : 0,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}
