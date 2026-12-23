import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import '../widgets/fade_route.dart';
import '../widgets/figma_surfaces.dart';
import 'guide_screen.dart';
import 'items_screen.dart';
import 'sections_screen.dart';

/// الرئيسية — Figma Weather template aesthetic:
/// Deep indigo sky header + sloped-top purple gradient cards + frosted glass favourites bar.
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
          24,
          AppTheme.pageMargin,
          36,
        ),
        children: [
          // Centered Hero Header inspired by figma_home.png
          Column(
            children: [
              Container(
                width: 56,
                height: 56,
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
                  size: 28,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'مردات وألحان الشماس',
                style: textTheme.displaySmall?.copyWith(fontSize: 26),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Text(
                'كتاب الشماس القبطي · يعمل بدون إنترنت',
                style: textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Sloped Card 1: مردات الشماس داخل الهيكل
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
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${toArabicIndic(catalog.sections.length)} طقوس داخل الهيكل',
                        style: const TextStyle(
                          fontFamily: AppTheme.uiFont,
                          fontSize: 13,
                          color: Color(0xB3EBEBF5),
                        ),
                      ),
                      const SizedBox(height: 8),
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
                  width: 64,
                  height: 64,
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
                    size: 34,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Sloped Card 2: دليل الشماس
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
                          fontSize: 34,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'التسبحة · الأجبية · دورات البخور والرشومات',
                        style: TextStyle(
                          fontFamily: AppTheme.uiFont,
                          fontSize: 13,
                          color: Color(0xB3EBEBF5),
                        ),
                      ),
                      const SizedBox(height: 8),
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
                  width: 64,
                  height: 64,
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
                    size: 32,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Frosted Glass Favourites Row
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
