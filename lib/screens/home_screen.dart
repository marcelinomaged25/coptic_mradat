import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import '../widgets/fade_route.dart';
import '../widgets/figma_surfaces.dart';
import 'absolemody_screen.dart';
import 'daily_screens.dart';
import 'dictionary_screen.dart';
import 'encyclopedia_screen.dart';
import 'guide_screen.dart';
import 'items_screen.dart';
import 'passion_week_screen.dart';
import 'sections_screen.dart';
import 'services_screen.dart';
import 'synaxarium_screen.dart';

/// الرئيسية — matching the Figma Community "Coptic Learning App" Home screen:
/// Curved-bottom sky-blue-to-gold gradient header with Coptic cross emblem +
/// inset white "النهاردة" daily card, followed by clean white module cards
/// with colored rounded-square icon tiles on warm parchment (#F5F1E8).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final catalog = ref.watch(catalogProvider);
    final favourites = ref.watch(favouritesProvider);

    return ListView(
      padding: const EdgeInsets.only(bottom: 110),
      children: [
        // Curved-bottom Sky-Blue -> Gold Header with Inset Daily Card
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topRight,
              end: Alignment.bottomLeft,
              colors: [p.skyBlue, p.gold],
            ),
            borderRadius:
                const BorderRadius.vertical(bottom: Radius.circular(34)),
            boxShadow: [
              BoxShadow(
                color: p.shadowColor,
                blurRadius: 14,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTheme.pageMargin,
                16,
                AppTheme.pageMargin,
                22,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(alpha: 0.28),
                        ),
                        child: const CopticIcon(
                          CopticSvgs.copticCross,
                          size: 24,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'مردات وألحان الشماس',
                              style: textTheme.headlineMedium?.copyWith(
                                color: Colors.white,
                                fontSize: 21,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'كتاب الشماس القبطي · بدون إنترنت',
                              style: textTheme.labelSmall?.copyWith(
                                color: Colors.white.withValues(alpha: 0.9),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  // Inset white "النهاردة" card
                  const TodayDailyCard(),
                ],
              ),
            ),
          ),
        ),

        // Module Cards on Warm Parchment Canvas
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppTheme.pageMargin,
            22,
            AppTheme.pageMargin,
            0,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('الأقسام الرئيسية', style: textTheme.titleLarge),
              const SizedBox(height: 12),
              _CopticModuleCard(
                title: 'مردات الشماس داخل الهيكل',
                subtitle:
                    '${toArabicIndic(catalog.sections.length)} طقوس · ${toArabicIndic(catalog.totalRiteItemRefs)} مرداً صوتياً ونصياً',
                tileColor: p.gold,
                iconColor: Colors.white,
                svgIcon: CopticSvgs.censer,
                onTap: () => Navigator.of(context).push(
                  editorialFadeRoute(context, const SectionsScreen()),
                ),
              ),
              const SizedBox(height: 12),
              _CopticModuleCard(
                title: 'دليل الشماس',
                subtitle:
                    '${toArabicIndic(catalog.topics.length)} مخططات طقسية وإيضاحات مصوّرة',
                tileColor: p.skyBlue,
                iconColor: Colors.white,
                svgIcon: CopticSvgs.scroll,
                onTap: () => Navigator.of(context).push(
                  editorialFadeRoute(context, const GuideScreen()),
                ),
              ),
              const SizedBox(height: 22),

              Text('المكتبة والكتب الطقسية', style: textTheme.titleLarge),
              const SizedBox(height: 12),
              _CopticModuleCard(
                title: 'الابصلمودية',
                subtitle: 'سنوي وكيهكي · نصوص عربية وقبطية وهزات',
                tileColor: p.gold,
                iconColor: Colors.white,
                badgeText: '١',
                onTap: () => Navigator.of(context).push(
                  editorialFadeRoute(context, const AbsolemodyScreen()),
                ),
              ),
              const SizedBox(height: 10),
              _CopticModuleCard(
                title: 'دلال أسبوع الآلام',
                subtitle: '١٢ يوماً وليلة · السواعي والطروحات والقداس',
                tileColor: p.sandstone,
                iconColor: p.ink,
                badgeText: '٢',
                onTap: () => Navigator.of(context).push(
                  editorialFadeRoute(context, const PassionWeekScreen()),
                ),
              ),
              const SizedBox(height: 10),
              _CopticModuleCard(
                title: 'خدمات طقسية',
                subtitle: 'المعمودية · الإكليل · مسحة المرضى · الجناز',
                tileColor: p.skyBlue,
                iconColor: Colors.white,
                badgeText: '٣',
                onTap: () => Navigator.of(context).push(
                  editorialFadeRoute(context, const ServicesScreen()),
                ),
              ),
              const SizedBox(height: 10),
              _CopticModuleCard(
                title: 'القاموس',
                subtitle: '٦٤٨٤ مصطلحاً · بحث فوري في المصطلحات والشرح',
                tileColor: p.sandstone,
                iconColor: p.ink,
                badgeText: '٤',
                onTap: () => Navigator.of(context).push(
                  editorialFadeRoute(context, const DictionaryScreen()),
                ),
              ),
              const SizedBox(height: 10),
              _CopticModuleCard(
                title: 'الموسوعة الكنسية',
                subtitle: 'البطاركة · رتب الشماسية · اللاهوت الطقسي',
                tileColor: p.skyBlue,
                iconColor: Colors.white,
                badgeText: '٥',
                onTap: () => Navigator.of(context).push(
                  editorialFadeRoute(context, const EncyclopediaScreen()),
                ),
              ),
              const SizedBox(height: 10),
              _CopticModuleCard(
                title: 'السنكسار',
                subtitle: '٣٦٦ يوماً قبطياً مرتبة حسب الشهور القبطية',
                tileColor: p.gold,
                iconColor: Colors.white,
                badgeText: '٦',
                onTap: () => Navigator.of(context).push(
                  editorialFadeRoute(context, const SynaxariumScreen()),
                ),
              ),
              const SizedBox(height: 16),

              // Favourites card
              _CopticModuleCard(
                title: 'المفضلة',
                subtitle: favourites.isEmpty
                    ? 'المردات المحفوظة للرجوع السريع'
                    : '${toArabicIndic(favourites.length)} مردات محفوظة',
                tileColor: p.creamTint,
                iconColor: p.goldDark,
                svgIcon: favourites.isNotEmpty
                    ? CopticSvgs.bookmarkFilled
                    : CopticSvgs.bookmarkOutline,
                onTap: () => Navigator.of(context).push(
                  editorialFadeRoute(
                    context,
                    const ItemsScreen(favouritesOnly: true),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CopticModuleCard extends StatelessWidget {
  const _CopticModuleCard({
    required this.title,
    required this.subtitle,
    required this.tileColor,
    required this.iconColor,
    required this.onTap,
    this.svgIcon,
    this.badgeText,
  });

  final String title;
  final String subtitle;
  final Color tileColor;
  final Color iconColor;
  final VoidCallback onTap;
  final String? svgIcon;
  final String? badgeText;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return FigmaGlassCard(
      borderRadius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tileColor,
              borderRadius: BorderRadius.circular(15),
            ),
            child: svgIcon != null
                ? CopticIcon(svgIcon!, size: 24, color: iconColor)
                : Text(
                    badgeText ?? '',
                    style: TextStyle(
                      fontFamily: AppTheme.uiFont,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: iconColor,
                    ),
                  ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: textTheme.titleMedium),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: textTheme.bodyMedium?.copyWith(fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
