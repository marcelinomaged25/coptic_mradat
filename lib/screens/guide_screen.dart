import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/mardat_models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import '../widgets/editorial_header.dart';
import '../widgets/fade_route.dart';
import '../widgets/mini_player.dart';

/// Screen 5: دليل الشماس — nine illustrated liturgical topics in Arabic-Indic order.
class GuideScreen extends ConsumerWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final catalog = ref.watch(catalogProvider);

    return SafeArea(
      bottom: false,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          EditorialHeader(
            kicker: '${toArabicIndic(catalog.topics.length)} مخططات طقسية',
            title: 'دليل الشماس',
            trailing: CopticIcon(
              CopticSvgs.scroll,
              size: 24,
              color: p.gold,
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.only(bottom: 32),
              itemCount: catalog.topics.length,
              separatorBuilder: (_, _) => Divider(
                height: 1,
                thickness: 1,
                color: p.hairline,
              ),
              itemBuilder: (context, index) {
                final topic = catalog.topics[index];
                return InkWell(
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
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTheme.pageMargin,
                      vertical: 18,
                    ),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 32,
                          child: Text(
                            toArabicIndic(index + 1),
                            style: textTheme.titleLarge?.copyWith(
                              color: p.gold,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            topic.title,
                            style: textTheme.titleLarge,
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
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Zoomable chart image (InteractiveViewer) with explanatory liturgical text below it.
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
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EditorialHeader(
              kicker: 'دليل الشماس · المخطط ${toArabicIndic(widget.orderNumber)}',
              title: widget.topic.title,
              showBack: true,
              trailing: _isZoomed
                  ? InkWell(
                      onTap: _resetZoom,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: p.gold, width: 1),
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          'إعادة الضبط',
                          style: textTheme.labelSmall?.copyWith(color: p.gold),
                        ),
                      ),
                    )
                  : null,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.only(bottom: 32),
                children: [
                  // Zoomable Chart Area
                  Container(
                    height: 430,
                    color: p.surfaceAlt,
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
                  Container(height: 1, color: p.hairline),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.pageMargin,
                      10,
                      AppTheme.pageMargin,
                      0,
                    ),
                    child: Text(
                      'اسحب وقرّب بإصبعين لتكبير المخطط وتصفحه بدقة',
                      style: textTheme.labelSmall,
                    ),
                  ),

                  // Explanatory Text Underneath
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.pageMargin,
                      20,
                      AppTheme.pageMargin,
                      24,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'الشرح الطقسي',
                          style: textTheme.titleMedium?.copyWith(color: p.gold),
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
