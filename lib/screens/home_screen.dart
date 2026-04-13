import 'dart:math' as math;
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

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  int _selectedIndex = 0;
  late PageController _pageController;
  late final AnimationController _navIconPulseController;
  final GlobalKey<CalculatorScreenState> _calcKey =
      GlobalKey<CalculatorScreenState>();
  CurtainStyle? _pendingStyle;
  int? _pulsingNavIndex;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
    _navIconPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _pulsingNavIndex = null);
        }
      });
  }

  @override
  void dispose() {
    _navIconPulseController.dispose();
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

  void _playNavIconPulse(int index) {
    setState(() => _pulsingNavIndex = index);
    _navIconPulseController.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    final locale = AppLocale.of(context);
    final loc = AppLocalizations(locale.languageCode);
    final langKey = locale.languageCode;
    final colors = ThemeProvider.of(context).colors;

    final screens = [
      CatalogScreen(
          key: ValueKey('catalog_$langKey'),
          onSwitchToCalculator: _handleSwitchToCalculator),
      CalculatorScreen(key: _calcKey),
      SettingsScreen(key: ValueKey('settings_$langKey')),
    ];

    return Scaffold(
      backgroundColor: colors.background,
      body: Stack(
        children: [
          SafeArea(
            left: false,
            right: false,
            bottom: false,
            child: PageView(
              controller: _pageController,
              onPageChanged: (index) {
                setState(() => _selectedIndex = index);
                _playNavIconPulse(index);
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
            left: 8,
            right: 8,
            child: AnimatedBuilder(
              animation: Listenable.merge(
                [_pageController, _navIconPulseController],
              ),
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

  Widget _buildBottomNav(
      AppColorScheme colors, AppLocalizations loc, double page) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 390;
        final navPadding = EdgeInsets.symmetric(
          horizontal: compact ? 8 : 12,
          vertical: compact ? 5 : 6,
        );
        final itemSpacing = compact ? 6.0 : 8.0;

        return ClipRRect(
          borderRadius: BorderRadius.circular(40),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              decoration: BoxDecoration(
                color: colors.cardBg.withValues(alpha: 0.85),
                borderRadius: BorderRadius.circular(40),
                border: Border.all(
                    color: colors.primary.withValues(alpha: 0.1), width: 1),
                boxShadow: [
                  BoxShadow(
                    color: colors.primary.withValues(alpha: 0.12),
                    blurRadius: 40,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Padding(
                padding: navPadding,
                child: Row(
                  children: [
                    Expanded(
                      child: _buildNavItem(
                        Icons.grid_view_rounded,
                        loc.t('catalog'),
                        0,
                        colors,
                        page,
                        compact,
                      ),
                    ),
                    SizedBox(width: itemSpacing),
                    Expanded(
                      child: _buildNavItem(
                        Icons.calculate_rounded,
                        loc.t('calculate'),
                        1,
                        colors,
                        page,
                        compact,
                      ),
                    ),
                    SizedBox(width: itemSpacing),
                    Expanded(
                      child: _buildNavItem(
                        Icons.settings,
                        loc.t('settings'),
                        2,
                        colors,
                        page,
                        compact,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildNavItem(
    IconData icon,
    String label,
    int index,
    AppColorScheme colors,
    double page,
    bool compact,
  ) {
    final selection = (1.0 - (page - index).abs()).clamp(0.0, 1.0);
    final eased = Curves.easeInOutCubic.transform(selection);
    final scale = lerpDouble(1.0, compact ? 1.02 : 1.05, eased)!;
    final bgColor = Color.lerp(
        Colors.transparent, colors.secondary.withValues(alpha: 0.18), eased)!;
    final borderColor = Color.lerp(
        Colors.transparent, colors.secondary.withValues(alpha: 0.6), eased)!;
    final iconColor = Color.lerp(
        colors.textSecondary.withValues(alpha: 0.55), colors.primary, eased)!;
    final textColor = Color.lerp(
        colors.textSecondary.withValues(alpha: 0.55), colors.primary, eased)!;
    final iconSize = lerpDouble(compact ? 22 : 24, compact ? 24 : 26, eased)!;
    final fontSize = lerpDouble(compact ? 10 : 11, compact ? 11 : 12, eased)!;
    final fontWeight =
        FontWeight.lerp(FontWeight.w500, FontWeight.w700, eased)!;
    final pulseProgress =
        _pulsingNavIndex == index ? _navIconPulseController.value : 0.0;
    final pulseWave = math.sin(math.pi * pulseProgress);
    final pulseSwing = math.sin(math.pi * 2 * pulseProgress);
    final iconLift = lerpDouble(0, compact ? 0.8 : 1.2, eased)! +
        (compact ? 0.8 : 1.1) * pulseWave;
    final iconPopScale = lerpDouble(1.0, compact ? 1.03 : 1.04, eased)! +
        (compact ? 0.04 : 0.05) * pulseWave;
    final iconTilt = (compact ? 0.02 : 0.03) * pulseSwing;
    final glowScale = 0.94 + (0.06 * eased) + (0.1 * pulseWave);
    final glowOpacity =
        (0.015 + (0.03 * eased) + (0.05 * pulseWave)).clamp(0.0, 0.1);
    final iconHaloSize = iconSize + (compact ? 8 : 10);
    final itemPadding = EdgeInsets.symmetric(
      horizontal: compact ? 10 : 18,
      vertical: compact ? 10 : 12,
    );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          if (index == _selectedIndex) {
            _playNavIconPulse(index);
            return;
          }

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
            width: double.infinity,
            constraints: BoxConstraints(minHeight: compact ? 64 : 72),
            padding: itemPadding,
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: borderColor, width: 1.2),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: iconHaloSize,
                  height: iconHaloSize,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Transform.scale(
                        scale: glowScale,
                        child: Container(
                          width: iconHaloSize,
                          height: iconHaloSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                colors.secondary.withValues(alpha: glowOpacity),
                                colors.secondary.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Transform.translate(
                        offset: Offset(0, -iconLift),
                        child: Transform.rotate(
                          angle: iconTilt,
                          child: Transform.scale(
                            scale: iconPopScale,
                            child: Icon(
                              icon,
                              size: iconSize,
                              color: iconColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: compact ? 3 : 5),
                SizedBox(
                  width: double.infinity,
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: fontSize,
                      fontWeight: fontWeight,
                      color: textColor,
                      letterSpacing: 0.2,
                    ),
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
