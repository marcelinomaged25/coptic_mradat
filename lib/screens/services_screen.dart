import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/xopoc_models.dart';
import '../providers/app_providers.dart';
import '../services/wakelock_service.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import '../widgets/coptic_text_view.dart';
import '../widgets/editorial_header.dart';
import '../widgets/fade_route.dart';
import '../widgets/figma_surfaces.dart';
import '../widgets/mini_player.dart';

/// خدمات طقسية — 9 church services (117 parts of full rite text).
class ServicesScreen extends ConsumerWidget {
  const ServicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final svcAsync = ref.watch(servicesProvider);

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const EditorialHeader(
                kicker: '٩ خدمات وصلوات طقسية كاملة',
                title: 'خدمات طقسية',
                showBack: true,
              ),
              Expanded(
                child: svcAsync.when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (_, _) => Center(
                    child: Text('تعذّر تحميل الخدمات الطقسية',
                        style: textTheme.bodyMedium),
                  ),
                  data: (services) => ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppTheme.pageMargin,
                      8,
                      AppTheme.pageMargin,
                      32,
                    ),
                    itemCount: services.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final service = services[index];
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
                              ServicePartsScreen(service: service),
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
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(service.title,
                                      style: textTheme.titleMedium),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${toArabicIndic(service.parts.length)} أجزاء',
                                    style: textTheme.labelSmall
                                        ?.copyWith(color: p.cyanAccent),
                                  ),
                                ],
                              ),
                            ),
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
              ),
              const MiniPlayerBar(),
            ],
          ),
        ),
      ),
    );
  }
}

class ServicePartsScreen extends StatelessWidget {
  const ServicePartsScreen({super.key, required this.service});

  final ChurchService service;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorialHeader(
                kicker: 'خدمات طقسية · ${toArabicIndic(service.parts.length)} جزءاً',
                title: service.title,
                showBack: true,
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    6,
                    AppTheme.pageMargin,
                    32,
                  ),
                  itemCount: service.parts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final part = service.parts[index];
                    return FigmaGlassCard(
                      borderRadius: 18,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          editorialFadeRoute(
                            context,
                            ServiceReaderScreen(
                              serviceTitle: service.title,
                              part: part,
                            ),
                          ),
                        );
                      },
                      child: Row(
                        children: [
                          SizedBox(
                            width: 28,
                            child: Text(
                              toArabicIndic(index + 1),
                              style: textTheme.labelLarge
                                  ?.copyWith(color: p.cyanAccent),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(part.title, style: textTheme.titleMedium),
                          ),
                          CopticIcon(
                            CopticSvgs.chevronLeft,
                            size: 16,
                            color: p.inkSecondary,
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

/// Large-type liturgical service reader that keeps the screen awake while open.
class ServiceReaderScreen extends ConsumerStatefulWidget {
  const ServiceReaderScreen({
    super.key,
    required this.serviceTitle,
    required this.part,
  });

  final String serviceTitle;
  final ServicePart part;

  @override
  ConsumerState<ServiceReaderScreen> createState() =>
      _ServiceReaderScreenState();
}

class _ServiceReaderScreenState extends ConsumerState<ServiceReaderScreen> {
  @override
  void initState() {
    super.initState();
    WakelockService.enable();
  }

  @override
  void dispose() {
    WakelockService.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorialHeader(
                kicker: '${widget.serviceTitle} · الشاشة تبقى مضاءة',
                title: widget.part.title,
                showBack: true,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    8,
                    AppTheme.pageMargin,
                    36,
                  ),
                  child: FigmaGlassCard(
                    borderRadius: 24,
                    padding: const EdgeInsets.all(22),
                    child: MixedCopticArabicText(
                      text: widget.part.body,
                      textSizeStep: settings.textSizeStep,
                      largeReader: true,
                    ),
                  ),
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
