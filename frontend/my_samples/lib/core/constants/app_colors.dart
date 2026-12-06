import 'package:flutter/material.dart';
import 'package:my_samples/core/theme/theme_controller.dart';

/// Dynamic App Palette backed by the user's selected [AppColorPalette] in [ThemeController].
class AppColors {
  // Surfaces & Background
  static Color get background => ThemeController().palette.background;
  static Color get surface => ThemeController().palette.surface;
  static Color get surfaceMuted => ThemeController().palette.surfaceMuted;
  static Color get border => ThemeController().palette.border;

  // Brand Primaries
  static Color get primary => ThemeController().palette.primary;
  static Color get primaryLight => ThemeController().palette.primaryLight;
  static Color get primaryDark => ThemeController().palette.primaryDark;
  static Color get electricMint => ThemeController().palette.electricMint;

  // Analytics Card Gradient
  static List<Color> get analyticsGradient =>
      ThemeController().palette.analyticsGradient;

  // Text Colors
  static Color get textPrimary => ThemeController().palette.textPrimary;
  static Color get textSecondary => ThemeController().palette.textSecondary;
  static Color get textMuted => ThemeController().palette.textMuted;

  // Status & Urgency Colors (Semantic)
  static const Color pending = Color(0xFFF59E0B); // Amber Orange
  static const Color approved = Color(0xFF67C090); // Fresh Jade
  static Color get posting => ThemeController().palette.primary;
  static const Color critical = Color(0xFFEF4444); // Crimson Coral (<= 2 days)
  static const Color warning = Color(0xFFF59E0B); // Amber Warning (3-5 days)
  static const Color safe = Color(0xFF67C090); // Fresh Jade (6+ days)

  static Color getUrgencyColor(int remainingDays) {
    if (remainingDays <= 2) return critical;
    if (remainingDays <= 5) return warning;
    return safe;
  }
}
