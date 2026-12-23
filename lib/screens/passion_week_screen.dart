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

/// دلال أسبوع الآلام — Level 1: 12 days (أحد الشعانين .. سبت النور).
class PassionWeekScreen extends ConsumerWidget {
  const PassionWeekScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final pwAsync = ref.watch(passionWeekProvider);

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const EditorialHeader(
                kicker: '١٢ يوماً وليلة من البصخة المقدسة',
                title: 'دلال أسبوع الآلام',
                showBack: true,
              ),
              Expanded(
                child: pwAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => Center(
                    child: Text('تعذّر تحميل دلال أسبوع الآلام',
                        style: textTheme.bodyMedium),
                  ),
                  data: (days) => ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.pageMargin,
                      8,
                      AppTheme.pageMargin,
                      32,
                    ),
                    itemCount: days.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final day = days[index];
                      final groups = day.hourGroups;
                      return FigmaGlassCard(
                        borderRadius: 20,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                        onTap: () {
                          Navigator.of(context).push(
                            editorialFadeRoute(
                              context,
                              PassionDayScreen(day: day),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            Container(
                              width: 36,
                              height: 36,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [p.cardStart, p.cardEnd],
                                ),
                              ),
                              child: Text(
                                toArabicIndic(index + 1),
                                style: const TextStyle(
                                  fontFamily: AppTheme.uiFont,
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(day.title, style: textTheme.titleMedium),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${toArabicIndic(groups.length)} سواعي · ${toArabicIndic(day.items.length)} بنداً',
                                    style: textTheme.labelSmall
                                        ?.copyWith(color: p.cyanAccent),
                                  ),
                                ],
                              ),
                            ),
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

/// Level 2: Hours inside a Passion Week day.
class PassionDayScreen extends StatelessWidget {
  const PassionDayScreen({super.key, required this.day});

  final PassionDay day;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final groups = day.hourGroups;

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorialHeader(
                kicker: 'دلال أسبوع الآلام · ${toArabicIndic(groups.length)} سواعي',
                title: day.title,
                showBack: true,
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    8,
                    AppTheme.pageMargin,
                    32,
                  ),
                  itemCount: groups.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final group = groups[index];
                    return FigmaGlassCard(
                      borderRadius: 20,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          editorialFadeRoute(
                            context,
                            PassionHourScreen(
                              dayTitle: day.title,
                              group: group,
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
                              style: textTheme.titleMedium
                                  ?.copyWith(color: p.cyanAccent),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(group.title, style: textTheme.titleMedium),
                                const SizedBox(height: 2),
                                Text(
                                  '${toArabicIndic(group.items.length)} بنداً',
                                  style: textTheme.labelSmall,
                                ),
                              ],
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

/// Level 2b: Items within a Passion Week hour.
class PassionHourScreen extends StatelessWidget {
  const PassionHourScreen({
    super.key,
    required this.dayTitle,
    required this.group,
  });

  final String dayTitle;
  final PassionHourGroup group;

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
                kicker: dayTitle,
                title: group.title,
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
                  itemCount: group.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = group.items[index];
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
                            PassionItemReaderScreen(
                              kicker: '$dayTitle · ${group.title}',
                              item: item,
                            ),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          SizedBox(
                            width: 28,
                            child: Text(
                              toArabicIndic(index + 1),
                              style: textTheme.labelLarge
                                  ?.copyWith(color: p.cyanAccent),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(item.title, style: textTheme.titleMedium),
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

/// Level 3: Passion Week item reader with Coptic + Arabic rendering.
class PassionItemReaderScreen extends ConsumerWidget {
  const PassionItemReaderScreen({
    super.key,
    required this.kicker,
    required this.item,
  });

  final String kicker;
  final PassionItem item;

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
                title: item.title,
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
                      text: item.body,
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
