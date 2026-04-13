import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/theme_provider.dart';
import 'core/utils/app_localizations.dart';
import 'core/providers/curtain_provider.dart';
import 'core/services/storage_service.dart';

import 'screens/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Supabase for curtain catalog
  try {
    await dotenv.load(fileName: ".env");
    await Supabase.initialize(
      url: dotenv.env['SUPABASE_URL'] ?? '',
      anonKey: dotenv.env['SUPABASE_ANON_KEY'] ?? '',
    );
    debugPrint('Supabase initialized successfully');
  } catch (e) {
    debugPrint('Supabase initialization failed: $e');
  }

  runApp(const CurtainDesignApp());
}

// Curtain styles are fetched from Supabase in pages
// See CurtainService.getCurtainStylesPage() in services/supabase_service.dart

class CurtainDesignApp extends StatefulWidget {
  const CurtainDesignApp({Key? key}) : super(key: key);

  @override
  State<CurtainDesignApp> createState() => _CurtainDesignAppState();
}

class _CurtainDesignAppState extends State<CurtainDesignApp> {
  String _currentLanguage = AppLocalizations.fallbackLanguageCode;
  bool _isDarkMode = false;
  final ValueNotifier<int> _savedRefreshTrigger = ValueNotifier(0);

  @override
  void initState() {
    super.initState();
    _applySystemUiOverlayStyle();
    _loadLanguage();
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    final isDark = await StorageService.getIsDarkMode();
    if (!mounted) return;

    setState(() => _isDarkMode = isDark);
    _applySystemUiOverlayStyle();
  }

  void _toggleTheme() {
    setState(() => _isDarkMode = !_isDarkMode);
    _applySystemUiOverlayStyle();
    StorageService.setIsDarkMode(_isDarkMode);
  }

  void _applySystemUiOverlayStyle() {
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness:
            _isDarkMode ? Brightness.light : Brightness.dark,
      ),
    );
  }

  @override
  void dispose() {
    _savedRefreshTrigger.dispose();
    super.dispose();
  }

  Future<void> _loadLanguage() async {
    final storedLanguage = await StorageService.getLanguage();
    final normalizedLanguage =
        AppLocalizations.normalizeLanguageCode(storedLanguage);

    if (storedLanguage != normalizedLanguage) {
      await StorageService.setLanguage(normalizedLanguage);
    }

    if (mounted) setState(() => _currentLanguage = normalizedLanguage);
  }

  void changeLanguage(String code) {
    final normalizedLanguage = AppLocalizations.normalizeLanguageCode(code);
    setState(() => _currentLanguage = normalizedLanguage);
    StorageService.setLanguage(normalizedLanguage);
  }

  @override
  Widget build(BuildContext context) {
    final colors = _isDarkMode ? AppColors.dark : AppColors.light;

    return ThemeProvider(
      isDarkMode: _isDarkMode,
      toggleTheme: _toggleTheme,
      child: AppLocale(
        languageCode: _currentLanguage,
        setLanguage: changeLanguage,
        savedRefreshTrigger: _savedRefreshTrigger,
        child: MaterialApp(
          title: 'NeoShtor',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: colors.brightness,
            primaryColor: colors.primary,
            scaffoldBackgroundColor: colors.background,
            textTheme: GoogleFonts.montserratTextTheme(
              (colors.brightness == Brightness.light
                      ? ThemeData.light()
                      : ThemeData.dark())
                  .textTheme
                  .apply(
                    bodyColor: colors.textPrimary,
                    displayColor: colors.textPrimary,
                  ),
            ),
            fontFamily: GoogleFonts.montserrat().fontFamily,
            appBarTheme: AppBarTheme(
              backgroundColor: colors.background,
              foregroundColor: colors.textPrimary,
              elevation: 0,
            ),
            colorScheme: colors.brightness == Brightness.light
                ? ColorScheme.light(
                    primary: colors.primary,
                    secondary: colors.secondary,
                    surface: colors.cardBg,
                  )
                : ColorScheme.dark(
                    primary: colors.primary,
                    secondary: colors.secondary,
                    surface: colors.cardBg,
                  ),
          ),
          builder: (context, child) => CurtainCatalogScope(
            child: child ?? const SizedBox.shrink(),
          ),
          home: const SplashScreen(),
        ),
      ),
    );
  }
}
