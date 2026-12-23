import 'package:flutter/material.dart';

/// Color tokens adapted from the Figma Weather App UI Design template:
/// Deep starry indigo (#2E335A -> #1C1B33), royal purple sloped cards (#5936B4 -> #362A84),
/// frosted glass sheets (#48319D33), active violet glow (#48319D), and cyan accent (#40CBD8).
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bgTop,
    required this.bgBottom,
    required this.cardStart,
    required this.cardEnd,
    required this.glassFill,
    required this.glassBorder,
    required this.activeAccent,
    required this.cyanAccent,
    required this.ink,
    required this.inkSecondary,
    required this.orbPrimary,
    required this.orbSecondary,
    required this.searchFill,
    required this.isDark,
  });

  final Color bgTop;
  final Color bgBottom;
  final Color cardStart;
  final Color cardEnd;
  final Color glassFill;
  final Color glassBorder;
  final Color activeAccent;
  final Color cyanAccent;
  final Color ink;
  final Color inkSecondary;
  final Color orbPrimary;
  final Color orbSecondary;
  final Color searchFill;
  final bool isDark;

  // Backwards-compatible aliases used by existing components
  Color get background => bgBottom;
  Color get surfaceAlt => glassFill;
  Color get gold => cyanAccent;
  Color get oxblood => const Color(0xFFE07A9A);
  Color get hairline => glassBorder;
  Color get activeTint => activeAccent.withValues(alpha: 0.25);

  /// Primary Figma template look (Dark Starry Indigo + Violet Glass)
  static const dark = AppPalette(
    bgTop: Color(0xFF2E335A),
    bgBottom: Color(0xFF1C1B33),
    cardStart: Color(0xFF5936B4),
    cardEnd: Color(0xFF362A84),
    glassFill: Color(0x3348319D),
    glassBorder: Color(0x33FFFFFF),
    activeAccent: Color(0xFF6A48D7),
    cyanAccent: Color(0xFF40CBD8),
    ink: Color(0xFFFFFFFF),
    inkSecondary: Color(0x99EBEBF5),
    orbPrimary: Color(0x66612FAB),
    orbSecondary: Color(0x553B267B),
    searchFill: Color(0x591C1B33),
    isDark: true,
  );

  /// Soft lavender-daylight counterpart preserving the exact Figma template geometry
  static const light = AppPalette(
    bgTop: Color(0xFFECE9FA),
    bgBottom: Color(0xFFDCD6F7),
    cardStart: Color(0xFF6B46C8),
    cardEnd: Color(0xFF48319D),
    glassFill: Color(0xB3FFFFFF),
    glassBorder: Color(0x3348319D),
    activeAccent: Color(0xFF5936B4),
    cyanAccent: Color(0xFF0E8FA0),
    ink: Color(0xFF1C1B33),
    inkSecondary: Color(0xFF524E73),
    orbPrimary: Color(0x338B6CE8),
    orbSecondary: Color(0x2840CBD8),
    searchFill: Color(0xCCFFFFFF),
    isDark: false,
  );

  @override
  AppPalette copyWith({
    Color? bgTop,
    Color? bgBottom,
    Color? cardStart,
    Color? cardEnd,
    Color? glassFill,
    Color? glassBorder,
    Color? activeAccent,
    Color? cyanAccent,
    Color? ink,
    Color? inkSecondary,
    Color? orbPrimary,
    Color? orbSecondary,
    Color? searchFill,
    bool? isDark,
  }) {
    return AppPalette(
      bgTop: bgTop ?? this.bgTop,
      bgBottom: bgBottom ?? this.bgBottom,
      cardStart: cardStart ?? this.cardStart,
      cardEnd: cardEnd ?? this.cardEnd,
      glassFill: glassFill ?? this.glassFill,
      glassBorder: glassBorder ?? this.glassBorder,
      activeAccent: activeAccent ?? this.activeAccent,
      cyanAccent: cyanAccent ?? this.cyanAccent,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      orbPrimary: orbPrimary ?? this.orbPrimary,
      orbSecondary: orbSecondary ?? this.orbSecondary,
      searchFill: searchFill ?? this.searchFill,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      bgTop: Color.lerp(bgTop, other.bgTop, t)!,
      bgBottom: Color.lerp(bgBottom, other.bgBottom, t)!,
      cardStart: Color.lerp(cardStart, other.cardStart, t)!,
      cardEnd: Color.lerp(cardEnd, other.cardEnd, t)!,
      glassFill: Color.lerp(glassFill, other.glassFill, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      activeAccent: Color.lerp(activeAccent, other.activeAccent, t)!,
      cyanAccent: Color.lerp(cyanAccent, other.cyanAccent, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      orbPrimary: Color.lerp(orbPrimary, other.orbPrimary, t)!,
      orbSecondary: Color.lerp(orbSecondary, other.orbSecondary, t)!,
      searchFill: Color.lerp(searchFill, other.searchFill, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension PaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.dark;
}

class AppTheme {
  static const String uiFont = 'IBMPlexSansArabic';
  static const String chantFont = 'NotoNaskhArabic';

  static const double pageMargin = 20.0;
  static const Duration fadeDuration = Duration(milliseconds: 180);

  static ThemeData light() => _build(AppPalette.light, Brightness.light);
  static ThemeData dark() => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final baseScheme = ColorScheme(
      brightness: brightness,
      primary: p.activeAccent,
      onPrimary: Colors.white,
      secondary: p.cyanAccent,
      onSecondary: Colors.white,
      error: const Color(0xFFFF6B8A),
      onError: Colors.white,
      surface: p.bgBottom,
      onSurface: p.ink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: p.bgBottom,
      fontFamily: uiFont,
      dividerColor: p.glassBorder,
      dividerTheme: DividerThemeData(
        color: p.glassBorder,
        thickness: 1,
        space: 1,
      ),
      textTheme: TextTheme(
        displaySmall: TextStyle(
          fontFamily: uiFont,
          fontSize: 30,
          fontWeight: FontWeight.w700,
          color: p.ink,
          height: 1.25,
        ),
        headlineMedium: TextStyle(
          fontFamily: uiFont,
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: p.ink,
          height: 1.35,
        ),
        titleLarge: TextStyle(
          fontFamily: uiFont,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: p.ink,
          height: 1.4,
        ),
        titleMedium: TextStyle(
          fontFamily: uiFont,
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: p.ink,
          height: 1.45,
        ),
        bodyLarge: TextStyle(
          fontFamily: uiFont,
          fontSize: 16,
          fontWeight: FontWeight.w400,
          color: p.ink,
          height: 1.6,
        ),
        bodyMedium: TextStyle(
          fontFamily: uiFont,
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: p.inkSecondary,
          height: 1.55,
        ),
        labelLarge: TextStyle(
          fontFamily: uiFont,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: p.ink,
        ),
        labelSmall: TextStyle(
          fontFamily: uiFont,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: p.inkSecondary,
        ),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 3,
        activeTrackColor: p.cyanAccent,
        inactiveTrackColor: p.glassBorder,
        thumbColor: Colors.white,
        overlayColor: p.cyanAccent.withValues(alpha: 0.2),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
      ),
      extensions: [p],
    );
  }

  /// Chant text style in Noto Naskh Arabic: 20 / 23 / 26 sp with 1.9 line height.
  static TextStyle chantTextStyle(
    BuildContext context, {
    required int sizeStep,
    bool isCopticTranslit = false,
  }) {
    final p = context.palette;
    final double baseSize = switch (sizeStep) {
      0 => 20.0,
      2 => 26.0,
      _ => 23.0,
    };
    return TextStyle(
      fontFamily: chantFont,
      fontSize: isCopticTranslit ? baseSize - 2.0 : baseSize,
      fontWeight: FontWeight.w400,
      height: 1.9,
      color: isCopticTranslit ? p.inkSecondary : p.ink,
    );
  }
}
