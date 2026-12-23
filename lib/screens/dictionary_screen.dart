import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/xopoc_models.dart';
import '../providers/app_providers.dart';
import '../theme/app_theme.dart';
import '../theme/coptic_icons.dart';
import '../utils/numerals.dart';
import '../widgets/coptic_text_view.dart';
import '../widgets/editorial_header.dart';
import '../widgets/fade_route.dart';
import '../widgets/figma_surfaces.dart';
import '../widgets/mini_player.dart';

/// القاموس — search-first dictionary (6,484 entries) searching both terms and
/// definitions, with an Arabic alphabet rail along the right (start) edge.
class DictionaryScreen extends ConsumerStatefulWidget {
  const DictionaryScreen({super.key});

  @override
  ConsumerState<DictionaryScreen> createState() => _DictionaryScreenState();
}

class _DictionaryScreenState extends ConsumerState<DictionaryScreen> {
  static const _arabicAlphabet = [
    'أ', 'ب', 'ت', 'ث', 'ج', 'ح', 'خ', 'د', 'ذ', 'ر', 'ز', 'س', 'ش', 'ص',
    'ض', 'ط', 'ظ', 'ع', 'غ', 'ف', 'ق', 'ك', 'ل', 'م', 'ن', 'ه', 'و', 'ي',
  ];

  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  String _query = '';
  String? _selectedLetter;

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  List<DictionaryEntry> _filter(List<DictionaryEntry> all) {
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      return all
          .where((e) => e.termLower.contains(q) || e.defLower.contains(q))
          .toList(growable: false);
    }
    if (_selectedLetter != null) {
      return all
          .where((e) => e.firstLetter == _selectedLetter)
          .toList(growable: false);
    }
    return all;
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;
    final dictAsync = ref.watch(dictionaryProvider);

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorialHeader(
                kicker: dictAsync.maybeWhen(
                  data: (list) => '${toArabicIndic(list.length)} مصطلحاً وشرحاً',
                  orElse: () => 'المعجم الكنسي واللاهوتي',
                ),
                title: 'القاموس',
                showBack: true,
                bottom: Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: p.searchFill,
                    border: Border.all(color: p.glassBorder, width: 1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      CopticIcon(
                        CopticSvgs.search,
                        size: 18,
                        color: p.inkSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          onChanged: (v) {
                            setState(() {
                              _query = v;
                              if (v.trim().isNotEmpty) _selectedLetter = null;
                            });
                          },
                          style: textTheme.bodyLarge?.copyWith(fontSize: 15),
                          decoration: InputDecoration(
                            isDense: true,
                            border: InputBorder.none,
                            hintText: 'ابحث في المصطلحات أو داخل الشرح...',
                            hintStyle: textTheme.bodyMedium,
                          ),
                        ),
                      ),
                      if (_query.isNotEmpty || _selectedLetter != null)
                        InkWell(
                          onTap: () {
                            _searchController.clear();
                            setState(() {
                              _query = '';
                              _selectedLetter = null;
                            });
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: CopticIcon(
                              CopticSvgs.close,
                              size: 16,
                              color: p.inkSecondary,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: dictAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(),
                  ),
                  error: (_, _) => Center(
                    child: Text('تعذّر تحميل القاموس',
                        style: textTheme.bodyMedium),
                  ),
                  data: (allEntries) {
                    final results = _filter(allEntries);
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Arabic alphabet rail along the right (start) edge in RTL
                        SizedBox(
                          width: 34,
                          child: ListView.builder(
                            padding: const EdgeInsets.symmetric(vertical: 6),
                            itemCount: _arabicAlphabet.length,
                            itemBuilder: (context, idx) {
                              final letter = _arabicAlphabet[idx];
                              final active = _selectedLetter == letter;
                              return InkWell(
                                onTap: () {
                                  _searchController.clear();
                                  setState(() {
                                    _query = '';
                                    _selectedLetter =
                                        active ? null : letter;
                                  });
                                  if (_scrollController.hasClients) {
                                    _scrollController.jumpTo(0);
                                  }
                                },
                                child: Container(
                                  height: 25,
                                  alignment: Alignment.center,
                                  decoration: active
                                      ? BoxDecoration(
                                          color: p.activeAccent,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                        )
                                      : null,
                                  child: Text(
                                    letter,
                                    style: TextStyle(
                                      fontFamily: AppTheme.uiFont,
                                      fontSize: 12,
                                      fontWeight: active
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: active
                                          ? p.onActiveAccent
                                          : p.cyanAccent,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                        Container(width: 1, color: p.glassBorder),

                        // Results list
                        Expanded(
                          child: results.isEmpty
                              ? Center(
                                  child: Padding(
                                    padding: const EdgeInsets.all(24),
                                    child: Text(
                                      'لا توجد نتائج مطابقة',
                                      style: textTheme.bodyMedium,
                                    ),
                                  ),
                                )
                              : ListView.separated(
                                  controller: _scrollController,
                                  padding: const EdgeInsets.fromLTRB(
                                    14,
                                    4,
                                    14,
                                    28,
                                  ),
                                  itemCount: results.length,
                                  separatorBuilder: (_, _) => Divider(
                                    height: 1,
                                    color: p.glassBorder,
                                  ),
                                  itemBuilder: (context, index) {
                                    final entry = results[index];
                                    return InkWell(
                                      onTap: () {
                                        Navigator.of(context).push(
                                          editorialFadeRoute(
                                            context,
                                            DictionaryDetailScreen(
                                                entry: entry),
                                          ),
                                        );
                                      },
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                          horizontal: 4,
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              entry.term,
                                              style: TextStyle(
                                                fontFamily: AppTheme.chantFont,
                                                fontSize: 19,
                                                fontWeight: FontWeight.w700,
                                                color: p.ink,
                                                height: 1.4,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 3),
                                            Text(
                                              entry.definition,
                                              style: textTheme.bodyMedium
                                                  ?.copyWith(height: 1.45),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                        ),
                      ],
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

class DictionaryDetailScreen extends ConsumerWidget {
  const DictionaryDetailScreen({super.key, required this.entry});

  final DictionaryEntry entry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(settingsProvider);

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              EditorialHeader(
                kicker: 'القاموس الكنسي',
                title: entry.term,
                showBack: true,
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    10,
                    AppTheme.pageMargin,
                    32,
                  ),
                  child: FigmaGlassCard(
                    borderRadius: 24,
                    padding: const EdgeInsets.all(22),
                    child: MixedCopticArabicText(
                      text: entry.definition,
                      textSizeStep: settings.textSizeStep,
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
