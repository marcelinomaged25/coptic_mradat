import 'package:flutter/material.dart';

/// "Ink and gold leaf" color tokens for light (warm parchment) and dark (deep ink).
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.background,
    required this.surfaceAlt,
    required this.ink,
    required this.inkSecondary,
    required this.gold,
    required this.oxblood,
    required this.hairline,
    required this.activeTint,
  });

  final Color background;
  final Color surfaceAlt;
  final Color ink;
  final Color inkSecondary;
  final Color gold;
  final Color oxblood;
  final Color hairline;
  final Color activeTint;

  static const light = AppPalette(
    background: Color(0xFFF6F1E6),
    surfaceAlt: Color(0xFFEFE9DB),
    ink: Color(0xFF101828),
    inkSecondary: Color(0xFF5B6472),
    gold: Color(0xFFB8912F),
    oxblood: Color(0xFF8C2F2F),
    hairline: Color(0x14101828), // 8% ink
    activeTint: Color(0x0FB8912F), // subtle 6% gold wash for active row
  );

  static const dark = AppPalette(
    background: Color(0xFF0E1524),
    surfaceAlt: Color(0xFF151E30),
    ink: Color(0xFFF3EFE6),
    inkSecondary: Color(0xFF9DA5B4),
    gold: Color(0xFFC8A143),
    oxblood: Color(0xFFC25454),
    hairline: Color(0x1AF6F1E6), // 10% warm parchment
    activeTint: Color(0x14C8A143),
  );

  @override
  AppPalette copyWith({
    Color? background,
    Color? surfaceAlt,
    Color? ink,
    Color? inkSecondary,
    Color? gold,
    Color? oxblood,
    Color? hairline,
    Color? activeTint,
  }) {
    return AppPalette(
      background: background ?? this.background,
      surfaceAlt: surfaceAlt ?? this.surfaceAlt,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      gold: gold ?? this.gold,
      oxblood: oxblood ?? this.oxblood,
      hairline: hairline ?? this.hairline,
      activeTint: activeTint ?? this.activeTint,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      background: Color.lerp(background, other.background, t)!,
      surfaceAlt: Color.lerp(surfaceAlt, other.surfaceAlt, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      oxblood: Color.lerp(oxblood, other.oxblood, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      activeTint: Color.lerp(activeTint, other.activeTint, t)!,
    );
  }
}

extension PaletteContext on BuildContext {
  AppPalette get palette => Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}

class AppTheme {
  static const String uiFont = 'IBMPlexSansArabic';
  static const String chantFont = 'NotoNaskhArabic';

  static const double pageMargin = 20.0;
  static const Duration fadeDuration = Duration(milliseconds: 150);

  static ThemeData light() => _build(AppPalette.light, Brightness.light);
  static ThemeData dark() => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final baseScheme = ColorScheme(
      brightness: brightness,
      primary: p.gold,
      onPrimary: p.background,
      secondary: p.oxblood,
      onSecondary: p.background,
      error: p.oxblood,
      onError: p.background,
      surface: p.background,
      onSurface: p.ink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: p.background,
      fontFamily: uiFont,
      splashFactory: NoSplash.splashFactory,
      highlightColor: p.activeTint,
      hoverColor: p.activeTint,
      dividerColor: p.hairline,
      dividerTheme: DividerThemeData(
        color: p.hairline,
        thickness: 1,
        space: 1,
      ),
      textTheme: TextTheme(
        displaySmall: TextStyle(
          fontFamily: uiFont,
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: p.ink,
          height: 1.3,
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
        trackHeight: 2,
        activeTrackColor: p.gold,
        inactiveTrackColor: p.hairline,
        thumbColor: p.gold,
        overlayColor: p.gold.withValues(alpha: 0.14),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 5.5),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 16),
      ),
      extensions: [p],
    );
  }

  /// Chant text style in Noto Naskh Arabic: 22-24sp base (3 user steps) with 1.9 line height.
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
