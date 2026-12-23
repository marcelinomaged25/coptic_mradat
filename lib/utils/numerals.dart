/// Numeral and duration formatting helpers.
/// Rule: Arabic-Indic numerals (١ ٢ ٣) in rite lists & counts;
/// Latin numerals ONLY for durations, timers, and playback speeds.
library;

const _arabicIndicDigits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

String toArabicIndic(int value) {
  final str = value.toString();
  final buf = StringBuffer();
  for (final codeUnit in str.codeUnits) {
    if (codeUnit >= 48 && codeUnit <= 57) {
      buf.write(_arabicIndicDigits[codeUnit - 48]);
    } else {
      buf.writeCharCode(codeUnit);
    }
  }
  return buf.toString();
}

/// Formats seconds as Latin `m:ss` (e.g. `1:40`, `0:06`).
String formatDurationLatin(Duration d) {
  final totalSeconds = d.inSeconds < 0 ? 0 : d.inSeconds;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

/// Formats a total duration in seconds as Latin minutes/seconds (e.g. `14:06`).
String formatSecondsLatin(int seconds) {
  return formatDurationLatin(Duration(seconds: seconds));
}

/// Formats total section duration as Latin minutes (e.g. `14.1 دقيقة` or `14:06`).
String formatSectionMinutesLatin(int totalSeconds) {
  final mins = (totalSeconds / 60.0);
  return '${mins.toStringAsFixed(1)} د';
}

/// Formats speed label in Latin numerals (e.g. `1×`, `0.75×`, `1.25×`).
String formatSpeedLatin(double speed) {
  if (speed == 1.0) return '1×';
  if (speed == 0.75) return '0.75×';
  if (speed == 1.25) return '1.25×';
  return '${speed.toStringAsFixed(2)}×';
}
