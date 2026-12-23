import 'dart:ui';

import 'package:coptic_mradat/data/mardat_repository.dart';
import 'package:coptic_mradat/data/xopoc_repository.dart';
import 'package:coptic_mradat/main.dart';
import 'package:coptic_mradat/providers/app_providers.dart';
import 'package:coptic_mradat/services/audio_handler.dart';
import 'package:coptic_mradat/services/storage_service.dart';
import 'package:coptic_mradat/utils/coptic_calendar.dart';
import 'package:coptic_mradat/utils/numerals.dart';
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

  test('Coptic calendar converts Gregorian dates accurately (incl. leap rule)',
      () {
    // 2026 -> 2027 is not leap, so 1 Tout 1743 = Sept 11, 2026
    final newYear2026 = CopticDate.fromGregorian(DateTime(2026, 9, 11));
    expect(newYear2026.year, 1743);
    expect(newYear2026.monthIndex, 1);
    expect(newYear2026.day, 1);
    expect(newYear2026.synaxariumCode, '01tout01');
    expect(newYear2026.defnarCode, 'defnar_01tout01');

    // 2027 -> 2028 IS leap, so 1 Tout 1744 = Sept 12, 2027
    final newYear2027 = CopticDate.fromGregorian(DateTime(2027, 9, 12));
    expect(newYear2027.year, 1744);
    expect(newYear2027.monthIndex, 1);
    expect(newYear2027.day, 1);
  });

  test('mardat.json and all 9 xopoc JSON bundles load cleanly offline',
      () async {
    final catalog = await MardatRepository().loadCatalog();
    expect(catalog.sections.length, 5);
    expect(catalog.totalRiteItemRefs, 125);
    expect(catalog.items.length, 66);
    expect(catalog.topics.length, 9);

    final xopoc = XopocRepository();
    final daily = await xopoc.loadDailyBundle();
    expect(daily.synaxarium.length, 366);
    expect(daily.defnar.length, 366);
    expect(daily.verses.length, 891);
    expect(daily.sayings.length, 1787);

    final dict = await xopoc.loadDictionary();
    expect(dict.length, 6484);
    final sw = Stopwatch()..start();
    final defMatches =
        dict.where((e) => e.defLower.contains('المسيح')).toList();
    sw.stop();
    expect(defMatches.isNotEmpty, isTrue);
    expect(sw.elapsedMilliseconds, lessThan(1000));

    final enc = await xopoc.loadEncyclopedia();
    expect(enc.length, 7);
    expect(enc.where((t) => t.nonEmptyEntries.isNotEmpty).length,
        greaterThanOrEqualTo(4));

    final pw = await xopoc.loadPassionWeek();
    expect(pw.length, 12);

    final abs = await xopoc.loadAbsolemody();
    expect(abs.length, 2);

    final svc = await xopoc.loadServices();
    expect(svc.length, 9);
  });

  testWidgets('Home renders النهاردة, categories, and 2-tab navigation',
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
    expect(find.text('قول الأب'), findsOneWidget);
    expect(find.text('مردات الشماس داخل الهيكل'), findsOneWidget);

    // Scroll down so the sloped card is clearly above the bottom dock
    await tester.drag(find.byType(ListView).first, const Offset(0, -240));
    await tester.pumpAndSettle();

    // Open Rites and verify no play-all button
    await tester.tap(find.text('مردات الشماس داخل الهيكل'));
    await tester.pumpAndSettle();
    expect(find.text('رفع بخور عشية'), findsOneWidget);
    expect(find.text('تشغيل القسم'), findsNothing);

    await tester.tap(find.bySemanticsLabel('رجوع'));
    await tester.pumpAndSettle();

    // Switch to الإعدادات tab
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    expect(find.text('حجم خط المردّات'), findsOneWidget);
  });
}
