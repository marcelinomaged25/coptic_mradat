import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/coptic_calendar.dart';
import '../utils/numerals.dart';
import '../widgets/editorial_header.dart';
import '../widgets/fade_route.dart';
import '../widgets/figma_surfaces.dart';
import '../widgets/mini_player.dart';
import 'daily_screens.dart';

/// السنكسار — 366 Coptic date entries filterable by Coptic month with today's date highlighted.
class SynaxariumScreen extends ConsumerStatefulWidget {
  const SynaxariumScreen({super.key});

  @override
  ConsumerState<SynaxariumScreen> createState() => _SynaxariumScreenState();
}

class _SynaxariumScreenState extends ConsumerState<SynaxariumScreen> {
  int? _selectedMonth; // 1..13, null = today's month

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final today = ref.watch(todayCopticDateProvider);
    final dailyAsync = ref.watch(dailyBundleProvider);

    final activeMonth = _selectedMonth ?? today.monthIndex;
    final monthPrefix = activeMonth.toString().padLeft(2, '0');

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorialHeader(
                kicker: 'التقويم القبطي · ${today.formattedAr}',
                title: 'السنكسار',
                showBack: true,
              ),
              // Month selector strip
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTheme.pageMargin,
                  ),
                  itemCount: CopticDate.monthNamesAr.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (context, idx) {
                    final m = idx + 1;
                    final selected = m == activeMonth;
                    return InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => setState(() => _selectedMonth = m),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: selected ? p.activeAccent : p.glassFill,
                          border: Border.all(
                            color: selected
                                ? Colors.white.withValues(alpha: 0.35)
                                : p.glassBorder,
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          CopticDate.monthNamesAr[idx],
                          style: textTheme.labelLarge?.copyWith(
                            color: selected ? Colors.white : p.inkSecondary,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: dailyAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => Center(
                    child: Text('تعذّر تحميل السنكسار',
                        style: textTheme.bodyMedium),
                  ),
                  data: (bundle) {
                    final monthEntries = bundle.synaxarium
                        .where((e) => e.code.startsWith(monthPrefix))
                        .toList(growable: false);

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppTheme.pageMargin,
                        4,
                        AppTheme.pageMargin,
                        32,
                      ),
                      itemCount: monthEntries.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final entry = monthEntries[index];
                        final isToday = entry.code == today.synaxariumCode;

                        return FigmaGlassCard(
                          borderRadius: 18,
                          highlighted: isToday,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              editorialFadeRoute(
                                context,
                                DailyBookDetailScreen(
                                  screenTitle: 'السنكسار',
                                  entry: entry,
                                  copticDateLabel: isToday
                                      ? 'اليوم · ${today.formattedAr}'
                                      : entry.date,
                                ),
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              SizedBox(
                                width: 30,
                                child: Text(
                                  toArabicIndic(index + 1),
                                  style: textTheme.labelLarge?.copyWith(
                                    color: isToday
                                        ? Colors.white
                                        : p.cyanAccent,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      isToday
                                          ? '${entry.date} (اليوم)'
                                          : entry.date,
                                      style: textTheme.titleMedium?.copyWith(
                                        color: isToday ? Colors.white : p.ink,
                                      ),
                                    ),
                                    if (entry.hasBody) ...[
                                      const SizedBox(height: 3),
                                      Text(
                                        entry.body,
                                        style: textTheme.bodyMedium,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              CopticIcon(
                                CopticSvgs.chevronLeft,
                                size: 16,
                                color: isToday
                                    ? Colors.white
                                    : p.inkSecondary,
                              ),
                            ],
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
