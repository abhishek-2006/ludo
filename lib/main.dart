import 'package:flutter/material.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'ludo_home_page.dart';

void main() {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  runApp(const LudoApp());
}

class LudoApp extends StatefulWidget {
  const LudoApp({super.key});

  @override
  State<LudoApp> createState() => _LudoAppState();
}

class _LudoAppState extends State<LudoApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ludo Kingdom',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        primaryColor: const Color(0xFFC5A850),
        scaffoldBackgroundColor: const Color(0xFF0F141C),
        cardColor: Colors.white.withValues(alpha: 0.08),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFFC5A850),
        scaffoldBackgroundColor: const Color(0xFF070B11),
        cardColor: const Color(0xFF151922).withValues(alpha: 0.4),
      ),
      home: LudoSplashScreen(onThemeToggle: _toggleTheme),
    );
  }
}

class LudoSplashScreen extends StatefulWidget {
  final VoidCallback onThemeToggle;
  const LudoSplashScreen({super.key, required this.onThemeToggle});

  @override
  State<LudoSplashScreen> createState() => _LudoSplashScreenState();
}

class _LudoSplashScreenState extends State<LudoSplashScreen> {
  @override
  void initState() {
    super.initState();
    _initialization();
  }

  void _initialization() async {
    // This allows the native splash to stay visible until Flutter builds the first frame.
    // Since our background colors match perfectly, the transition will be invisible.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      FlutterNativeSplash.remove();
    });

    // Keep the logo visible for a moment before moving to home
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => LudoHomePage(onThemeToggle: widget.onThemeToggle),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF070B11) : const Color(0xFF0F141C),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Hero(
              tag: 'logo',
              child: Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.rectangle,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFC5A850).withValues(alpha: 0.2),
                      blurRadius: 40,
                      spreadRadius: 5,
                    )
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset(
                    'assets/logo.png',
                    fit: BoxFit.contain,
                    errorBuilder: (c, e, s) => const Icon(
                      Icons.casino_rounded,
                      size: 80,
                      color: Color(0xFFC5A850),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              'LUDO KINGDOM',
              style: TextStyle(
                color: Color(0xFFC5A850),
                fontSize: 32,
                fontWeight: FontWeight.w900,
                letterSpacing: 3.0,
              ),
            ),
            const SizedBox(height: 20),
            const SizedBox(
              width: 40,
              height: 40,
              child: CircularProgressIndicator(
                strokeWidth: 3,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFC5A850)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}