import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'ludo_computer.dart';

class LudoHomePage extends StatelessWidget {
  final VoidCallback onThemeToggle;
  const LudoHomePage({super.key, required this.onThemeToggle});

  // Helper to calculate clamped responsive sizes
  double _getResponsiveSize(double base, double scale, {double? max}) {
    double size = base * scale;
    if (max != null) {
      return math.min(size, max);
    }
    return size;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xff0B2E82),
              Color(0xff031740),
            ],
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              /// Background Particles
              const BackgroundDecoration(),

              LayoutBuilder(
                builder: (context, constraints) {
                  final double w = constraints.maxWidth;
                  final double h = constraints.maxHeight;
                  
                  // Base scale for calculation
                  final double scale = math.min(w / 360, h / 640);

                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: _getResponsiveSize(20, scale, max: 32),
                      vertical: _getResponsiveSize(15, scale, max: 24),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        // Top Bar
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            TopMenuButton(
                              icon: Icons.settings,
                              title: "SETTINGS",
                              scale: scale,
                              responsiveHelper: _getResponsiveSize,
                            ),
                            GestureDetector(
                              onTap: onThemeToggle,
                              child: TopMenuButton(
                                icon: Icons.brightness_6,
                                title: "THEME",
                                scale: scale,
                                responsiveHelper: _getResponsiveSize,
                              ),
                            ),
                          ],
                        ),

                        // Center Content
                        Expanded(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              SizedBox(height: _getResponsiveSize(10, scale, max: 15)),
                              Flexible(
                                flex: 4,
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    maxHeight: _getResponsiveSize(180, scale, max: 240),
                                  ),
                                  child: Image.asset(
                                    "assets/logo.png",
                                    fit: BoxFit.contain,
                                  ),
                                ),
                              ),
                              SizedBox(height: _getResponsiveSize(50, scale, max: 70)),
                              GameModeButton(
                                color: Colors.red,
                                icon: Icons.smart_toy,
                                title: "VS COMPUTER",
                                subtitle: "CHALLENGE THE AI",
                                scale: scale,
                                responsiveHelper: _getResponsiveSize,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const LudoGameScreen(isVsComputer: true),
                                    ),
                                  );
                                },
                              ),
                              SizedBox(height: _getResponsiveSize(15, scale, max: 20)),
                              GameModeButton(
                                color: Colors.blue,
                                icon: Icons.groups,
                                title: "VS PLAYER",
                                subtitle: "PLAY WITH A FRIEND",
                                scale: scale,
                                responsiveHelper: _getResponsiveSize,
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const LudoGameScreen(isVsComputer: false),
                                    ),
                                  );
                                },
                              ),
                              const Spacer(),
                            ],
                          ),
                        ),

                        // Bottom Credits
                        DevCredits(scale: scale, responsiveHelper: _getResponsiveSize),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class TopMenuButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final double scale;
  final double Function(double, double, {double? max}) responsiveHelper;

  const TopMenuButton({
    super.key,
    required this.icon,
    required this.title,
    required this.scale,
    required this.responsiveHelper,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: responsiveHelper(32, scale, max: 40),
          backgroundColor: Colors.orange,
          child: CircleAvatar(
            radius: responsiveHelper(26, scale, max: 34),
            backgroundColor: Colors.blue,
            child: Icon(icon, color: Colors.white, size: responsiveHelper(28, scale, max: 36)),
          ),
        ),
        SizedBox(height: responsiveHelper(6, scale, max: 10)),
        Text(
          title,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: responsiveHelper(9, scale, max: 11),
          ),
        ),
      ],
    );
  }
}

class GameModeButton extends StatelessWidget {
  final Color color;
  final IconData icon;
  final String title;
  final String subtitle;
  final double scale;
  final double Function(double, double, {double? max}) responsiveHelper;
  final VoidCallback onTap;

  const GameModeButton({
    super.key,
    required this.color,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    required this.scale,
    required this.responsiveHelper,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(responsiveHelper(28, scale, max: 36)),
      onTap: onTap,
      child: Container(
        height: responsiveHelper(100, scale, max: 120),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(responsiveHelper(28, scale, max: 36)),
          border: Border.all(
            color: Colors.amber,
            width: responsiveHelper(3, scale, max: 5),
          ),
          boxShadow: [
            BoxShadow(
              blurRadius: responsiveHelper(10, scale, max: 15),
              color: Colors.black38,
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(width: responsiveHelper(15, scale, max: 20)),
            CircleAvatar(
              radius: responsiveHelper(30, scale, max: 38),
              backgroundColor: Colors.amber,
              child: Icon(
                icon,
                size: responsiveHelper(36, scale, max: 46),
                color: Colors.white,
              ),
            ),
            SizedBox(width: responsiveHelper(15, scale, max: 20)),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: responsiveHelper(24, scale, max: 30),
                        color: Colors.white,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: responsiveHelper(14, scale, max: 18),
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DevCredits extends StatelessWidget {
  final double scale;
  final double Function(double, double, {double? max}) responsiveHelper;

  const DevCredits({super.key, required this.scale, required this.responsiveHelper});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          "MADE BY",
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.4),
            fontSize: responsiveHelper(9, scale, max: 11),
            fontWeight: FontWeight.bold,
            letterSpacing: responsiveHelper(2, scale, max: 3),
          ),
        ),
        SizedBox(height: responsiveHelper(2, scale, max: 5)),
        Text(
          "ABHISHEK SHAH",
          style: TextStyle(
            color: Colors.amber,
            fontWeight: FontWeight.w900,
            fontSize: responsiveHelper(16, scale, max: 20),
            letterSpacing: responsiveHelper(1.0, scale, max: 1.5),
          ),
        ),
      ],
    );
  }
}

class BackgroundDecoration extends StatelessWidget {
  const BackgroundDecoration({super.key});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(
        painter: ParticlePainter(),
        size: Size.infinite,
      ),
    );
  }
}

class ParticlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white.withValues(alpha: 0.05);
    final random = math.Random(42);
    for (int i = 0; i < 40; i++) {
      canvas.drawCircle(
        Offset(random.nextDouble() * size.width, random.nextDouble() * size.height),
        random.nextDouble() * 2.5,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
