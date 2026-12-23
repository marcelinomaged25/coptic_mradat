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

/// القسم — the five rites rendered as the signature Figma sloped-top purple cards.
class SectionsScreen extends ConsumerWidget {
  const SectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);
    final activeSectionId =
        ref.watch(playerSnapshotProvider).valueOrNull?.sectionId;

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const EditorialHeader(
                kicker: 'الطقوس الخمسة',
                title: 'مردات الشماس داخل الهيكل',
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
                  itemCount: catalog.sections.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final section = catalog.sections[index];
                    final totalSec = catalog.sectionDurationSec(section);
                    final isCurrent = activeSectionId == section.id;

                    return _RiteSlopedCard(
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
      ),
    );
  }
}

class _RiteSlopedCard extends StatelessWidget {
  const _RiteSlopedCard({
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
    return FigmaSlopedCard(
      highlighted: isActive,
      onTap: onOpen,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  toArabicIndic(orderNumber),
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFont,
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  section.title,
                  style: const TextStyle(
                    fontFamily: AppTheme.uiFont,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  runSpacing: 2,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      '${toArabicIndic(section.itemIds.length)} بنداً',
                      style: const TextStyle(
                        fontFamily: AppTheme.uiFont,
                        fontSize: 13,
                        color: Color(0xB3EBEBF5),
                      ),
                    ),
                    const Text(
                      '·',
                      style: TextStyle(color: Color(0xB3EBEBF5)),
                    ),
                    Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        formatSectionMinutesLatin(totalSec),
                        style: const TextStyle(
                          fontFamily: AppTheme.uiFont,
                          fontSize: 13,
                          color: Color(0xFF40CBD8),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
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
  }
}
