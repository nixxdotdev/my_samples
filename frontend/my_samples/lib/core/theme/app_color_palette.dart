import 'package:flutter/material.dart';

/// Immutable color palette definition for user-selectable app themes.
class AppColorPalette {
  final String id;
  final String name;
  final String subtitle;
  final bool isDark;

  // Surfaces & Background
  final Color background;
  final Color surface;
  final Color surfaceMuted;
  final Color border;

  // Brand Primaries
  final Color primary;
  final Color primaryLight;
  final Color primaryDark;
  final Color electricMint;

  // Analytics Card Gradient
  final List<Color> analyticsGradient;

  // Text Colors
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;

  const AppColorPalette({
    required this.id,
    required this.name,
    required this.subtitle,
    this.isDark = false,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.primary,
    required this.primaryLight,
    required this.primaryDark,
    required this.electricMint,
    required this.analyticsGradient,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
  });

  static const deepMarine = AppColorPalette(
    id: 'deep_marine',
    name: 'Deep Marine',
    subtitle: 'Teal & Fresh Mint',
    background: Color(0xFFF2FAF6),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFE6F5EE),
    border: Color(0xFFCDE8DC),
    primary: Color(0xFF215B63),
    primaryLight: Color(0xFF67C090),
    primaryDark: Color(0xFF124170),
    electricMint: Color(0xFFAAFFC7),
    analyticsGradient: [Color(0xFF124170), Color(0xFF215B63)],
    textPrimary: Color(0xFF0D2533),
    textSecondary: Color(0xFF4A7079),
    textMuted: Color(0xFF81A6AD),
  );

  static const creatorRose = AppColorPalette(
    id: 'creator_rose',
    name: 'Creator Rose',
    subtitle: 'Crimson & Blush',
    background: Color(0xFFFFF5F7),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFFFE4E8),
    border: Color(0xFFFECDD3),
    primary: Color(0xFFE11D48),
    primaryLight: Color(0xFFFB7185),
    primaryDark: Color(0xFF881337),
    electricMint: Color(0xFFFFE4E6),
    analyticsGradient: [Color(0xFF881337), Color(0xFFE11D48)],
    textPrimary: Color(0xFF231118),
    textSecondary: Color(0xFF6E4A56),
    textMuted: Color(0xFFA37E8A),
  );

  static const royalIndigo = AppColorPalette(
    id: 'royal_indigo',
    name: 'Royal Indigo',
    subtitle: 'Indigo & Lavender',
    background: Color(0xFFF5F6FF),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFEAEBFF),
    border: Color(0xFFD1D5FD),
    primary: Color(0xFF4F46E5),
    primaryLight: Color(0xFF818CF8),
    primaryDark: Color(0xFF312E81),
    electricMint: Color(0xFFE0E7FF),
    analyticsGradient: [Color(0xFF312E81), Color(0xFF4F46E5)],
    textPrimary: Color(0xFF14132E),
    textSecondary: Color(0xFF52547A),
    textMuted: Color(0xFF888AB0),
  );

  static const botanicalEmerald = AppColorPalette(
    id: 'botanical_emerald',
    name: 'Emerald Studio',
    subtitle: 'Forest & Jade',
    background: Color(0xFFF0FDF7),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFDCFCE7),
    border: Color(0xFFBBF7D0),
    primary: Color(0xFF047857),
    primaryLight: Color(0xFF34D399),
    primaryDark: Color(0xFF064E3B),
    electricMint: Color(0xFFD1FAE5),
    analyticsGradient: [Color(0xFF064E3B), Color(0xFF047857)],
    textPrimary: Color(0xFF0B261C),
    textSecondary: Color(0xFF3E6B59),
    textMuted: Color(0xFF76A391),
  );

  static const sunsetAmber = AppColorPalette(
    id: 'sunset_amber',
    name: 'Warm Sunset',
    subtitle: 'Terracotta & Gold',
    background: Color(0xFFFFF8F3),
    surface: Color(0xFFFFFFFF),
    surfaceMuted: Color(0xFFFFEDD5),
    border: Color(0xFFFED7AA),
    primary: Color(0xFFC2410C),
    primaryLight: Color(0xFFFB923C),
    primaryDark: Color(0xFF7C2D12),
    electricMint: Color(0xFFFFEDD5),
    analyticsGradient: [Color(0xFF7C2D12), Color(0xFFC2410C)],
    textPrimary: Color(0xFF29170D),
    textSecondary: Color(0xFF78523D),
    textMuted: Color(0xFFA88470),
  );

  static const midnightDark = AppColorPalette(
    id: 'midnight_dark',
    name: 'Midnight Dark',
    subtitle: 'Slate & Indigo',
    isDark: true,
    background: Color(0xFF0B1218),
    surface: Color(0xFF131E27),
    surfaceMuted: Color(0xFF1B2A36),
    border: Color(0xFF263B4A),
    primary: Color(0xFF6366F1),
    primaryLight: Color(0xFF818CF8),
    primaryDark: Color(0xFF3730A3),
    electricMint: Color(0xFF312E81),
    analyticsGradient: [Color(0xFF1E1B4B), Color(0xFF3730A3)],
    textPrimary: Color(0xFFF1F5F9),
    textSecondary: Color(0xFF94A3B8),
    textMuted: Color(0xFF64748B),
  );

  static const List<AppColorPalette> presets = [
    deepMarine,
    creatorRose,
    royalIndigo,
    botanicalEmerald,
    sunsetAmber,
    midnightDark,
  ];

  static AppColorPalette byId(String? id) {
    if (id == null) return deepMarine;
    for (final preset in presets) {
      if (preset.id == id) return preset;
    }
    return deepMarine;
  }
}
