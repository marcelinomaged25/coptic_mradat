import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Renders liturgical text that may contain both Arabic lines (NotoNaskhArabic, RTL)
/// and legacy Latin-mapped Coptic lines (AvvaShenouda, LTR).
class MixedCopticArabicText extends StatelessWidget {
  const MixedCopticArabicText({
    super.key,
    required this.text,
    required this.textSizeStep,
    this.forceCopticFont = false,
    this.largeReader = false,
    this.secondary = false,
  });

  final String text;
  final int textSizeStep;
  final bool forceCopticFont;
  final bool largeReader;
  final bool secondary;

  static final _arabicRegex = RegExp(r'[\u0600-\u06FF]');
  static final _latinCopticRegex = RegExp(r'[A-Za-z`~\\]');

  static String _sanitize(String raw) {
    return raw
        .replaceAll('\ufeff', '')
        .replaceAll('\uFFFD', '')
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .trim();
  }

  static bool _isLegacyCopticLine(String line) {
    return !_arabicRegex.hasMatch(line) && _latinCopticRegex.hasMatch(line);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final cleaned = _sanitize(text);
    if (cleaned.isEmpty) return const SizedBox.shrink();

    final double baseSize = switch (textSizeStep) {
      0 => largeReader ? 23.0 : 19.0,
      2 => largeReader ? 29.0 : 25.0,
      _ => largeReader ? 26.0 : 22.0,
    };

    final arStyle = TextStyle(
      fontFamily: AppTheme.chantFont,
      fontSize: baseSize,
      height: 1.85,
      color: secondary ? p.inkSecondary : p.ink,
    );

    final copticStyle = TextStyle(
      fontFamily: 'AvvaShenouda',
      fontSize: baseSize + 1.0,
      height: 1.75,
      color: secondary ? p.inkSecondary : p.cyanAccent,
    );

    if (forceCopticFont) {
      return _renderLines(cleaned.split('\n'), arStyle, copticStyle, true);
    }

    return _renderLines(cleaned.split('\n'), arStyle, copticStyle, false);
  }

  Widget _renderLines(
    List<String> lines,
    TextStyle arStyle,
    TextStyle copticStyle,
    bool preferCoptic,
  ) {
    final blocks = <({bool isCoptic, List<String> lines})>[];

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) {
        if (blocks.isNotEmpty && blocks.last.lines.last.isNotEmpty) {
          blocks.last.lines.add('');
        }
        continue;
      }
      final isCop = preferCoptic
          ? !_arabicRegex.hasMatch(line)
          : _isLegacyCopticLine(line);
      if (blocks.isEmpty || blocks.last.isCoptic != isCop) {
        blocks.add((isCoptic: isCop, lines: [line]));
      } else {
        blocks.last.lines.add(line);
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < blocks.length; i++) ...[
          if (i > 0) const SizedBox(height: 12),
          if (blocks[i].isCoptic)
            Directionality(
              textDirection: TextDirection.ltr,
              child: SelectableText(
                blocks[i].lines.join('\n').trim(),
                style: copticStyle,
                textAlign: TextAlign.left,
              ),
            )
          else
            SelectableText(
              blocks[i].lines.join('\n').trim(),
              style: arStyle,
              textAlign: TextAlign.start,
            ),
        ],
      ],
    );
  }
}
