import 'dart:ui';

import 'package:coptic_mradat/data/mardat_repository.dart';
import 'package:coptic_mradat/main.dart';
import 'package:coptic_mradat/providers/app_providers.dart';
import 'package:coptic_mradat/services/audio_handler.dart';
import 'package:coptic_mradat/services/storage_service.dart';
import 'package:coptic_mradat/utils/numerals.dart';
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

  test('mardat.json loads all 5 rites (125 refs), 66 unique items, and 9 topics',
      () async {
    final catalog = await MardatRepository().loadCatalog();
    expect(catalog.sections.length, 5);
    expect(catalog.totalRiteItemRefs, 125);
    expect(catalog.items.length, 66);
    expect(catalog.topics.length, 9);

    // Shared item check: epeepros_coptic appears in all 5 rites
    for (final sec in catalog.sections) {
      expect(sec.itemIds.contains('epeepros_coptic'), isTrue);
    }

    // Bug fixes verified:
    expect(
      catalog.itemsById['oshy_sick_coptic']?.title,
      'مرد - أوشية المرضى',
    );
    expect(
      catalog.itemsById['eprosefaksasty_farah']?.bodyAr.isNotEmpty,
      isTrue,
    );
  });

  testWidgets('Home screen renders RTL Arabic categories and switches tabs',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final prefs = await tester.runAsync(SharedPreferences.getInstance);
    final storage = StorageService(prefs!);
    final catalog =
        (await tester.runAsync(() => MardatRepository().loadCatalog()))!;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          catalogProvider.overrideWithValue(catalog),
          storageProvider.overrideWithValue(storage),
          playerSnapshotProvider.overrideWith(
            (ref) => Stream<PlayerSnapshot>.value(const PlayerSnapshot()),
          ),
        ],
        child: const MardatApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('مردات وألحان الشماس'), findsOneWidget);
    expect(find.text('دليل الشماس'), findsOneWidget);
    expect(find.text('متابعة من حيث توقفت'), findsOneWidget);
    expect(find.text('المفضلة'), findsOneWidget);

    // Navigate to المردات tab
    await tester.tap(find.text('المردات'));
    await tester.pumpAndSettle();
    expect(find.text('رفع بخور عشية'), findsOneWidget);
    expect(find.text('رفع بخور باكر'), findsOneWidget);

    // Navigate to الدليل tab
    await tester.tap(find.text('الدليل'));
    await tester.pumpAndSettle();
    expect(find.text('مخططات التسبحة'), findsOneWidget);

    // Navigate to الإعدادات tab
    await tester.tap(find.text('الإعدادات'));
    await tester.pumpAndSettle();
    expect(find.text('حجم خط المردّات'), findsOneWidget);
  });
}
