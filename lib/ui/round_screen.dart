import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../audio/sfx.dart';
import '../haptics.dart';
import '../logic/round_result.dart';
import '../logic/tower_logic.dart';
import '../persistence/progression_store.dart';
import '../persistence/stats_store.dart';
import 'results_screen.dart';

/// The game itself: full-screen tower + HUD, tap a floor to route the car.
///
/// Pass 3 feel: arrival pulse, idle bobbing, a win ring burst with a short
/// celebration beat (so the FX is actually visible), tap/deliver sounds, and
/// haptics. All feedback is non-blocking and failure-tolerant — audio/haptics
/// must never break or stall a round. Haptics go through [Haptics] so the
/// menu toggle can gate them. Each finished round is recorded to [StatsStore]
/// (rounds/wins) and the cumulative totals are shown on the results card.
class RoundScreen extends StatefulWidget {
  const RoundScreen({super.key, this.logic, this.textScale = 1.0, this.reduceMotion = false});

  /// Optional injected logic (tests only; defaults to a fresh seeded round).
  final TowerLogic? logic;

  /// Text scale for the canvas HUD/floor numbers (the painter doesn't read
  /// [MediaQuery], so the value is passed down explicitly).
  final double textScale;

  /// Reduce-motion (accessibility): passed to the results card so it skips its
  /// entrance animation when on.
  final bool reduceMotion;

  @override
  State<RoundScreen> createState() => _RoundScreenState();
}

class _RoundScreenState extends State<RoundScreen> with WidgetsBindingObserver {
  late final TowerLogic logic =
      widget.logic ?? (TowerLogic()..seed(12345)..reset());

  Timer? _ticker;
  Timer? _celebrationTimer;
  bool _paused = false;
  bool _finished = false;
  bool _celebrating = false;
  int _bestBefore = 0;
  Stats _startStats = const Stats(rounds: 0, wins: 0);

  // Feel state.
  double _feelClock = 0.0; // advances even after game over (drives FX)
  double _pulse = 0.0; // arrival pulse, decays 0..1
  bool _wasMoving = false;
  double? _winAt; // feel-clock time of the win, for the ring burst

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadBest();
    _loadStats();
    _startTicker();
  }

  Future<void> _loadBest() async {
    final p = await ProgressionStore.load();
    if (!mounted) return;
    setState(() => _bestBefore = p.bestDeliveries);
  }

  Future<void> _loadStats() async {
    final s = await StatsStore.load();
    if (!mounted) return;
    setState(() => _startStats = s);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _celebrationTimer?.cancel();
    Sfx.stop();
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
      _celebrationTimer?.cancel();
      _celebrating = false;
      Sfx.stop(); // audio-focus lite: silence on background
    } else {
      _startTicker();
    }
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(milliseconds: 16), (_) {
      if (!mounted || _paused || _finished) return;
      setState(() {
        _feelClock += 1 / 60;
        final prevDelivered = logic.delivered;
        logic.update(1 / 60);

        // Arrival pulse when the car comes to rest.
        if (_wasMoving && !logic.moving) _pulse = 1.0;
        _wasMoving = logic.moving;
        _pulse = (_pulse - (1 / 60) * 2.2).clamp(0.0, 1.0);

        // Delivery feedback (count went up).
        if (logic.delivered > prevDelivered) {
          Sfx.deliver();
          Haptics.lightImpact();
        }

        // Win: celebrate on a separate beat so the rings are visible.
        if (logic.won && !_celebrating) {
          _celebrating = true;
          _winAt = _feelClock;
          Sfx.win();
          Haptics.heavyImpact();
          _celebrationTimer = Timer(
            const Duration(milliseconds: 1500),
            _finishRound,
          );
          return;
        }

        // Time out: immediate result with a low tone.
        if (logic.gameOver && !_celebrating) {
          Sfx.lose();
          Haptics.mediumImpact();
          _finishRound();
        }
      });
    });
  }

  void _finishRound() {
    if (_finished) return;
    _finished = true;
    _celebrationTimer?.cancel();
    final result = RoundResult(
      won: logic.won,
      delivered: logic.delivered,
      bestBefore: _bestBefore,
    );
    ProgressionStore.save(result.updated);
    // Record this round in the cumulative stats (fire-and-forget, like best).
    final updated = _startStats.recordRound(won: result.won);
    StatsStore.save(updated);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultsScreen(
          result: result,
          textScale: widget.textScale,
          reduceMotion: widget.reduceMotion,
          stats: updated,
        ),
      ),
    );
  }

  String _announcement() =>
      'Round. Delivered ${logic.delivered} of ${logic.targetToWin}. '
      'Time ${logic.timeLeft.toStringAsFixed(0)} seconds. '
      'Elevator on floor ${logic.floorPos.round() + 1}. '
      '${logic.gameOver ? (logic.won ? 'Round won.' : "Time's up.") : ''}';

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
      Sfx.tap();
      Haptics.selectionClick();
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
            child: Semantics(
              container: true,
              label: _announcement(),
              child: CustomPaint(
                painter: _TowerPainter(
                  logic,
                  _pulse,
                  _winAt,
                  _feelClock,
                  widget.textScale,
                ),
                size: size,
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TowerPainter extends CustomPainter {
  _TowerPainter(this.logic, this.pulse, this.winAt, this.feelClock, this.textScale);

  final TowerLogic logic;
  final double pulse;
  final double? winAt;
  final double feelClock;
  final double textScale;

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

    final baseStyle =
        TextStyle(color: const Color(0xFF9EA6B8), fontSize: 22 * textScale);

    for (var i = 0; i < TowerLogic.floorCount; i++) {
      final y = hudTop + i * floorH;
      canvas.drawLine(Offset(40, y), Offset(w - 40, y), linePaint);
      final tp = TextPainter(
        text: TextSpan(style: baseStyle, text: '${i + 1}'),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(24, y + 8));
    }

    // Elevator car (with arrival pulse scale).
    final carH = floorH * 0.62;
    final here = logic.floorPos.round();
    final cy = hudTop + here * floorH - carH * 0.5;
    final scale = 1.0 + pulse * 0.08;
    final carRect = Rect.fromCenter(
      center: Offset(cx, cy + carH / 2),
      width: 120 * scale,
      height: carH * scale,
    );
    canvas.drawRect(carRect, Paint()..color = const Color(0xFFF2BF3F));
    canvas.drawRect(
      carRect,
      Paint()
        ..color = const Color(0x59FFFFFF)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    // Win ring burst: expanding, fading rings from the car (runs on its own
    // clock so it stays visible during the celebration beat).
    if (winAt != null) {
      final t = (feelClock - winAt!).clamp(0.0, 1.4) / 1.4;
      if (t >= 0 && t < 1) {
        for (var r = 0; r < 3; r++) {
          final lag = (t + r * 0.12).clamp(0.0, 1.0);
          final radius = 40 + lag * (w * 0.55);
          canvas.drawCircle(
            Offset(cx, cy + carH / 2),
            radius,
            Paint()
              ..color = const Color(0xFFF2BF3F)
                  .withValues(alpha: (1 - lag) * 0.5)
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3 * (1 - lag) + 1,
          );
        }
      }
    }

    // People waiting at their floor (gentle bob).
    final bob = math.sin(feelClock * 3.0) * 2.0;
    for (final p in logic.people) {
      if (p.inCar) continue;
      final y = hudTop + p.from * floorH + bob;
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
        text: TextSpan(style: TextStyle(color: color, fontSize: fs * textScale)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(24, y - fs * textScale));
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
  bool shouldRepaint(covariant _TowerPainter old) =>
      old.logic != logic ||
      old.pulse != pulse ||
      old.winAt != winAt ||
      old.feelClock != feelClock ||
      old.textScale != textScale;
}