import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/mardat_models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import '../widgets/editorial_header.dart';
import '../widgets/fade_route.dart';
import '../widgets/lang_chip.dart';
import '../widgets/mini_player.dart';
import 'player_screen.dart';

/// Screen 3: البنود — rite items in liturgical order with Arabic-Indic numbers,
/// language chip (عربي / قبطي), Latin duration, inline play triangle, and a
/// header search field that filters across every item in the app.
class ItemsScreen extends ConsumerStatefulWidget {
  const ItemsScreen({
    super.key,
    this.section,
    this.favouritesOnly = false,
  });

  final RiteSection? section;
  final bool favouritesOnly;

  @override
  ConsumerState<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends ConsumerState<ItemsScreen> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final catalog = ref.watch(catalogProvider);
    final favourites = ref.watch(favouritesProvider);
    final snapshot = ref.watch(playerSnapshotProvider).valueOrNull;

    final trimmed = _query.trim();
    final isSearching = trimmed.isNotEmpty;

    final List<ChantItem> displayedItems;
    if (isSearching) {
      // Search filters across EVERY item in the app
      final q = trimmed.toLowerCase();
      displayedItems = catalog.items.where((it) {
        return it.title.toLowerCase().contains(q) ||
            it.bodyAr.toLowerCase().contains(q) ||
            it.bodyCoptic.toLowerCase().contains(q) ||
            it.lang.labelAr.contains(q);
      }).toList(growable: false);
    } else if (widget.favouritesOnly) {
      displayedItems = catalog.items
          .where((it) => favourites.contains(it.id))
          .toList(growable: false);
    } else if (widget.section != null) {
      displayedItems = catalog.itemsForSection(widget.section!);
    } else {
      displayedItems = catalog.items;
    }

    final headerTitle = widget.favouritesOnly
        ? 'المفضلة'
        : (widget.section?.title ?? 'كل المردات');

    final headerKicker = isSearching
        ? 'نتائج البحث في كل المردات (${toArabicIndic(displayedItems.length)})'
        : widget.favouritesOnly
            ? '${toArabicIndic(displayedItems.length)} بنداً محفوظاً'
            : widget.section != null
                ? '${toArabicIndic(displayedItems.length)} بنداً · ${formatSectionMinutesLatin(catalog.sectionDurationSec(widget.section!))}'
                : null;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EditorialHeader(
              title: headerTitle,
              kicker: headerKicker,
              showBack: true,
              trailing: (!isSearching && widget.section != null)
                  ? Semantics(
                      button: true,
                      label: 'تشغيل القسم كاملاً',
                      child: InkWell(
                        onTap: () async {
                          await ref
                              .read(playbackControllerProvider)
                              .playRite(widget.section!, startIndex: 0);
                          if (context.mounted) {
                            Navigator.of(context).push(
                              expandPlayerRoute(context, const PlayerScreen()),
                            );
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            border: Border.all(color: p.gold, width: 1.2),
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CopticIcon(CopticSvgs.play,
                                  size: 14, color: p.gold),
                              const SizedBox(width: 5),
                              Text(
                                'تشغيل القسم',
                                style: textTheme.labelLarge?.copyWith(
                                  color: p.gold,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : null,
              bottom: Container(
                height: 44,
                decoration: BoxDecoration(
                  color: p.surfaceAlt,
                  border: Border.all(color: p.hairline, width: 1),
                  borderRadius: BorderRadius.circular(2),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  children: [
                    CopticIcon(
                      CopticSvgs.search,
                      size: 18,
                      color: p.inkSecondary,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (v) => setState(() => _query = v),
                        style: textTheme.bodyLarge?.copyWith(fontSize: 15),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          hintText: 'ابحث في جميع مردات التطبيق...',
                          hintStyle: textTheme.bodyMedium,
                        ),
                      ),
                    ),
                    if (isSearching)
                      InkWell(
                        onTap: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                        child: Padding(
                          padding: const EdgeInsets.all(4),
                          child: CopticIcon(
                            CopticSvgs.close,
                            size: 16,
                            color: p.inkSecondary,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: displayedItems.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(32),
                        child: Text(
                          isSearching
                              ? 'لا توجد مردات مطابقة لـ «$trimmed»'
                              : 'لا توجد مردات في المفضلة بعد',
                          style: textTheme.bodyMedium,
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: displayedItems.length,
                      separatorBuilder: (_, _) => Divider(
                        height: 1,
                        thickness: 1,
                        color: p.hairline,
                      ),
                      itemBuilder: (context, index) {
                        final item = displayedItems[index];
                        final isCurrent = snapshot?.currentItem?.id == item.id;
                        final isPlayingThis =
                            isCurrent && (snapshot?.isPlaying ?? false);
                        final hasAudio = catalog.hasAudioAsset(item);

                        return _ChantItemRow(
                          orderNumber: index + 1,
                          item: item,
                          isCurrent: isCurrent,
                          isPlaying: isPlayingThis,
                          hasAudio: hasAudio,
                          onTapRow: () async {
                            if (!isSearching && widget.section != null) {
                              await ref
                                  .read(playbackControllerProvider)
                                  .playRite(widget.section!, startIndex: index);
                            } else {
                              await ref
                                  .read(playbackControllerProvider)
                                  .playSingleOrInSection(item);
                            }
                            if (context.mounted) {
                              Navigator.of(context).push(
                                expandPlayerRoute(
                                    context, const PlayerScreen()),
                              );
                            }
                          },
                          onTapPlayInline: () async {
                            final handler = ref.read(audioHandlerProvider);
                            if (isCurrent) {
                              if (isPlayingThis) {
                                await handler.pause();
                              } else {
                                await handler.play();
                              }
                            } else if (!isSearching && widget.section != null) {
                              await ref
                                  .read(playbackControllerProvider)
                                  .playRite(widget.section!, startIndex: index);
                            } else {
                              await ref
                                  .read(playbackControllerProvider)
                                  .playSingleOrInSection(item);
                            }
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

class _ChantItemRow extends StatelessWidget {
  const _ChantItemRow({
    required this.orderNumber,
    required this.item,
    required this.isCurrent,
    required this.isPlaying,
    required this.hasAudio,
    required this.onTapRow,
    required this.onTapPlayInline,
  });

  final int orderNumber;
  final ChantItem item;
  final bool isCurrent;
  final bool isPlaying;
  final bool hasAudio;
  final VoidCallback onTapRow;
  final VoidCallback onTapPlayInline;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTapRow,
      child: Container(
        color: isCurrent ? p.activeTint : Colors.transparent,
        padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.pageMargin,
          vertical: 14,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 30,
              child: Text(
                toArabicIndic(orderNumber),
                style: textTheme.labelLarge?.copyWith(
                  color: isCurrent ? p.gold : p.inkSecondary,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: textTheme.titleMedium?.copyWith(
                      color: isCurrent ? p.gold : p.ink,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      LangChip(lang: item.lang),
                      const SizedBox(width: 10),
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Text(
                          formatSecondsLatin(item.durationSec),
                          style: textTheme.labelSmall,
                        ),
                      ),
                      if (!hasAudio) ...[
                        const SizedBox(width: 10),
                        Text(
                          'التسجيل غير متوفر',
                          style: textTheme.labelSmall?.copyWith(
                            color: p.oxblood,
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Semantics(
              button: true,
              label: isPlaying ? 'إيقاف مؤقت' : 'تشغيل ${item.title}',
              child: InkWell(
                onTap: onTapPlayInline,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: CopticIcon(
                    isPlaying ? CopticSvgs.pause : CopticSvgs.play,
                    size: 18,
                    color: isCurrent ? p.gold : p.inkSecondary,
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
