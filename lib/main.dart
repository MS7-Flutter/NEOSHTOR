import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'dart:convert';
import 'services/supabase_service.dart';

// Custom Top SnackBar Helper with Animations
class TopSnackBar {
  static void show(BuildContext context, {
    required String title,
    required String subtitle,
    required Color color,
    required IconData icon,
  }) {
    final overlay = Overlay.of(context);
    late OverlayEntry overlayEntry;

    overlayEntry = OverlayEntry(
      builder: (context) => _AnimatedTopSnackBar(
        title: title,
        subtitle: subtitle,
        color: color,
        icon: icon,
        onDismiss: () => overlayEntry.remove(),
      ),
    );

    overlay.insert(overlayEntry);
  }

  static void success(BuildContext context, String title, String subtitle) {
    show(context, title: title, subtitle: subtitle, color: const Color(0xFF2ECC71), icon: Icons.check_circle);
  }

  static void error(BuildContext context, String title, String subtitle) {
    show(context, title: title, subtitle: subtitle, color: Colors.red, icon: Icons.error);
  }
}

class _AnimatedTopSnackBar extends StatefulWidget {
  final String title;
  final String subtitle;
  final Color color;
  final IconData icon;
  final VoidCallback onDismiss;

  const _AnimatedTopSnackBar({
    required this.title,
    required this.subtitle,
    required this.color,
    required this.icon,
    required this.onDismiss,
  });

  @override
  State<_AnimatedTopSnackBar> createState() => _AnimatedTopSnackBarState();
}

class _AnimatedTopSnackBarState extends State<_AnimatedTopSnackBar> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    ));

    _controller.forward();

    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        _controller.reverse().then((_) => widget.onDismiss());
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: MediaQuery.of(context).padding.top + 16,
      left: 16,
      right: 16,
      child: SlideTransition(
        position: _slideAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Material(
            color: Colors.transparent,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    widget.color.withOpacity(0.95),
                    widget.color.withOpacity(0.85),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.white.withOpacity(0.3), width: 1.5),
                boxShadow: [
                  BoxShadow(
                    color: widget.color.withOpacity(0.4),
                    blurRadius: 24,
                    offset: const Offset(0, 8),
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.25),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(widget.icon, color: Colors.white, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.title,
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          widget.subtitle,
                          style: GoogleFonts.inter(
                            color: Colors.white.withOpacity(0.85),
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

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

// App Colors
class AppColors {
  static const primary = Color(0xFF293656);
  static const secondary = Color(0xFF3498DB);
  static const accent = Color(0xFF2ECC71);
  static const background = Color(0xFF1A1A2E);
  static const cardBg = Color(0xFF293656);
}

// Complete Localization System
class AppLocalizations {
  final String languageCode;

  AppLocalizations(this.languageCode);

  static final Map<String, Map<String, String>> _translations = {
    'en': {
      'app_title': 'NEOSHTORI',
      'home_decor': 'Professional Curtain Design',
      'explore_styles': 'Explore Curtain Styles',
      'explore_subtitle': 'Browse our collection of classic, modern, and luxury designs',
      'calculate_needs': 'Calculate Your Needs',
      'calculate_subtitle': 'Measure and calculate fabric requirements with pricing',
      'get_started': 'Get Started',
      'get_started_subtitle': 'Find the perfect curtains for your space',
      'next': 'Next',
      'catalog': 'Catalog',
      'calculate': 'Calculate',
      'saved': 'Saved',
      'profile': 'Profile',
      'curtain_catalog': 'Curtain Catalog',
      'explore_premium': 'Explore our premium collection',
      'all': 'All',
      'neoclassic': 'Neoclassic',
      'classic': 'Classic',
      'hitech': 'Hi-Tech',
      'luxury': 'Luxury',
      'description': 'Description',
      'features': 'Features',
      'curtain_calculator': 'Curtain Calculator',
      'calculator_subtitle': 'Calculate fabric requirements and costs',
      'select_style': 'Select Style',
      'choose_style': 'Choose a curtain style',
      'window_measurements': 'Window Measurements',
      'window_width': 'Window Width (meters)',
      'window_height': 'Window Height (meters)',
      'fullness_coefficient': 'Fullness Coefficient',
      'fullness_hint': '2.0 (standard)',
      'fullness_info': 'Fullness: 1.5 = Light, 2.0 = Standard, 2.5 = Full',
      'results': 'Results',
      'total_fabric': 'Total Fabric',
      'price_per_meter': 'Price per meter',
      'total_cost': 'Total Cost',
      'save_calculation': 'Save Calculation',
      'no_saved': 'No saved calculations yet',
      'go_calculator': 'Go to Calculator to create and save',
      'saved_calculations': 'Saved Calculations',
      'my_profile': 'My Profile',
      'my_calculations': 'My Calculations',
      'language_settings': 'Language',
      'about': 'About',
      'clear_all_data': 'Clear All Data',
      'delete_saved': 'Delete',
      'cancel': 'Cancel',
      'save': 'Save',
      'fullness_saved': '✓ Default fullness saved',
      'language_saved': '✓ Language updated',
      'clear_data_title': 'Clear all data?',
      'clear_data_message': 'This will remove all saved calculations',
      'clear_all': 'Clear All',
      'all_data_cleared': 'All data cleared',
      'calculation_saved': '✓ Saved!',
      'calculation_deleted': 'Calculation deleted',
      'calculate_first': 'Please enter measurements',
      'search_curtains': 'Search curtains...',
      'search_designs': 'Search designs',
      'version': 'Version 1.0.0',
      'light_airy': '1.0-1.7: Light & Airy (Tulle)',
      'standard': '1.8-2.2: Standard',
      'full_luxurious': '2.3-3.0: Full & Luxurious',
      'today': 'Today',
      'yesterday': 'Yesterday',
      'days_ago': 'days ago',
      'window_size': 'Window Size',
      'fullness': 'Fullness',
      'select_language': 'Select Language',
      'neoclassic_desc': 'Timeless design with ornate details and luxurious fabrics',
      'classic_desc': 'Traditional patterns with timeless appeal',
      'hitech_desc': 'Sleek, minimalist design with smart fabric technology',
      'baroque_desc': 'Opulent baroque style with rich textures',
      'contemporary_desc': 'Clean lines with modern aesthetic',
      'victorian_desc': 'Classic Victorian era inspired designs',
      'artdeco_desc': 'Bold geometric patterns and metallic accents',
      'industrial_desc': 'Raw textures with urban appeal',
      'enter_measurements_first': 'Enter measurements first',
      'successfully_saved': 'Successfully saved',
      'removed_from_saved': 'Removed from saved',
      'language_updated': 'Language updated',
    },
    'ru': {
      'app_title': 'NEOSHTORI',
      'home_decor': 'Профессиональный Дизайн',
      'explore_styles': 'Изучите Стили Штор',
      'explore_subtitle': 'Просмотрите нашу коллекцию',
      'calculate_needs': 'Рассчитайте Потребности',
      'calculate_subtitle': 'Измерьте и рассчитайте требования',
      'get_started': 'Начать',
      'get_started_subtitle': 'Найдите идеальные шторы',
      'next': 'Далее',
      'catalog': 'Каталог',
      'calculate': 'Расчет',
      'saved': 'Сохранено',
      'profile': 'Профиль',
      'curtain_catalog': 'Каталог Штор',
      'explore_premium': 'Премиум коллекция',
      'all': 'Все',
      'neoclassic': 'Неоклассика',
      'classic': 'Классика',
      'hitech': 'Хай-тек',
      'luxury': 'Люкс',
      'description': 'Описание',
      'features': 'Особенности',
      'curtain_calculator': 'Калькулятор Штор',
      'calculator_subtitle': 'Рассчитайте ткани',
      'select_style': 'Выберите Стиль',
      'choose_style': 'Выберите стиль',
      'window_measurements': 'Размеры Окна',
      'window_width': 'Ширина (метры)',
      'window_height': 'Высота (метры)',
      'fullness_coefficient': 'Коэффициент',
      'fullness_hint': '2.0 (стандарт)',
      'fullness_info': '1.5 = Легкая, 2.0 = Стандарт, 2.5 = Полная',
      'results': 'Результаты',
      'total_fabric': 'Всего Ткани',
      'price_per_meter': 'Цена за метр',
      'total_cost': 'Общая Стоимость',
      'save_calculation': 'Сохранить',
      'no_saved': 'Нет расчетов',
      'go_calculator': 'Перейдите в Калькулятор',
      'saved_calculations': 'Сохраненные Расчеты',
      'my_profile': 'Мой Профиль',
      'my_calculations': 'Мои Расчеты',
      'currency_settings': 'Валюта',
      'default_fullness': 'Пышность',
      'language_settings': 'Язык',
      'about': 'О Приложении',
      'clear_all_data': 'Очистить Данные',
      'delete_saved': 'Удалить расчеты',
      'exchange_rate': 'Курс',
      'tap_currency': 'Изменить',
      'preferred_currency': 'Валюта',
      'exchange_rate_label': 'Курс (1 USD = ? UZS)',
      'cancel': 'Отмена',
      'save': 'Сохранить',
      'currency_saved': '✓ Сохранено',
      'fullness_saved': '✓ Сохранено',
      'language_saved': '✓ Язык изменен',
      'clear_data_title': 'Очистить?',
      'clear_data_message': 'Это удалит все расчеты',
      'clear_all': 'Очистить',
      'all_data_cleared': 'Удалено',
      'calculation_saved': '✓ Сохранено!',
      'calculation_deleted': 'Удалено',
      'calculate_first': 'Введите размеры',
      'search_curtains': 'Поиск...',
      'search_designs': 'Поиск штор',
      'version': 'Версия 1.0.0',
      'usd_preferred': 'USD',
      'uzs_preferred': 'UZS',
      'light_airy': '1.0-1.7: Легкая',
      'standard': '1.8-2.2: Стандарт',
      'full_luxurious': '2.3-3.0: Роскошная',
      'today': 'Сегодня',
      'yesterday': 'Вчера',
      'days_ago': 'дней назад',
      'window_size': 'Размер',
      'fullness': 'Пышность',
      'select_language': 'Выберите Язык',
      'neoclassic_desc': 'Роскошные ткани',
      'classic_desc': 'Традиционные узоры',
      'hitech_desc': 'Умная ткань',
      'baroque_desc': 'Барочный стиль',
      'contemporary_desc': 'Современная эстетика',
      'victorian_desc': 'Викторианский дизайн',
      'artdeco_desc': 'Геометрические узоры',
      'industrial_desc': 'Городской стиль',
      'enter_measurements_first': 'Введите размеры сначала',
      'successfully_saved': 'Успешно сохранено',
      'removed_from_saved': 'Удалено из сохранённых',
      'language_updated': 'Язык обновлён',
    },
    'uz': {
      'app_title': 'NEOSHTORI',
      'home_decor': 'Professional Dizayn',
      'explore_styles': 'Parda Uslublari',
      'explore_subtitle': 'Kolleksiyani ko\'ring',
      'calculate_needs': 'Hisoblash',
      'calculate_subtitle': 'Mato hisoblang',
      'get_started': 'Boshlash',
      'get_started_subtitle': 'Pardalarni toping',
      'next': 'Keyingisi',
      'catalog': 'Katalog',
      'calculate': 'Hisoblash',
      'saved': 'Saqlangan',
      'profile': 'Profil',
      'curtain_catalog': 'Katalog',
      'explore_premium': 'Premium',
      'all': 'Hammasi',
      'neoclassic': 'Neoklassik',
      'classic': 'Klassik',
      'hitech': 'Hi-Tech',
      'luxury': 'Hashamat',
      'description': 'Tavsif',
      'features': 'Xususiyatlar',
      'curtain_calculator': 'Kalkulyator',
      'calculator_subtitle': 'Mato hisoblang',
      'select_style': 'Uslub',
      'choose_style': 'Tanlang',
      'window_measurements': 'O\'lchamlar',
      'window_width': 'Kengligi (metr)',
      'window_height': 'Balandligi (metr)',
      'fullness_coefficient': 'Koeffitsient',
      'fullness_hint': '2.0 (standart)',
      'fullness_info': '1.5 = Engil, 2.0 = Standart, 2.5 = To\'liq',
      'results': 'Natijalar',
      'total_fabric': 'Jami',
      'price_per_meter': 'Metr narxi',
      'total_cost': 'Umumiy',
      'save_calculation': 'Saqlash',
      'no_saved': 'Yo\'q',
      'go_calculator': 'Kalkulyatorga',
      'saved_calculations': 'Saqlangan',
      'my_profile': 'Profilim',
      'my_calculations': 'Hisob-kitoblarim',
      'currency_settings': 'Valyuta',
      'default_fullness': 'To\'liqlik',
      'language_settings': 'Til',
      'about': 'Haqida',
      'clear_all_data': 'O\'chirish',
      'delete_saved': 'O\'chirish',
      'exchange_rate': 'Kurs',
      'tap_currency': 'O\'zgartirish',
      'preferred_currency': 'Valyuta',
      'exchange_rate_label': 'Kurs (1 USD = ? UZS)',
      'cancel': 'Bekor',
      'save': 'Saqlash',
      'currency_saved': '✓ Saqlandi',
      'fullness_saved': '✓ Saqlandi',
      'language_saved': '✓ Til o\'zgartirildi',
      'clear_data_title': 'O\'chirish?',
      'clear_data_message': 'Hisob-kitoblar o\'chiriladi',
      'clear_all': 'O\'chirish',
      'all_data_cleared': 'O\'chirildi',
      'calculation_saved': '✓ Saqlandi!',
      'calculation_deleted': 'O\'chirildi',
      'calculate_first': 'O\'lchamlarni kiriting',
      'search_curtains': 'Qidirish...',
      'search_designs': 'Qidirish',
      'version': 'Versiya 1.0.0',
      'usd_preferred': 'USD',
      'uzs_preferred': 'UZS',
      'light_airy': '1.0-1.7: Engil',
      'standard': '1.8-2.2: Standart',
      'full_luxurious': '2.3-3.0: To\'liq',
      'today': 'Bugun',
      'yesterday': 'Kecha',
      'days_ago': 'kun oldin',
      'window_size': 'O\'lcham',
      'fullness': 'To\'liqlik',
      'select_language': 'Tilni Tanlang',
      'neoclassic_desc': 'Hashamatli',
      'classic_desc': 'Klassik',
      'hitech_desc': 'Aqlli mato',
      'baroque_desc': 'Barok',
      'contemporary_desc': 'Zamonaviy',
      'victorian_desc': 'Viktoriya',
      'artdeco_desc': 'Geometrik',
      'industrial_desc': 'Shahar',
      'enter_measurements_first': 'O\'lchamlarni kiriting',
      'successfully_saved': 'Muvaffaqiyatli saqlandi',
      'removed_from_saved': 'Saqlanganlardan o\'chirildi',
      'language_updated': 'Til yangilandi',
    },
  };

  String t(String key) => _translations[languageCode]?[key] ?? _translations['en']![key]!;
}

// App-wide locale (language) and saved-list refresh – use AppLocale.of(context) in any screen
class AppLocale extends InheritedWidget {
  final String languageCode;
  final void Function(String code) setLanguage;
  final ValueNotifier<int>? savedRefreshTrigger;

  const AppLocale({
    Key? key,
    required this.languageCode,
    required this.setLanguage,
    this.savedRefreshTrigger,
    required Widget child,
  }) : super(key: key, child: child);

  static AppLocale of(BuildContext context) {
    final locale = context.dependOnInheritedWidgetOfExactType<AppLocale>();
    assert(locale != null, 'AppLocale not found. Wrap your app with AppLocale.');
    return locale!;
  }

  @override
  bool updateShouldNotify(AppLocale oldWidget) => languageCode != oldWidget.languageCode;
}

// Curtain styles are now fetched from Supabase database
// See CurtainService.getCurtainStyles() in services/supabase_service.dart

// Curtain Catalog Provider - Manages curtain styles from Supabase
// Curtain Catalog Provider - Manages curtain styles and catalogs from Supabase
class CurtainCatalog extends InheritedWidget {
  final List<CurtainStyle> curtainStyles;
  final List<Catalog> catalogs;
  final bool isLoading;
  final String? error;
  final Future<void> Function() reload;

  const CurtainCatalog({
    Key? key,
    required this.curtainStyles,
    required this.catalogs,
    required this.isLoading,
    this.error,
    required this.reload,
    required Widget child,
  }) : super(key: key, child: child);

  static CurtainCatalog of(BuildContext context) {
    final catalog = context.dependOnInheritedWidgetOfExactType<CurtainCatalog>();
    assert(catalog != null, 'CurtainCatalog not found in widget tree');
    return catalog!;
  }

  @override
  bool updateShouldNotify(CurtainCatalog oldWidget) =>
      curtainStyles != oldWidget.curtainStyles ||
      catalogs != oldWidget.catalogs ||
      isLoading != oldWidget.isLoading ||
      error != oldWidget.error;
}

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
          title: 'NEOSHTORI',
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

// Splash Screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(duration: const Duration(milliseconds: 2000), vsync: this);
    _controller.forward();

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => const HomeScreen(),
          ),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocale.of(context);
    final loc = AppLocalizations(locale.languageCode);

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF293656), // Darker blue from logo
              Color(0xFF293656), // Medium blue
              Color(0xFF293656), // Lighter blue from logo
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Large logo without frames
              Image.asset(
                'assets/logo.png',
                width: 850,
                height: 550,
                fit: BoxFit.contain,
              ),
              const SizedBox(height: 60),
              Text(loc.t('app_title'), style: const TextStyle(fontSize: 48, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 4)),
              const SizedBox(height: 15),
              Text(loc.t('home_decor'), style: const TextStyle(fontSize: 18, color: Colors.white70, letterSpacing: 1.5)),
              // Locale comes from AppLocale.of(context)
            ],
          ),
        ),
      ),
    );
  }
}

// Home Screen
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocale.of(context);
    final loc = AppLocalizations(locale.languageCode);
    final langKey = locale.languageCode;

    final screens = [
      CatalogScreen(key: ValueKey('catalog_$langKey'), onSwitchToCalculator: () => setState(() => _selectedIndex = 1)),
      CalculatorScreen(key: ValueKey('calc_$langKey')),
      ProfileScreen(key: ValueKey('profile_$langKey')),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: IndexedStack(index: _selectedIndex, children: screens),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.cardBg,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(28),
            topRight: Radius.circular(28),
          ),
          border: Border(top: BorderSide(color: Colors.white.withOpacity(0.06), width: 1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 24,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(Icons.grid_view_rounded, loc.t('catalog'), 0),
                _buildNavItem(Icons.calculate_rounded, loc.t('calculate'), 1),
                _buildNavItem(Icons.person_rounded, loc.t('profile'), 2),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    final isSelected = _selectedIndex == index;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _selectedIndex = index),
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            gradient: isSelected
                ? LinearGradient(
              colors: [
                AppColors.secondary.withOpacity(0.25),
                AppColors.secondary.withOpacity(0.12),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
                : null,
            borderRadius: BorderRadius.circular(20),
            border: isSelected ? Border.all(color: AppColors.secondary.withOpacity(0.4), width: 1.5) : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isSelected ? AppColors.secondary : Colors.white.withOpacity(0.45),
                size: isSelected ? 26 : 24,
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: GoogleFonts.inter(
                  color: isSelected ? AppColors.secondary : Colors.white.withOpacity(0.45),
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Catalog Screen
class CatalogScreen extends StatefulWidget {
  final VoidCallback? onSwitchToCalculator;

  const CatalogScreen({Key? key, this.onSwitchToCalculator}) : super(key: key);

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  int _selectedCatalogId = -1; // -1 for 'All'

  List<CurtainStyle> get filteredStyles {
    final styles = CurtainCatalog.of(context).curtainStyles;
    if (_selectedCatalogId == -1) return styles;
    return styles.where((style) => style.catalogId == _selectedCatalogId).toList();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Auto-select first catalog if none selected and catalogs exist
    final catalogs = CurtainCatalog.of(context).catalogs;
    if (_selectedCatalogId == -1 && catalogs.isNotEmpty && _selectedCatalogId == -2) {
       // Just keeping default logic, simple All (-1) is default
    }
  }



  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(AppLocale.of(context).languageCode);

    return RefreshIndicator(
      onRefresh: CurtainCatalog.of(context).reload,
      color: AppColors.secondary,
      backgroundColor: AppColors.cardBg,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.t('curtain_catalog'),
                  style: GoogleFonts.montserrat(
                    fontSize: 28,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    height: 1.2,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  loc.t('explore_premium'),
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.55),
                    fontWeight: FontWeight.w400,
                    letterSpacing: 0.15,
                  ),
                ),
                const SizedBox(height: 24),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildFilterChip(loc.t('all'), -1),
                      ...CurtainCatalog.of(context).catalogs.map((cat) => 
                        _buildFilterChip(cat.getName(loc.languageCode), cat.id)
                      ).toList(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          sliver: SliverGrid(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.72, crossAxisSpacing: 14, mainAxisSpacing: 14),
            delegate: SliverChildBuilderDelegate(
                  (context, index) {
                final style = filteredStyles[index];
                return CurtainCard(style: style, onSwitchToCalculator: widget.onSwitchToCalculator);
              },
              childCount: filteredStyles.length,
            ),
          ),
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 20)),
      ],
    ));
  }

  Widget _buildFilterChip(String label, int catalogId) {
    final isSelected = _selectedCatalogId == catalogId;
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _selectedCatalogId = catalogId),
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              gradient: isSelected
                  ? LinearGradient(
                colors: [AppColors.secondary, AppColors.secondary.withOpacity(0.85)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
                  : null,
              color: isSelected ? null : AppColors.cardBg.withOpacity(0.6),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isSelected ? AppColors.secondary : Colors.white.withOpacity(0.08),
                width: isSelected ? 1.5 : 1,
              ),
              boxShadow: isSelected ? [BoxShadow(color: AppColors.secondary.withOpacity(0.25), blurRadius: 10, offset: const Offset(0, 3))] : null,
            ),
            child: Text(
              label,
              style: GoogleFonts.inter(
                color: isSelected ? Colors.white : Colors.white.withOpacity(0.75),
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                fontSize: 13,
                letterSpacing: 0.2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// Curtain Card
class CurtainCard extends StatelessWidget {
  final CurtainStyle style;
  final VoidCallback? onSwitchToCalculator;

  const CurtainCard({Key? key, required this.style, this.onSwitchToCalculator}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final languageCode = AppLocale.of(context).languageCode;
    return GestureDetector(
      onTap: () {
        Navigator.push(context, MaterialPageRoute(builder: (context) => DetailScreen(style: style, languageCode: languageCode, onSwitchToCalculator: onSwitchToCalculator)));
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 250),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.35),
              blurRadius: 16,
              offset: const Offset(0, 6),
              spreadRadius: 0,
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                style.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: AppColors.cardBg,
                  child: Icon(Icons.image, size: 50, color: Colors.white.withOpacity(0.2)),
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      Colors.black.withOpacity(0.3),
                      Colors.black.withOpacity(0.95),
                    ],
                    stops: const [0.4, 0.7, 1.0],
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.fromLTRB(14, 20, 14, 14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.transparent, Colors.black.withOpacity(0.85)],
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        style.name,
                        style: GoogleFonts.montserrat(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          height: 1.25,
                          letterSpacing: -0.15,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: AppColors.secondary.withOpacity(0.25),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppColors.secondary.withOpacity(0.45), width: 1),
                            ),
                            child: Text(
                              '\$${style.priceUSD.toStringAsFixed(0)}/m',
                              style: GoogleFonts.inter(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
/*
                          Text(
                            '${(style.priceUSD * 12500 / 1000).toStringAsFixed(0)}k UZS',
                            style: GoogleFonts.inter(
                              color: Colors.white.withOpacity(0.65),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
*/
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Detail Screen
class DetailScreen extends StatelessWidget {
  final CurtainStyle style;
  final String languageCode;
  final VoidCallback? onSwitchToCalculator;

  const DetailScreen({Key? key, required this.style, required this.languageCode, this.onSwitchToCalculator}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(languageCode);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.background,
            leading: Padding(
              padding: const EdgeInsets.all(8),
              child: Material(
                color: Colors.black.withOpacity(0.4),
                borderRadius: BorderRadius.circular(14),
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                style.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(color: AppColors.cardBg, child: const Icon(Icons.image, size: 80, color: Colors.white24)),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    style.name,
                    style: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white, letterSpacing: -0.3),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.secondary.withOpacity(0.9), AppColors.accent.withOpacity(0.8)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(14),
                          boxShadow: [BoxShadow(color: AppColors.secondary.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
                        ),
                        child: Text(
                          '\$${style.priceUSD.toStringAsFixed(2)} /m',
                          style: GoogleFonts.inter(fontSize: 15, color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: 0.2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Text(
                    loc.t('description'),
                    style: GoogleFonts.montserrat(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white, letterSpacing: -0.2),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    style.description,
                    style: GoogleFonts.inter(fontSize: 15, color: Colors.white.withOpacity(0.75), height: 1.6),
                  ),
                  const SizedBox(height: 24),
                  const SizedBox(height: 32),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () {
                        final onSwitch = onSwitchToCalculator;
                        Navigator.pop(context);
                        onSwitch?.call();
                      },
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.secondary, AppColors.secondary.withOpacity(0.85)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [BoxShadow(color: AppColors.secondary.withOpacity(0.4), blurRadius: 16, offset: const Offset(0, 6))],
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.calculate_rounded, color: Colors.white, size: 24),
                            const SizedBox(width: 12),
                            Text(
                              loc.t('calculate'),
                              style: GoogleFonts.inter(fontSize: 17, color: Colors.white, fontWeight: FontWeight.w700, letterSpacing: 0.3),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Calculator Screen with AUTO-CALCULATE and FIXED dropdown
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({Key? key}) : super(key: key);

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final TextEditingController _widthController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _fullnessController = TextEditingController();

  String? _selectedStyleId; // Store ID instead of object
  double _totalMeters = 0.0;
  double _totalPriceUSD = 0.0;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _widthController.addListener(_autoCalculate);
    _heightController.addListener(_autoCalculate);
    _fullnessController.addListener(_autoCalculate);
  }

  @override
  void dispose() {
    _widthController.dispose();
    _heightController.dispose();
    _fullnessController.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    final defaultFullness = await StorageService.getDefaultFullness();

    if (mounted) {
      setState(() {
        _fullnessController.text = defaultFullness.toString();
      });
    }
  }

  CurtainStyle? get _selectedStyle {
    if (_selectedStyleId == null) return null;
    try {
      return CurtainCatalog.of(context).curtainStyles.firstWhere((s) => s.id == _selectedStyleId);
    } catch (e) {
      return null;
    }
  }

  void _autoCalculate() {
    final width = double.tryParse(_widthController.text) ?? 0;
    final height = double.tryParse(_heightController.text) ?? 0;
    final fullness = double.tryParse(_fullnessController.text) ?? 2.0;

    if (width > 0 && height > 0 && _selectedStyle != null) {
      setState(() {
        _totalMeters = (width * fullness) * height;
        _totalPriceUSD = _totalMeters * _selectedStyle!.priceUSD;
      });
    } else {
      setState(() {
        _totalMeters = 0;
        _totalPriceUSD = 0;
      });
    }
  }


  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations(AppLocale.of(context).languageCode);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        Text(
          loc.t('curtain_calculator'),
          style: GoogleFonts.montserrat(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: Colors.white,
            height: 1.2,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          loc.t('calculator_subtitle'),
          style: GoogleFonts.inter(
            fontSize: 14,
            color: Colors.white.withOpacity(0.55),
            fontWeight: FontWeight.w400,
            letterSpacing: 0.15,
          ),
        ),
        const SizedBox(height: 28),
        Text(
          loc.t('select_style'),
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.white.withOpacity(0.9),
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.cardBg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.secondary.withOpacity(0.2), width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: _selectedStyleId,
              hint: Text(
                loc.t('choose_style'),
                style: GoogleFonts.inter(
                  color: Colors.white.withOpacity(0.5),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              isExpanded: true,
              dropdownColor: AppColors.cardBg,
              icon: Icon(Icons.keyboard_arrow_down, color: AppColors.secondary),
              style: GoogleFonts.inter(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              items: CurtainCatalog.of(context).curtainStyles.map((style) {
                return DropdownMenuItem<String>(
                  value: style.id,
                  child: Text(
                    '${style.name} - \$${style.priceUSD}/m',
                    style: GoogleFonts.inter(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedStyleId = value;
                  _autoCalculate();
                });
              },
            ),
          ),
        ),
        const SizedBox(height: 30),
        Text(loc.t('window_measurements'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
        const SizedBox(height: 15),
        _buildTextField(controller: _widthController, label: loc.t('window_width'), hint: 'e.g., 3.0'),
        const SizedBox(height: 15),
        _buildTextField(controller: _heightController, label: loc.t('window_height'), hint: 'e.g., 2.5'),
        const SizedBox(height: 15),
        _buildTextField(controller: _fullnessController, label: loc.t('fullness_coefficient'), hint: '2.0'),
        const SizedBox(height: 10),
        Text(loc.t('fullness_info'), style: TextStyle(fontSize: 12, color: Colors.white.withOpacity(0.5))),
        if (_totalMeters > 0) ...[
          const SizedBox(height: 32),
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  AppColors.secondary.withOpacity(0.18),
                  AppColors.accent.withOpacity(0.12),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.secondary.withOpacity(0.35),
                width: 1.5,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.secondary.withOpacity(0.2),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      loc.t('results'),
                      style: GoogleFonts.montserrat(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                        letterSpacing: -0.3,
                      ),
                    ),
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.cardBg.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(4),
                      child: Text(
                        'USD',
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ),
                Divider(color: Colors.white.withOpacity(0.15), height: 32, thickness: 1),
                _buildResultRow(loc.t('total_fabric'), '${_totalMeters.toStringAsFixed(2)} m²'),
                const SizedBox(height: 12),
                _buildResultRow(
                  loc.t('price_per_meter'),
                  '\$${_selectedStyle!.priceUSD.toStringAsFixed(2)}',
                ),
                Divider(color: Colors.white.withOpacity(0.15), height: 28, thickness: 1),
                _buildResultRow(
                  loc.t('total_cost'),
                  '\$${_totalPriceUSD.toStringAsFixed(2)}',
                  isTotal: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

        ],
      ],
    );
  }

  Widget _buildTextField({required TextEditingController controller, required String label, required String hint}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            color: Colors.white.withOpacity(0.9),
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            style: GoogleFonts.inter(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.inter(
                color: Colors.white.withOpacity(0.3),
                fontSize: 16,
                fontWeight: FontWeight.w400,
              ),
              filled: true,
              fillColor: AppColors.cardBg,
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: Colors.white.withOpacity(0.08), width: 1),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide(color: AppColors.secondary, width: 2),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResultRow(String label, String value, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              color: Colors.white.withOpacity(isTotal ? 0.95 : 0.7),
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.w600 : FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.montserrat(
              color: Colors.white,
              fontSize: isTotal ? 28 : 16,
              fontWeight: FontWeight.w700,
              letterSpacing: isTotal ? -0.5 : 0.3,
            ),
          ),
        ],
      ),
    );
  }
}

// Profile Screen
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  Future<void> _showLanguageDialog() async {
    final locale = AppLocale.of(context);
    final loc = AppLocalizations(locale.languageCode);

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.cardBg,
        title: Text(loc.t('select_language'), style: const TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildLanguageOption('🇬🇧 English', 'en'),
            const SizedBox(height: 10),
            _buildLanguageOption('🇷🇺 Русский', 'ru'),
            const SizedBox(height: 10),
            _buildLanguageOption('🇺🇿 O\'zbek', 'uz'),
          ],
        ),
      ),
    );
  }

  Widget _buildLanguageOption(String label, String code) {
    final locale = AppLocale.of(context);
    return ListTile(
      title: Text(label, style: const TextStyle(color: Colors.white)),
      tileColor: locale.languageCode == code ? AppColors.secondary.withOpacity(0.3) : Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: locale.languageCode == code ? AppColors.secondary : Colors.transparent)),
      onTap: () {
        locale.setLanguage(code);
        Navigator.pop(context);

        final loc = AppLocalizations(code);
        TopSnackBar.success(context, loc.t('language_saved'), loc.t('language_updated'));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocale.of(context);
    final loc = AppLocalizations(locale.languageCode);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      children: [
        Center(
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.secondary.withOpacity(0.85), AppColors.accent.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.secondary.withOpacity(0.35),
                      blurRadius: 20,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: const Icon(Icons.person_rounded, size: 52, color: Colors.white),
              ),
              const SizedBox(height: 18),
              Text(
                loc.t('my_profile'),
                style: GoogleFonts.montserrat(
                  fontSize: 26,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 36),
        _buildOption(Icons.language_rounded, loc.t('language_settings'), locale.languageCode.toUpperCase(), _showLanguageDialog),
        _buildOption(Icons.info_outline_rounded, loc.t('about'), loc.t('version'), () {
          showAboutDialog(context: context, applicationName: loc.t('app_title'), applicationVersion: '1.0.0', applicationIcon: Icon(Icons.curtains_rounded, size: 48, color: AppColors.secondary));
        }),
      ],
    );
  }

  Widget _buildOption(IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            decoration: BoxDecoration(
              color: AppColors.cardBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.secondary.withOpacity(0.12)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 10, offset: const Offset(0, 4))],
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(11),
                  decoration: BoxDecoration(
                    color: AppColors.secondary.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(icon, color: AppColors.secondary, size: 24),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: GoogleFonts.inter(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                          letterSpacing: 0.2,
                        ),
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: GoogleFonts.inter(
                            color: Colors.white.withOpacity(0.5),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, color: Colors.white.withOpacity(0.25), size: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }
}