import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../services/audio_handler.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import '../widgets/lang_chip.dart';

/// Screen 4: المشغّل — full-screen liturgical player with Noto Naskh Arabic chant
/// text, Coptic transliteration underneath, swipe left/right through the rite,
/// speed (0.75x / 1x / 1.25x), repeat-one, sleep timer (5/10/15/30/45), and favourite.
class PlayerScreen extends ConsumerStatefulWidget {
  const PlayerScreen({super.key});

  @override
  ConsumerState<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends ConsumerState<PlayerScreen> {
  double? _dragSeekMs;

  void _handleSwipe(DragEndDetails details, PlayerSnapshot snapshot) {
    final velocity = details.primaryVelocity ?? 0;
    if (velocity.abs() < 260) return;
    final handler = ref.read(audioHandlerProvider);
    // In RTL reading flow: swiping right-to-left (negative velocity) goes to next item;
    // swiping left-to-right (positive velocity) goes to previous item.
    if (velocity < 0 && snapshot.hasNext) {
      handler.skipToNext();
    } else if (velocity > 0 && snapshot.hasPrevious) {
      handler.skipToPrevious();
    }
  }

  Future<void> _showSleepTimerSheet(
    BuildContext context,
    MardatAudioHandler handler,
    Duration? currentRemaining,
  ) async {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    const options = [5, 10, 15, 30, 45];

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: p.background,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(height: 1.5, color: p.gold),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.pageMargin,
                  18,
                  AppTheme.pageMargin,
                  12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('مؤقّت النوم', style: textTheme.titleLarge),
                    if (currentRemaining != null)
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          formatDurationLatin(currentRemaining),
                          style: textTheme.labelLarge?.copyWith(color: p.gold),
                        ),
                      ),
                  ],
                ),
              ),
              Divider(height: 1, color: p.hairline),
              for (final mins in options) ...[
                InkWell(
                  onTap: () {
                    handler.setSleepTimer(Duration(minutes: mins));
                    Navigator.of(ctx).pop();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.pageMargin,
                      vertical: 14,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('بعد $mins دقيقة', style: textTheme.bodyLarge),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            '$mins:00',
                            style: textTheme.labelSmall,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Divider(height: 1, color: p.hairline),
              ],
              if (currentRemaining != null)
                InkWell(
                  onTap: () {
                    handler.setSleepTimer(null);
                    Navigator.of(ctx).pop();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.pageMargin,
                      vertical: 16,
                    ),
                    child: Text(
                      'إلغاء المؤقّت',
                      style: textTheme.titleMedium?.copyWith(color: p.oxblood),
                    ),
                  ),
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final snapshot = ref.watch(playerSnapshotProvider).valueOrNull;
    final settings = ref.watch(settingsProvider);
    final favourites = ref.watch(favouritesProvider);
    final handler = ref.read(audioHandlerProvider);

    final item = snapshot?.currentItem;
    if (snapshot == null || item == null) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('لا يوجد مردّ قيد التشغيل حالياً',
                    style: textTheme.bodyMedium),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: () => Navigator.of(context).maybePop(),
                  child: Text('رجوع', style: TextStyle(color: p.gold)),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final isFav = favourites.contains(item.id);
    final totalMs = snapshot.duration.inMilliseconds > 0
        ? snapshot.duration.inMilliseconds
        : item.durationSec * 1000;
    final posMs = (_dragSeekMs ?? snapshot.position.inMilliseconds.toDouble())
        .clamp(0.0, totalMs > 0 ? totalMs.toDouble() : 1.0);
    final elapsed = Duration(milliseconds: posMs.round());
    final remaining = Duration(
      milliseconds: (totalMs - posMs.round()).clamp(0, totalMs),
    );

    return Hero(
      tag: 'mardat_player_surface',
      child: Scaffold(
        body: SafeArea(
          child: GestureDetector(
            behavior: HitTestBehavior.translucent,
            onHorizontalDragEnd: (d) => _handleSwipe(d, snapshot),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top bar: collapse, rite info, favourite
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    10,
                    AppTheme.pageMargin,
                    10,
                  ),
                  child: Row(
                    children: [
                      Semantics(
                        button: true,
                        label: 'تصغير المشغّل',
                        child: InkWell(
                          onTap: () => Navigator.of(context).maybePop(),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: CopticIcon(
                              CopticSvgs.chevronDown,
                              size: 24,
                              color: p.ink,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              snapshot.sectionTitle ?? 'مردات الشماس',
                              style: textTheme.labelLarge?.copyWith(
                                color: p.gold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (snapshot.queue.length > 1)
                              Text(
                                '${toArabicIndic(snapshot.currentIndex + 1)} من ${toArabicIndic(snapshot.queue.length)}',
                                style: textTheme.labelSmall,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Semantics(
                        button: true,
                        label: isFav ? 'إزالة من المفضلة' : 'إضافة للمفضلة',
                        child: InkWell(
                          onTap: () => ref
                              .read(favouritesProvider.notifier)
                              .toggle(item.id),
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: CopticIcon(
                              isFav
                                  ? CopticSvgs.bookmarkFilled
                                  : CopticSvgs.bookmarkOutline,
                              size: 22,
                              color: isFav ? p.gold : p.inkSecondary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(height: 1, color: p.hairline),

                // Scrollable Chant Text Area
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.pageMargin,
                      20,
                      AppTheme.pageMargin,
                      28,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                style: textTheme.headlineMedium,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: LangChip(lang: item.lang),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Container(height: 1.5, color: p.gold),
                        const SizedBox(height: 20),

                        if (snapshot.audioMissing) ...[
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              border: Border.all(color: p.oxblood, width: 1.2),
                              borderRadius: BorderRadius.circular(2),
                            ),
                            child: Text(
                              'التسجيل غير متوفر حالياً لهذا البند — يمكنك قراءة النص ومتابعة الطقس.',
                              style: textTheme.bodyMedium?.copyWith(
                                color: p.oxblood,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],

                        // Primary Arabic Chant Text in Noto Naskh Arabic
                        if (item.bodyAr.isNotEmpty)
                          _LiturgicalTextBlock(
                            text: item.bodyAr,
                            textSizeStep: settings.textSizeStep,
                            isCopticTranslit: false,
                          ),

                        // Coptic Transliteration underneath
                        if (item.bodyCoptic.isNotEmpty) ...[
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Text(
                                'النطق القبطي',
                                style: textTheme.labelSmall?.copyWith(
                                  color: p.oxblood,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Container(height: 1, color: p.hairline),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          _LiturgicalTextBlock(
                            text: item.bodyCoptic,
                            textSizeStep: settings.textSizeStep,
                            isCopticTranslit: true,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // Transport Controls Console (single top hairline, no shadows)
                Container(
                  decoration: BoxDecoration(
                    color: p.background,
                    border: Border(
                      top: BorderSide(color: p.hairline, width: 1),
                    ),
                  ),
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    12,
                    AppTheme.pageMargin,
                    16,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Seek bar + elapsed / remaining in Latin numerals
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Column(
                          children: [
                            Slider(
                              value: posMs,
                              min: 0,
                              max: totalMs > 0 ? totalMs.toDouble() : 1.0,
                              onChanged: snapshot.audioMissing
                                  ? null
                                  : (v) => setState(() => _dragSeekMs = v),
                              onChangeEnd: snapshot.audioMissing
                                  ? null
                                  : (v) {
                                      setState(() => _dragSeekMs = null);
                                      handler.seek(
                                        Duration(milliseconds: v.round()),
                                      );
                                    },
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 6),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    formatDurationLatin(elapsed),
                                    style: textTheme.labelSmall,
                                  ),
                                  Text(
                                    '-${formatDurationLatin(remaining)}',
                                    style: textTheme.labelSmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Main transport buttons
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Repeat-one
                          Semantics(
                            button: true,
                            label: 'تكرار المرد',
                            child: InkWell(
                              onTap: handler.toggleRepeatOne,
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: CopticIcon(
                                  CopticSvgs.repeatOne,
                                  size: 22,
                                  color: snapshot.repeatOne
                                      ? p.gold
                                      : p.inkSecondary,
                                ),
                              ),
                            ),
                          ),

                          // Previous (right side in RTL, points right)
                          Semantics(
                            button: true,
                            label: 'السابق',
                            child: InkWell(
                              onTap: snapshot.hasPrevious ||
                                      snapshot.position.inSeconds > 3
                                  ? handler.skipToPrevious
                                  : null,
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: CopticIcon(
                                  CopticSvgs.next,
                                  size: 24,
                                  color: snapshot.hasPrevious ||
                                          snapshot.position.inSeconds > 3
                                      ? p.ink
                                      : p.hairline,
                                ),
                              ),
                            ),
                          ),

                          // Play / Pause in Gold
                          Semantics(
                            button: true,
                            label:
                                snapshot.isPlaying ? 'إيقاف مؤقت' : 'تشغيل',
                            child: InkWell(
                              onTap: snapshot.audioMissing
                                  ? null
                                  : () {
                                      if (snapshot.isPlaying) {
                                        handler.pause();
                                      } else {
                                        handler.play();
                                      }
                                    },
                              child: Container(
                                width: 60,
                                height: 60,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: snapshot.audioMissing
                                        ? p.hairline
                                        : p.gold,
                                    width: 1.8,
                                  ),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                                child: CopticIcon(
                                  snapshot.isPlaying
                                      ? CopticSvgs.pause
                                      : CopticSvgs.play,
                                  size: 26,
                                  color: snapshot.audioMissing
                                      ? p.inkSecondary
                                      : p.gold,
                                ),
                              ),
                            ),
                          ),

                          // Next (left side in RTL, points left)
                          Semantics(
                            button: true,
                            label: 'التالي',
                            child: InkWell(
                              onTap:
                                  snapshot.hasNext ? handler.skipToNext : null,
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: CopticIcon(
                                  CopticSvgs.previous,
                                  size: 24,
                                  color: snapshot.hasNext ? p.ink : p.hairline,
                                ),
                              ),
                            ),
                          ),

                          // Sleep timer
                          Semantics(
                            button: true,
                            label: 'مؤقّت النوم',
                            child: InkWell(
                              onTap: () => _showSleepTimerSheet(
                                context,
                                handler,
                                snapshot.sleepRemaining,
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CopticIcon(
                                      CopticSvgs.timer,
                                      size: 22,
                                      color: snapshot.sleepRemaining != null
                                          ? p.gold
                                          : p.inkSecondary,
                                    ),
                                    if (snapshot.sleepRemaining != null) ...[
                                      const SizedBox(width: 4),
                                      Directionality(
                                        textDirection: TextDirection.ltr,
                                        child: Text(
                                          formatDurationLatin(
                                            snapshot.sleepRemaining!,
                                          ),
                                          style: textTheme.labelSmall?.copyWith(
                                            color: p.gold,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      // Speed selector: 0.75× / 1× / 1.25×
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (final spd in const [0.75, 1.0, 1.25])
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: InkWell(
                                  onTap: () => handler.setSpeed(spd),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 5,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: snapshot.speed == spd
                                            ? p.gold
                                            : p.hairline,
                                        width: 1,
                                      ),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                    child: Text(
                                      formatSpeedLatin(spd),
                                      style: textTheme.labelSmall?.copyWith(
                                        color: snapshot.speed == spd
                                            ? p.gold
                                            : p.inkSecondary,
                                        fontWeight: snapshot.speed == spd
                                            ? FontWeight.w600
                                            : FontWeight.w400,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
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

/// Renders chant text in Noto Naskh Arabic, styling speaker rubrics (【...】) cleanly.
class _LiturgicalTextBlock extends StatelessWidget {
  const _LiturgicalTextBlock({
    required this.text,
    required this.textSizeStep,
    required this.isCopticTranslit,
  });

  final String text;
  final int textSizeStep;
  final bool isCopticTranslit;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final chantStyle = AppTheme.chantTextStyle(
      context,
      sizeStep: textSizeStep,
      isCopticTranslit: isCopticTranslit,
    );

    final paragraphs = text.split('\n\n');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int i = 0; i < paragraphs.length; i++) ...[
          if (i > 0) const SizedBox(height: 16),
          ..._buildParagraph(paragraphs[i], p, textTheme, chantStyle),
        ],
      ],
    );
  }

  List<Widget> _buildParagraph(
    String block,
    AppPalette p,
    TextTheme textTheme,
    TextStyle chantStyle,
  ) {
    final lines = block.split('\n');
    final widgets = <Widget>[];
    final bodyLines = <String>[];

    void flushBody() {
      if (bodyLines.isEmpty) return;
      widgets.add(
        SelectableText(
          bodyLines.join('\n'),
          style: chantStyle,
          textAlign: TextAlign.start,
        ),
      );
      bodyLines.clear();
    }

    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.startsWith('【') && trimmed.endsWith('】')) {
        flushBody();
        final label = trimmed.substring(1, trimmed.length - 1);
        final isDeacon = label.contains('الشماس');
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              label,
              style: textTheme.labelSmall?.copyWith(
                color: isDeacon ? p.gold : p.inkSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        );
      } else if (trimmed.isNotEmpty) {
        bodyLines.add(trimmed);
      }
    }
    flushBody();
    return widgets;
  }
}
