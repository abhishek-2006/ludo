import 'dart:math' as math;

import 'package:flutter/material.dart';

// DATA MODELS & STATE ARCHITECTURE
enum PlayerColor { red, green, yellow, blue }

class LudoToken {
  final int id;
  final PlayerColor color;
  int position; // -1 = Home Base, 0 to 50 = Common Path, 51 to 56 = Home Stretch, 57 = Goal
  bool isSafe;

  LudoToken({required this.id, required this.color, this.position = -1, this.isSafe = false});
}

class LudoGameState {
  List<LudoToken> tokens;
  int currentPlayerIndex; // 0: Red, 1: Green, 2: Yellow, 3: Blue
  int currentDiceValue;
  bool hasRolled;
  bool isMoving;

  LudoGameState({
    required this.tokens,
    this.currentPlayerIndex = 0,
    this.currentDiceValue = 0,
    this.hasRolled = false,
    this.isMoving = false,
  });
}

// ACTIVE GAME SCREEN INTERFACE
class LudoGameScreen extends StatefulWidget {
  final bool isVsComputer;
  const LudoGameScreen({super.key, required this.isVsComputer});

  @override
  State<LudoGameScreen> createState() => _LudoGameScreenState();
}

class _LudoGameScreenState extends State<LudoGameScreen> with SingleTickerProviderStateMixin {
  late LudoGameState _gameState;
  late AnimationController _rollAnimationController;
  final List<PlayerColor> _playerOrder = [PlayerColor.red, PlayerColor.green, PlayerColor.yellow, PlayerColor.blue];

  @override
  void initState() {
    super.initState();
    _rollAnimationController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _initializeNewGame();
  }

  void _initializeNewGame() {
    List<LudoToken> initialTokens = [];
    for (var color in _playerOrder) {
      for (int i = 0; i < 4; i++) {
        initialTokens.add(LudoToken(id: i, color: color, position: -1));
      }
    }
    _gameState = LudoGameState(tokens: initialTokens);
  }

  void _rollDice() {
    if (_gameState.hasRolled || _gameState.isMoving) return;

    _rollAnimationController.forward(from: 0.0).then((_) {
      setState(() {
        // Generates robust calculation weights securely between [1, 6]
        _gameState.currentDiceValue = 1 + (DateTime.now().microsecondsSinceEpoch % 6);
        _gameState.hasRolled = true;

        // Evaluate if the player can actually move. If not, pass turn automatically
        if (!_hasValidMoves()) {
          Future.delayed(const Duration(seconds: 1), _switchTurn);
        }
      });
    });
  }

  bool _hasValidMoves() {
    // If you roll a 6, you can deploy from home or move any active token
    if (_gameState.currentDiceValue == 6) return true;

    // Otherwise, check if any token is already outside the home base (-1)
    return _gameState.tokens
        .where((t) => t.color == _playerOrder[_gameState.currentPlayerIndex])
        .any((t) => t.position != -1 && t.position + _gameState.currentDiceValue <= 57);
  }

  void _switchTurn() {
    setState(() {
      _gameState.currentPlayerIndex = (_gameState.currentPlayerIndex + 1) % 4;
      _gameState.hasRolled = false;
      _gameState.currentDiceValue = 0;
      _gameState.isMoving = false;
    });
  }

  @override
  void dispose() {
    _rollAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF05050C) : const Color(0xFFF0F3F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text('ARENA MATCH', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.0, color: Colors.white)),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Status Info Bar Indicators
            _buildMatchStatusBar(theme),

            const Spacer(),

            // Interactive Modular Ludo Board Wrapper
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: AspectRatio(
                aspectRatio: 1.0,
                child: Container(
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF121124) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.4 : 0.1),
                        blurRadius: 25,
                        spreadRadius: 2,
                      )
                    ],
                  ),
                  child: CustomPaint(
                    painter: LudoBoardEnginePainter(
                      gameState: _gameState,
                      isDarkMode: isDark,
                    ),
                  ),
                ),
              ),
            ),

            const Spacer(),

            // Interactive Bottom Control Dock Panel
            _buildControlDockPanel(theme, isDark),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildMatchStatusBar(ThemeData theme) {
    final activeColor = _playerOrder[_gameState.currentPlayerIndex];
    final colorMap = {
      PlayerColor.red: Colors.redAccent,
      PlayerColor.green: Colors.greenAccent,
      PlayerColor.yellow: Colors.amber,
      PlayerColor.blue: Colors.blueAccent,
    };

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Container(
                width: 14, height: 14,
                decoration: BoxDecoration(shape: BoxShape.circle, color: colorMap[activeColor]),
              ),
              const SizedBox(width: 10),
              Text(
                '${activeColor.name.toUpperCase()}\'S TURN',
                style: const TextStyle(fontWeight: FontWeight.w900, color: Colors.white, letterSpacing: 0.5, fontSize: 13),
              ),
            ],
          ),
          Text(
            widget.isVsComputer ? 'VS COMPUTER' : 'PASS & PLAY',
            style: TextStyle(fontSize: 11, color: theme.colorScheme.primary, fontWeight: FontWeight.bold),
          )
        ],
      ),
    );
  }

  Widget _buildControlDockPanel(ThemeData theme, bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Dice Interactive Trigger Setup
          GestureDetector(
            onTap: _rollDice,
            child: AnimatedBuilder(
              animation: _rollAnimationController,
              builder: (context, child) {
                final angle = _rollAnimationController.value * math.pi * 4;
                return Transform.rotate(angle: angle, child: child);
              },
              child: Container(
                width: 65, height: 65,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(color: theme.colorScheme.primary.withOpacity(0.3), blurRadius: 12),
                  ],
                ),
                alignment: Alignment.center,
                child: _gameState.currentDiceValue == 0
                    ? const Icon(Icons.casino_rounded, size: 32, color: Color(0xFF0F101A))
                    : Text(
                  '${_gameState.currentDiceValue}',
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF0F101A)),
                ),
              ),
            ),
          ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                _gameState.hasRolled ? 'SELECT A TOKEN TO MOVE' : 'TAP DICE CONTAINER TO ROLL',
                style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 2),
              Text(
                'Rolled a 6 to deploy tokens out of base.',
                style: TextStyle(color: Colors.white.withOpacity(0.35), fontSize: 10),
              ),
            ],
          )
        ],
      ),
    );
  }
}

// ----------------------------------------------------------------------
// QUANTUM HIGH-FIDELITY LUDO BOARD CANVAS CANVAS ENGINE
// ----------------------------------------------------------------------
class LudoBoardEnginePainter extends CustomPainter {
  final LudoGameState gameState;
  final bool isDarkMode;

  LudoBoardEnginePainter({required this.gameState, required this.isDarkMode});

  @override
  void paint(Canvas canvas, Size size) {
    final double step = size.width / 15;
    final paint = Paint()..style = PaintingStyle.fill;
    final strokePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..color = isDarkMode ? Colors.white.withOpacity(0.08) : Colors.black.withOpacity(0.1);

    final Map<PlayerColor, Color> mainColors = {
      PlayerColor.red: const Color(0xFFFF4757),
      PlayerColor.green: const Color(0xFF2ED573),
      PlayerColor.yellow: const Color(0xFFFFA502),
      PlayerColor.blue: const Color(0xFF1E90FF),
    };

    // 1. Draw 4 Corner Home Bases Matrix
    _drawHomeBaseBlock(canvas, Offset.zero, step * 6, step * 6, mainColors[PlayerColor.red]!, paint, strokePaint);
    _drawHomeBaseBlock(canvas, Offset(step * 9, 0), step * 6, step * 6, mainColors[PlayerColor.green]!, paint, strokePaint);
    _drawHomeBaseBlock(canvas, Offset(0, step * 9), step * 6, step * 6, mainColors[PlayerColor.blue]!, paint, strokePaint);
    _drawHomeBaseBlock(canvas, Offset(step * 9, step * 9), step * 6, step * 6, mainColors[PlayerColor.yellow]!, paint, strokePaint);

    // 2. Draw Navigation Cross Tracks (Rows and Columns)
    for (int row = 0; row < 15; row++) {
      for (int col = 0; col < 15; col++) {
        // Exclude drawing grids over corner boxes and center triangles
        if ((row < 6 || row > 8) && (col < 6 || col > 8)) continue;
        if (row >= 6 && row <= 8 && col >= 6 && col <= 8) continue;

        final rect = Rect.fromLTWH(col * step, row * step, step, step);
        paint.color = isDarkMode ? const Color(0xFF18162E) : const Color(0xFFF8F9FA);
        canvas.drawRect(rect, paint);
        canvas.drawRect(rect, strokePaint);

        // Highlight Home Stretch tracks with player gradients contextually
        if (col == 1 && row == 7) _colorTrackCell(canvas, rect, paint, mainColors[PlayerColor.red]!);
        if (row == 1 && col == 7) _colorTrackCell(canvas, rect, paint, mainColors[PlayerColor.green]!);
        if (col == 13 && row == 7) _colorTrackCell(canvas, rect, paint, mainColors[PlayerColor.yellow]!);
        if (row == 13 && col == 7) _colorTrackCell(canvas, rect, paint, mainColors[PlayerColor.blue]!);

        // Color explicit Home Run stretch blocks
        if (col > 0 && col < 6 && row == 7) _colorTrackCell(canvas, rect, paint, mainColors[PlayerColor.red]!.withOpacity(0.4));
        if (row > 0 && row < 6 && col == 7) _colorTrackCell(canvas, rect, paint, mainColors[PlayerColor.green]!.withOpacity(0.4));
        if (col > 8 && col < 14 && row == 7) _colorTrackCell(canvas, rect, paint, mainColors[PlayerColor.yellow]!.withOpacity(0.4));
        if (row > 8 && row < 14 && col == 7) _colorTrackCell(canvas, rect, paint, mainColors[PlayerColor.blue]!.withOpacity(0.4));
      }
    }

    // 3. Draw Center Triangle Goal
    final centerTrianglePaint = Paint()..style = PaintingStyle.fill;
    final centerOffset = Offset(size.width / 2, size.height / 2);

    // Red Goal Triangle
    _drawTriangle(canvas, centerOffset, Offset(step * 6, step * 6), Offset(step * 6, step * 9), mainColors[PlayerColor.red]!, centerTrianglePaint);
    // Green Goal Triangle
    _drawTriangle(canvas, centerOffset, Offset(step * 6, step * 6), Offset(step * 9, step * 6), mainColors[PlayerColor.green]!, centerTrianglePaint);
    // Yellow Goal Triangle
    _drawTriangle(canvas, centerOffset, Offset(step * 9, step * 6), Offset(step * 9, step * 9), mainColors[PlayerColor.yellow]!, centerTrianglePaint);
    // Blue Goal Triangle
    _drawTriangle(canvas, centerOffset, Offset(step * 6, step * 9), Offset(step * 9, step * 9), mainColors[PlayerColor.blue]!, centerTrianglePaint);
  }

  void _drawHomeBaseBlock(Canvas canvas, Offset offset, double w, double h, Color c, Paint p, Paint stroke) {
    final outerRect = Rect.fromLTWH(offset.dx, offset.dy, w, h);
    p.color = c.withOpacity(0.15);
    canvas.drawRect(outerRect, p);
    canvas.drawRect(outerRect, stroke);

    // Draw stylized inner player container dashboard layout rings
    p.color = c.withOpacity(0.6);
    final double radius = w / 5;
    canvas.drawCircle(Offset(offset.dx + w * 0.25, offset.dy + h * 0.25), radius, p);
    canvas.drawCircle(Offset(offset.dx + w * 0.75, offset.dy + h * 0.25), radius, p);
    canvas.drawCircle(Offset(offset.dx + w * 0.25, offset.dy + h * 0.75), radius, p);
    canvas.drawCircle(Offset(offset.dx + w * 0.75, offset.dy + h * 0.75), radius, p);
  }

  void _colorTrackCell(Canvas canvas, Rect r, Paint p, Color color) {
    p.color = color;
    canvas.drawRect(r.deflate(2), p);
  }

  void _drawTriangle(Canvas canvas, Offset p1, Offset p2, Offset p3, Color c, Paint p) {
    p.color = c.withOpacity(0.8);
    final path = Path()..moveTo(p1.dx, p1.dy)..lineTo(p2.dx, p2.dy)..lineTo(p3.dx, p3.dy)..close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant LudoBoardEnginePainter oldDelegate) => true;
}