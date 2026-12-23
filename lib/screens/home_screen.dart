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

/// Home screen adapted from the ToyCad reference layout into a Coptic Orthodox aesthetic:
/// - Top bar: app icon + title on right, gold-accented المفضلة pill on left
/// - Capsule segmented switcher bar (الكل / القداس والخدمة / المعرفة واللغة)
/// - Crisp hairline search field
/// - "النهاردة" card (آية اليوم & قول الآباء only)
/// - 2-column bold rounded cards (contrasting dark obsidian featured cards + parchment cards)
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  int _selectedChip = 0;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openSearch() {
    final q = _searchController.text.trim();
    Navigator.of(context).push(
      editorialFadeRoute(context, ItemsScreen(initialQuery: q)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final catalog = ref.watch(catalogProvider);
    final favCount = ref.watch(favouritesProvider).length;

    final allCards = <_HomeCardData>[
      _HomeCardData(
        title: 'مردّات الشماس',
        kicker: 'القداس الإلهي',
        subtitle: '${toArabicIndic(catalog.sections.length)} طقوس مسموعة ومقروءة',
        badge: toArabicIndic(catalog.totalRiteItemRefs),
        svg: CopticSvgs.copticCross,
        group: 1,
        featuredDark: true,
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const SectionsScreen()),
        ),
      ),
      _HomeCardData(
        title: 'دليل الشماس',
        kicker: 'مخططات تفاعلية',
        subtitle: '١٢ مخططاً طقسياً قابلاً للبحث والتكبير',
        badge: '١٢',
        svg: CopticSvgs.scroll,
        group: 1,
        featuredDark: true,
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const GuideScreen()),
        ),
      ),
      _HomeCardData(
        title: 'خدمات طقسية',
        kicker: 'مقسّمة بالمتحدث',
        subtitle: 'الإكليل، المعمودية، التجنيز والقنديل',
        badge: '٦',
        svg: CopticSvgs.censer,
        group: 1,
        featuredDark: false,
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const ServicesScreen()),
        ),
      ),
      _HomeCardData(
        title: 'موسوعة الكنيسة',
        kicker: 'تاريخ وطقس',
        subtitle: 'البطاركة، الحروف القبطية والنتيجة',
        badge: '٧',
        svg: CopticSvgs.scroll,
        group: 2,
        featuredDark: false,
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const EncyclopediaScreen()),
        ),
      ),
      _HomeCardData(
        title: 'قاموس قبطي',
        kicker: 'معجم فوري',
        subtitle: 'قبطي–عربي مع البحث الفوري',
        badge: '٦٤٨٤',
        svg: CopticSvgs.search,
        group: 2,
        featuredDark: false,
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const DictionaryScreen()),
        ),
      ),
      _HomeCardData(
        title: 'المفضلة',
        kicker: 'مختاراتك',
        subtitle: favCount == 0
            ? 'احفظ مردّاتك للوصول السريع'
            : '${toArabicIndic(favCount)} مردّ محفوظ',
        badge: toArabicIndic(favCount),
        svg: CopticSvgs.bookmarkFilled,
        group: 2,
        featuredDark: false,
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const ItemsScreen(favouritesOnly: true)),
        ),
      ),
    ];

    final visibleCards = _selectedChip == 0
        ? allCards
        : allCards.where((c) => c.group == _selectedChip).toList();

    const chips = ['الكل', 'القداس والخدمة', 'المعرفة واللغة'];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.pageMargin,
          14,
          AppTheme.pageMargin,
          28,
        ),
        children: [
          // ToyCad-style Top Bar: App Emblem + Title on right, Gold Pill CTA on left
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: p.gold, width: 1.5),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/app_icon.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'بسلام وبركة',
                      style: textTheme.labelSmall?.copyWith(
                        color: p.gold,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      'مردات وألحان الشماس',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppTheme.chantFont,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: p.ink,
                        height: 1.25,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => Navigator.of(context).push(
                  editorialFadeRoute(
                    context,
                    const ItemsScreen(favouritesOnly: true),
                  ),
                ),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: p.gold,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CopticIcon(
                        CopticSvgs.bookmarkFilled,
                        size: 14,
                        color: p.isDark
                            ? const Color(0xFF14161B)
                            : Colors.white,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'المفضلة',
                        style: TextStyle(
                          fontFamily: AppTheme.uiFont,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: p.isDark
                              ? const Color(0xFF14161B)
                              : Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // ToyCad-style Capsule Segmented Switcher Bar
          Container(
            height: 44,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: p.cardSurface,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: p.border, width: 1),
            ),
            child: Row(
              children: [
                for (int idx = 0; idx < chips.length; idx++)
                  Expanded(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setState(() => _selectedChip = idx),
                      child: AnimatedContainer(
                        duration: AppTheme.fadeDuration,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _selectedChip == idx
                              ? p.activeAccent
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          chips[idx],
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTheme.uiFont,
                            fontSize: 12.5,
                            fontWeight: _selectedChip == idx
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: _selectedChip == idx
                                ? p.onActiveAccent
                                : p.inkSecondary,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Clean Hairline Search Bar
          Container(
            height: 46,
            decoration: BoxDecoration(
              color: p.searchFill,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: p.border, width: 1),
            ),
            child: TextField(
              controller: _searchController,
              onSubmitted: (_) => _openSearch(),
              textInputAction: TextInputAction.search,
              style: textTheme.bodyLarge?.copyWith(fontSize: 14.5),
              decoration: InputDecoration(
                hintText: 'ابحث في المردّات والألحان...',
                hintStyle: textTheme.bodyMedium?.copyWith(
                  color: p.inkMuted,
                  fontSize: 13.5,
                ),
                prefixIcon: Padding(
                  padding: const EdgeInsets.all(13),
                  child: CopticIcon(
                    CopticSvgs.search,
                    size: 18,
                    color: p.inkMuted,
                  ),
                ),
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 11,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // "النهاردة" Daily Card (آية اليوم & قول الآباء only)
          const TodayDailyCard(),
          const SizedBox(height: 18),

          // Section Label
          Row(
            children: [
              Text(
                'أقسام الخدمة',
                style: TextStyle(
                  fontFamily: AppTheme.uiFont,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: p.gold,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: Container(height: 1, color: p.border)),
            ],
          ),
          const SizedBox(height: 12),

          // ToyCad-inspired 2-Column Rounded Cards Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: visibleCards.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.90,
            ),
            itemBuilder: (context, index) {
              final card = visibleCards[index];
              final isObsidian = card.featuredDark && !p.isDark;
              final bg = isObsidian ? const Color(0xFF14161B) : p.cardSurface;
              final borderCol = isObsidian
                  ? const Color(0xFF14161B)
                  : (card.featuredDark ? p.gold : p.border);
              final titleCol =
                  isObsidian ? const Color(0xFFF2EEE4) : p.ink;
              final kickerCol =
                  isObsidian ? const Color(0xFFD9B24A) : p.gold;
              final subCol =
                  isObsidian ? const Color(0xFFA6AEBC) : p.inkSecondary;

              return Container(
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: borderCol, width: 1),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(22),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(22),
                    onTap: card.onTap,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  card.kicker,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontFamily: AppTheme.uiFont,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: kickerCol,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 7,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: kickerCol.withValues(alpha: 0.6),
                                    width: 1,
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  card.badge,
                                  style: TextStyle(
                                    fontFamily: AppTheme.uiFont,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: kickerCol,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            card.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTheme.chantFont,
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: titleCol,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            card.subtitle,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: AppTheme.uiFont,
                              fontSize: 11.5,
                              color: subCol,
                              height: 1.35,
                            ),
                          ),
                          const Spacer(),
                          // Centered Coptic emblem medallion (echoing ToyCad card center focus)
                          Align(
                            alignment: AlignmentDirectional.bottomEnd,
                            child: Container(
                              width: 40,
                              height: 40,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isObsidian
                                    ? const Color(0xFF222631)
                                    : p.creamTint,
                                borderRadius: BorderRadius.circular(13),
                                border: Border.all(
                                  color: kickerCol.withValues(alpha: 0.4),
                                  width: 1,
                                ),
                              ),
                              child: CopticIcon(
                                card.svg,
                                size: 20,
                                color: kickerCol,
                              ),
                            ),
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

class _HomeCardData {
  const _HomeCardData({
    required this.title,
    required this.kicker,
    required this.subtitle,
    required this.badge,
    required this.svg,
    required this.group,
    required this.featuredDark,
    required this.onTap,
  });

  final String title;
  final String kicker;
  final String subtitle;
  final String badge;
  final String svg;
  final int group;
  final bool featuredDark;
  final VoidCallback onTap;
}
