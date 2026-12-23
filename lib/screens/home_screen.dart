import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import '../widgets/fade_route.dart';
import 'items_screen.dart';
import 'player_screen.dart';

/// Screen 1: البداية — two full-bleed typographic category panels stacked vertically,
/// followed by compact hairline rows for "متابعة من حيث توقفت" and "المفضلة".
class HomeScreen extends ConsumerWidget {
  const HomeScreen({
    super.key,
    required this.onOpenRites,
    required this.onOpenGuide,
  });

  final VoidCallback onOpenRites;
  final VoidCallback onOpenGuide;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final catalog = ref.watch(catalogProvider);
    final favourites = ref.watch(favouritesProvider);
    final progress = ref.watch(progressProvider);

    final lastItem = progress.lastItemId != null
        ? catalog.itemsById[progress.lastItemId!]
        : null;
    final lastPosSec =
        lastItem != null ? progress.positionFor(lastItem.id) : 0;

    return SafeArea(
      bottom: false,
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pageMargin,
                20,
                AppTheme.pageMargin,
                16,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  CopticIcon(
                    CopticSvgs.copticCross,
                    size: 26,
                    color: p.gold,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'مردات وألحان الشماس',
                          style: textTheme.headlineMedium,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'كتاب الشماس القبطي الأرثوذكسي · بدون إنترنت',
                          style: textTheme.labelSmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Container(height: 1, color: p.hairline),
          ),

          // Category Panel 1: مردات الشماس داخل الهيكل
          SliverToBoxAdapter(
            child: _CategoryPanel(
              kicker: 'القسم الأول',
              title: 'مردات الشماس\nداخل الهيكل',
              meta:
                  '${toArabicIndic(catalog.sections.length)} طقوس · ${toArabicIndic(catalog.totalRiteItemRefs)} مرداً',
              svgIcon: CopticSvgs.censer,
              onTap: onOpenRites,
            ),
          ),

          // Category Panel 2: دليل الشماس
          SliverToBoxAdapter(
            child: _CategoryPanel(
              kicker: 'القسم الثاني',
              title: 'دليل الشماس',
              meta: '${toArabicIndic(catalog.topics.length)} مخططات طقسية وإيضاحات',
              svgIcon: CopticSvgs.scroll,
              onTap: onOpenGuide,
            ),
          ),

          // Compact Row 1: متابعة من حيث توقفت
          SliverToBoxAdapter(
            child: _CompactActionRow(
              svgIcon: CopticSvgs.play,
              iconColor: lastItem != null ? p.gold : p.inkSecondary,
              title: 'متابعة من حيث توقفت',
              subtitle: lastItem != null
                  ? lastItem.title
                  : 'لم يبدأ الاستماع بعد',
              trailingText:
                  lastItem != null ? formatSecondsLatin(lastPosSec) : null,
              enabled: lastItem != null,
              onTap: lastItem == null
                  ? null
                  : () async {
                      final resumed = await ref
                          .read(playbackControllerProvider)
                          .resumeLastPlayed();
                      if (resumed && context.mounted) {
                        Navigator.of(context).push(
                          expandPlayerRoute(context, const PlayerScreen()),
                        );
                      }
                    },
            ),
          ),

          // Compact Row 2: المفضلة
          SliverToBoxAdapter(
            child: _CompactActionRow(
              svgIcon: favourites.isNotEmpty
                  ? CopticSvgs.bookmarkFilled
                  : CopticSvgs.bookmarkOutline,
              iconColor: favourites.isNotEmpty ? p.gold : p.inkSecondary,
              title: 'المفضلة',
              subtitle: favourites.isEmpty
                  ? 'احفظ المردات التي تراجعها باستمرار'
                  : '${toArabicIndic(favourites.length)} مردات محفوظة',
              trailingText: null,
              enabled: true,
              onTap: () {
                Navigator.of(context).push(
                  editorialFadeRoute(
                    context,
                    const ItemsScreen(favouritesOnly: true),
                  ),
                );
              },
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

class _CategoryPanel extends StatelessWidget {
  const _CategoryPanel({
    required this.kicker,
    required this.title,
    required this.meta,
    required this.svgIcon,
    required this.onTap,
  });

  final String kicker;
  final String title;
  final String meta;
  final String svgIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppTheme.pageMargin,
              28,
              AppTheme.pageMargin,
              24,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      kicker,
                      style: textTheme.labelSmall?.copyWith(
                        color: p.gold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    CopticIcon(
                      svgIcon,
                      size: 28,
                      color: p.ink.withValues(alpha: 0.78),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  style: textTheme.displaySmall?.copyWith(height: 1.25),
                ),
                const SizedBox(height: 16),
                // Thin gold rule under the category title
                Container(
                  width: 56,
                  height: 1.5,
                  color: p.gold,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        meta,
                        style: textTheme.bodyMedium,
                      ),
                    ),
                    CopticIcon(
                      CopticSvgs.chevronLeft,
                      size: 18,
                      color: p.inkSecondary,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(height: 1, color: p.hairline),
        ],
      ),
    );
  }
}

class _CompactActionRow extends StatelessWidget {
  const _CompactActionRow({
    required this.svgIcon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.trailingText,
    required this.enabled,
    required this.onTap,
  });

  final String svgIcon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final String? trailingText;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: enabled ? onTap : null,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.pageMargin,
              vertical: 16,
            ),
            child: Row(
              children: [
                CopticIcon(svgIcon, size: 20, color: iconColor),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: textTheme.titleMedium?.copyWith(
                          color: enabled ? p.ink : p.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: textTheme.bodyMedium,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                if (trailingText != null) ...[
                  const SizedBox(width: 12),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      trailingText!,
                      style: textTheme.labelSmall?.copyWith(
                        color: p.gold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 8),
                CopticIcon(
                  CopticSvgs.chevronLeft,
                  size: 16,
                  color: p.inkSecondary,
                ),
              ],
            ),
          ),
          Container(height: 1, color: p.hairline),
        ],
      ),
    );
  }
}
