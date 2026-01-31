import 'package:flutter/material.dart';
import '../core/utils/app_localizations.dart';
import 'home_screen.dart';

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
            ],
          ),
        ),
      ),
    );
  }
}
