import 'package:flutter/material.dart';

import '../models/mardat_models.dart';
import '../theme/app_theme.dart';

/// Editorial language chip: oxblood (#8C2F2F) is strictly reserved for Coptic.
class LangChip extends StatelessWidget {
  const LangChip({super.key, required this.lang});

  final ChantLang lang;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isCoptic = lang == ChantLang.coptic;
    final color = isCoptic ? p.oxblood : p.inkSecondary;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        border: Border.all(
          color: isCoptic ? p.oxblood : p.hairline,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Text(
        lang.labelAr,
        style: TextStyle(
          fontFamily: AppTheme.uiFont,
          fontSize: 11,
          fontWeight: isCoptic ? FontWeight.w600 : FontWeight.w500,
          color: color,
          height: 1.3,
        ),
      ),
    );
  }
}
