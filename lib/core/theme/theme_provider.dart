import 'package:flutter/material.dart';
import 'app_colors.dart';

/// InheritedWidget to provide theme mode throughout the widget tree.
/// Follows the same pattern as AppLocale.
class ThemeProvider extends InheritedWidget {
  final bool isDarkMode;
  final VoidCallback toggleTheme;

  const ThemeProvider({
    Key? key,
    required this.isDarkMode,
    required this.toggleTheme,
    required Widget child,
  }) : super(key: key, child: child);

  /// Get the current color scheme based on dark/light mode.
  AppColorScheme get colors => isDarkMode ? AppColors.dark : AppColors.light;

  /// Get the logo asset path based on current theme.
  String get logoAsset => isDarkMode ? 'assets/logo.png' : 'assets/logo_light.png';

  static ThemeProvider of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<ThemeProvider>();
    assert(provider != null, 'ThemeProvider not found. Wrap your app with ThemeProvider.');
    return provider!;
  }

  @override
  bool updateShouldNotify(ThemeProvider oldWidget) => isDarkMode != oldWidget.isDarkMode;
}
