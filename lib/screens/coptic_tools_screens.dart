import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_theme.dart';
import '../utils/coptic_calendar.dart';
import '../utils/numerals.dart';
import '../widgets/editorial_header.dart';
import '../widgets/figma_surfaces.dart';
import '../widgets/mini_player.dart';

/// All 32 Coptic letters: glyph, Arabic-transliterated name, and pronunciation rules.
class CopticAlphabetScreen extends StatelessWidget {
  const CopticAlphabetScreen({super.key});

  static const List<({String glyph, String name, String sound})> _letters = [
    (glyph: 'Ⲁ ⲁ', name: 'ألفا', sound: 'أ (مثل a في father)'),
    (glyph: 'Ⲃ ⲃ', name: 'فيتا', sound: 'ف إذا تلاه حرف متحرك، وب فيما عدا ذلك'),
    (glyph: 'Ⲅ ⲅ', name: 'غما', sound: 'ج قبل الحروف المائلة للكسر، ن قبل الحروف الحلقية، غ فيما عدا ذلك'),
    (glyph: 'Ⲇ ⲇ', name: 'دلتا', sound: 'د في أسماء الأعلام، وذ فيما عدا ذلك'),
    (glyph: 'Ⲉ ⲉ', name: 'إي', sound: 'ياء خفيفة مائلة للفتح (مثل e في bed)'),
    (glyph: 'Ⲋ ⲋ', name: 'سو', sound: 'يُستخدم كرقم ٦ فقط (أحياناً س في كلمات قديمة)'),
    (glyph: 'Ⲍ ⲍ', name: 'زيتا', sound: 'ز'),
    (glyph: 'Ⲏ ⲏ', name: 'إيتا', sound: 'ياء طويلة ممدودة (مثل ee)'),
    (glyph: 'Ⲑ ⲑ', name: 'ثيتا', sound: 'ت بعد س أو ش، وث فيما عدا ذلك'),
    (glyph: 'Ⲓ ⲓ', name: 'يوطا', sound: 'ياء قصيرة (مثل i)'),
    (glyph: 'Ⲕ ⲕ', name: 'كبا', sound: 'ك'),
    (glyph: 'Ⲗ ⲗ', name: 'لولا', sound: 'ل'),
    (glyph: 'Ⲙ ⲙ', name: 'مي', sound: 'م'),
    (glyph: 'Ⲛ ⲛ', name: 'ني', sound: 'ن'),
    (glyph: 'Ⲝ ⲝ', name: 'إكسي', sound: 'ك + س (مثل x)'),
    (glyph: 'Ⲟ ⲟ', name: 'أو (أوميكرون)', sound: 'واو قصيرة مضمومة (مثل o)'),
    (glyph: 'Ⲡ ⲡ', name: 'بي', sound: 'ب ثقيلة (مثل p)'),
    (glyph: 'Ⲣ ⲣ', name: 'رو', sound: 'ر'),
    (glyph: 'Ⲥ ⲥ', name: 'سيما', sound: 'س (وأحياناً ز قبل م في الكلمات اليونانية)'),
    (glyph: 'Ⲧ ⲧ', name: 'تاف', sound: 'ت (ود بعد ن في الكلمات اليونانية)'),
    (glyph: 'Ⲩ ⲩ', name: 'إبسلون', sound: 'ف بعد أ أو إ، وأو بعد أوميكرون، وياء فيما عدا ذلك'),
    (glyph: 'Ⲫ ⲫ', name: 'في', sound: 'ف'),
    (glyph: 'Ⲭ ⲭ', name: 'كي', sound: 'ك في القبطي، وش قبل حروف الكسر أو خ في اليوناني'),
    (glyph: 'Ⲯ ⲯ', name: 'إبسي', sound: 'ب + س (مثل ps)'),
    (glyph: 'Ⲱ ⲱ', name: 'أو طويلة (أوميجا)', sound: 'واو طويلة ممدودة (مثل o في more)'),
    (glyph: 'Ϣ ϣ', name: 'شاي', sound: 'ش (حرف ديموطيقي)'),
    (glyph: 'Ϥ ϥ', name: 'فاي', sound: 'ف (حرف ديموطيقي)'),
    (glyph: 'Ϧ ϧ', name: 'خاي', sound: 'خ (حرف ديموطيقي)'),
    (glyph: 'Ϩ ϩ', name: 'هوري', sound: 'هـ (حرف ديموطيقي)'),
    (glyph: 'Ϫ ϫ', name: 'چنچا', sound: 'چ (ج معطشة) قبل حروف الكسر، وج صلبة فيما عدا ذلك'),
    (glyph: 'Ϭ ϭ', name: 'تشيما', sound: 'تش (مثل ch في church)'),
    (glyph: 'Ϯ ϯ', name: 'تي', sound: 'تي (ت + ي)'),
  ];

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
              const EditorialHeader(
                kicker: 'الموسوعة الكنسية · ٣٢ حرفاً قبطياً',
                title: 'الحروف القبطية',
                showBack: true,
                tone: HeaderBannerTone.sky,
              ),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    14,
                    AppTheme.pageMargin,
                    32,
                  ),
                  itemCount: _letters.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final letter = _letters[index];
                    return FigmaGlassCard(
                      borderRadius: 18,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Large Coptic glyph box
                          Container(
                            width: 72,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: p.creamTint,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Directionality(
                              textDirection: TextDirection.ltr,
                              child: Text(
                                letter.glyph,
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w700,
                                  color: p.goldDark,
                                  height: 1.2,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      '${toArabicIndic(index + 1)}. ',
                                      style: textTheme.labelLarge
                                          ?.copyWith(color: p.goldDark),
                                    ),
                                    Expanded(
                                      child: Text(
                                        letter.name,
                                        style: textTheme.titleMedium,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  letter.sound,
                                  style: textTheme.bodyMedium
                                      ?.copyWith(height: 1.5),
                                ),
                              ],
                            ),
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

/// Interactive offline Coptic Calendar tool:
/// 1. Gregorian -> Coptic date converter
/// 2. Coptic -> Gregorian date converter
/// 3. Full list of Feasts & Fasts for any chosen Coptic year (using Alexandrian Abqti Easter computus)
class CopticCalendarToolScreen extends ConsumerStatefulWidget {
  const CopticCalendarToolScreen({super.key});

  @override
  ConsumerState<CopticCalendarToolScreen> createState() =>
      _CopticCalendarToolScreenState();
}

class _CopticCalendarToolScreenState
    extends ConsumerState<CopticCalendarToolScreen> {
  late DateTime _selectedGregorian;
  late int _copticYear;
  late int _copticMonth;
  late int _copticDay;
  late int _feastsYear;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedGregorian = DateTime(now.year, now.month, now.day);
    final c = CopticDate.fromGregorian(_selectedGregorian);
    _copticYear = c.year;
    _copticMonth = c.monthIndex;
    _copticDay = c.day;
    _feastsYear = c.year;
  }

  Future<void> _pickGregorianDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedGregorian,
      firstDate: DateTime(1900, 1, 1),
      lastDate: DateTime(2150, 12, 31),
      locale: const Locale('ar'),
    );
    if (picked != null) {
      setState(() => _selectedGregorian = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final textTheme = Theme.of(context).textTheme;

    final convertedCoptic = CopticDate.fromGregorian(_selectedGregorian);
    final maxDays = CopticDate.daysInCopticMonth(_copticYear, _copticMonth);
    final safeDay = _copticDay.clamp(1, maxDays);
    final reverseCoptic = CopticDate.create(_copticYear, _copticMonth, safeDay);
    final convertedGregorian = reverseCoptic.toGregorian();
    final events = CopticDate.feastsAndFastsForCopticYear(_feastsYear);

    return Scaffold(
      body: FigmaBackdrop(
        child: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const EditorialHeader(
                kicker: 'الموسوعة الكنسية · حاسبة التقويم والأعياد',
                title: 'النتيجة القبطية',
                showBack: true,
                tone: HeaderBannerTone.sky,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppTheme.pageMargin,
                    16,
                    AppTheme.pageMargin,
                    36,
                  ),
                  children: [
                    // 1. Gregorian -> Coptic
                    FigmaGlassCard(
                      borderRadius: 22,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'تحويل من ميلادي إلى قبطي',
                            style: textTheme.titleMedium
                                ?.copyWith(color: p.goldDark),
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: _pickGregorianDate,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: p.creamTint,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    CopticDate.formatGregorianAr(
                                        _selectedGregorian),
                                    style: textTheme.titleMedium,
                                  ),
                                  Text(
                                    'تغيير التاريخ',
                                    style: textTheme.labelLarge
                                        ?.copyWith(color: p.goldDark),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            convertedCoptic.formattedAr,
                            style: textTheme.headlineMedium
                                ?.copyWith(color: p.goldDark),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'اليوم رقم ${toArabicIndic(convertedCoptic.dayOfYear + 1)} في السنة القبطية',
                            style: textTheme.bodyMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // 2. Coptic -> Gregorian
                    FigmaGlassCard(
                      borderRadius: 22,
                      padding: const EdgeInsets.all(18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'تحويل من قبطي إلى ميلادي',
                            style: textTheme.titleMedium
                                ?.copyWith(color: p.goldDark),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              // Day dropdown
                              Expanded(
                                flex: 2,
                                child: _CompactDropdown<int>(
                                  label: 'اليوم',
                                  value: safeDay,
                                  items: [
                                    for (int d = 1; d <= maxDays; d++)
                                      DropdownMenuItem(
                                        value: d,
                                        child: Text(toArabicIndic(d)),
                                      ),
                                  ],
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _copticDay = v);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Month dropdown
                              Expanded(
                                flex: 3,
                                child: _CompactDropdown<int>(
                                  label: 'الشهر',
                                  value: _copticMonth,
                                  items: [
                                    for (int m = 1; m <= 13; m++)
                                      DropdownMenuItem(
                                        value: m,
                                        child: Text(
                                            CopticDate.monthNamesAr[m - 1]),
                                      ),
                                  ],
                                  onChanged: (v) {
                                    if (v != null) {
                                      setState(() => _copticMonth = v);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              // Year stepper
                              Expanded(
                                flex: 3,
                                child: _YearStepper(
                                  label: 'السنة',
                                  year: _copticYear,
                                  onChanged: (y) =>
                                      setState(() => _copticYear = y),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Text(
                            CopticDate.formatGregorianAr(convertedGregorian),
                            style: textTheme.headlineMedium
                                ?.copyWith(color: p.goldDark),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // 3. Feasts & Fasts for chosen Coptic Year
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'الأعياد والأصوام لسنة ${toArabicIndic(_feastsYear)} ش',
                          style: textTheme.titleLarge,
                        ),
                        Row(
                          children: [
                            _MiniYearBtn(
                              label: '−',
                              onTap: () => setState(() => _feastsYear--),
                            ),
                            const SizedBox(width: 8),
                            _MiniYearBtn(
                              label: '+',
                              onTap: () => setState(() => _feastsYear++),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FigmaGlassCard(
                      borderRadius: 22,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Column(
                        children: [
                          for (int i = 0; i < events.length; i++) ...[
                            if (i > 0) Divider(height: 1, color: p.border),
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          events[i].title,
                                          style:
                                              textTheme.titleMedium?.copyWith(
                                            fontSize: 15,
                                            color: events[i].isFast
                                                ? p.inkSecondary
                                                : p.ink,
                                          ),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          CopticDate.formatGregorianAr(
                                              events[i].gregorianDate),
                                          style: textTheme.labelSmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Text(
                                    '${toArabicIndic(events[i].copticDate.day)} ${events[i].copticDate.monthNameAr}',
                                    style: textTheme.labelLarge?.copyWith(
                                      color: p.goldDark,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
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

class _CompactDropdown<T> extends StatelessWidget {
  const _CompactDropdown({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final T value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: p.creamTint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: p.cardSurface,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontSize: 14),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

class _YearStepper extends StatelessWidget {
  const _YearStepper({
    required this.label,
    required this.year,
    required this.onChanged,
  });

  final String label;
  final int year;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      height: 50,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: p.creamTint,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          InkWell(
            onTap: () => onChanged(year - 1),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Text('−',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: p.goldDark)),
            ),
          ),
          Text(
            toArabicIndic(year),
            style: Theme.of(context).textTheme.labelLarge,
          ),
          InkWell(
            onTap: () => onChanged(year + 1),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Text('+',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: p.goldDark)),
            ),
          ),
        ],
      ),
    );
  }
}

class _MiniYearBtn extends StatelessWidget {
  const _MiniYearBtn({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: p.cardSurface,
          border: Border.all(color: p.border),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: p.goldDark,
          ),
        ),
      ),
    );
  }
}
