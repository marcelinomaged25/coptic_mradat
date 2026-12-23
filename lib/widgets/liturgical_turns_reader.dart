import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import 'coptic_text_view.dart';
import 'figma_surfaces.dart';

enum SpeakerRole {
  service('الخدمة'),
  priest('الكاهن'),
  deacon('الشماس'),
  congregation('الشعب'),
  all('الكل'),
  deaconAndPriest('الشماس والكاهن'),
  priestAndCongregation('الكاهن والشعب');

  const SpeakerRole(this.label);
  final String label;
}

class LiturgicalTurn {
  const LiturgicalTurn({
    required this.role,
    required this.text,
  });

  final SpeakerRole role;
  final String text;
}

/// Parses raw liturgical service text into speaker turns without dropping any words.
/// Recognizes: يقول الشماس / الشماس / مرد الشماس / يجاوبه الشماس,
/// يقول الكاهن / الكاهن, يقول الشعب / الشعب / مرد الشعب / يجاوبه الشعب,
/// الكل, الشماس والكاهن, الكاهن والشعب (with or without ال, :, ., or preceding -).
class LiturgicalTurnParser {
  static final _markerRe = RegExp(
    r'^\s*[-–—•]*\s*'
    r'(?:(?:يقول|يجاوبه|يجيب|مرد)\s+)?'
    r'(?:ال)?(شماس\s+والكاهن|كاهن\s+والشعب|شماس|كاهن|شعب|كل)'
    r'\s*[:.\-–—]?\s*(.*)$',
  );

  static final _leadWordOnlyRe =
      RegExp(r'^\s*[-–—•]*\s*(يقول|يجاوبه|يجيب|مرد)\s*$');

  static SpeakerRole _roleFromToken(String token) {
    final norm = token.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (norm.contains('شماس') && norm.contains('كاهن')) {
      return SpeakerRole.deaconAndPriest;
    }
    if (norm.contains('كاهن') && norm.contains('شعب')) {
      return SpeakerRole.priestAndCongregation;
    }
    if (norm.contains('شماس')) return SpeakerRole.deacon;
    if (norm.contains('كاهن')) return SpeakerRole.priest;
    if (norm.contains('شعب')) return SpeakerRole.congregation;
    return SpeakerRole.all;
  }

  static List<LiturgicalTurn> parse(String rawBody) {
    final cleaned = rawBody
        .replaceAll('\ufeff', '')
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .trim();
    if (cleaned.isEmpty) return const [];

    // Pre-join lines where a speaker verb ("يقول", "يجاوبه", "مرد") sits alone before the speaker noun
    final rawLines = cleaned.split('\n');
    final lines = <String>[];
    for (int i = 0; i < rawLines.length; i++) {
      final cur = rawLines[i].trim();
      if (_leadWordOnlyRe.hasMatch(cur) && i + 1 < rawLines.length) {
        final next = rawLines[i + 1].trim();
        if (_markerRe.hasMatch(next)) {
          lines.add('$cur $next');
          i++;
          continue;
        }
      }
      lines.add(rawLines[i]);
    }

    final turns = <LiturgicalTurn>[];
    SpeakerRole? currentRole;
    final buf = <String>[];
    bool foundAnyMarker = false;

    void flush() {
      final content = buf.join('\n').trim();
      if (content.isNotEmpty) {
        turns.add(LiturgicalTurn(
          role: currentRole ?? SpeakerRole.service,
          text: content,
        ));
      }
      buf.clear();
    }

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        if (buf.isNotEmpty && buf.last.isNotEmpty) buf.add('');
        continue;
      }

      // Only treat as a speaker marker if the line is purely a marker OR marker + ": text"
      final m = _markerRe.firstMatch(trimmed);
      final isPureMarker = m != null && (m.group(2) ?? '').trim().isEmpty;
      final isColonMarker =
          m != null && trimmed.contains(':') && (m.group(2) ?? '').isNotEmpty;

      if (isPureMarker || isColonMarker) {
        foundAnyMarker = true;
        flush();
        currentRole = _roleFromToken(m.group(1)!);
        final remainder = (m.group(2) ?? '').trim();
        if (remainder.isNotEmpty) {
          buf.add(remainder);
        }
      } else {
        buf.add(trimmed);
      }
    }
    flush();

    if (!foundAnyMarker) {
      return [LiturgicalTurn(role: SpeakerRole.service, text: cleaned)];
    }
    return turns;
  }
}

/// Renders parsed liturgical speaker turns as a clear, scannable dialogue:
/// - Small gold-ruled bold speaker label above each turn
/// - Priest (الكاهن) turns have a thin gold rule on the right (start) edge
/// - Congregation (الشعب) turns are indented slightly
/// - Deacon (الشماس) turns stay flush
/// - Coptic lines stay with their turn in AvvaShenouda font
/// - Whole entry remains copyable as one string
class LiturgicalTurnsReader extends StatelessWidget {
  const LiturgicalTurnsReader({
    super.key,
    required this.rawBody,
    required this.textSizeStep,
    this.largeReader = true,
  });

  final String rawBody;
  final int textSizeStep;
  final bool largeReader;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final turns = LiturgicalTurnParser.parse(rawBody);

    return SelectionArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.pageMargin,
          14,
          AppTheme.pageMargin,
          36,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Subtle copy-all action bar so long-press or one tap copies original text
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: InkWell(
                borderRadius: BorderRadius.circular(10),
                onTap: () {
                  Clipboard.setData(ClipboardData(text: rawBody.trim()));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      backgroundColor: p.cardStart,
                      content: const Text(
                        'تم نسخ النص الكامل',
                        style: TextStyle(
                          fontFamily: AppTheme.uiFont,
                          color: Colors.white,
                        ),
                      ),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: p.surfaceAlt,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: p.border, width: 1),
                  ),
                  child: Text(
                    'نسخ النص كاملاً',
                    style: textTheme.labelSmall?.copyWith(color: p.ink),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            for (int i = 0; i < turns.length; i++) ...[
              if (i > 0) const SizedBox(height: 14),
              _TurnBlock(
                turn: turns[i],
                textSizeStep: textSizeStep,
                largeReader: largeReader,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TurnBlock extends StatelessWidget {
  const _TurnBlock({
    required this.turn,
    required this.textSizeStep,
    required this.largeReader,
  });

  final LiturgicalTurn turn;
  final int textSizeStep;
  final bool largeReader;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    final isPriest = turn.role == SpeakerRole.priest ||
        turn.role == SpeakerRole.priestAndCongregation ||
        turn.role == SpeakerRole.deaconAndPriest;
    final isCongregation = turn.role == SpeakerRole.congregation;

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: isCongregation ? 18 : 0,
      ),
      child: FigmaGlassCard(
        borderRadius: 16,
        padding: EdgeInsets.zero,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: isPriest
                ? Border(
                    right: BorderSide(color: p.gold, width: 3),
                  )
                : null,
          ),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Gold-ruled bold speaker label
              Row(
                children: [
                  Text(
                    turn.role.label,
                    style: textTheme.labelLarge?.copyWith(
                      color: p.goldDark,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 1,
                      color: p.gold.withValues(alpha: 0.45),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              MixedCopticArabicText(
                text: turn.text,
                textSizeStep: textSizeStep,
                largeReader: largeReader,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
