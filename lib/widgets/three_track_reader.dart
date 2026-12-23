import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'figma_surfaces.dart';

enum HymnTrackKind {
  arabic('عربي'),
  coptic('قبطي'),
  copticArabic('قبطي معرب');

  const HymnTrackKind(this.label);
  final String label;
}

class HymnTracks {
  const HymnTracks({
    required this.arabic,
    required this.coptic,
    required this.copticArabic,
  });

  final List<String> arabic;
  final List<String> coptic;
  final List<String> copticArabic;

  List<HymnTrackKind> get availableTracks => [
        if (arabic.isNotEmpty) HymnTrackKind.arabic,
        if (coptic.isNotEmpty) HymnTrackKind.coptic,
        if (copticArabic.isNotEmpty) HymnTrackKind.copticArabic,
      ];

  List<String> linesFor(HymnTrackKind kind) => switch (kind) {
        HymnTrackKind.arabic => arabic,
        HymnTrackKind.coptic => coptic,
        HymnTrackKind.copticArabic => copticArabic,
      };

  static final _arabicRe = RegExp(r'[\u0600-\u06FF]');
  static final _latinCopticRe = RegExp(r'[A-Za-z`~\\]');
  static final _multiSpaceRe = RegExp(r'[ \t]+');

  static bool _isPureCoptic(String s) =>
      !_arabicRe.hasMatch(s) && _latinCopticRe.hasMatch(s);

  /// Joins broken 1-2 word wraps into cohesive phrases and splits long runs
  /// at sentence/comma/colon boundaries so each line reads as a chant line.
  static List<String> _formatLines(List<String> rawPhrases,
      {bool isCoptic = false}) {
    final result = <String>[];
    final splitRe = isCoptic
        ? RegExp(r'(?<=[.:;!?])\s+')
        : RegExp(r'(?<=[.،:؛؟!])\s+');

    for (final raw in rawPhrases) {
      final cleaned = raw
          .replaceAll('\ufeff', '')
          .replaceAll('\uFFFD', ' ')
          .replaceAll(RegExp(r'\s*\n\s*'), ' ')
          .replaceAll(_multiSpaceRe, ' ')
          .trim();
      if (cleaned.isEmpty || cleaned == '.' || cleaned == '،') continue;

      final parts = cleaned.split(splitRe);
      for (final part in parts) {
        final line = part.trim();
        if (line.isEmpty || line == '.' || line == '،') continue;
        // Avoid orphan 1-word punctuation fragments by merging into previous line
        if (result.isNotEmpty &&
            line.split(' ').length <= 2 &&
            line.length < 10 &&
            !isCoptic) {
          result[result.length - 1] = '${result.last} $line';
        } else {
          result.add(line);
        }
      }
    }
    return result;
  }

  /// Parses raw hymn data into up to three clean, separate tracks:
  /// عربي, قبطي, قبطي معرب.
  factory HymnTracks.parse({
    String body = '',
    String coptic = '',
    String? explicitArabic,
    String? explicitCopticArabic,
  }) {
    if (explicitArabic != null || explicitCopticArabic != null) {
      final arLines = _formatLines((explicitArabic ?? '').split('\n'));
      final copLines = _formatLines(
        coptic.split('\n').where(_isPureCoptic).toList(),
        isCoptic: true,
      );
      final trLines = _formatLines((explicitCopticArabic ?? '').split('\n'));
      return HymnTracks(
        arabic: arLines,
        coptic: copLines,
        copticArabic: trLines,
      );
    }

    final arPhrases = <String>[];
    final copPhrases = <String>[];
    final trPhrases = <String>[];

    // Extract pure Coptic phrases from `coptic` field (and any pure Coptic lines in `body`)
    if (coptic.trim().isNotEmpty) {
      final cSegments = coptic.contains('\uFFFD')
          ? coptic.split('\uFFFD')
          : coptic.split('\n');
      for (final seg in cSegments) {
        final s = seg.replaceAll('\ufeff', '').trim();
        if (s.isEmpty) continue;
        // Split segment lines to guarantee Coptic and Arabic are NEVER mixed on one line
        final cBuf = <String>[];
        for (final ln in s.split('\n')) {
          final t = ln.trim();
          if (t.isEmpty) continue;
          if (_isPureCoptic(t)) {
            cBuf.add(t);
          }
        }
        if (cBuf.isNotEmpty) {
          copPhrases.add(cBuf.join(' '));
        }
      }
    }

    // Parse `body`: if it contains `\uFFFD` (Absolemody format), alternating phrases
    // after the title are Arabic meaning and Coptic-in-Arabic transliteration.
    if (body.contains('\uFFFD')) {
      final rawSegs = body
          .replaceAll('\ufeff', '')
          .split('\uFFFD')
          .map((s) => s.replaceAll(RegExp(r'\s*\n\s*'), ' ').trim())
          .where((s) => s.isNotEmpty && s != '.' && s != '،' && s != ':')
          .toList();

      // Check if segment 0 is just a short header (e.g. "لحن تين ثينو")
      int start = 0;
      if (rawSegs.length >= 3 && rawSegs.first.length < 36) {
        arPhrases.add(rawSegs.first);
        start = 1;
      }

      // Alternating: even offset -> عربي, odd offset -> قبطي معرب
      for (int i = start; i < rawSegs.length; i++) {
        final seg = rawSegs[i];
        if (_isPureCoptic(seg)) {
          copPhrases.add(seg);
        } else if ((i - start).isEven) {
          arPhrases.add(seg);
        } else {
          trPhrases.add(seg);
        }
      }
    } else if (body.trim().isNotEmpty) {
      // Standard liturgical text (Passion Week / Services): separate pure Coptic vs Arabic
      final arBuf = <String>[];
      final copBuf = <String>[];

      void flushAr() {
        if (arBuf.isNotEmpty) {
          arPhrases.add(arBuf.join(' '));
          arBuf.clear();
        }
      }

      void flushCop() {
        if (copBuf.isNotEmpty) {
          copPhrases.add(copBuf.join(' '));
          copBuf.clear();
        }
      }

      for (final rawLine in body.replaceAll('\ufeff', '').split('\n')) {
        final line = rawLine.trim();
        if (line.isEmpty) {
          flushAr();
          flushCop();
          continue;
        }
        if (_isPureCoptic(line)) {
          flushAr();
          copBuf.add(line);
        } else {
          flushCop();
          // Skip UI artifact lines from source app
          if (line.contains('اضغط للتغيير') || line.contains('🔽')) continue;
          arBuf.add(line);
        }
      }
      flushAr();
      flushCop();
    }

    return HymnTracks(
      arabic: _formatLines(arPhrases),
      coptic: _formatLines(copPhrases, isCoptic: true),
      copticArabic: _formatLines(trPhrases),
    );
  }
}

/// Three-track hymn reader:
/// - Tracks in order: عربي، قبطي، قبطي معرب (each with gold-ruled label)
/// - Phone (< 600px): segmented control switches track while keeping vertical scroll position
/// - Tablet / landscape (>= 600px): displays existing tracks side by side right-to-left
/// - Missing tracks are hidden completely
class ThreeTrackHymnReader extends StatefulWidget {
  const ThreeTrackHymnReader({
    super.key,
    required this.tracks,
    required this.textSizeStep,
    this.largeReader = false,
    this.topAside,
  });

  final HymnTracks tracks;
  final int textSizeStep;
  final bool largeReader;
  final Widget? topAside;

  @override
  State<ThreeTrackHymnReader> createState() => _ThreeTrackHymnReaderState();
}

class _ThreeTrackHymnReaderState extends State<ThreeTrackHymnReader> {
  final _scrollController = ScrollController();
  late HymnTrackKind _selectedTrack;

  @override
  void initState() {
    super.initState();
    final available = widget.tracks.availableTracks;
    _selectedTrack =
        available.isNotEmpty ? available.first : HymnTrackKind.arabic;
  }

  @override
  void didUpdateWidget(covariant ThreeTrackHymnReader oldWidget) {
    super.didUpdateWidget(oldWidget);
    final available = widget.tracks.availableTracks;
    if (available.isNotEmpty && !available.contains(_selectedTrack)) {
      _selectedTrack = available.first;
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final available = widget.tracks.availableTracks;

    if (available.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            'لا يوجد نص متاح لهذا البند',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 600;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // On phone, show segmented control only if more than 1 track exists
            if (!isWide && available.length > 1)
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.pageMargin,
                  12,
                  AppTheme.pageMargin,
                  4,
                ),
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: p.cardSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: p.border, width: 0.9),
                  ),
                  child: Row(
                    children: [
                      for (final track in available)
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: () => setState(() => _selectedTrack = track),
                            child: AnimatedContainer(
                              duration: AppTheme.fadeDuration,
                              padding: const EdgeInsets.symmetric(vertical: 9),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: _selectedTrack == track
                                    ? p.gold
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Text(
                                track.label,
                                style: TextStyle(
                                  fontFamily: AppTheme.uiFont,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: _selectedTrack == track
                                      ? Colors.white
                                      : p.inkSecondary,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),

            // Single shared vertical ScrollController preserves scroll position across tracks
            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.pageMargin,
                  12,
                  AppTheme.pageMargin,
                  32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.topAside != null) ...[
                      widget.topAside!,
                      const SizedBox(height: 14),
                    ],
                    if (isWide)
                      // Side-by-side RTL columns on tablet / landscape
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (int i = 0; i < available.length; i++) ...[
                            if (i > 0) const SizedBox(width: 12),
                            Expanded(
                              child: _TrackCard(
                                kind: available[i],
                                lines: widget.tracks.linesFor(available[i]),
                                textSizeStep: widget.textSizeStep,
                                largeReader: widget.largeReader,
                              ),
                            ),
                          ],
                        ],
                      )
                    else
                      _TrackCard(
                        kind: _selectedTrack,
                        lines: widget.tracks.linesFor(_selectedTrack),
                        textSizeStep: widget.textSizeStep,
                        largeReader: widget.largeReader,
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _TrackCard extends StatelessWidget {
  const _TrackCard({
    required this.kind,
    required this.lines,
    required this.textSizeStep,
    required this.largeReader,
  });

  final HymnTrackKind kind;
  final List<String> lines;
  final int textSizeStep;
  final bool largeReader;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isCoptic = kind == HymnTrackKind.coptic;

    final double baseSize = switch (textSizeStep) {
      0 => largeReader ? 23.0 : 20.0,
      2 => largeReader ? 29.0 : 26.0,
      _ => largeReader ? 26.0 : 23.0,
    };

    final style = TextStyle(
      fontFamily: isCoptic ? 'AvvaShenouda' : AppTheme.chantFont,
      fontSize: isCoptic ? baseSize + 1.0 : baseSize,
      height: isCoptic ? 1.75 : 1.9,
      color: p.ink,
    );

    return FigmaGlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Small gold-ruled label with the exact track name
          Row(
            children: [
              Text(
                kind.label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: p.goldDark,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 1.2,
                  color: p.gold.withValues(alpha: 0.55),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Directionality(
            textDirection: isCoptic ? TextDirection.ltr : TextDirection.rtl,
            child: SelectableText(
              lines.join('\n'),
              style: style,
              textAlign: isCoptic ? TextAlign.left : TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
