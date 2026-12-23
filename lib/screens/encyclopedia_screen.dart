import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/xopoc_models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import '../widgets/coptic_text_view.dart';
import '../widgets/editorial_header.dart';
import '../widgets/fade_route.dart';
import '../widgets/figma_surfaces.dart';
import '../widgets/mini_player.dart';
import 'coptic_tools_screens.dart';

/// الموسوعة الكنسية — all 7 topics are working:
/// - ag_copticcalendar -> interactive CopticCalendarToolScreen
/// - ag_copticletters -> 32-letter CopticAlphabetScreen
/// - ag_copticpops -> full list of 119 Patriarchs (name — years)
/// - 4 full-text topics -> topic entries -> reader
class EncyclopediaScreen extends ConsumerWidget {
  const EncyclopediaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final encAsync = ref.watch(encyclopediaProvider);

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const EditorialHeader(
                kicker: '٧ موضوعات وأدوات كنسية',
                title: 'الموسوعة الكنسية',
                showBack: true,
                tone: HeaderBannerTone.sandstone,
              ),
              Expanded(
                child: encAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => Center(
                    child: Text('تعذّر تحميل الموسوعة',
                        style: textTheme.bodyMedium),
                  ),
                  data: (topics) => ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.pageMargin,
                      14,
                      AppTheme.pageMargin,
                      32,
                    ),
                    itemCount: topics.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final topic = topics[index];
                      final isCalendar = topic.id == 'ag_copticcalendar';
                      final isLetters = topic.id == 'ag_copticletters';
                      final isPopes = topic.id == 'ag_copticpops';
                      final available = topic.nonEmptyEntries;

                      final String subtitle;
                      final VoidCallback? onTap;

                      if (isCalendar) {
                        subtitle = 'تحويل التواريخ · الأعياد والأصوام القبطية';
                        onTap = () => Navigator.of(context).push(
                              editorialFadeRoute(
                                context,
                                const CopticCalendarToolScreen(),
                              ),
                            );
                      } else if (isLetters) {
                        subtitle = '٣٢ حرفاً قبطياً · الشكل والاسم والنطق';
                        onTap = () => Navigator.of(context).push(
                              editorialFadeRoute(
                                context,
                                const CopticAlphabetScreen(),
                              ),
                            );
                      } else if (isPopes) {
                        subtitle =
                            '${toArabicIndic(topic.entries.length)} بطريركاً بالتسلسل الزمني';
                        onTap = () => Navigator.of(context).push(
                              editorialFadeRoute(
                                context,
                                PatriarchsListScreen(topic: topic),
                              ),
                            );
                      } else if (available.isNotEmpty) {
                        subtitle = '${toArabicIndic(available.length)} موضوعاً';
                        onTap = () => Navigator.of(context).push(
                              editorialFadeRoute(
                                context,
                                EncyclopediaTopicScreen(
                                  topic: topic,
                                  entries: available,
                                ),
                              ),
                            );
                      } else {
                        subtitle = 'المحتوى غير متوفر';
                        onTap = null;
                      }

                      return FigmaGlassCard(
                        borderRadius: 20,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        onTap: onTap,
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: onTap != null ? p.gold : p.creamTint,
                                borderRadius: BorderRadius.circular(13),
                              ),
                              child: Text(
                                toArabicIndic(index + 1),
                                style: TextStyle(
                                  fontFamily: AppTheme.uiFont,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: onTap != null
                                      ? Colors.white
                                      : p.inkSecondary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(topic.title, style: textTheme.titleMedium),
                                  const SizedBox(height: 3),
                                  Text(
                                    subtitle,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: onTap != null
                                          ? p.goldDark
                                          : p.oxblood,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (onTap != null)
                              CopticIcon(
                                CopticSvgs.chevronLeft,
                                size: 18,
                                color: p.inkSecondary,
                              ),
                          ],
                        ),
                      );
                    },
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

/// Lists all 119 Coptic Orthodox Patriarchs by name and years exactly as in encyclopedia.json.
class PatriarchsListScreen extends StatelessWidget {
  const PatriarchsListScreen({super.key, required this.topic});

  final EncyclopediaTopic topic;

  static ({String numStr, String name, String years}) _parseRow(String raw) {
    // Example: "001 - البابا مرقس الأول (مارمرقس الرسول) | 61-68م"
    final pipeParts = raw.split('|');
    final left = pipeParts.first.trim();
    final years = pipeParts.length > 1 ? pipeParts.sublist(1).join('|').trim() : '';

    final dashIdx = left.indexOf(' - ');
    if (dashIdx > 0 && dashIdx <= 4) {
      final numPart = left.substring(0, dashIdx).trim();
      final namePart = left.substring(dashIdx + 3).trim();
      final parsedNum = int.tryParse(numPart);
      return (
        numStr: parsedNum != null ? toArabicIndic(parsedNum) : numPart,
        name: namePart,
        years: years,
      );
    }
    return (numStr: '', name: left, years: years);
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    // Skip the first intro row if it has no "|" years and starts with "ترتيب"
    final rows = topic.entries
        .where((e) => !e.title.startsWith('ترتيب بطاركة'))
        .toList(growable: false);

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorialHeader(
                kicker:
                    'الموسوعة الكنسية · ${toArabicIndic(rows.length)} بطريركاً',
                title: topic.title,
                showBack: true,
                tone: HeaderBannerTone.sandstone,
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    12,
                    AppTheme.pageMargin,
                    32,
                  ),
                  itemCount: rows.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final parsed = _parseRow(rows[index].title);
                    final displayNum = parsed.numStr.isNotEmpty
                        ? parsed.numStr
                        : toArabicIndic(index + 1);

                    return FigmaGlassCard(
                      borderRadius: 16,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 13,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: p.creamTint,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Text(
                              displayNum,
                              style: textTheme.labelLarge
                                  ?.copyWith(color: p.goldDark),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  parsed.name,
                                  style: textTheme.titleMedium
                                      ?.copyWith(fontSize: 15),
                                ),
                                if (parsed.years.isNotEmpty) ...[
                                  const SizedBox(height: 3),
                                  Text(
                                    parsed.years,
                                    style: textTheme.labelSmall
                                        ?.copyWith(color: p.goldDark),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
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

class EncyclopediaTopicScreen extends StatelessWidget {
  const EncyclopediaTopicScreen({
    super.key,
    required this.topic,
    required this.entries,
  });

  final EncyclopediaTopic topic;
  final List<EncyclopediaEntry> entries;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorialHeader(
                kicker:
                    'الموسوعة الكنسية · ${toArabicIndic(entries.length)} بنداً',
                title: topic.title,
                showBack: true,
                tone: HeaderBannerTone.sandstone,
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    12,
                    AppTheme.pageMargin,
                    32,
                  ),
                  itemCount: entries.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    return FigmaGlassCard(
                      borderRadius: 18,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          editorialFadeRoute(
                            context,
                            EncyclopediaEntryScreen(
                              topicTitle: topic.title,
                              entry: entry,
                            ),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          SizedBox(
                            width: 30,
                            child: Text(
                              toArabicIndic(index + 1),
                              style: textTheme.labelLarge
                                  ?.copyWith(color: p.goldDark),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              entry.title,
                              style: textTheme.titleMedium,
                            ),
                          ),
                          CopticIcon(
                            CopticSvgs.chevronLeft,
                            size: 16,
                            color: p.inkSecondary,
                          ),
                        ],
                      ),
                    );
                  },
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

class EncyclopediaEntryScreen extends ConsumerWidget {
  const EncyclopediaEntryScreen({
    super.key,
    required this.topicTitle,
    required this.entry,
  });

  final String topicTitle;
  final EncyclopediaEntry entry;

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
                kicker: topicTitle,
                title: entry.title,
                showBack: true,
                tone: HeaderBannerTone.sandstone,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    12,
                    AppTheme.pageMargin,
                    32,
                  ),
                  child: FigmaGlassCard(
                    borderRadius: 24,
                    padding: const EdgeInsets.all(22),
                    child: MixedCopticArabicText(
                      text: entry.body,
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
