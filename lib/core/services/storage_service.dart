import 'package:shared_preferences/shared_preferences.dart';

// Storage Service for local settings (currency, language, etc.)
class StorageService {
  static const String _fullnessKey = 'default_fullness';
  static const String _languageKey = 'app_language';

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
}
