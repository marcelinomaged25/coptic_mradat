import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import '../widgets/fade_route.dart';
import 'daily_screens.dart';
import 'dictionary_screen.dart';
import 'encyclopedia_screen.dart';
import 'guide_screen.dart';
import 'items_screen.dart';
import 'sections_screen.dart';
import 'services_screen.dart';

/// الرئيسية — modeled directly on the Figma eCommerce minimalist template (`409:1703`):
/// - Clean white header with title + app launcher icon
/// - Outlined search bar + #292526 dark square favourites button
/// - Horizontal monochrome category pills
/// - "النهاردة" daily card (آية اليوم + قول الآباء)
/// - 2-column clean card grid for the 5 active categories + المفضلة
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedChip = 0;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final catalog = ref.watch(catalogProvider);
    final favourites = ref.watch(favouritesProvider);

    final allCards = [
      (
        id: 'mardat',
        chipIndex: 1,
        title: 'مردات الشماس داخل الهيكل',
        meta:
            '${toArabicIndic(catalog.sections.length)} طقوس · ${toArabicIndic(catalog.totalRiteItemRefs)} مرداً',
        badge: toArabicIndic(catalog.totalRiteItemRefs),
        svg: CopticSvgs.censer,
        dark: true,
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const SectionsScreen()),
        ),
      ),
      (
        id: 'guide',
        chipIndex: 2,
        title: 'دليل الشماس',
        meta: '${toArabicIndic(catalog.topics.length)} مخططات طقسية',
        badge: toArabicIndic(catalog.topics.length),
        svg: CopticSvgs.scroll,
        dark: false,
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const GuideScreen()),
        ),
      ),
      (
        id: 'services',
        chipIndex: 3,
        title: 'خدمات طقسية',
        meta: '٩ خدمات · ١١٧ بنداً',
        badge: '٩',
        svg: CopticSvgs.copticCross,
        dark: false,
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const ServicesScreen()),
        ),
      ),
      (
        id: 'dictionary',
        chipIndex: 4,
        title: 'القاموس',
        meta: '٦٤٨٤ مصطلحاً وشرحاً',
        badge: 'أ–ي',
        svg: CopticSvgs.search,
        dark: false,
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const DictionaryScreen()),
        ),
      ),
      (
        id: 'encyclopedia',
        chipIndex: 5,
        title: 'الموسوعة الكنسية',
        meta: 'البطاركة · الحروف · النتيجة',
        badge: '٧',
        svg: CopticSvgs.scroll,
        dark: false,
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const EncyclopediaScreen()),
        ),
      ),
      (
        id: 'favourites',
        chipIndex: 0,
        title: 'المفضلة',
        meta: favourites.isEmpty
            ? 'المردات المحفوظة'
            : '${toArabicIndic(favourites.length)} مردات محفوظة',
        badge: toArabicIndic(favourites.length),
        svg: favourites.isNotEmpty
            ? CopticSvgs.bookmarkFilled
            : CopticSvgs.bookmarkOutline,
        dark: false,
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(
            context,
            const ItemsScreen(favouritesOnly: true),
          ),
        ),
      ),
    ];

    final visibleCards = _selectedChip == 0
        ? allCards
        : allCards.where((c) => c.chipIndex == _selectedChip).toList();

    const chips = [
      'الكل',
      'المردات',
      'الدليل',
      'الخدمات',
      'القاموس',
      'الموسوعة',
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.pageMargin,
          16,
          AppTheme.pageMargin,
          28,
        ),
        children: [
          // Top Header Row (matching ecom_home.png: greeting + bold name + app icon avatar)
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'كتاب الشماس القبطي الأرثوذكسي',
                      style: textTheme.labelSmall,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'مردات وألحان الشماس',
                      style: textTheme.displaySmall?.copyWith(fontSize: 22),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  'assets/images/app_icon.png',
                  width: 44,
                  height: 44,
                  fit: BoxFit.cover,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),

          // Search Bar + Dark #292526 Square Action Button (exact ecom_home.png row)
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => Navigator.of(context).push(
                    editorialFadeRoute(context, const ItemsScreen()),
                  ),
                  child: Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    decoration: BoxDecoration(
                      color: p.searchFill,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: p.border, width: 1),
                    ),
                    child: Row(
                      children: [
                        CopticIcon(
                          CopticSvgs.search,
                          size: 19,
                          color: p.inkMuted,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'ابحث في المردات...',
                            style: textTheme.bodyMedium
                                ?.copyWith(color: p.inkMuted),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Semantics(
                button: true,
                label: 'المفضلة',
                child: InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => Navigator.of(context).push(
                    editorialFadeRoute(
                      context,
                      const ItemsScreen(favouritesOnly: true),
                    ),
                  ),
                  child: Container(
                    width: 48,
                    height: 48,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: const Color(0xFF292526),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const CopticIcon(
                      CopticSvgs.bookmarkOutline,
                      size: 20,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Horizontal Monochrome Category Pills (exact ecom_home.png strip)
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: chips.length,
              separatorBuilder: (_, _) => const SizedBox(width: 10),
              itemBuilder: (context, idx) {
                final active = _selectedChip == idx;
                return InkWell(
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => setState(() => _selectedChip = idx),
                  child: AnimatedContainer(
                    duration: AppTheme.fadeDuration,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? const Color(0xFF292526) : p.cardSurface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: active ? const Color(0xFF292526) : p.border,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      chips[idx],
                      style: TextStyle(
                        fontFamily: AppTheme.uiFont,
                        fontSize: 13,
                        fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                        color: active ? Colors.white : p.ink,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),

          // Daily "النهاردة" Card (آية اليوم + قول الآباء only)
          const TodayDailyCard(),
          const SizedBox(height: 20),

          // 2-Column Minimalist Card Grid (matching ecom_home.png product grid)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: visibleCards.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 0.92,
            ),
            itemBuilder: (context, index) {
              final card = visibleCards[index];
              final isDarkCard = card.dark && !p.isDark;
              final bg = isDarkCard ? const Color(0xFF292526) : p.cardSurface;
              final titleColor = isDarkCard ? Colors.white : p.ink;
              final subColor =
                  isDarkCard ? const Color(0xFFA3A1A2) : p.inkSecondary;

              return Container(
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isDarkCard ? const Color(0xFF292526) : p.border,
                    width: 1,
                  ),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(16),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: card.onTap,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: isDarkCard
                                      ? Colors.white.withValues(alpha: 0.14)
                                      : p.creamTint,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: CopticIcon(
                                  card.svg,
                                  size: 20,
                                  color: isDarkCard ? Colors.white : p.ink,
                                ),
                              ),
                              Text(
                                card.badge,
                                style: TextStyle(
                                  fontFamily: AppTheme.uiFont,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: isDarkCard
                                      ? const Color(0xFFD9B65B)
                                      : p.goldDark,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            card.title,
                            style: textTheme.titleMedium?.copyWith(
                              color: titleColor,
                              fontWeight: FontWeight.w700,
                              height: 1.35,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            card.meta,
                            style: textTheme.labelSmall?.copyWith(
                              color: subColor,
                              fontSize: 11,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
