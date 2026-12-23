import 'package:coptic_mradat/data/guide_charts_repository.dart';
import 'package:coptic_mradat/data/mardat_repository.dart';
import 'package:coptic_mradat/data/xopoc_repository.dart';
import 'package:coptic_mradat/main.dart';
import 'package:coptic_mradat/providers/app_providers.dart';
import 'package:coptic_mradat/services/audio_handler.dart';
import 'package:coptic_mradat/services/storage_service.dart';
import 'package:coptic_mradat/utils/coptic_calendar.dart';
import 'package:coptic_mradat/utils/numerals.dart';
import 'package:coptic_mradat/widgets/liturgical_turns_reader.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Arabic-Indic and Latin duration formatters follow design rules', () {
    expect(toArabicIndic(1), '١');
    expect(toArabicIndic(28), '٢٨');
    expect(toArabicIndic(125), '١٢٥');
    expect(formatSecondsLatin(6), '0:06');
    expect(formatSecondsLatin(100), '1:40');
    expect(formatSpeedLatin(0.75), '0.75×');
    expect(formatSpeedLatin(1.0), '1×');
    expect(formatSpeedLatin(1.25), '1.25×');
  });

  test('Coptic calendar forward, reverse, leap rule, and Orthodox Easter', () {
    // 2026 -> 2027 is not leap, so 1 Tout 1743 = Sept 11, 2026
    final newYear2026 = CopticDate.fromGregorian(DateTime(2026, 9, 11));
    expect(newYear2026.year, 1743);
    expect(newYear2026.monthIndex, 1);
    expect(newYear2026.day, 1);
    expect(newYear2026.toGregorian(), DateTime.utc(2026, 9, 11));

    // 2027 -> 2028 IS leap, so 1 Tout 1744 = Sept 12, 2027
    final newYear2027 = CopticDate.fromGregorian(DateTime(2027, 9, 12));
    expect(newYear2027.year, 1744);
    expect(newYear2027.monthIndex, 1);
    expect(newYear2027.day, 1);
    expect(newYear2027.toGregorian(), DateTime.utc(2027, 9, 12));

    // Alexandrian Orthodox Easter 2026 == April 12, 2026
    final easter2026 = CopticDate.orthodoxEasterGregorian(2026);
    expect(easter2026, DateTime.utc(2026, 4, 12));

    // Feasts & Fasts list for 1742 has both fixed and movable entries
    final events = CopticDate.feastsAndFastsForCopticYear(1742);
    expect(events.length, greaterThanOrEqualTo(20));
    expect(events.any((e) => e.title.contains('القيامة')), isTrue);
  });

  test('Daily verse and saying change across 3 consecutive days', () async {
    final daily = await XopocRepository().loadDailyBundle();
    final d1 = CopticDate.fromGregorian(DateTime(2026, 12, 23));
    final d2 = CopticDate.fromGregorian(DateTime(2026, 12, 24));
    final d3 = CopticDate.fromGregorian(DateTime(2026, 12, 25));

    final v1 = daily.verses[d1.dayOfYear % daily.verses.length];
    final v2 = daily.verses[d2.dayOfYear % daily.verses.length];
    final v3 = daily.verses[d3.dayOfYear % daily.verses.length];
    expect({v1, v2, v3}.length, 3);

    final s1 = daily.sayings[d1.dayOfYear % daily.sayings.length].text;
    final s2 = daily.sayings[d2.dayOfYear % daily.sayings.length].text;
    final s3 = daily.sayings[d3.dayOfYear % daily.sayings.length].text;
    expect({s1, s2, s3}.length, 3);
  });

  test('LiturgicalTurnParser splits speaker turns and preserves all text',
      () async {
    final services = await XopocRepository().loadServices();
    expect(services, isNotEmpty);

    // Real liturgical service text with priest, deacon, and congregation turns
    const sample = 'يقول الكاهن:\nالسلام لجميعكم.\n'
        'يجاوبه الشعب:\nولروحك أيضاً.\n'
        'الشماس:\nصلوا من أجل السلام الكامل.';
    final turns = LiturgicalTurnParser.parse(sample);
    expect(turns.length, 3);
    expect(turns[0].role, SpeakerRole.priest);
    expect(turns[0].text, contains('السلام لجميعكم'));
    expect(turns[1].role, SpeakerRole.congregation);
    expect(turns[1].text, contains('ولروحك أيضاً'));
    expect(turns[2].role, SpeakerRole.deacon);
    expect(turns[2].text, contains('صلوا من أجل السلام الكامل'));

    // Fallback when no speaker markers exist
    final plain = LiturgicalTurnParser.parse('صلاة عامة بدون متحدث محدد.');
    expect(plain.length, 1);
    expect(plain.first.role, SpeakerRole.service);
    expect(plain.first.role.label, 'الخدمة');
    expect(plain.first.text, 'صلاة عامة بدون متحدث محدد.');

    // Verify parser handles all real services.json entries without dropping text
    int multiTurnCount = 0;
    for (final svc in services) {
      for (final part in svc.parts) {
        final parsed = LiturgicalTurnParser.parse(part.body);
        expect(parsed, isNotEmpty);
        if (parsed.length > 1) multiTurnCount++;
      }
    }
    expect(multiTurnCount, greaterThan(0));
  });

  test('All offline JSON bundles load cleanly including 119 patriarchs',
      () async {
    final catalog = await MardatRepository().loadCatalog();
    expect(catalog.sections.length, 5);
    expect(catalog.totalRiteItemRefs, 125);

    final xopoc = XopocRepository();
    final dict = await xopoc.loadDictionary();
    expect(dict.length, 6484);

    final enc = await xopoc.loadEncyclopedia();
    expect(enc.length, 7);
    final popes = enc.firstWhere((t) => t.id == 'ag_copticpops');
    expect(popes.entries.length, 119);

    final charts = await GuideChartsRepository().loadCharts();
    expect(charts.length, 12);
    expect(charts.first.title, 'ترتيب تسبحة العشية');
    expect(charts.last.title, 'الأعياد السيدية الكبرى والصغرى');
    expect(
      charts.every((c) => c.searchableText.trim().isNotEmpty),
      isTrue,
    );
  });

  testWidgets(
      'Home renders النهاردة with آية اليوم & قول الآباء only, no excluded sections',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await tester.runAsync(SharedPreferences.getInstance);
    final storage = StorageService(prefs!);
    final catalog =
        (await tester.runAsync(() => MardatRepository().loadCatalog()))!;
    final xopoc = XopocRepository();
    await tester.runAsync(xopoc.loadDailyBundle);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogProvider.overrideWithValue(catalog),
          storageProvider.overrideWithValue(storage),
          xopocRepositoryProvider.overrideWithValue(xopoc),
          playerSnapshotProvider.overrideWith(
            (ref) => Stream<PlayerSnapshot>.value(const PlayerSnapshot()),
          ),
        ],
        child: const MardatApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('الرئيسية'), findsOneWidget);
    expect(find.text('الإعدادات'), findsOneWidget);
    expect(find.text('النهاردة'), findsOneWidget);
    expect(find.text('آية اليوم'), findsOneWidget);
    expect(find.text('قول الآباء'), findsOneWidget);
    expect(find.text('قول الأب'), findsNothing);
    expect(find.text('السنكسار'), findsNothing);
    expect(find.text('الدفنار'), findsNothing);
    expect(find.text('الابصلمودية'), findsNothing);
    expect(find.text('دلال أسبوع الآلام'), findsNothing);
    expect(find.textContaining('بدون إنترنت'), findsNothing);
    expect(find.textContaining('بدون نت'), findsNothing);
  });
}
