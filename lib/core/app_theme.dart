import 'package:flutter/material.dart';

import 'app_colors.dart';

/// All the colours that CHANGE between light and dark mode.
/// Every screen asks: context.colors.card, context.colors.text, ...
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  final Color background;   // page
  final Color card;         // white cards (dark blue-grey in dark mode)
  final Color border;
  final Color text;         // titles and main text
  final Color textSoft;     // secondary text
  final Color hint;         // placeholders, inactive tabs
  final Color tile;         // small icon squares, ring background
  final Color accent;       // icons, selected tab, focused field
  final Color primary;      // main buttons
  final Color onPrimary;    // text/icons on main buttons
  final Color hero;         // the big "Hello Gabriella" card
  final Color heroCircle;   // soft circle behind the waving student
  final Color navBar;
  final Color shadow;
  final Color logoBackdrop; // light square behind the QR logo (dark mode only)
  final Color success;
  final Color warning;
  final Color danger;

  const AppPalette({
    required this.background,
    required this.card,
    required this.border,
    required this.text,
    required this.textSoft,
    required this.hint,
    required this.tile,
    required this.accent,
    required this.primary,
    required this.onPrimary,
    required this.hero,
    required this.heroCircle,
    required this.navBar,
    required this.shadow,
    required this.logoBackdrop,
    required this.success,
    required this.warning,
    required this.danger,
  });

  static const light = AppPalette(
    background: Color(0xFFF3F6FA), // "cloud"
    card: Color(0xFFFFFFFF),
    border: Color(0xFFE2E9F0),
    text: Color(0xFF1B2A3A),
    textSoft: Color(0xFF567C8D),
    hint: Color(0xFF93A6B3),
    tile: Color(0xFFE6EEF5),
    accent: Color(0xFF2F4156),
    primary: Color(0xFF2F4156),
    onPrimary: Color(0xFFFFFFFF),
    hero: Color(0xFF2F4156),
    heroCircle: Color(0xFF3A5068),
    navBar: Color(0xFFFFFFFF),
    shadow: Color(0x142F4156), // navy at 8%
    logoBackdrop: Color(0x00000000), // invisible in light mode
    success: Color(0xFF4E8A6E),
    warning: Color(0xFFD69E3C),
    danger: Color(0xFFC0504D),
  );

  static const dark = AppPalette(
    background: Color(0xFF0E1620), // deep navy-black
    card: Color(0xFF18232F),
    border: Color(0xFF243241),
    text: Color(0xFFE8EEF4),
    textSoft: Color(0xFF93A9B8),
    hint: Color(0xFF6F8595),
    tile: Color(0xFF22344A),
    accent: Color(0xFFC8D9E6),
    primary: Color(0xFFC8D9E6), // light sky buttons with navy text
    onPrimary: Color(0xFF1B2A3A),
    hero: Color(0xFF22344A),
    heroCircle: Color(0xFF2C4159),
    navBar: Color(0xFF18232F),
    shadow: Color(0x66000000),
    logoBackdrop: Color(0xFFE8EEF4), // so the navy QR stays visible
    success: Color(0xFF6DB08F),
    warning: Color(0xFFE3B05A),
    danger: Color(0xFFD9645F),
  );

  // Flutter requires these two methods for a ThemeExtension.
  @override
  AppPalette copyWith() => this;

  @override
  AppPalette lerp(ThemeExtension<AppPalette>? other, double t) {
    if (other is! AppPalette) return this;
    return t < 0.5 ? this : other; // switch halfway through the theme change
  }
}

/// Lets any widget write: context.colors.text
extension PaletteContext on BuildContext {
  AppPalette get colors => Theme.of(this).extension<AppPalette>()!;
}

/// Builds the whole app theme for light OR dark.
ThemeData buildTheme(Brightness brightness) {
  final p = brightness == Brightness.dark ? AppPalette.dark : AppPalette.light;

  final fieldBorder = OutlineInputBorder(
    borderRadius: BorderRadius.circular(16),
    borderSide: BorderSide(color: p.border),
  );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: ColorScheme.fromSeed(seedColor: AppColors.navy, brightness: brightness),
    scaffoldBackgroundColor: p.background,
    fontFamily: 'Manrope', // the bundled font from pubspec.yaml
    extensions: [p], // makes context.colors work
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: p.card,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      hintStyle: TextStyle(color: p.hint),
      prefixIconColor: p.textSoft,
      suffixIconColor: p.textSoft,
      border: fieldBorder,
      enabledBorder: fieldBorder,
      focusedBorder: fieldBorder.copyWith(borderSide: BorderSide(color: p.accent, width: 1.6)),
      errorBorder: fieldBorder.copyWith(borderSide: BorderSide(color: p.danger)),
      focusedErrorBorder: fieldBorder.copyWith(borderSide: BorderSide(color: p.danger, width: 1.6)),
      errorStyle: TextStyle(color: p.danger),
    ),
    textSelectionTheme: TextSelectionThemeData(cursorColor: p.accent),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: p.text,
      contentTextStyle: TextStyle(color: p.background, fontWeight: FontWeight.w600),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
    ),
  );
}