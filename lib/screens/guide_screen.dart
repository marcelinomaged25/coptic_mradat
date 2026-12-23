import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/guide_chart_models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import '../widgets/editorial_header.dart';
import '../widgets/fade_route.dart';
import '../widgets/figma_surfaces.dart';
import '../widgets/guide_chart_renderers.dart';
import '../widgets/mini_player.dart';

/// دليل الشماس — 12 native, data-driven, searchable liturgical charts (zero images).
class GuideScreen extends ConsumerStatefulWidget {
  const GuideScreen({super.key});

  @override
  ConsumerState<GuideScreen> createState() => _GuideScreenState();
}

class _GuideScreenState extends ConsumerState<GuideScreen> {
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
    final chartsAsync = ref.watch(guideChartsProvider);

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const EditorialHeader(
                kicker: '١٢ مخططاً طقسياً تفاعلياً',
                title: 'دليل الشماس',
                showBack: true,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppTheme.pageMargin,
                  0,
                  AppTheme.pageMargin,
                  12,
                ),
                child: Container(
                  height: 46,
                  decoration: BoxDecoration(
                    color: p.searchFill,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: p.border, width: 1),
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: (v) => setState(() => _query = v.trim()),
                    textInputAction: TextInputAction.search,
                    style: textTheme.bodyLarge?.copyWith(fontSize: 14.5),
                    decoration: InputDecoration(
                      hintText: 'ابحث داخل المخططات والملاحظات...',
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
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              icon: Icon(
                                Icons.close_rounded,
                                size: 18,
                                color: p.inkSecondary,
                              ),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                            )
                          : null,
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: chartsAsync.when(
                  loading: () => Center(
                    child: CircularProgressIndicator(color: p.gold),
                  ),
                  error: (err, _) => Center(
                    child: Text(
                      'تعذّر تحميل مخططات دليل الشماس',
                      style: textTheme.bodyMedium,
                    ),
                  ),
                  data: (charts) {
                    final filtered = _query.isEmpty
                        ? charts
                        : charts
                            .where((c) => c.searchableText.contains(_query))
                            .toList();

                    if (filtered.isEmpty) {
                      return Center(
                        child: Text(
                          'لا توجد نتائج مطابقة لـ «$_query»',
                          style: textTheme.bodyMedium,
                        ),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(
                        AppTheme.pageMargin,
                        4,
                        AppTheme.pageMargin,
                        32,
                      ),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final chart = filtered[index];
                        return FigmaGlassCard(
                          borderRadius: 16,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          onTap: () {
                            Navigator.of(context).push(
                              editorialFadeRoute(
                                context,
                                GuideChartDetailScreen(chart: chart),
                              ),
                            );
                          },
                          child: Row(
                            children: [
                              Container(
                                width: 34,
                                height: 34,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: p.gold,
                                ),
                                child: Text(
                                  toArabicIndic(chart.order),
                                  style: TextStyle(
                                    fontFamily: AppTheme.uiFont,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: p.isDark
                                        ? const Color(0xFF14161B)
                                        : Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      chart.title,
                                      style: textTheme.titleMedium,
                                    ),
                                    if (chart.subtitle.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        chart.subtitle,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: textTheme.bodyMedium?.copyWith(
                                          fontSize: 12.5,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              CopticIcon(
                                CopticSvgs.chevronLeft,
                                size: 17,
                                color: p.gold,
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

/// Full-screen native chart viewer with pinch-to-zoom, panning, and fit-to-width toggle on dense charts.
class GuideChartDetailScreen extends StatefulWidget {
  const GuideChartDetailScreen({super.key, required this.chart});

  final GuideChart chart;

  @override
  State<GuideChartDetailScreen> createState() => _GuideChartDetailScreenState();
}

class _GuideChartDetailScreenState extends State<GuideChartDetailScreen> {
  final _transformController = TransformationController();
  bool _fitToWidth = true;
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _transformController.addListener(_onTransformChanged);
  }

  void _onTransformChanged() {
    final scale = _transformController.value.getMaxScaleOnAxis();
    final zoomed = scale > 1.05 || scale < 0.95;
    if (zoomed != _isZoomed) {
      setState(() => _isZoomed = zoomed);
    }
  }

  @override
  void dispose() {
    _transformController.removeListener(_onTransformChanged);
    _transformController.dispose();
    super.dispose();
  }

  void _resetZoom() {
    _transformController.value = Matrix4.identity();
  }

  @override
  Widget build(BuildContext context) {
    final c = ChartColors.of(context);
    final chart = widget.chart;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EditorialHeader(
              kicker: 'دليل الشماس · المخطط ${toArabicIndic(chart.order)}',
              title: chart.title,
              showBack: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (_isZoomed)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: _HeaderToggleChip(
                        label: '١٠٠٪',
                        active: false,
                        c: c,
                        onTap: _resetZoom,
                      ),
                    ),
                  if (chart.dense)
                    _HeaderToggleChip(
                      label: _fitToWidth ? 'عرض كامل' : 'ملاءمة الشاشة',
                      active: !_fitToWidth,
                      c: c,
                      onTap: () {
                        _resetZoom();
                        setState(() => _fitToWidth = !_fitToWidth);
                      },
                    ),
                ],
              ),
            ),
            Expanded(
              child: _fitToWidth
                  ? InteractiveViewer(
                      transformationController: _transformController,
                      minScale: 1.0,
                      maxScale: 3.5,
                      panEnabled: true,
                      scaleEnabled: true,
                      child: SingleChildScrollView(
                        child: GuideChartCanvas(
                          chart: chart,
                          forceWide: false,
                        ),
                      ),
                    )
                  : InteractiveViewer(
                      transformationController: _transformController,
                      constrained: false,
                      minScale: 0.45,
                      maxScale: 3.0,
                      boundaryMargin: const EdgeInsets.all(40),
                      child: SizedBox(
                        width: 860,
                        child: GuideChartCanvas(
                          chart: chart,
                          forceWide: true,
                        ),
                      ),
                    ),
            ),
            const MiniPlayerBar(),
          ],
        ),
      ),
    );
  }
}

class _HeaderToggleChip extends StatelessWidget {
  const _HeaderToggleChip({
    required this.label,
    required this.active,
    required this.c,
    required this.onTap,
  });
  final String label;
  final bool active;
  final ChartColors c;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active ? c.gold : c.surface,
          border: Border.all(color: c.gold, width: 1),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontFamily: AppTheme.uiFont,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: active
                ? (c.isDark ? const Color(0xFF14161B) : Colors.white)
                : c.gold,
          ),
        ),
      ),
    );
  }
}
