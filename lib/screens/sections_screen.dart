import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/mardat_models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import '../widgets/editorial_header.dart';
import '../widgets/fade_route.dart';
import '../widgets/figma_surfaces.dart';
import '../widgets/mini_player.dart';
import 'items_screen.dart';

/// القسم — solid gold curved banner (matching Hymns List in the Coptic Figma design)
/// above clean white elevated rite cards.
class SectionsScreen extends ConsumerWidget {
  const SectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);
    final activeSectionId =
        ref.watch(playerSnapshotProvider).valueOrNull?.sectionId;

    return Scaffold(
      body: FigmaBackdrop(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SafeArea(
              bottom: false,
              child: EditorialHeader(
                kicker: 'الطقوس الخمسة',
                title: 'مردات الشماس داخل الهيكل',
                showBack: true,
                tone: HeaderBannerTone.gold,
              ),
            ),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.pageMargin,
                  18,
                  AppTheme.pageMargin,
                  32,
                ),
                itemCount: catalog.sections.length,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final section = catalog.sections[index];
                  final totalSec = catalog.sectionDurationSec(section);
                  final isCurrent = activeSectionId == section.id;

                  return _RiteCard(
                    orderNumber: index + 1,
                    section: section,
                    totalSec: totalSec,
                    isActive: isCurrent,
                    onOpen: () {
                      Navigator.of(context).push(
                        editorialFadeRoute(
                          context,
                          ItemsScreen(section: section),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            const MiniPlayerBar(),
          ],
        ),
      ),
    );
  }
}

class _RiteCard extends StatelessWidget {
  const _RiteCard({
    required this.orderNumber,
    required this.section,
    required this.totalSec,
    required this.isActive,
    required this.onOpen,
  });

  final int orderNumber;
  final RiteSection section;
  final int totalSec;
  final bool isActive;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return FigmaGlassCard(
      borderRadius: 22,
      highlighted: isActive,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      onTap: onOpen,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isActive ? p.gold : p.creamTint,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Text(
              toArabicIndic(orderNumber),
              style: TextStyle(
                fontFamily: AppTheme.uiFont,
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: isActive ? Colors.white : p.goldDark,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(section.title, style: textTheme.titleMedium),
                const SizedBox(height: 4),
                Wrap(
                  spacing: 6,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${toArabicIndic(section.itemIds.length)} بنداً',
                      style: textTheme.bodyMedium,
                    ),
                    Text('·', style: textTheme.bodyMedium),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        formatSectionMinutesLatin(totalSec),
                        style: textTheme.labelSmall?.copyWith(
                          color: p.goldDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CopticIcon(
            CopticSvgs.chevronLeft,
            size: 18,
            color: p.inkSecondary,
          ),
        ],
      ),
    );
  }
}
