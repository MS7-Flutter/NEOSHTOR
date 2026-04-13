import 'package:flutter/material.dart';
import '../core/utils/app_localizations.dart';
import '../core/theme/theme_provider.dart';
import 'home_screen.dart';

// Splash Screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        duration: const Duration(milliseconds: 1500), vsync: this);

    _fadeAnimation =
        Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.8, curve: Curves.easeOut),
    ));

    _scaleAnimation =
        Tween<double>(begin: 0.95, end: 1.0).animate(CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 1.0, curve: Curves.easeOutCubic),
    ));

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.1), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.4, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _controller.forward();

    Future.delayed(const Duration(milliseconds: 2500), () {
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
    final theme = ThemeProvider.of(context);
    final colors = theme.colors;
    final size = MediaQuery.of(context).size;
    double logoSize = size.width * 0.88;
    final maxLogoHeight = size.height * 0.45;
    if (logoSize > maxLogoHeight) {
      logoSize = maxLogoHeight;
    }
    final logoRadius = logoSize * 0.2;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          color: colors.brightness == Brightness.dark
              ? const Color(0xFF293656)
              : const Color(0xFFFCCAA7),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Large logo without frames
              FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: Container(
                    width: logoSize,
                    height: logoSize,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(logoRadius),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(logoRadius),
                      child: Image.asset(
                        theme.logoAsset,
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: Column(
                    children: [
                      Text(
                        loc.t('app_title'),
                        style: TextStyle(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: colors.brightness == Brightness.light
                              ? const Color(0xFF293656)
                              : const Color(0xFFFCCAA7),
                          letterSpacing: 4,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        loc.t('home_decor'),
                        style: TextStyle(
                          fontSize: 18,
                          color: colors.brightness == Brightness.light
                              ? const Color(0xFF293656).withValues(alpha: 0.7)
                              : const Color(0xFFFCCAA7).withValues(alpha: 0.7),
                          letterSpacing: 1.5,
                        ),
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
