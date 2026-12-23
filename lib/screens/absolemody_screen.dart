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

/// الابصلمودية — Level 1: Two books (سنوي & كيهكي).
class AbsolemodyScreen extends ConsumerWidget {
  const AbsolemodyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final absAsync = ref.watch(absolemodyProvider);

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const EditorialHeader(
                kicker: 'التسبحة السنوية والكيهكية',
                title: 'الابصلمودية',
                showBack: true,
              ),
              Expanded(
                child: absAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => Center(
                    child: Text('تعذّر تحميل الابصلمودية',
                        style: textTheme.bodyMedium),
                  ),
                  data: (books) => ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.pageMargin,
                      12,
                      AppTheme.pageMargin,
                      32,
                    ),
                    itemCount: books.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 18),
                    itemBuilder: (context, index) {
                      final book = books[index];
                      return FigmaSlopedCard(
                        onTap: () {
                          Navigator.of(context).push(
                            editorialFadeRoute(
                              context,
                              AbsolemodyBookScreen(book: book),
                            ),
                          );
                        },
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'الابصلمودية ${book.title}',
                                    style: const TextStyle(
                                      fontFamily: AppTheme.uiFont,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${toArabicIndic(book.days.length)} أقسام وأيام · ${toArabicIndic(book.totalItems)} لحناً',
                                    style: TextStyle(
                                      fontFamily: AppTheme.uiFont,
                                      fontSize: 13,
                                      color: Colors.white.withValues(alpha: 0.9),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 48,
                              height: 48,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withValues(alpha: 0.14),
                              ),
                              child: const CopticIcon(
                                CopticSvgs.chevronLeft,
                                size: 20,
                                color: Colors.white,
                              ),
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

/// Level 2: Days / sections inside an Absolemody book.
class AbsolemodyBookScreen extends StatelessWidget {
  const AbsolemodyBookScreen({super.key, required this.book});

  final AbsolemodyBook book;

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
                kicker: 'الابصلمودية · ${toArabicIndic(book.days.length)} قسماً',
                title: 'الابصلمودية ${book.title}',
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
                  itemCount: book.days.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final day = book.days[index];
                    return FigmaGlassCard(
                      borderRadius: 18,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 15,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          editorialFadeRoute(
                            context,
                            AbsolemodyDayScreen(
                              bookTitle: book.title,
                              day: day,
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
                                Text(day.title, style: textTheme.titleMedium),
                                const SizedBox(height: 2),
                                Text(
                                  '${toArabicIndic(day.items.length)} لحناً وبنداً',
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

/// Level 2b: Hymns inside an Absolemody day.
class AbsolemodyDayScreen extends StatelessWidget {
  const AbsolemodyDayScreen({
    super.key,
    required this.bookTitle,
    required this.day,
  });

  final String bookTitle;
  final AbsolemodyDay day;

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
                kicker: 'الابصلمودية $bookTitle',
                title: day.title,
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
                  itemCount: day.items.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = day.items[index];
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
                            AbsolemodyHymnReaderScreen(
                              kicker: '${day.title} · $bookTitle',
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

/// Level 3: Hymn reader showing Arabic `body`, Coptic `coptic` (AvvaShenouda),
/// and `note` (hazzat / performance note) as a ruled aside.
class AbsolemodyHymnReaderScreen extends ConsumerWidget {
  const AbsolemodyHymnReaderScreen({
    super.key,
    required this.kicker,
    required this.item,
  });

  final String kicker;
  final AbsolemodyItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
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
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (item.note.isNotEmpty) ...[
                        // Hazzat / performance note as a ruled aside (not inline)
                        Container(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                          decoration: BoxDecoration(
                            color: p.searchFill,
                            borderRadius: BorderRadius.circular(14),
                            border: Border(
                              right: BorderSide(
                                color: p.cyanAccent,
                                width: 3,
                              ),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'ملاحظة الأداء والهزات',
                                style: textTheme.labelSmall?.copyWith(
                                  color: p.cyanAccent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 6),
                              MixedCopticArabicText(
                                text: item.note,
                                textSizeStep: 0,
                                secondary: true,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (item.body.isNotEmpty) ...[
                        FigmaGlassCard(
                          borderRadius: 24,
                          padding: const EdgeInsets.all(20),
                          child: MixedCopticArabicText(
                            text: item.body,
                            textSizeStep: settings.textSizeStep,
                          ),
                        ),
                        const SizedBox(height: 14),
                      ],
                      if (item.coptic.isNotEmpty)
                        FigmaGlassCard(
                          borderRadius: 24,
                          padding: const EdgeInsets.all(20),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'النص القبطي',
                                style: textTheme.labelSmall?.copyWith(
                                  color: p.cyanAccent,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 10),
                              MixedCopticArabicText(
                                text: item.coptic,
                                textSizeStep: settings.textSizeStep,
                                forceCopticFont: true,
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
