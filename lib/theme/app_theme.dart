import 'package:flutter/material.dart';

/// Color tokens from the Figma "Mobile eCommerce Clothing Store App Design" Styleguide (404:328):
/// 01: #292526 (Deep Espresso Charcoal — primary dark buttons, active pills, floating capsule nav)
/// 02: #787676 (Warm Medium Gray — secondary text & captions)
/// 03: #A3A1A2 (Soft Gray — hints & subtle icons)
/// 04: #F2F2F2 (Crisp Off-White — tinted surfaces & chips)
/// 05: #121111 (Obsidian Black — bold headings)
/// Canvas: #FFFFFF (Pure Crisp White)
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.bgCanvas,
    required this.cardSurface,
    required this.primaryDark,
    required this.gold,
    required this.goldDark,
    required this.skyBlue,
    required this.skyBlueDark,
    required this.sandstone,
    required this.sandstoneDark,
    required this.creamTint,
    required this.ink,
    required this.inkSecondary,
    required this.inkMuted,
    required this.border,
    required this.shadowColor,
    required this.isDark,
  });

  final Color bgCanvas;
  final Color cardSurface;
  final Color primaryDark;
  final Color gold;
  final Color goldDark;
  final Color skyBlue;
  final Color skyBlueDark;
  final Color sandstone;
  final Color sandstoneDark;
  final Color creamTint;
  final Color ink;
  final Color inkSecondary;
  final Color inkMuted;
  final Color border;
  final Color shadowColor;
  final bool isDark;

  Color get background => bgCanvas;
  Color get bgTop => isDark ? const Color(0xFF28164A) : const Color(0xFFF0EAF9);
  Color get bgBottom => isDark ? const Color(0xFF130B24) : const Color(0xFFF7F4FC);
  Color get surfaceAlt => creamTint;
  Color get cardStart => isDark ? const Color(0xFF3A2264) : const Color(0xFF2C194F);
  Color get cardEnd => isDark ? const Color(0xFF241540) : const Color(0xFF1A0F31);
  Color get glassFill =>
      isDark ? const Color(0xCC271940) : const Color(0xE6FFFFFF);
  Color get glassBorder =>
      isDark ? const Color(0x40FFFFFF) : const Color(0xFFD9CEE9);
  Color get activeAccent => isDark ? primaryDark : primaryDark;
  Color get onPrimaryDark => Colors.white;
  Color get onActiveAccent => Colors.white;
  Color get cyanAccent => isDark ? const Color(0xFFA78BFA) : primaryDark;
  Color get oxblood => isDark ? const Color(0xFFFF6B7B) : const Color(0xFF8C2F2F);
  Color get hairline => border;
  Color get searchFill =>
      isDark ? const Color(0xB3281A42) : const Color(0xFFFFFFFF);
  Color get activeTint => primaryDark.withValues(alpha: isDark ? 0.20 : 0.10);

  static const light = AppPalette(
    bgCanvas: Color(0xFFF5F2FA),
    cardSurface: Color(0xFFFFFFFF),
    primaryDark: Color(0xFF5E35B1),
    gold: Color(0xFFB8912F),
    goldDark: Color(0xFF96731E),
    skyBlue: Color(0xFF7E57C2),
    skyBlueDark: Color(0xFF512DA8),
    sandstone: Color(0xFFECE6F6),
    sandstoneDark: Color(0xFFE0D6F0),
    creamTint: Color(0xFFECE6F6),
    ink: Color(0xFF1A102B),
    inkSecondary: Color(0xFF5B4F70),
    inkMuted: Color(0xFF827699),
    border: Color(0xFFDDD4EC),
    shadowColor: Color(0x183A1C6B),
    isDark: false,
  );

  static const dark = AppPalette(
    bgCanvas: Color(0xFF1A0F2E),
    cardSurface: Color(0xFF281942),
    primaryDark: Color(0xFF9765FF),
    gold: Color(0xFFE2BD62),
    goldDark: Color(0xFFF2D485),
    skyBlue: Color(0xFF7B61FF),
    skyBlueDark: Color(0xFF5A3DB8),
    sandstone: Color(0xFF332152),
    sandstoneDark: Color(0xFF24163D),
    creamTint: Color(0xFF332152),
    ink: Color(0xFFFFFFFF),
    inkSecondary: Color(0xFFC5B8DC),
    inkMuted: Color(0xFF9586B3),
    border: Color(0xFF453166),
    shadowColor: Color(0x55080214),
    isDark: true,
  );

  @override
  AppPalette copyWith({
    Color? bgCanvas,
    Color? cardSurface,
    Color? primaryDark,
    Color? gold,
    Color? goldDark,
    Color? skyBlue,
    Color? skyBlueDark,
    Color? sandstone,
    Color? sandstoneDark,
    Color? creamTint,
    Color? ink,
    Color? inkSecondary,
    Color? inkMuted,
    Color? border,
    Color? shadowColor,
    bool? isDark,
  }) {
    return AppPalette(
      bgCanvas: bgCanvas ?? this.bgCanvas,
      cardSurface: cardSurface ?? this.cardSurface,
      primaryDark: primaryDark ?? this.primaryDark,
      gold: gold ?? this.gold,
      goldDark: goldDark ?? this.goldDark,
      skyBlue: skyBlue ?? this.skyBlue,
      skyBlueDark: skyBlueDark ?? this.skyBlueDark,
      sandstone: sandstone ?? this.sandstone,
      sandstoneDark: sandstoneDark ?? this.sandstoneDark,
      creamTint: creamTint ?? this.creamTint,
      ink: ink ?? this.ink,
      inkSecondary: inkSecondary ?? this.inkSecondary,
      inkMuted: inkMuted ?? this.inkMuted,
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
      primaryDark: Color.lerp(primaryDark, other.primaryDark, t)!,
      gold: Color.lerp(gold, other.gold, t)!,
      goldDark: Color.lerp(goldDark, other.goldDark, t)!,
      skyBlue: Color.lerp(skyBlue, other.skyBlue, t)!,
      skyBlueDark: Color.lerp(skyBlueDark, other.skyBlueDark, t)!,
      sandstone: Color.lerp(sandstone, other.sandstone, t)!,
      sandstoneDark: Color.lerp(sandstoneDark, other.sandstoneDark, t)!,
      creamTint: Color.lerp(creamTint, other.creamTint, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkSecondary: Color.lerp(inkSecondary, other.inkSecondary, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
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
  static const Duration fadeDuration = Duration(milliseconds: 160);

  static ThemeData light() => _build(AppPalette.light, Brightness.light);
  static ThemeData dark() => _build(AppPalette.dark, Brightness.dark);

  static ThemeData _build(AppPalette p, Brightness brightness) {
    final baseScheme = ColorScheme(
      brightness: brightness,
      primary: p.primaryDark,
      onPrimary: p.isDark ? const Color(0xFF121111) : Colors.white,
      secondary: p.gold,
      onSecondary: Colors.white,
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
          fontSize: 26,
          fontWeight: FontWeight.w700,
          color: p.ink,
          height: 1.25,
        ),
        headlineMedium: TextStyle(
          fontFamily: uiFont,
          fontSize: 21,
          fontWeight: FontWeight.w700,
          color: p.ink,
          height: 1.35,
        ),
        titleLarge: TextStyle(
          fontFamily: uiFont,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: p.ink,
          height: 1.4,
        ),
        titleMedium: TextStyle(
          fontFamily: uiFont,
          fontSize: 15,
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
        activeTrackColor: p.primaryDark,
        inactiveTrackColor: p.border,
        thumbColor: p.primaryDark,
        overlayColor: p.primaryDark.withValues(alpha: 0.14),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 15),
      ),
      extensions: [p],
    );
  }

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
