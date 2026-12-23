import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/mardat_models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import '../widgets/editorial_header.dart';
import '../widgets/fade_route.dart';
import '../widgets/figma_surfaces.dart';
import '../widgets/mini_player.dart';

/// دليل الشماس — nine liturgical guide topics in frosted glass cards on Figma backdrop.
class GuideScreen extends ConsumerWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final catalog = ref.watch(catalogProvider);

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorialHeader(
                kicker: '${toArabicIndic(catalog.topics.length)} مخططات طقسية',
                title: 'دليل الشماس',
                showBack: true,
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    8,
                    AppTheme.pageMargin,
                    32,
                  ),
                  itemCount: catalog.topics.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final topic = catalog.topics[index];
                    return FigmaGlassCard(
                      borderRadius: 20,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          editorialFadeRoute(
                            context,
                            GuideDetailScreen(
                              topic: topic,
                              orderNumber: index + 1,
                            ),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          Container(
                            width: 36,
                            height: 36,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [p.cardStart, p.cardEnd],
                              ),
                            ),
                            child: Text(
                              toArabicIndic(index + 1),
                              style: const TextStyle(
                                fontFamily: AppTheme.uiFont,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              topic.title,
                              style: textTheme.titleMedium,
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

/// Zoomable chart image (InteractiveViewer) with frosted glass explanation card underneath.
class GuideDetailScreen extends ConsumerStatefulWidget {
  const GuideDetailScreen({
    super.key,
    required this.topic,
    required this.orderNumber,
  });

  final GuideTopic topic;
  final int orderNumber;

  @override
  ConsumerState<GuideDetailScreen> createState() => _GuideDetailScreenState();
}

class _GuideDetailScreenState extends ConsumerState<GuideDetailScreen> {
  final _transformController = TransformationController();
  bool _isZoomed = false;

  @override
  void initState() {
    super.initState();
    _transformController.addListener(_onTransformChanged);
  }

  void _onTransformChanged() {
    final scale = _transformController.value.getMaxScaleOnAxis();
    final zoomed = scale > 1.05;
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
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final catalog = ref.watch(catalogProvider);
    final hasImage = catalog.hasTopicImage(widget.topic);

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorialHeader(
                kicker:
                    'دليل الشماس · المخطط ${toArabicIndic(widget.orderNumber)}',
                title: widget.topic.title,
                showBack: true,
                trailing: _isZoomed
                    ? InkWell(
                        borderRadius: BorderRadius.circular(14),
                        onTap: _resetZoom,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: p.glassFill,
                            border: Border.all(color: p.cyanAccent, width: 1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Text(
                            'إعادة الضبط',
                            style: textTheme.labelSmall
                                ?.copyWith(color: p.cyanAccent),
                          ),
                        ),
                      )
                    : null,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    6,
                    AppTheme.pageMargin,
                    32,
                  ),
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: Container(
                        height: 430,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF6F1E6),
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(color: p.glassBorder, width: 1),
                        ),
                        child: hasImage
                            ? InteractiveViewer(
                                transformationController: _transformController,
                                minScale: 1.0,
                                maxScale: 4.0,
                                boundaryMargin: const EdgeInsets.all(24),
                                child: Center(
                                  child: Image.asset(
                                    widget.topic.assetPath,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, _, _) =>
                                        _MissingChartNotice(p: p),
                                  ),
                                ),
                              )
                            : _MissingChartNotice(p: p),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'اسحب وقرّب بإصبعين لتكبير المخطط وتصفحه بدقة',
                      style: textTheme.labelSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FigmaGlassCard(
                      borderRadius: 22,
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'الشرح الطقسي',
                            style: textTheme.titleMedium
                                ?.copyWith(color: p.cyanAccent),
                          ),
                          const SizedBox(height: 10),
                          SelectableText(
                            widget.topic.body,
                            style: textTheme.bodyLarge?.copyWith(height: 1.85),
                          ),
                        ],
                      ),
                    ),
                  ],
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

class _MissingChartNotice extends StatelessWidget {
  const _MissingChartNotice({required this.p});
  final AppPalette p;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'صورة المخطط غير متوفرة حالياً',
          style: Theme.of(context)
              .textTheme
              .bodyMedium
              ?.copyWith(color: p.oxblood),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
