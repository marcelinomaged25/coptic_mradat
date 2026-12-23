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

/// الموسوعة الكنسية — 7 topics; hides empty entries and shows "المحتوى غير متوفر"
/// for topics with no available content.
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
                kicker: '٧ موضوعات كنسية',
                title: 'الموسوعة الكنسية',
                showBack: true,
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
                      8,
                      AppTheme.pageMargin,
                      32,
                    ),
                    itemCount: topics.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final topic = topics[index];
                      final available = topic.nonEmptyEntries;
                      final hasContent = available.isNotEmpty;

                      return FigmaGlassCard(
                        borderRadius: 20,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        onTap: hasContent
                            ? () {
                                Navigator.of(context).push(
                                  editorialFadeRoute(
                                    context,
                                    EncyclopediaTopicScreen(
                                      topic: topic,
                                      entries: available,
                                    ),
                                  ),
                                );
                              }
                            : null,
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: hasContent
                                    ? LinearGradient(
                                        colors: [p.cardStart, p.cardEnd],
                                      )
                                    : null,
                                color: hasContent ? null : p.searchFill,
                              ),
                              child: Text(
                                toArabicIndic(index + 1),
                                style: TextStyle(
                                  fontFamily: AppTheme.uiFont,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: hasContent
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
                                  Text(
                                    topic.title,
                                    style: textTheme.titleMedium?.copyWith(
                                      color: hasContent
                                          ? p.ink
                                          : p.inkSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    hasContent
                                        ? '${toArabicIndic(available.length)} موضوعاً'
                                        : 'المحتوى غير متوفر',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: hasContent
                                          ? p.cyanAccent
                                          : p.oxblood,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (hasContent)
                              CopticIcon(
                                CopticSvgs.chevronLeft,
                                size: 18,
                                color: p.cyanAccent,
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
                kicker: 'الموسوعة الكنسية · ${toArabicIndic(entries.length)} بنداً',
                title: topic.title,
                showBack: true,
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    6,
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
                                  ?.copyWith(color: p.cyanAccent),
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
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    8,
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
