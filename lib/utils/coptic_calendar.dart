import 'numerals.dart';

class LiturgicalEvent {
  const LiturgicalEvent({
    required this.title,
    required this.copticDate,
    required this.gregorianDate,
    required this.isFast,
  });

  final String title;
  final CopticDate copticDate;
  final DateTime gregorianDate;
  final bool isFast;
}

/// Offline Coptic calendar engine (Alexandrian calendar + Orthodox Easter Abqti computus).
class CopticDate {
  const CopticDate({
    required this.year,
    required this.monthIndex, // 1..13
    required this.day, // 1..30 (or 1..6 for month 13)
    required this.dayOfYear, // 0..365
  });

  final int year;
  final int monthIndex;
  final int day;
  final int dayOfYear;

  static const List<String> monthNamesAr = [
    'توت',
    'بابة',
    'هاتور',
    'كيهك',
    'طوبة',
    'أمشير',
    'برمهات',
    'برمودة',
    'بشنس',
    'بؤونة',
    'أبيب',
    'مسرى',
    'النسئ',
  ];

  static const List<String> monthCodes = [
    'tout',
    'paopi',
    'hathor',
    'koiak',
    'tobi',
    'meshir',
    'paremhat',
    'paremoude',
    'pashons',
    'paoni',
    'epip',
    'mesori',
    'pikogi',
  ];

  static const List<String> gregorianMonthsAr = [
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  String get monthNameAr => monthNamesAr[(monthIndex - 1).clamp(0, 12)];

  String get synaxariumCode {
    final mm = monthIndex.toString().padLeft(2, '0');
    final dd = day.toString().padLeft(2, '0');
    final slug = monthCodes[(monthIndex - 1).clamp(0, 12)];
    return '$mm$slug$dd';
  }

  String get defnarCode => 'defnar_$synaxariumCode';

  /// e.g. `١٤ كيهك ١٧٤٣ ش`
  String get formattedAr =>
      '${toArabicIndic(day)} $monthNameAr ${toArabicIndic(year)} ش';

  String toStorageString() => '$year:$monthIndex:$day:$dayOfYear';

  static CopticDate? tryParseStorage(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final parts = raw.split(':');
    if (parts.length != 4) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    final doy = int.tryParse(parts[3]);
    if (y == null || m == null || d == null || doy == null) return null;
    return CopticDate(year: y, monthIndex: m, day: d, dayOfYear: doy);
  }

  static bool isGregorianLeap(int year) {
    return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
  }

  /// A Coptic year is leap (6 days in النسئ) when (copticYear % 4 == 3).
  static bool isCopticLeap(int copticYear) => (copticYear % 4) == 3;

  static int daysInCopticMonth(int copticYear, int monthIndex) {
    if (monthIndex < 13) return 30;
    return isCopticLeap(copticYear) ? 6 : 5;
  }

  /// Converts a local Gregorian [DateTime] into its exact Coptic calendar date.
  static CopticDate fromGregorian(DateTime date) {
    final gYear = date.year;
    final gDate = DateTime.utc(gYear, date.month, date.day);

    final newYearDayThisYear = isGregorianLeap(gYear + 1) ? 12 : 11;
    final copticNewYearThisYear = DateTime.utc(gYear, 9, newYearDayThisYear);

    late final DateTime copticYearStart;
    late final int copticYear;

    if (!gDate.isBefore(copticNewYearThisYear)) {
      copticYearStart = copticNewYearThisYear;
      copticYear = gYear - 283;
    } else {
      final prevNewYearDay = isGregorianLeap(gYear) ? 12 : 11;
      copticYearStart = DateTime.utc(gYear - 1, 9, prevNewYearDay);
      copticYear = gYear - 284;
    }

    final diffDays = gDate.difference(copticYearStart).inDays.clamp(0, 365);
    final monthIndex = (diffDays ~/ 30) + 1; // 1..13
    final day = (diffDays % 30) + 1;

    return CopticDate(
      year: copticYear,
      monthIndex: monthIndex.clamp(1, 13),
      day: day,
      dayOfYear: diffDays,
    );
  }

  /// Converts a Coptic date back to its exact Gregorian [DateTime] (UTC midnight).
  DateTime toGregorian() {
    final gYearStart = year + 283;
    final newYearDay = isGregorianLeap(gYearStart + 1) ? 12 : 11;
    final start = DateTime.utc(gYearStart, 9, newYearDay);
    final offset = (monthIndex - 1) * 30 + (day - 1);
    return start.add(Duration(days: offset));
  }

  static CopticDate create(int year, int monthIndex, int day) {
    final m = monthIndex.clamp(1, 13);
    final maxD = daysInCopticMonth(year, m);
    final d = day.clamp(1, maxD);
    final doy = (m - 1) * 30 + (d - 1);
    return CopticDate(year: year, monthIndex: m, day: d, dayOfYear: doy);
  }

  /// Alexandrian / Orthodox Easter computus (Abqti) for a given Gregorian year.
  static DateTime orthodoxEasterGregorian(int gregorianYear) {
    final a = gregorianYear % 4;
    final b = gregorianYear % 7;
    final c = gregorianYear % 19;
    final d = (19 * c + 15) % 30;
    final e = (2 * a + 4 * b - d + 34) % 7;
    final julianMonth = (d + e + 114) ~/ 31; // 3 = March, 4 = April
    final julianDay = ((d + e + 114) % 31) + 1;
    final julianToGregorianOffset =
        (gregorianYear ~/ 100) - (gregorianYear ~/ 400) - 2;
    return DateTime.utc(gregorianYear, julianMonth, julianDay)
        .add(Duration(days: julianToGregorianOffset));
  }

  static String formatGregorianAr(DateTime d) {
    return '${toArabicIndic(d.day)} ${gregorianMonthsAr[d.month - 1]} ${toArabicIndic(d.year)} م';
  }

  /// Returns the major fixed and movable feasts & fasts for [copticYear], sorted chronologically.
  static List<LiturgicalEvent> feastsAndFastsForCopticYear(int copticYear) {
    final events = <LiturgicalEvent>[];

    void addFixed(String title, int month, int day, {bool isFast = false}) {
      final cd = CopticDate.create(copticYear, month, day);
      events.add(LiturgicalEvent(
        title: title,
        copticDate: cd,
        gregorianDate: cd.toGregorian(),
        isFast: isFast,
      ));
    }

    void addMovable(String title, DateTime gDate, {bool isFast = false}) {
      events.add(LiturgicalEvent(
        title: title,
        copticDate: CopticDate.fromGregorian(gDate),
        gregorianDate: gDate,
        isFast: isFast,
      ));
    }

    // Fixed Coptic feasts & fasts
    addFixed('عيد النيروز (رأس السنة القبطية)', 1, 1);
    addFixed('عيد الصليب المجيد', 1, 17);
    addFixed('بداية صوم الميلاد المجيد', 3, 16, isFast: true);
    addFixed('عيد الميلاد المجيد', 4, 29);
    addFixed('عيد الختان المجيد', 5, 6);
    addFixed('عيد الغطاس المجيد', 5, 11);
    addFixed('عيد عرس قانا الجليل', 5, 13);
    addFixed('عيد دخول السيد المسيح الهيكل', 6, 8);
    addFixed('عيد البشارة المجيد', 7, 29);
    addFixed('عيد دخول السيد المسيح أرض مصر', 9, 24);
    addFixed('عيد الرسل القديسين', 11, 5);
    addFixed('بداية صوم السيدة العذراء', 12, 1, isFast: true);
    addFixed('عيد التجلي المجيد', 12, 13);
    addFixed('عيد صعود جسد السيدة العذراء', 12, 16);

    // Movable feasts & fasts from Alexandrian Orthodox Easter (Gregorian year = copticYear + 284)
    final easter = orthodoxEasterGregorian(copticYear + 284);
    addMovable('بداية صوم يونان النبي', easter.subtract(const Duration(days: 69)),
        isFast: true);
    addMovable(
        'بداية الصوم الأربعيني المقدس', easter.subtract(const Duration(days: 55)),
        isFast: true);
    addMovable('أحد الشعانين', easter.subtract(const Duration(days: 7)));
    addMovable('خميس العهد', easter.subtract(const Duration(days: 3)));
    addMovable('الجمعة العظيمة', easter.subtract(const Duration(days: 2)),
        isFast: true);
    addMovable('عيد القيامة المجيد', easter);
    addMovable('أحد توما', easter.add(const Duration(days: 7)));
    addMovable('عيد الصعود المجيد', easter.add(const Duration(days: 39)));
    addMovable('عيد العنصرة (حلول الروح القدس)',
        easter.add(const Duration(days: 49)));
    addMovable('بداية صوم الرسل', easter.add(const Duration(days: 50)),
        isFast: true);

    events.sort((a, b) => a.gregorianDate.compareTo(b.gregorianDate));
    return events;
  }
}
