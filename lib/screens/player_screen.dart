import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../services/audio_handler.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import '../widgets/figma_surfaces.dart';
import '../widgets/lang_chip.dart';

/// المشغّل — crisp monochrome minimalist player matching `ecom_detail.png`:
/// Pure white top bar with circular bordered buttons, clean reading card,
/// and #292526 dark circular play button & pill speed controls.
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
      backgroundColor: p.cardSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 10),
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.border,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.pageMargin,
                  16,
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
                          style: textTheme.labelLarge,
                        ),
                      ),
                  ],
                ),
              ),
              Divider(height: 1, color: p.border),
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
                          child: Text('$mins:00', style: textTheme.labelSmall),
                        ),
                      ],
                    ),
                  ),
                ),
                Divider(height: 1, color: p.border),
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
        body: FigmaBackdrop(
          child: SafeArea(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('لا يوجد مردّ قيد التشغيل حالياً',
                      style: textTheme.bodyMedium),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Text('رجوع', style: TextStyle(color: p.ink)),
                  ),
                ],
              ),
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
        body: FigmaBackdrop(
          child: SafeArea(
            bottom: false,
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onHorizontalDragEnd: (d) => _handleSwipe(d, snapshot),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Clean White Top Bar with Circular Bordered Buttons (ecom_detail.png)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.pageMargin,
                      10,
                      AppTheme.pageMargin,
                      12,
                    ),
                    child: Row(
                      children: [
                        Semantics(
                          button: true,
                          label: 'تصغير المشغّل',
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => Navigator.of(context).maybePop(),
                            child: Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: p.cardSurface,
                                border: Border.all(color: p.border, width: 1),
                              ),
                              child: CopticIcon(
                                CopticSvgs.chevronDown,
                                size: 20,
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
                                style: textTheme.labelLarge,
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
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => ref
                                .read(favouritesProvider.notifier)
                                .toggle(item.id),
                            child: Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isFav
                                    ? const Color(0xFF292526)
                                    : p.cardSurface,
                                border: Border.all(
                                  color: isFav
                                      ? const Color(0xFF292526)
                                      : p.border,
                                  width: 1,
                                ),
                              ),
                              child: CopticIcon(
                                isFav
                                    ? CopticSvgs.bookmarkFilled
                                    : CopticSvgs.bookmarkOutline,
                                size: 19,
                                color: isFav ? Colors.white : p.ink,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: p.border),

                  // Scrollable Chant Text
                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppTheme.pageMargin,
                        16,
                        AppTheme.pageMargin,
                        20,
                      ),
                      child: FigmaGlassCard(
                        borderRadius: 18,
                        padding: const EdgeInsets.all(20),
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
                                const SizedBox(width: 10),
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: LangChip(lang: item.lang),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Container(height: 1, color: p.border),
                            const SizedBox(height: 18),

                            if (snapshot.audioMissing) ...[
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: p.oxblood.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  'التسجيل غير متوفر حالياً لهذا البند — يمكنك قراءة النص ومتابعة الطقس.',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: p.oxblood,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 18),
                            ],

                            if (item.bodyAr.isNotEmpty)
                              _LiturgicalTextBlock(
                                text: item.bodyAr,
                                textSizeStep: settings.textSizeStep,
                                isCopticTranslit: false,
                              ),

                            if (item.bodyCoptic.isNotEmpty) ...[
                              const SizedBox(height: 22),
                              Row(
                                children: [
                                  Text(
                                    'قبطي معرب',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: p.goldDark,
                                      fontWeight: FontWeight.w700,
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
                  ),

                  // Clean Monochrome Bottom Transport Console
                  Container(
                    decoration: BoxDecoration(
                      color: p.cardSurface,
                      border: Border(top: BorderSide(color: p.border, width: 1)),
                    ),
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppTheme.pageMargin,
                          10,
                          AppTheme.pageMargin,
                          16,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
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
                                        : (v) =>
                                            setState(() => _dragSeekMs = v),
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
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(formatDurationLatin(elapsed),
                                            style: textTheme.labelSmall),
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
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Semantics(
                                  button: true,
                                  label: 'تكرار المرد',
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: handler.toggleRepeatOne,
                                    child: Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: CopticIcon(
                                        CopticSvgs.repeatOne,
                                        size: 22,
                                        color: snapshot.repeatOne
                                            ? p.ink
                                            : p.inkMuted,
                                      ),
                                    ),
                                  ),
                                ),
                                Semantics(
                                  button: true,
                                  label: 'السابق',
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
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
                                            : p.border,
                                      ),
                                    ),
                                  ),
                                ),
                                Semantics(
                                  button: true,
                                  label: snapshot.isPlaying
                                      ? 'إيقاف مؤقت'
                                      : 'تشغيل',
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(34),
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
                                      width: 62,
                                      height: 62,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        color: snapshot.audioMissing
                                            ? p.creamTint
                                            : p.primaryDark,
                                      ),
                                      child: CopticIcon(
                                        snapshot.isPlaying
                                            ? CopticSvgs.pause
                                            : CopticSvgs.play,
                                        size: 24,
                                        color: snapshot.audioMissing
                                            ? p.inkSecondary
                                            : (p.isDark
                                                ? const Color(0xFF121111)
                                                : Colors.white),
                                      ),
                                    ),
                                  ),
                                ),
                                Semantics(
                                  button: true,
                                  label: 'التالي',
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
                                    onTap: snapshot.hasNext
                                        ? handler.skipToNext
                                        : null,
                                    child: Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: CopticIcon(
                                        CopticSvgs.previous,
                                        size: 24,
                                        color: snapshot.hasNext
                                            ? p.ink
                                            : p.border,
                                      ),
                                    ),
                                  ),
                                ),
                                Semantics(
                                  button: true,
                                  label: 'مؤقّت النوم',
                                  child: InkWell(
                                    borderRadius: BorderRadius.circular(20),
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
                                            color:
                                                snapshot.sleepRemaining != null
                                                    ? p.ink
                                                    : p.inkMuted,
                                          ),
                                          if (snapshot.sleepRemaining !=
                                              null) ...[
                                            const SizedBox(width: 4),
                                            Directionality(
                                              textDirection: TextDirection.ltr,
                                              child: Text(
                                                formatDurationLatin(
                                                    snapshot.sleepRemaining!),
                                                style: textTheme.labelSmall
                                                    ?.copyWith(
                                                  color: p.ink,
                                                  fontWeight: FontWeight.w700,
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
                            Directionality(
                              textDirection: TextDirection.ltr,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  for (final spd in const [0.75, 1.0, 1.25])
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(20),
                                        onTap: () => handler.setSpeed(spd),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 6,
                                          ),
                                          decoration: BoxDecoration(
                                            color: snapshot.speed == spd
                                                ? p.primaryDark
                                                : p.creamTint,
                                            borderRadius:
                                                BorderRadius.circular(20),
                                          ),
                                          child: Text(
                                            formatSpeedLatin(spd),
                                            style: textTheme.labelSmall
                                                ?.copyWith(
                                              color: snapshot.speed == spd
                                                  ? (p.isDark
                                                      ? const Color(0xFF121111)
                                                      : Colors.white)
                                                  : p.inkSecondary,
                                              fontWeight: FontWeight.w600,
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
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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
                color: isDeacon ? p.goldDark : p.inkSecondary,
                fontWeight: FontWeight.w700,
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
