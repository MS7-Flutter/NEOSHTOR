import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';


import 'services/supabase_service.dart';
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
    print('✅ Supabase initialized - ready to fetch curtain catalog');
  } catch (e) {
    print('⚠️ Supabase initialization failed: $e');
    print('Please check your .env file has correct credentials');
  }
  
  runApp(const CurtainDesignApp());
}



// Curtain styles are now fetched from Supabase database
// See CurtainService.getCurtainStyles() in services/supabase_service.dart

class CurtainDesignApp extends StatefulWidget {
  const CurtainDesignApp({Key? key}) : super(key: key);

  @override
  State<CurtainDesignApp> createState() => _CurtainDesignAppState();
}

class _CurtainDesignAppState extends State<CurtainDesignApp> {
  String _currentLanguage = 'en';
  bool _isDarkMode = false;
  final ValueNotifier<int> _savedRefreshTrigger = ValueNotifier(0);
  
  // Curtain catalog state
  List<CurtainStyle> _curtainStyles = [];
  List<Catalog> _catalogs = [];
  bool _isLoadingCurtains = true;
  String? _catalogError;

  @override
  void initState() {
    super.initState();
    _loadLanguage();
    _loadTheme();
    _loadCurtainCatalog();
  }

  Future<void> _loadTheme() async {
    final isDark = await StorageService.getIsDarkMode();
    if (mounted) setState(() => _isDarkMode = isDark);
  }

  void _toggleTheme() {
    setState(() => _isDarkMode = !_isDarkMode);
    StorageService.setIsDarkMode(_isDarkMode);
  }

  Future<void> _loadCurtainCatalog() async {
    setState(() {
      _isLoadingCurtains = true;
      _catalogError = null;
    });

    try {
      final results = await Future.wait([
        CurtainService.getCurtainStyles(),
        CurtainService.getCatalogs(),
      ]);
      
      final styles = results[0] as List<CurtainStyle>;
      final catalogs = results[1] as List<Catalog>;

      if (mounted) {
        setState(() {
          _curtainStyles = styles;
          _catalogs = catalogs;
          _isLoadingCurtains = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _catalogError = e.toString();
          _isLoadingCurtains = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _savedRefreshTrigger.dispose();
    super.dispose();
  }

  Future<void> _loadLanguage() async {
    final lang = await StorageService.getLanguage();
    if (mounted) setState(() => _currentLanguage = lang);
  }

  void changeLanguage(String code) {
    setState(() => _currentLanguage = code);
    StorageService.setLanguage(code);
  }

  @override
  Widget build(BuildContext context) {
    final colors = _isDarkMode ? AppColors.dark : AppColors.light;

    // Update status bar based on theme
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: _isDarkMode ? Brightness.light : Brightness.dark,
      ),
    );

    return ThemeProvider(
      isDarkMode: _isDarkMode,
      toggleTheme: _toggleTheme,
      child: AppLocale(
        languageCode: _currentLanguage,
        setLanguage: changeLanguage,
        savedRefreshTrigger: _savedRefreshTrigger,
        child: CurtainCatalog(
          curtainStyles: _curtainStyles,
          catalogs: _catalogs,
          isLoading: _isLoadingCurtains,
          error: _catalogError,
          reload: _loadCurtainCatalog,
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
                    : ThemeData.dark()
                ).textTheme.apply(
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
            home: const SplashScreen(),
          ),
        ),
      ),
    );
  }
}