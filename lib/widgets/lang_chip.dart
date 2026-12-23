import 'package:flutter/material.dart';

import '../models/mardat_models.dart';
import '../theme/app_theme.dart';

/// Soft parchment/gold pill tag matching the Coptic Figma design (`Faith` pill style).
class LangChip extends StatelessWidget {
  const LangChip({super.key, required this.lang});

  final ChantLang lang;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isCoptic = lang == ChantLang.coptic;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: isCoptic ? p.gold.withValues(alpha: 0.16) : p.creamTint,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        lang.labelAr,
        style: TextStyle(
          fontFamily: AppTheme.uiFont,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isCoptic ? p.goldDark : p.inkSecondary,
          height: 1.3,
        ),
      ),
    );
  }
}
