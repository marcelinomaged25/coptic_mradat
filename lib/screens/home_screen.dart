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

/// الرئيسية — Figma glassmorphism home screen with:
/// 1. Hero header
/// 2. Daily "النهاردة" card (Coptic date + Synaxarium, Defnar, Verse, Saying)
/// 3. Featured sloped cards (مردات الشماس داخل الهيكل & دليل الشماس)
/// 4. Six new liturgical books & references
/// 5. Favourites row
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final catalog = ref.watch(catalogProvider);
    final favourites = ref.watch(favouritesProvider);

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppTheme.pageMargin,
          18,
          AppTheme.pageMargin,
          110,
        ),
        children: [
          // Hero Header
          Column(
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [p.cardStart, p.cardEnd],
                  ),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.3),
                    width: 1.2,
                  ),
                ),
                child: const CopticIcon(
                  CopticSvgs.copticCross,
                  size: 26,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'مردات وألحان الشماس',
                style: textTheme.displaySmall?.copyWith(fontSize: 25),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 4),
              Text(
                'كتاب الشماس القبطي · يعمل بدون إنترنت',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Daily "النهاردة" Card
          const TodayDailyCard(),
          const SizedBox(height: 20),

          // Featured Sloped Card 1: مردات الشماس داخل الهيكل
          FigmaSlopedCard(
            onTap: () {
              Navigator.of(context).push(
                editorialFadeRoute(context, const SectionsScreen()),
              );
            },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${toArabicIndic(catalog.totalRiteItemRefs)} مرداً',
                        style: const TextStyle(
                          fontFamily: AppTheme.uiFont,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${toArabicIndic(catalog.sections.length)} طقوس داخل الهيكل',
                        style: const TextStyle(
                          fontFamily: AppTheme.uiFont,
                          fontSize: 13,
                          color: Color(0xB3EBEBF5),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'مردات الشماس داخل الهيكل',
                        style: TextStyle(
                          fontFamily: AppTheme.uiFont,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 60,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                      width: 1,
                    ),
                  ),
                  child: const CopticIcon(
                    CopticSvgs.censer,
                    size: 32,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Featured Sloped Card 2: دليل الشماس
          FigmaSlopedCard(
            onTap: () {
              Navigator.of(context).push(
                editorialFadeRoute(context, const GuideScreen()),
              );
            },
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${toArabicIndic(catalog.topics.length)} مخططات',
                        style: const TextStyle(
                          fontFamily: AppTheme.uiFont,
                          fontSize: 32,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'التسبحة · الأجبية · دورات البخور والرشومات',
                        style: TextStyle(
                          fontFamily: AppTheme.uiFont,
                          fontSize: 13,
                          color: Color(0xB3EBEBF5),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'دليل الشماس',
                        style: TextStyle(
                          fontFamily: AppTheme.uiFont,
                          fontSize: 17,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  width: 60,
                  height: 60,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.14),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.25),
                      width: 1,
                    ),
                  ),
                  child: const CopticIcon(
                    CopticSvgs.scroll,
                    size: 30,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Section Heading: المكتبة والكتب الطقسية (6 new categories)
          Padding(
            padding: const EdgeInsets.only(bottom: 12, right: 4),
            child: Text(
              'المكتبة والكتب الطقسية',
              style: textTheme.titleLarge,
            ),
          ),

          _CategoryGlassRow(
            number: 1,
            title: 'الابصلمودية',
            subtitle: 'سنوي وكيهكي · نصوص عربية وقبطية وهزات',
            onTap: () => Navigator.of(context).push(
              editorialFadeRoute(context, const AbsolemodyScreen()),
            ),
          ),
          const SizedBox(height: 10),
          _CategoryGlassRow(
            number: 2,
            title: 'دلال أسبوع الآلام',
            subtitle: '١٢ يوماً وليلة · السواعي والطروحات والقداس',
            onTap: () => Navigator.of(context).push(
              editorialFadeRoute(context, const PassionWeekScreen()),
            ),
          ),
          const SizedBox(height: 10),
          _CategoryGlassRow(
            number: 3,
            title: 'خدمات طقسية',
            subtitle: 'المعمودية · الإكليل · مسحة المرضى · الجناز والخدمات',
            onTap: () => Navigator.of(context).push(
              editorialFadeRoute(context, const ServicesScreen()),
            ),
          ),
          const SizedBox(height: 10),
          _CategoryGlassRow(
            number: 4,
            title: 'القاموس',
            subtitle: '٦٤٨٤ مصطلحاً · بحث فوري في المصطلحات والشرح',
            onTap: () => Navigator.of(context).push(
              editorialFadeRoute(context, const DictionaryScreen()),
            ),
          ),
          const SizedBox(height: 10),
          _CategoryGlassRow(
            number: 5,
            title: 'الموسوعة الكنسية',
            subtitle: 'البطاركة · رتب الشماسية · علم اللاهوت الطقسي',
            onTap: () => Navigator.of(context).push(
              editorialFadeRoute(context, const EncyclopediaScreen()),
            ),
          ),
          const SizedBox(height: 10),
          _CategoryGlassRow(
            number: 6,
            title: 'السنكسار',
            subtitle: '٣٦٦ يوماً قبطياً مرتبة حسب الشهور القبطية',
            onTap: () => Navigator.of(context).push(
              editorialFadeRoute(context, const SynaxariumScreen()),
            ),
          ),
          const SizedBox(height: 20),

          // Favourites Row
          FigmaGlassCard(
            borderRadius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            onTap: () {
              Navigator.of(context).push(
                editorialFadeRoute(
                  context,
                  const ItemsScreen(favouritesOnly: true),
                ),
              );
            },
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: p.cyanAccent.withValues(alpha: 0.16),
                  ),
                  child: CopticIcon(
                    favourites.isNotEmpty
                        ? CopticSvgs.bookmarkFilled
                        : CopticSvgs.bookmarkOutline,
                    size: 20,
                    color: p.cyanAccent,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('المفضلة', style: textTheme.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        favourites.isEmpty
                            ? 'المردات المحفوظة للرجوع السريع'
                            : '${toArabicIndic(favourites.length)} مردات محفوظة',
                        style: textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
                CopticIcon(
                  CopticSvgs.chevronLeft,
                  size: 18,
                  color: p.inkSecondary,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryGlassRow extends StatelessWidget {
  const _CategoryGlassRow({
    required this.number,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final int number;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return FigmaGlassCard(
      borderRadius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [p.cardStart, p.cardEnd]),
            ),
            child: Text(
              toArabicIndic(number),
              style: const TextStyle(
                fontFamily: AppTheme.uiFont,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: Colors.white,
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
            color: p.cyanAccent,
          ),
        ],
      ),
    );
  }
}
