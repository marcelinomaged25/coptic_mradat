import 'package:flutter/material.dart';

import '../models/mardat_models.dart';
import '../theme/app_theme.dart';

/// Glassmorphic language pill: cyan accent for Coptic, soft translucent pill for Arabic.
class LangChip extends StatelessWidget {
  const LangChip({super.key, required this.lang});

  final ChantLang lang;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isCoptic = lang == ChantLang.coptic;
    final color = isCoptic ? p.cyanAccent : p.inkSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: isCoptic
            ? p.cyanAccent.withValues(alpha: 0.14)
            : p.glassFill,
        border: Border.all(
          color: isCoptic
              ? p.cyanAccent.withValues(alpha: 0.55)
              : p.glassBorder,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        lang.labelAr,
        style: TextStyle(
          fontFamily: AppTheme.uiFont,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
          height: 1.3,
        ),
      ),
    );
  }
}
