import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/xopoc_models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../widgets/coptic_text_view.dart';
import '../widgets/editorial_header.dart';
import '../widgets/fade_route.dart';
import '../widgets/figma_surfaces.dart';
import '../widgets/mini_player.dart';

/// Daily "النهاردة" card on HomeScreen:
/// Shows today's Coptic date and the two daily rotating items:
/// آية اليوم and قول الآباء (both derived deterministically from dayOfCopticYear).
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
                style: textTheme.titleLarge?.copyWith(color: p.goldDark),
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
          Container(height: 1, color: p.gold.withValues(alpha: 0.45)),
          dailyAsync.when(
            loading: () => Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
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
              final verse = bundle.verses.isNotEmpty
                  ? bundle.verses[copticDate.dayOfYear % bundle.verses.length]
                  : '';
              final saying = bundle.sayings.isNotEmpty
                  ? bundle
                      .sayings[copticDate.dayOfYear % bundle.sayings.length]
                  : const FatherSaying(saint: '', text: '');

              return Column(
                children: [
                  if (verse.isNotEmpty)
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
                  if (verse.isNotEmpty && saying.text.isNotEmpty)
                    Container(
                      height: 0.8,
                      color: p.gold.withValues(alpha: 0.35),
                    ),
                  if (saying.text.isNotEmpty)
                    _DailyRow(
                      title: 'قول الآباء',
                      preview: saying.saint.isNotEmpty
                          ? '${saying.saint}: ${saying.text}'
                          : saying.text,
                      onTap: () {
                        Navigator.of(context).push(
                          editorialFadeRoute(
                            context,
                            DailyTextDetailScreen(
                              title: 'قول الآباء',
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
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(
              preview,
              style: textTheme.bodyMedium?.copyWith(height: 1.5),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Full screen for آية اليوم or قول الآباء.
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
                tone: HeaderBannerTone.sky,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    14,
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
