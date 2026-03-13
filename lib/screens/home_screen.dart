import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../core/theme/theme_provider.dart';
import '../core/theme/app_colors.dart';
import '../core/utils/app_localizations.dart';
import '../services/supabase_service.dart';
import 'catalog/catalog_screen.dart';
import 'calculator/calculator_screen.dart';
import 'settings/settings_screen.dart';

// Home Screen
class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  late PageController _pageController;
  final GlobalKey<CalculatorScreenState> _calcKey = GlobalKey<CalculatorScreenState>();
  CurtainStyle? _pendingStyle;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _handleSwitchToCalculator(CurtainStyle? style) {
    if (style != null) {
      if (_calcKey.currentState != null) {
        _calcKey.currentState?.selectStyle(style);
      } else {
        _pendingStyle = style;
      }
    }
    _pageController.animateToPage(
      1,
      duration: const Duration(milliseconds: 280),
      curve: Curves.fastOutSlowIn,
    );
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocale.of(context);
    final loc = AppLocalizations(locale.languageCode);
    final langKey = locale.languageCode;
    final colors = ThemeProvider.of(context).colors;

    final screens = [
      CatalogScreen(key: ValueKey('catalog_$langKey'), onSwitchToCalculator: _handleSwitchToCalculator),
      CalculatorScreen(key: _calcKey),
      SettingsScreen(key: ValueKey('settings_$langKey')),
    ];

    return Scaffold(
      backgroundColor: colors.background,
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() => _selectedIndex = index);
                if (index == 1 && _pendingStyle != null) {
                  final style = _pendingStyle;
                  _pendingStyle = null;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (style != null) {
                      _calcKey.currentState?.selectStyle(style);
                    }
                  });
                }
              },
              physics: const BouncingScrollPhysics(),
              children: screens,
            ),
          ),
          Positioned(
            bottom: MediaQuery.of(context).padding.bottom + 2,
            left: 12,
            right: 12,
            child: AnimatedBuilder(
              animation: _pageController,
              builder: (context, _) {
                final page = _pageController.hasClients
                    ? (_pageController.page ?? _selectedIndex.toDouble())
                    : _selectedIndex.toDouble();
                return _buildBottomNav(colors, loc, page);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(AppColorScheme colors, AppLocalizations loc, double page) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(40),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          decoration: BoxDecoration(
            color: colors.cardBg.withOpacity(0.85),
            borderRadius: BorderRadius.circular(40),
            border: Border.all(color: colors.primary.withOpacity(0.1), width: 1),
            boxShadow: [
              BoxShadow(
                color: colors.primary.withOpacity(0.12),
                blurRadius: 40,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildNavItem(Icons.grid_view_rounded, loc.t('catalog'), 0, colors, page),
                _buildNavItem(Icons.calculate_rounded, loc.t('calculate'), 1, colors, page),
                _buildNavItem(Icons.settings_rounded, loc.t('settings'), 2, colors, page),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index, AppColorScheme colors, double page) {
    final selection = (1.0 - (page - index).abs()).clamp(0.0, 1.0);
    final eased = Curves.easeInOutCubic.transform(selection);
    final scale = lerpDouble(1.0, 1.05, eased)!;
    final bgColor = Color.lerp(Colors.transparent, colors.secondary.withOpacity(0.18), eased)!;
    final borderColor = Color.lerp(Colors.transparent, colors.secondary.withOpacity(0.6), eased)!;
    final iconColor = Color.lerp(colors.textSecondary.withOpacity(0.55), colors.primary, eased)!;
    final textColor = Color.lerp(colors.textSecondary.withOpacity(0.55), colors.primary, eased)!;
    final iconSize = lerpDouble(24, 26, eased)!;
    final fontSize = lerpDouble(11, 12, eased)!;
    final fontWeight = FontWeight.lerp(FontWeight.w500, FontWeight.w700, eased)!;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          _pageController.animateToPage(
            index,
            duration: const Duration(milliseconds: 280),
            curve: Curves.fastOutSlowIn,
          );
        },
        borderRadius: BorderRadius.circular(24),
        child: Transform.scale(
          scale: scale,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: borderColor, width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: iconSize,
                  color: iconColor,
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  style: GoogleFonts.inter(
                    fontSize: fontSize,
                    fontWeight: fontWeight,
                    color: textColor,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
