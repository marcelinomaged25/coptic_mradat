import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/mardat_models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import '../widgets/editorial_header.dart';
import '../widgets/fade_route.dart';
import 'items_screen.dart';
import 'player_screen.dart';

/// Screen 2: القسم — the five rites as a numbered list in Arabic-Indic numerals,
/// with item count, total duration (Latin), and a play button for continuous rite playback.
class SectionsScreen extends ConsumerWidget {
  const SectionsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(catalogProvider);
    final activeSectionId =
        ref.watch(playerSnapshotProvider).valueOrNull?.sectionId;

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EditorialHeader(
            kicker: 'الطقوس الخمسة',
            title: 'مردات الشماس داخل الهيكل',
            trailing: CopticIcon(
              CopticSvgs.censer,
              size: 24,
              color: context.palette.gold,
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 32),
              itemCount: catalog.sections.length,
              separatorBuilder: (context, _) => Divider(
                height: 1,
                thickness: 1,
                color: context.palette.hairline,
              ),
              itemBuilder: (context, index) {
                final section = catalog.sections[index];
                final totalSec = catalog.sectionDurationSec(section);
                final isCurrent = activeSectionId == section.id;

                return _RiteSectionRow(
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
                  onPlayAll: () async {
                    await ref
                        .read(playbackControllerProvider)
                        .playRite(section, startIndex: 0);
                    if (context.mounted) {
                      Navigator.of(context).push(
                        expandPlayerRoute(context, const PlayerScreen()),
                      );
                    }
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _RiteSectionRow extends StatelessWidget {
  const _RiteSectionRow({
    required this.orderNumber,
    required this.section,
    required this.totalSec,
    required this.isActive,
    required this.onOpen,
    required this.onPlayAll,
  });

  final int orderNumber;
  final RiteSection section;
  final int totalSec;
  final bool isActive;
  final VoidCallback onOpen;
  final VoidCallback onPlayAll;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onOpen,
      child: Container(
        color: isActive ? p.activeTint : Colors.transparent,
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.pageMargin,
          vertical: 20,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 34,
              child: Text(
                toArabicIndic(orderNumber),
                style: textTheme.headlineMedium?.copyWith(
                  color: p.gold,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    section.title,
                    style: textTheme.titleLarge?.copyWith(
                      color: isActive ? p.gold : p.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    runSpacing: 2,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        '${toArabicIndic(section.itemIds.length)} بنداً',
                        style: textTheme.bodyMedium,
                      ),
                      Text(
                        '·',
                        style: textTheme.bodyMedium,
                      ),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          formatSectionMinutesLatin(totalSec),
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Semantics(
              button: true,
              label: 'تشغيل القسم ${section.title}',
              child: InkWell(
                onTap: onPlayAll,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: p.gold, width: 1.2),
                    borderRadius: BorderRadius.circular(2),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CopticIcon(CopticSvgs.play, size: 15, color: p.gold),
                      const SizedBox(width: 5),
                      Text(
                        'تشغيل',
                        style: textTheme.labelLarge?.copyWith(
                          color: p.gold,
                          fontSize: 12,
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
    );
  }
}
