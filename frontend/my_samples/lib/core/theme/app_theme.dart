import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_samples/core/theme/app_color_palette.dart';

class AppTheme {
  static ThemeData buildTheme(AppColorPalette palette) {
    final brightness = palette.isDark ? Brightness.dark : Brightness.light;
    return ThemeData(
      brightness: brightness,
      scaffoldBackgroundColor: palette.background,
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: palette.primary,
        brightness: brightness,
        primary: palette.primary,
        surface: palette.surface,
      ),
      fontFamily: GoogleFonts.dmSans().fontFamily,
    );
  }

  static ThemeData get lightTheme => buildTheme(AppColorPalette.deepMarine);
}
