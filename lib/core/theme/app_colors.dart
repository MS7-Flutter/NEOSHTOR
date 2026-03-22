import 'package:flutter/material.dart';

class AppColorScheme {
  final Color primary;
  final Color secondary;
  final Color accent;
  final Color background;
  final Color cardBg;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Brightness brightness;

  const AppColorScheme({
    required this.primary,
    required this.secondary,
    required this.accent,
    required this.background,
    required this.cardBg,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.brightness,
  });
}

class AppColors {
  // ═══════════════════════════════════════════
  //  LIGHT THEME  (#FCCAA7 peach)
  // ═══════════════════════════════════════════
  static const light = AppColorScheme(
    primary: Color(0xFF293656),
    secondary: Color(0xFFE8985A),
    accent: Color(0xFFD4764E),
    background: Color(0xFFFCCAA7),
    cardBg: Color(0xFFFFF5EC),
    surface: Color(0xFFFCCAA7),
    textPrimary: Color(0xFF293656),
    textSecondary: Color(0xFF5A6A85),
    brightness: Brightness.light,
  );

  // ═══════════════════════════════════════════
  //  DARK THEME  (navy blue)
  // ═══════════════════════════════════════════
  static const dark = AppColorScheme(
    primary: Color(0xFF7EB6FF), // Soft sky-blue for active/selection
    secondary: Color(0xFF5B9BF6), // Core accent blue
    accent: Color(0xFFE8985A), // Warm peach accent (matches light theme)
    background: Color(0xFF293656), // Navy blue base
    cardBg: Color(0xFF32466B), // Navy for cards
    surface: Color(0xFF3A5078), // Slightly lighter navy for surfaces
    textPrimary: Color(0xFFF0F4FA), // Soft white
    textSecondary: Color(0xFF9AADCA), // Muted blue-grey
    brightness: Brightness.dark,
  );
}
