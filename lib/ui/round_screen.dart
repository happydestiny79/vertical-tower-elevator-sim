import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../logic/round_result.dart';
import '../ui/results_screen.dart';
import '../logic/tower_logic.dart';
import '../persistence/progression_store.dart';

/// The game itself: full-screen tower + HUD, tap a floor to route the car.
class RoundScreen extends StatefulWidget {
  const RoundScreen({super.key});

  @override
  State<RoundScreen> createState() => _RoundScreenState();
}

class _RoundScreenState extends State<RoundScreen> with WidgetsBindingObserver {
  late final TowerLogic logic = TowerLogic()..seed(12345)..reset();

  Timer? _ticker;
  bool _paused = false;
  bool _finished = false;
  int _bestBefore = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadBest();
    _startTicker();
  }

  Future<void> _loadBest() async {
    final p = await ProgressionStore.load();
    if (!mounted) return;
    setState(() => _bestBefore = p.bestDeliveries);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final shouldPause = state == AppLifecycleState.paused;
    if (shouldPause == _paused) return;
    _paused = shouldPause;
    if (_paused) {
      _ticker?.cancel();
    } else {
      _startTicker();
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!mounted || _paused || _finished) return;
      setState(() {
        logic.update(1 / 60);
        if (logic.gameOver) _finishRound();
      });
    });
  }

  void _finishRound() {
    if (_finished) return;
    _finished = true;
    final result = RoundResult(
      won: logic.won,
      delivered: logic.delivered,
      bestBefore: _bestBefore,
    );
    ProgressionStore.save(result.updated);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => ResultsScreen(result: result)),
    );
  }

  void _tap(Offset local, Size size) {
    if (_finished) return;
    const hudTop = 140.0;
    const bottomPad = 60.0;
    final floorH = math.min(
      (size.height - hudTop - bottomPad) / TowerLogic.floorCount,
      96.0,
    );
    final idx = ((local.dy - hudTop) / floorH).floor();
    if (idx >= 0 && idx < TowerLogic.floorCount) {
      setState(() => logic.moveToFloor(idx));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF14161E),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          return GestureDetector(
            onTapDown: (d) => _tap(d.localPosition, size),
            child: CustomPaint(
              painter: _TowerPainter(logic),
              size: size,
            ),
          );
        },
      ),
    );
  }
}

class _TowerPainter extends CustomPainter {
  _TowerPainter(this.logic);

  final TowerLogic logic;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF14161E),
    );

    const hudTop = 140.0;
    const bottomPad = 60.0;
    final floorH = math.min(
      (size.height - hudTop - bottomPad) / TowerLogic.floorCount,
      96.0,
    );
    final w = size.width;
    final cx = w * 0.5;

    final linePaint = Paint()
      ..color = const Color(0xFF3D4557)
      ..strokeWidth = 2;

    final baseStyle = TextStyle(color: const Color(0xFF9EA6B8), fontSize: 22);

    for (var i = 0; i < TowerLogic.floorCount; i++) {
      final y = hudTop + i * floorH;
      canvas.drawLine(Offset(40, y), Offset(w - 40, y), linePaint);
      final tp = TextPainter(
        text: TextSpan(style: baseStyle, text: '${i + 1}'),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(24, y + 8));
    }

    // Elevator car
    final carH = floorH * 0.62;
    final here = logic.floorPos.round();
    final cy = hudTop + here * floorH - carH * 0.5;
    final carRect = Rect.fromCenter(
      center: Offset(cx, cy + carH / 2),
      width: 120,
      height: carH,
    );
    canvas.drawRect(carRect, Paint()..color = const Color(0xFFF2BF3F));
    canvas.drawRect(
      carRect,
      Paint()
        ..color = const Color(0x59FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // People waiting at their floor
    for (final p in logic.people) {
      if (p.inCar) continue;
      final y = hudTop + p.from * floorH;
      final hue = (p.id * 0.61803398875) % 1.0;
      canvas.drawCircle(
        Offset(w - 96, y),
        9,
        Paint()..color = _hslColor(hue, 0.55, 1.0),
      );
    }

    // People inside the car
    var slot = 0;
    for (final p in logic.people) {
      if (!p.inCar) continue;
      final off = (slot % 3) * 22.0 - 22.0;
      canvas.drawCircle(
        Offset(cx - 34 + off, cy + carH * 0.32),
        7,
        Paint()..color = Colors.white,
      );
      slot++;
    }

    // HUD
    void hud(String text, double y, double fs, Color color) {
      final tp = TextPainter(
        text: TextSpan(style: TextStyle(color: color, fontSize: fs)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(24, y - fs));
    }

    final status =
        logic.gameOver ? (logic.won ? 'You win!' : "Time's up") : 'Rush hour';
    final statusColor = logic.gameOver
        ? const Color(0xFFD1B159)
        : const Color(0xFF99E6A6);

    hud(
      'Delivered ${logic.delivered} / ${logic.targetToWin}',
      44,
      28,
      const Color(0xFFEBF0FF),
    );
    hud(
      'Waiting ${logic.waitingCount()}   Time ${logic.timeLeft.toStringAsFixed(0)}s',
      82,
      22,
      const Color(0xFFB3BDE0),
    );
    hud(status, 116, 26, statusColor);
  }

  static Color _hslColor(double h, double s, double l) {
    return HSLColor.fromAHSL(1.0, h * 360, s, l).toColor();
  }

  @override
  bool shouldRepaint(covariant _TowerPainter old) => old.logic != logic;
}