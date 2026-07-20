import 'dart:ui';
import 'package:flutter/material.dart';
import 'dart:math' as math;
import 'ludo_game_screen.dart';

void main() {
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
        cardColor: Colors.white.withOpacity(0.08),
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: const Color(0xFFC5A850),
        scaffoldBackgroundColor: const Color(0xFF070B11),
        cardColor: const Color(0xFF151922).withOpacity(0.4),
      ),
      home: LudoHomePage(onThemeToggle: _toggleTheme),
    );
  }
}

class LudoHomePage extends StatefulWidget {
  final VoidCallback onThemeToggle;
  const LudoHomePage({super.key, required this.onThemeToggle});

  @override
  State<LudoHomePage> createState() => _LudoHomePageState();
}

class _LudoHomePageState extends State<LudoHomePage> with TickerProviderStateMixin {
  late AnimationController _bgAnimationController;
  late AnimationController _diceController;
  bool _controllersInitialized = false;
  int _currentDiceValue = 5;

  @override
  void initState() {
    super.initState();
    _bgAnimationController = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();

    _diceController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _controllersInitialized = true;
  }

  @override
  void dispose() {
    _bgAnimationController.dispose();
    _diceController.dispose();
    super.dispose();
  }

  void _rollHeroDice() {
    if (!_diceController.isAnimating) {
      _diceController.forward(from: 0.0).then((_) {
        setState(() {
          _currentDiceValue = math.Random().nextInt(6) + 1;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_controllersInitialized || !mounted) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          // 1. CYBER METRIC GRID BACKGROUND
          AnimatedBuilder(
            animation: _bgAnimationController,
            builder: (context, child) {
              return CustomPaint(
                painter: CyberGridPainter(
                  animationValue: _bgAnimationController.value,
                  isDarkMode: isDark,
                ),
                child: Container(),
              );
            },
          ),

          // 2. MAIN SKEUOMORPHIC UI LAYOUT
          SafeArea(
            child: Column(
              children: [
                // Top Utilities Dashboard Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      ),
                      Row(
                        children: [
                          _buildTopBarAction(Icons.settings_outlined, () => _showSettingsDialog(context)),
                          const SizedBox(width: 15),
                          _buildTopBarAction(isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round_rounded, widget.onThemeToggle),
                        ],
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Column(
                      children: [
                        const SizedBox(height: 10),

                        // Core Kingdom Logo Circle Hero
                        Center(
                          child: Container(
                            width: 190,
                            height: 190,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFFC5A850).withOpacity(0.15),
                                  blurRadius: 35,
                                  spreadRadius: 2,
                                )
                              ],
                            ),
                            child: Image.asset(
                              'assets/logo.png',
                              fit: BoxFit.cover,
                              errorBuilder: (c, e, s) => Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: LinearGradient(colors: [Colors.blue[900]!, Colors.blue[400]!]),
                                  border: Border.all(color: const Color(0xFFC5A850), width: 3),
                                ),
                                child: const Icon(Icons.casino_rounded, size: 60, color: Colors.amber),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Center Block: Stylized Gold Skeuomorphic Dice Roller Card
                        _buildGoldDiceRollerCard(),

                        const SizedBox(height: 24),

                        // Bottom Match Selection Hub: Dual Columns Layout
                        Expanded(
                          child: Row(
                            children: [
                              Expanded(
                                child: _buildSkeuomorphicModeCard(
                                  title: 'VS\nCOMPUTER',
                                  subtitle: 'AI Sandbox Chamber',
                                  icon: Icons.computer_rounded,
                                  baseColor: const Color(0xFF4C1D27),
                                  borderColor: const Color(0xFFB37E5D),
                                ),
                              ),
                              const SizedBox(width: 18),
                              Expanded(
                                child: _buildSkeuomorphicModeCard(
                                  title: 'PASS &\nPlay',
                                  subtitle: 'Local Arena Core',
                                  icon: Icons.people_alt_rounded,
                                  baseColor: const Color(0xFF164858),
                                  borderColor: const Color(0xFFB19F77),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                    ),
                  ),
                ),

                // Bottom Elegant Branding Signature & Version Tracker
                Padding(
                  padding: const EdgeInsets.only(bottom: 12.0),
                  child: Column(
                    children: [
                      Text(
                        'Made by Abhishek Shah',
                        style: TextStyle(color: Colors.white.withOpacity(0.35), fontWeight: FontWeight.bold, fontSize: 13, letterSpacing: 0.8),
                      ),
                    ],
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildTopBarAction(IconData icon, VoidCallback onTap) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.04),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: IconButton(
        padding: EdgeInsets.zero,
        icon: Icon(icon, size: 18, color: Colors.white70),
        onPressed: onTap,
      ),
    );
  }

  Widget _buildGoldDiceRollerCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFBC9C4E), Color(0xFF8A6E30)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE5CE83), width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        children: [
          GestureDetector(
            onTap: _rollHeroDice,
            child: AnimatedBuilder(
              animation: _diceController,
              builder: (context, child) {
                final double angle = _diceController.value * math.pi * 4;
                final double scale = 1.0 - (math.sin(_diceController.value * math.pi) * 0.12);
                return Transform.rotate(
                  angle: angle,
                  child: Transform.scale(scale: scale, child: child),
                );
              },
              child: Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF4A3B18).withOpacity(0.4),
                      blurRadius: 6,
                      offset: const Offset(0, 3),
                    )
                  ],
                ),
                child: Center(child: _buildDiceDotsView(_currentDiceValue)),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'ROLL THE DICE',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 1.0, shadows: [
              Shadow(color: Colors.black38, offset: Offset(0, 2), blurRadius: 4),
            ]),
          ),
          const SizedBox(height: 4),
          Text(
            'Press to Seed Game',
            style: TextStyle(fontSize: 10, color: Colors.white.withOpacity(0.75), fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildDiceDotsView(int value) {
    final Map<int, List<Offset>> dotPositions = {
      1: [Offset.zero],
      2: [const Offset(-12, -12), const Offset(12, 12)],
      3: [const Offset(-12, -12), Offset.zero, const Offset(12, 12)],
      4: [const Offset(-12, -12), const Offset(12, -12), const Offset(-12, 12), const Offset(12, 12)],
      5: [const Offset(-12, -12), const Offset(12, -12), Offset.zero, const Offset(-12, 12), const Offset(12, 12)],
      6: [const Offset(-10, -14), const Offset(10, -14), const Offset(-10, 0), const Offset(10, 0), const Offset(-10, 14), const Offset(10, 14)],
    };

    return Stack(
      alignment: Alignment.center,
      children: dotPositions[value]!.map((pos) {
        return Transform.translate(
          offset: pos,
          child: Container(width: 8, height: 8, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF1E2026))),
        );
      }).toList(),
    );
  }

  Widget _buildSkeuomorphicModeCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color baseColor,
    required Color borderColor,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: borderColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(28),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => LudoGameScreen(
                  isVsComputer: title.contains('COMPUTER'),
                ),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 20.0),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.topLeft,
                  child: Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(color: Colors.white.withOpacity(0.08), shape: BoxShape.circle),
                    child: Icon(icon, color: Colors.white60, size: 16),
                  ),
                ),
                const Spacer(),
                // Classic metallic inner emblem framework ring
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: borderColor.withOpacity(0.6), width: 2),
                    color: Colors.black12,
                  ),
                  child: Center(
                    child: Icon(
                      icon == Icons.computer_rounded ? Icons.laptop_chromebook_rounded : Icons.groups_rounded,
                      color: const Color(0xFFE5CE83),
                      size: 40,
                    ),
                  ),
                ),
                const Spacer(),
                Text(
                  title,
                  textAlign: Alignment.center == Alignment.center ? TextAlign.center : TextAlign.left,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 18, height: 1.1, letterSpacing: 0.5),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.white.withOpacity(0.4), fontSize: 10, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showSettingsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF141922),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24), side: const BorderSide(color: Colors.white10)),
        title: const Text('Configurations', style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white)),
        content: const Text('Modify engine core presets, interface guidelines, and active matching rules configurations here.', style: TextStyle(color: Colors.white70)),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close', style: TextStyle(color: Color(0xFFC5A850))))],
      ),
    );
  }
}

class CyberGridPainter extends CustomPainter {
  final double animationValue;
  final bool isDarkMode;

  CyberGridPainter({required this.animationValue, required this.isDarkMode});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    paint.color = isDarkMode ? const Color(0xFF070B11) : const Color(0xFF0F141C);
    canvas.drawRect(Offset.zero & size, paint);

    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = Colors.white.withOpacity(0.015);

    final double gridSpace = size.width / 10;
    for (int i = 0; i <= 10; i++) {
      canvas.drawLine(Offset(i * gridSpace, 0), Offset(i * gridSpace, size.height), strokePaint);
    }
    for (double i = 0; i < size.height; i += gridSpace) {
      canvas.drawLine(Offset(0, i), Offset(size.width, i), strokePaint);
    }
  }

  @override
  bool shouldRepaint(covariant CyberGridPainter oldDelegate) => false;
}