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

/// Home screen styled after the Dark Mode NFT app Figma template:
/// - Atmospheric purple-indigo backdrop with glowing gold Coptic accents
/// - Top bar: circular app emblem + title on right, violet المفضلة pill on left
/// - Translucent glass search bar
/// - "النهاردة" glass daily card (آية اليوم & قول الآباء only)
/// - 2-column rounded image cards with generated Coptic Orthodox artwork,
///   frosted count badge, and dark scrim overlay caption
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();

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

    final cards = <_HomeCardData>[
      _HomeCardData(
        title: 'مردّات الشماس',
        kicker: 'القداس الإلهي',
        subtitle: '${toArabicIndic(catalog.sections.length)} طقوس مسموعة',
        badge: toArabicIndic(catalog.totalRiteItemRefs),
        imageAsset: 'assets/images/card_mardat.jpg',
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const SectionsScreen()),
        ),
      ),
      _HomeCardData(
        title: 'دليل الشماس',
        kicker: 'مخططات تفاعلية',
        subtitle: '١٢ مخططاً طقسياً',
        badge: '١٢',
        imageAsset: 'assets/images/card_guide.jpg',
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const GuideScreen()),
        ),
      ),
      _HomeCardData(
        title: 'خدمات طقسية',
        kicker: 'مقسّمة بالمتحدث',
        subtitle: 'إكليل، معمودية، قنديل',
        badge: '٦',
        imageAsset: 'assets/images/card_services.jpg',
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const ServicesScreen()),
        ),
      ),
      _HomeCardData(
        title: 'موسوعة الكنيسة',
        kicker: 'تاريخ وطقس',
        subtitle: 'البطاركة والنتيجة',
        badge: '٧',
        imageAsset: 'assets/images/card_encyclopedia.jpg',
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const EncyclopediaScreen()),
        ),
      ),
      _HomeCardData(
        title: 'قاموس قبطي',
        kicker: 'معجم فوري',
        subtitle: 'قبطي–عربي شامل',
        badge: '٦٤٨٤',
        imageAsset: 'assets/images/card_dictionary.jpg',
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const DictionaryScreen()),
        ),
      ),
      _HomeCardData(
        title: 'المفضلة',
        kicker: 'مختاراتك',
        subtitle: favCount == 0
            ? 'احفظ مردّاتك المفضلة'
            : '${toArabicIndic(favCount)} مردّ محفوظ',
        badge: toArabicIndic(favCount),
        imageAsset: 'assets/images/card_favorites.jpg',
        onTap: () => Navigator.of(context).push(
          editorialFadeRoute(context, const ItemsScreen(favouritesOnly: true)),
        ),
      ),
    ];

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
          // Top Header Bar
          Row(
            children: [
              Container(
                width: 46,
                height: 46,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [p.gold, p.primaryDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/app_icon.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              const SizedBox(width: 12),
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
                borderRadius: BorderRadius.circular(22),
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
                    gradient: LinearGradient(
                      colors: [p.primaryDark, p.skyBlue],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const CopticIcon(
                        CopticSvgs.bookmarkFilled,
                        size: 14,
                        color: Colors.white,
                      ),
                      const SizedBox(width: 5),
                      const Text(
                        'المفضلة',
                        style: TextStyle(
                          fontFamily: AppTheme.uiFont,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Glass Pill Search Bar
          Container(
            height: 46,
            decoration: BoxDecoration(
              color: p.searchFill,
              borderRadius: BorderRadius.circular(23),
              border: Border.all(color: p.glassBorder, width: 1),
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
                  horizontal: 14,
                  vertical: 11,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // "النهاردة" Daily Glass Card (آية اليوم & قول الآباء only)
          const TodayDailyCard(),
          const SizedBox(height: 20),

          // Section Label
          Row(
            children: [
              Text(
                'أقسام الخدمة',
                style: TextStyle(
                  fontFamily: AppTheme.uiFont,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: p.ink,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  height: 1,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        p.gold.withValues(alpha: 0.7),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 2-Column NFT-Style Image Cards Grid
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cards.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 13,
              mainAxisSpacing: 13,
              childAspectRatio: 0.84,
            ),
            itemBuilder: (context, index) {
              return _NftImageCard(card: cards[index], palette: p);
            },
          ),
        ],
      ),
    );
  }
}

class _NftImageCard extends StatelessWidget {
  const _NftImageCard({required this.card, required this.palette});

  final _HomeCardData card;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(24);
    final p = palette;

    return Container(
      decoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(
          color: p.isDark
              ? const Color(0x45FFFFFF)
              : p.border,
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: p.isDark
                ? const Color(0x44080214)
                : const Color(0x1F3A1C6B),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(23),
        child: Material(
          color: p.cardSurface,
          child: InkWell(
            onTap: card.onTap,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // Full-bleed generated Coptic Orthodox artwork
                Image.asset(
                  card.imageAsset,
                  fit: BoxFit.cover,
                  gaplessPlayback: true,
                ),

                // Top-to-bottom dark plum scrim for crisp text legibility
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0x55120820),
                        Color(0x10120820),
                        Color(0xB8180B2B),
                        Color(0xEA120820),
                      ],
                      stops: [0.0, 0.35, 0.72, 1.0],
                    ),
                  ),
                ),

                // Card overlay content
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top row: kicker + frosted count pill
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              card.kicker,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: AppTheme.uiFont,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFFEAE1FA),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0x9923123D),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: p.gold.withValues(alpha: 0.75),
                                width: 1,
                              ),
                            ),
                            child: Text(
                              card.badge,
                              style: TextStyle(
                                fontFamily: AppTheme.uiFont,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: p.isDark
                                    ? p.gold
                                    : const Color(0xFFF5D882),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const Spacer(),

                      // Bottom frosted title & subtitle strip
                      Text(
                        card.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppTheme.chantFont,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        card.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppTheme.uiFont,
                          fontSize: 11.5,
                          color: Color(0xFFD5C8EB),
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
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
    required this.imageAsset,
    required this.onTap,
  });

  final String title;
  final String kicker;
  final String subtitle;
  final String badge;
  final String imageAsset;
  final VoidCallback onTap;
}
