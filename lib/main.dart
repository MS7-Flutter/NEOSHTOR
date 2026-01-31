import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:url_launcher/url_launcher.dart';

import 'services/supabase_service.dart';
import 'core/theme/app_colors.dart';
import 'core/utils/app_localizations.dart';
import 'core/providers/curtain_provider.dart';
import 'core/services/storage_service.dart';
import 'widgets/common/top_snackbar.dart';
import 'widgets/curtain_card.dart';
import 'screens/catalog/detail_screen.dart';
import 'screens/splash_screen.dart';
import 'screens/home_screen.dart';
import 'screens/catalog/catalog_screen.dart';
import 'screens/calculator/calculator_screen.dart';
import 'screens/settings/settings_screen.dart';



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
  
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );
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
    _loadCurtainCatalog();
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
    return AppLocale(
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
            primarySwatch: Colors.blue,
            scaffoldBackgroundColor: AppColors.background,
            textTheme: GoogleFonts.montserratTextTheme(),
            fontFamily: GoogleFonts.montserrat().fontFamily,
          ),
          home: const SplashScreen(),
        ),
      ),
    );
  }
}