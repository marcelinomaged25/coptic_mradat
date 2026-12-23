import 'numerals.dart';

/// Offline Coptic calendar conversion (Alexandrian calendar).
/// Coptic year starts Sept 11, or Sept 12 when the following Gregorian year is a leap year.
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

  String get monthNameAr => monthNamesAr[(monthIndex - 1).clamp(0, 12)];

  /// e.g. `01tout01`, `04koiak14`, `13pikogi05`
  String get synaxariumCode {
    final mm = monthIndex.toString().padLeft(2, '0');
    final dd = day.toString().padLeft(2, '0');
    final slug = monthCodes[(monthIndex - 1).clamp(0, 12)];
    return '$mm$slug$dd';
  }

  /// e.g. `defnar_01tout01`
  String get defnarCode => 'defnar_$synaxariumCode';

  /// Formatted in Arabic with Arabic-Indic numerals, e.g. `١٤ كيهك ١٧٤٣ ش`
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

  static bool _isGregorianLeap(int year) {
    return (year % 4 == 0 && year % 100 != 0) || (year % 400 == 0);
  }

  /// Converts a local Gregorian [DateTime] into its exact Coptic calendar date.
  static CopticDate fromGregorian(DateTime date) {
    final gYear = date.year;
    final gDate = DateTime.utc(gYear, date.month, date.day);

    final newYearDayThisYear = _isGregorianLeap(gYear + 1) ? 12 : 11;
    final copticNewYearThisYear = DateTime.utc(gYear, 9, newYearDayThisYear);

    late final DateTime copticYearStart;
    late final int copticYear;

    if (!gDate.isBefore(copticNewYearThisYear)) {
      copticYearStart = copticNewYearThisYear;
      copticYear = gYear - 283;
    } else {
      final prevNewYearDay = _isGregorianLeap(gYear) ? 12 : 11;
      copticYearStart = DateTime.utc(gYear - 1, 9, prevNewYearDay);
      copticYear = gYear - 284;
    }

    final diffDays = gDate.difference(copticYearStart).inDays.clamp(0, 365);
    final monthIndex = (diffDays ~/ 30) + 1; // 1..13
    final day = (diffDays % 30) + 1; // 1..30 (or 1..6 in month 13)

    return CopticDate(
      year: copticYear,
      monthIndex: monthIndex.clamp(1, 13),
      day: day,
      dayOfYear: diffDays,
    );
  }
}
