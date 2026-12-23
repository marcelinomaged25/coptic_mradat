import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Custom geometric SVG icon set inspired by the Coptic cross and liturgical censer.
/// Zero Material icons in primary navigation and player controls.
class CopticIcon extends StatelessWidget {
  const CopticIcon(
    this.svg, {
    super.key,
    this.size = 22,
    this.color,
  });

  final String svg;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final resolvedColor = color ?? IconTheme.of(context).color ?? Colors.black;
    return SvgPicture.string(
      svg,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(resolvedColor, BlendMode.srcIn),
    );
  }
}

class CopticSvgs {
  /// Coptic cross with trefoil-inspired flared ends (Home / البداية)
  static const String copticCross = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M12 2.5V21.5M2.5 12H21.5" stroke="currentColor" stroke-width="1.6" stroke-linecap="square"/>
  <path d="M9.5 4.2L12 2.5L14.5 4.2M9.5 19.8L12 21.5L14.5 19.8M4.2 9.5L2.5 12L4.2 14.5M19.8 9.5L21.5 12L19.8 14.5" stroke="currentColor" stroke-width="1.3" stroke-linecap="round" stroke-linejoin="round"/>
  <circle cx="12" cy="12" r="2.2" fill="none" stroke="currentColor" stroke-width="1.4"/>
</svg>
''';

  /// Liturgical censer (الشورية) suspended by three chains (Rites / المردات)
  static const String censer = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <circle cx="12" cy="3.2" r="1.4" stroke="currentColor" stroke-width="1.4"/>
  <path d="M12 4.6V13.5M10.8 4.4L6.8 13.5M13.2 4.4L17.2 13.5" stroke="currentColor" stroke-width="1.2" stroke-linecap="round"/>
  <path d="M5.5 13.5H18.5C18.2 17.2 15.6 19.2 12 19.2C8.4 19.2 5.8 17.2 5.5 13.5Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
  <path d="M9.2 21.2H14.8M12 19.2V21.2" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
</svg>
''';

  /// Liturgical scroll / diptych book (دليل الشماس)
  static const String scroll = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M5 4.5H16.5C17.9 4.5 19 5.6 19 7V19.5H7.5C6.1 19.5 5 18.4 5 17V4.5Z" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
  <path d="M9 8.5H15M9 12H15M9 15.5H12.5" stroke="currentColor" stroke-width="1.4" stroke-linecap="round"/>
</svg>
''';

  /// Minimal geometric rosette / settings dial (الإعدادات)
  static const String settings = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <circle cx="12" cy="12" r="3.2" stroke="currentColor" stroke-width="1.5"/>
  <circle cx="12" cy="12" r="7.2" stroke="currentColor" stroke-width="1.3" stroke-dasharray="2.8 2.4"/>
  <path d="M12 2.4V4.8M12 19.2V21.6M2.4 12H4.8M19.2 12H21.6" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
</svg>
''';

  /// Sharp inline play triangle (pointing left in RTL? No, media play triangle universally points right)
  static const String play = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M7.5 5L19 12L7.5 19V5Z" fill="currentColor"/>
</svg>
''';

  /// Pause two crisp vertical bars
  static const String pause = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <rect x="6.5" y="5" width="3.4" height="14" fill="currentColor"/>
  <rect x="14.1" y="5" width="3.4" height="14" fill="currentColor"/>
</svg>
''';

  /// Next track (visual right-pointing chevron + bar; flip in RTL where needed)
  static const String next = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M6 6L14.5 12L6 18V6Z" fill="currentColor"/>
  <rect x="16.5" y="6" width="2" height="12" fill="currentColor"/>
</svg>
''';

  /// Previous track
  static const String previous = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M18 6L9.5 12L18 18V6Z" fill="currentColor"/>
  <rect x="5.5" y="6" width="2" height="12" fill="currentColor"/>
</svg>
''';

  /// Repeat-one loop
  static const String repeatOne = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M17 4L20 7L17 10" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M4 11V9C4 7.9 4.9 7 6 7H19.5" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/>
  <path d="M7 20L4 17L7 14" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
  <path d="M20 13V15C20 16.1 19.1 17 18 17H4.5" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/>
  <path d="M12.3 9.8V14.4M11.2 10.6L12.3 9.8" stroke="currentColor" stroke-width="1.5" stroke-linecap="round"/>
</svg>
''';

  /// Hourglass / Sleep timer
  static const String timer = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M6 3.5H18M6 20.5H18" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/>
  <path d="M7.5 3.5V7C7.5 9.2 10 11 12 12C10 13 7.5 14.8 7.5 17V20.5M16.5 3.5V7C16.5 9.2 14 11 12 12C14 13 16.5 14.8 16.5 17V20.5" stroke="currentColor" stroke-width="1.5" stroke-linejoin="round"/>
</svg>
''';

  /// Ribbon bookmark (outline) for Favourites
  static const String bookmarkOutline = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M6.5 4H17.5V20.5L12 16.8L6.5 20.5V4Z" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/>
</svg>
''';

  /// Ribbon bookmark (filled) for Favourites
  static const String bookmarkFilled = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M6.5 4H17.5V20.5L12 16.8L6.5 20.5V4Z" fill="currentColor" stroke="currentColor" stroke-width="1.6" stroke-linejoin="round"/>
</svg>
''';

  /// Search lens
  static const String search = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <circle cx="10.8" cy="10.8" r="6.3" stroke="currentColor" stroke-width="1.6"/>
  <path d="M15.6 15.6L20 20" stroke="currentColor" stroke-width="1.7" stroke-linecap="round"/>
</svg>
''';

  /// RTL back arrow (points right ->)
  static const String backRtl = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M5 12H19M13.5 6.5L19 12L13.5 17.5" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  /// RTL forward chevron (points left <)
  static const String chevronLeft = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M14.5 6L8.5 12L14.5 18" stroke="currentColor" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  /// Down chevron (collapse full player)
  static const String chevronDown = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M6 9.5L12 15.5L18 9.5" stroke="currentColor" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''';

  /// Close X
  static const String close = '''
<svg viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
  <path d="M6 6L18 18M18 6L6 18" stroke="currentColor" stroke-width="1.6" stroke-linecap="round"/>
</svg>
''';
}
