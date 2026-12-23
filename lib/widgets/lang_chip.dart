import 'package:flutter/material.dart';

import '../models/mardat_models.dart';
import '../theme/app_theme.dart';

/// Minimalist language chip: subtle oxblood tint for Coptic, soft #F2F2F2 pill for Arabic.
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
        color: isCoptic ? p.oxblood.withValues(alpha: 0.1) : p.creamTint,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        lang.labelAr,
        style: TextStyle(
          fontFamily: AppTheme.uiFont,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: isCoptic ? p.oxblood : p.inkSecondary,
          height: 1.3,
        ),
      ),
    );
  }
}
