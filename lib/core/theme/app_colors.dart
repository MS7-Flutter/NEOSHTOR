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
  //  DARK THEME  (original navy)
  // ═══════════════════════════════════════════
  static const dark = AppColorScheme(
    primary: Color(0xFF60A5FA), // Bright blue for active/selection
    secondary: Color(0xFF3B82F6), // Core accent blue
    accent: Color(0xFF10B981), // Emerald accent
    background: Color(0xFF0A0C10), // Deep blue-black
    cardBg: Color(0xFF161B22), // Deep grey-blue for cards
    surface: Color(0xFF161B22),
    textPrimary: Color(0xFFF8FAFC), // Off-white
    textSecondary: Color(0xFF94A3B8), // Slate grey
    brightness: Brightness.dark,
  );
}
