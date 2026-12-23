import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/mardat_models.dart';
import '../models/xopoc_models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../widgets/coptic_text_view.dart';
import '../widgets/editorial_header.dart';
import '../widgets/fade_route.dart';
import '../widgets/figma_surfaces.dart';
import '../widgets/mini_player.dart';
import 'player_screen.dart';

/// Daily "النهاردة" surface shown above the categories on HomeScreen.
/// Displays today's Coptic date and 4 daily items separated by thin rules:
/// السنكسار، الدفنار، آية اليوم، قول الأب.
class TodayDailyCard extends ConsumerWidget {
  const TodayDailyCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final copticDate = ref.watch(todayCopticDateProvider);
    final dailyAsync = ref.watch(dailyBundleProvider);

    return FigmaGlassCard(
      borderRadius: 24,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'النهاردة',
                style: textTheme.titleLarge?.copyWith(color: p.cyanAccent),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  copticDate.formattedAr,
                  style: textTheme.labelLarge?.copyWith(color: p.ink),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(height: 1, color: p.cyanAccent.withValues(alpha: 0.4)),
          dailyAsync.when(
            loading: () => Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Text(
                'جارٍ تحميل اليوميات...',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
            error: (_, _) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                'تعذّر تحميل اليوميات',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ),
            data: (bundle) {
              final synEntry =
                  bundle.synaxariumByCode[copticDate.synaxariumCode] ??
                      DailyBookEntry(
                        code: copticDate.synaxariumCode,
                        date: '${copticDate.day} ${copticDate.monthNameAr}',
                        body: '',
                        audio: '',
                      );
              final defEntry =
                  bundle.defnarByCode[copticDate.defnarCode] ??
                      DailyBookEntry(
                        code: copticDate.defnarCode,
                        date: '${copticDate.day} ${copticDate.monthNameAr}',
                        body: '',
                        audio: '',
                      );
              final verse = bundle.verses.isNotEmpty
                  ? bundle.verses[copticDate.dayOfYear % bundle.verses.length]
                  : '';
              final saying = bundle.sayings.isNotEmpty
                  ? bundle
                      .sayings[copticDate.dayOfYear % bundle.sayings.length]
                  : const FatherSaying(saint: '', text: '');

              return Column(
                children: [
                  _DailyRow(
                    title: 'السنكسار',
                    preview: synEntry.hasBody
                        ? synEntry.body
                        : 'سنكسار ${synEntry.date} — النص غير مضمّن محلياً',
                    onTap: () {
                      Navigator.of(context).push(
                        editorialFadeRoute(
                          context,
                          DailyBookDetailScreen(
                            screenTitle: 'السنكسار',
                            entry: synEntry,
                            copticDateLabel: copticDate.formattedAr,
                          ),
                        ),
                      );
                    },
                  ),
                  _DailyRule(color: p.cyanAccent),
                  _DailyRow(
                    title: 'الدفنار',
                    preview: defEntry.hasBody
                        ? defEntry.body
                        : 'دفنار ${defEntry.date} — النص غير مضمّن محلياً',
                    onTap: () {
                      Navigator.of(context).push(
                        editorialFadeRoute(
                          context,
                          DailyBookDetailScreen(
                            screenTitle: 'الدفنار',
                            entry: defEntry,
                            copticDateLabel: copticDate.formattedAr,
                          ),
                        ),
                      );
                    },
                  ),
                  _DailyRule(color: p.cyanAccent),
                  _DailyRow(
                    title: 'آية اليوم',
                    preview: verse,
                    onTap: () {
                      Navigator.of(context).push(
                        editorialFadeRoute(
                          context,
                          DailyTextDetailScreen(
                            title: 'آية اليوم',
                            kicker: copticDate.formattedAr,
                            body: verse,
                          ),
                        ),
                      );
                    },
                  ),
                  _DailyRule(color: p.cyanAccent),
                  _DailyRow(
                    title: 'قول الأب',
                    preview: saying.saint.isNotEmpty
                        ? '${saying.saint}: ${saying.text}'
                        : saying.text,
                    onTap: () {
                      Navigator.of(context).push(
                        editorialFadeRoute(
                          context,
                          DailyTextDetailScreen(
                            title: 'قول الأب',
                            kicker: saying.saint.isNotEmpty
                                ? saying.saint
                                : copticDate.formattedAr,
                            body: saying.text,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DailyRule extends StatelessWidget {
  const _DailyRule({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(height: 0.8, color: color.withValues(alpha: 0.25));
  }
}

class _DailyRow extends StatelessWidget {
  const _DailyRow({
    required this.title,
    required this.preview,
    required this.onTap,
  });

  final String title;
  final String preview;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 11),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: textTheme.labelLarge,
            ),
            const SizedBox(height: 3),
            Text(
              preview,
              style: textTheme.bodyMedium?.copyWith(height: 1.45),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Full screen for آية اليوم or قول الأب.
class DailyTextDetailScreen extends ConsumerWidget {
  const DailyTextDetailScreen({
    super.key,
    required this.title,
    required this.kicker,
    required this.body,
  });

  final String title;
  final String kicker;
  final String body;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorialHeader(
                kicker: kicker,
                title: title,
                showBack: true,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    10,
                    AppTheme.pageMargin,
                    32,
                  ),
                  child: FigmaGlassCard(
                    borderRadius: 24,
                    padding: const EdgeInsets.all(22),
                    child: MixedCopticArabicText(
                      text: body,
                      textSizeStep: settings.textSizeStep,
                    ),
                  ),
                ),
              ),
              const MiniPlayerBar(),
            ],
          ),
        ),
      ),
    );
  }
}

/// Full screen for a Synaxarium or Defnar day entry (text + audio wiring).
class DailyBookDetailScreen extends ConsumerWidget {
  const DailyBookDetailScreen({
    super.key,
    required this.screenTitle,
    required this.entry,
    this.copticDateLabel,
  });

  final String screenTitle;
  final DailyBookEntry entry;
  final String? copticDateLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final settings = ref.watch(settingsProvider);
    final catalog = ref.watch(catalogProvider);

    final hasAudioFile = entry.audio.isNotEmpty &&
        catalog.availableAssets.contains('assets/audio/${entry.audio}');

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorialHeader(
                kicker: copticDateLabel ?? screenTitle,
                title: '$screenTitle — ${entry.date}',
                showBack: true,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    10,
                    AppTheme.pageMargin,
                    32,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (entry.audio.isNotEmpty) ...[
                        FigmaGlassCard(
                          borderRadius: 20,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          onTap: () async {
                            final item = ChantItem(
                              id: entry.code,
                              title: '$screenTitle — ${entry.date}',
                              lang: ChantLang.arabic,
                              audio: 'audio/${entry.audio}',
                              durationSec: 0,
                              bodyAr: entry.hasBody
                                  ? entry.body
                                  : '$screenTitle — ${entry.date}',
                              bodyCoptic: '',
                            );
                            await ref
                                .read(audioHandlerProvider)
                                .loadQueue(
                                  items: [item],
                                  startIndex: 0,
                                  sectionTitle: screenTitle,
                                  speed: settings.defaultSpeed,
                                  autoPlay: true,
                                );
                            if (context.mounted) {
                              Navigator.of(context).push(
                                expandPlayerRoute(
                                    context, const PlayerScreen()),
                              );
                            }
                          },
                          child: Row(
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: hasAudioFile
                                      ? Colors.white
                                      : p.searchFill,
                                ),
                                child: CopticIcon(
                                  CopticSvgs.play,
                                  size: 18,
                                  color: hasAudioFile
                                      ? const Color(0xFF48319D)
                                      : p.inkSecondary,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'الاستماع للتسجيل الصوتي',
                                      style: textTheme.titleMedium,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      hasAudioFile
                                          ? entry.audio
                                          : 'التسجيل غير متوفر محلياً',
                                      style: textTheme.labelSmall?.copyWith(
                                        color: hasAudioFile
                                            ? p.cyanAccent
                                            : p.oxblood,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      FigmaGlassCard(
                        borderRadius: 24,
                        padding: const EdgeInsets.all(22),
                        child: entry.hasBody
                            ? MixedCopticArabicText(
                                text: entry.body,
                                textSizeStep: settings.textSizeStep,
                              )
                            : Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    entry.date,
                                    style: textTheme.titleLarge
                                        ?.copyWith(color: p.cyanAccent),
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'نص هذا اليوم غير مضمّن محلياً في النسخة الحالية (التطبيق يعمل بالكامل بدون إنترنت).',
                                    style: textTheme.bodyMedium
                                        ?.copyWith(height: 1.7),
                                  ),
                                ],
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              const MiniPlayerBar(),
            ],
          ),
        ),
      ),
    );
  }
}
