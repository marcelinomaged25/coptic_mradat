import 'package:flutter/material.dart';

/// Color tokens from the Figma Community "Coptic Learning App" design (1577060088455893175):
/// Warm parchment (#F5F1E8), pure white cards (#FFFFFF), liturgical gold (#D4AF37),
/// soft sky blue (#A7C7E7 / #8BB4D9), sandstone beige (#E8D7C3), and deep charcoal-brown ink (#2C2416).
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bgCanvas,
    required this.cardSurface,
    required this.gold,
    required this.goldDark,
    required this.skyBlue,
    required this.skyBlueDark,
    required this.sandstone,
    required this.sandstoneDark,
    required this.creamTint,
    required this.ink,
    required this.inkSecondary,
    required this.border,
    required this.shadowColor,
    required this.isDark,
  });

  final Color bgCanvas;
  final Color cardSurface;
  final Color gold;
  final Color goldDark;
  final Color skyBlue;
  final Color skyBlueDark;
  final Color sandstone;
  final Color sandstoneDark;
  final Color creamTint;
  final Color ink;
  final Color inkSecondary;
  final Color border;
  final Color shadowColor;
  final bool isDark;

  // Semantic aliases so every screen stays cohesive without breaking references
  Color get background => bgCanvas;
  Color get bgTop => bgCanvas;
  Color get bgBottom => bgCanvas;
  Color get surfaceAlt => creamTint;
  Color get cardStart => gold;
  Color get cardEnd => goldDark;
  Color get glassFill => cardSurface;
  Color get glassBorder => border;
  Color get activeAccent => gold;
  Color get cyanAccent => goldDark;
  Color get oxblood => const Color(0xFFB24A3E);
  Color get hairline => border;
  Color get searchFill => isDark ? const Color(0xFF2B241B) : Colors.white;
  Color get activeTint => gold.withValues(alpha: 0.14);

  /// Primary Figma template look: Warm Parchment, Liturgical Gold & Sky Blue
  static const light = AppPalette(
    bgCanvas: Color(0xFFF5F1E8),
    cardSurface: Color(0xFFFFFFFF),
    gold: Color(0xFFD4AF37),
    goldDark: Color(0xFFB59024),
    skyBlue: Color(0xFFA7C7E7),
    skyBlueDark: Color(0xFF8BB4D9),
    sandstone: Color(0xFFE8D7C3),
    sandstoneDark: Color(0xFFD4C4B0),
    creamTint: Color(0xFFEDE6D8),
    ink: Color(0xFF2C2416),
    inkSecondary: Color(0xFF6F6556),
    border: Color(0xFFE6DEC9),
    shadowColor: Color(0x162C2416),
    isDark: false,
  );

  /// Warm dark church-night counterpart preserving gold, sky-blue, and sandstone accents
  static const dark = AppPalette(
    bgCanvas: Color(0xFF17130E),
    cardSurface: Color(0xFF231E17),
    gold: Color(0xFFD4AF37),
    goldDark: Color(0xFFE2C15A),
    skyBlue: Color(0xFF5D84AB),
    skyBlueDark: Color(0xFF476B8F),
    sandstone: Color(0xFF3E3429),
    sandstoneDark: Color(0xFF2F271F),
    creamTint: Color(0xFF2B241C),
    ink: Color(0xFFF5F1E8),
    inkSecondary: Color(0xFFB6AB9A),
    border: Color(0xFF383026),
    shadowColor: Color(0x33000000),
    isDark: true,
  );

  @override
  AppPalette copyWith({
    Color? bgCanvas,
    Color? cardSurface,
    Color? gold,
    Color? goldDark,
    Color? skyBlue,
    Color? skyBlueDark,
    Color? sandstone,
    Color? sandstoneDark,
    Color? creamTint,
    Color? ink,
    Color? inkSecondary,
    Color? border,
    Color? shadowColor,
    bool? isDark,
  }) {
    return AppPalette(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      cardSurface: cardSurface ?? this.cardSurface,
      gold: gold ?? this.gold,
      goldDark: goldDark ?? this.goldDark,
      skyBlue: skyBlue ?? this.skyBlue,
      skyBlueDark: skyBlueDark ?? this.skyBlueDark,
      sandstone: sandstone ?? this.sandstone,
      sandstoneDark: sandstoneDark ?? this.sandstoneDark,
      creamTint: creamTint ?? this.creamTint,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      border: border ?? this.border,
      shadowColor: shadowColor ?? this.shadowColor,
      isDark: isDark ?? this.isDark,
    );
  }

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return AppPalette(
      bgCanvas: Color.lerp(bgCanvas, other.bgCanvas, t)!,
      cardSurface: Color.lerp(cardSurface, other.cardSurface, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldDark: Color.lerp(goldDark, other.goldDark, t)!,
      skyBlue: Color.lerp(skyBlue, other.skyBlue, t)!,
      skyBlueDark: Color.lerp(skyBlueDark, other.skyBlueDark, t)!,
      sandstone: Color.lerp(sandstone, other.sandstone, t)!,
      sandstoneDark: Color.lerp(sandstoneDark, other.sandstoneDark, t)!,
      creamTint: Color.lerp(creamTint, other.creamTint, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      border: Color.lerp(border, other.border, t)!,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
      isDark: t < 0.5 ? isDark : other.isDark,
    );
  }
}

extension PaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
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
      primary: p.gold,
      onPrimary: Colors.white,
      secondary: p.skyBlue,
      onSecondary: p.ink,
      error: p.oxblood,
      onError: Colors.white,
      surface: p.cardSurface,
      onSurface: p.ink,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: baseScheme,
      scaffoldBackgroundColor: p.bgCanvas,
      fontFamily: uiFont,
      dividerColor: p.border,
      dividerTheme: DividerThemeData(
        color: p.border,
        thickness: 1,
        space: 1,
      ),
      textTheme: TextTheme(
        displaySmall: TextStyle(
          fontFamily: uiFont,
          fontSize: 28,
          fontWeight: FontWeight.w700,
          color: p.ink,
          height: 1.28,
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
        trackHeight: 3.5,
        activeTrackColor: p.gold,
        inactiveTrackColor: p.creamTint,
        thumbColor: p.gold,
        overlayColor: p.gold.withValues(alpha: 0.18),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6.5),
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
