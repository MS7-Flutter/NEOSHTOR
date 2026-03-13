import 'package:shared_preferences/shared_preferences.dart';

// Storage Service for local settings (currency, language, etc.)
class StorageService {
  static const String _fullnessKey = 'default_fullness';
  static const String _languageKey = 'app_language';
  static const String _themeKey = 'is_dark_mode';

  static Future<void> setDefaultFullness(double fullness) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_fullnessKey, fullness);
  }

  static Future<double> getDefaultFullness() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_fullnessKey) ?? 2.0;
  }

  static Future<void> setLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
  }

  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_languageKey) ?? 'en';
  }

  static Future<void> setIsDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDark);
  }

  static Future<bool> getIsDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_themeKey) ?? false; // default to light mode
  }
}
