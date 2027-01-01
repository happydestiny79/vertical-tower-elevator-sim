import 'dart:async';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../audio/sfx.dart';
import '../haptics.dart';
import '../logic/round_result.dart';
import '../logic/tower_logic.dart';
import '../persistence/progression_store.dart';
import '../persistence/stats_store.dart';
import 'how_to_play_dialog.dart';
import 'results_screen.dart';

/// The game itself: full-screen tower + HUD, tap a floor to route the car.
///
/// Onboarding: a how-to-play dialog via the "?" button (top corner) or the menu.
/// Intuitiveness: a nearest-pickup / target-floor highlight and a pickup/dropoff
/// toast when the car arrives. Feel: arrival pulse, idle bobbing, a win ring
/// burst with a short celebration beat, tap/deliver sounds, and haptics — all
/// non-blocking and failure-tolerant. Haptics go through [Haptics] so the menu
/// toggle can gate them. Each finished round is recorded to [StatsStore]
/// (rounds/wins) and the cumulative totals are shown on results.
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
  Timer? _toastTimer;
  bool _paused = false;
  bool _finished = false;
  bool _celebrating = false;
  bool _showHint = true;
  String? _toast;
  int _bestBefore = 0;
  Stats _startStats = const Stats(rounds: 0, wins: 0);

  // Feel state.
  double _feelClock = 0.0;
  double _pulse = 0.0;
  bool _wasMoving = false;
  double? _winAt;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadBest();
    _loadStats();
    _loadHintPref();
    _startTicker();
    // Onboarding: the how-to-play is opened via the "?" button (top corner)
    // or from the menu — no blocking modal on the round itself.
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

  Future<void> _loadHintPref() async {
    final seen = await SharedPreferences.getInstance();
    if (!mounted) return;
    final played = seen.getBool('howto_played'); // sync bool? in this version
    if (!mounted) return;
    setState(() => _showHint = !(played ?? false));
  }

  void _dismissHint() {
    setState(() => _showHint = false);
    SharedPreferences.getInstance().then((s) => s.setBool('howto_played', true));
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _celebrationTimer?.cancel();
    _toastTimer?.cancel();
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
      Sfx.stop();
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
        final prevInCar = logic.inCarCount();
        logic.update(1 / 60);

        // Arrival pulse when the car comes to rest.
        if (_wasMoving && !logic.moving) _pulse = 1.0;
        _wasMoving = logic.moving;
        _pulse = (_pulse - (1 / 60) * 2.2).clamp(0.0, 1.0);

        // Pickup/dropoff feedback when the car is stopped at a floor.
        final arrived = !logic.moving && logic.floorPos == logic.targetFloor.toDouble();
        if (arrived && (logic.delivered != prevDelivered || logic.inCarCount() != prevInCar)) {
          final picked = logic.inCarCount() - prevInCar;
          final dropped = logic.delivered - prevDelivered;
          final parts = <String>[
            if (picked > 0) 'Picked up $picked',
            if (dropped > 0) 'Dropped off $dropped',
          ];
          if (parts.isNotEmpty) _showToast(parts.join('  ·  '));
        }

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

  void _showToast(String message) {
    setState(() => _toast = message);
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(milliseconds: 1400), () {
      if (mounted) setState(() => _toast = null);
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
          return Stack(
            children: [
              GestureDetector(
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
              ),
              // "?" how-to-play button (top corner).
              Positioned(
                top: 8,
                right: 8,
                child: Semantics(
                  label: 'How to play',
                  child: IconButton(
                    tooltip: 'How to play',
                    icon: const Icon(Icons.help_outline),
                    onPressed: () => showHowToPlay(context),
                  ),
                ),
              ),
              // One-time guided hint banner (non-blocking: sits above the floor area,
                  // so floor taps still work). Dismissed by tap or "Got it".
                  if (_showHint)
                    Positioned(
                      top: 8,
                      left: 8,
                      right: 64,
                      child: Semantics(
                        label: 'Tap a floor to move the elevator. The floor with waiting people nearest the car is highlighted.',
                        child: GestureDetector(
                          onTap: _dismissHint,
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E2433),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFF6EC1FF)),
                            ),
                            child: const Text(
                              'Tap a floor to move the car — nearest pickup is highlighted. Tap to dismiss.',
                              style: TextStyle(color: Color(0xFFBFD4FF), fontSize: 13),
                            ),
                          ),
                        ),
                      ),
                    ),
              // Pickup/dropoff toast.
              if (_toast != null)
                Positioned(
                  top: 96,
                  left: 0,
                  right: 0,
                  child: Center(
                    child: Semantics(
                      label: _toast!,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1E2433),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFF2BF3F)),
                        ),
                        child: Text(
                          _toast!,
                          style: const TextStyle(color: Color(0xFFEBF0FF), fontSize: 18),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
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
    // Background: vertical sky gradient.
    final sky = Paint()
      ..shader = ui.Gradient.linear(
        const Offset(0, 0),
        Offset(0, size.height),
        [
          const Color(0xFF1B2233),
          const Color(0xFF2E3E5C),
        ],
      );
    canvas.drawRect(Offset.zero & size, sky);

    const hudTop = 140.0;
    const bottomPad = 60.0;
    final floorH = math.min(
      (size.height - hudTop - bottomPad) / TowerLogic.floorCount,
      96.0,
    );
    final w = size.width;
    final cx = w * 0.5;

    // City skyline silhouette along the bottom.
    final rnd = math.Random(7);
    final skylinePaint = Paint()..color = const Color(0xFF0E1220);
    var bx = -20.0;
    while (bx < w + 20) {
      final bw = 34.0 + rnd.nextInt(46);
      final bh = 40.0 + rnd.nextInt(120);
      canvas.drawRect(
        Rect.fromLTWH(bx, size.height - bottomPad - bh, bw, bh),
        skylinePaint,
      );
      bx += bw + 6.0 + rnd.nextInt(14);
    }

    final linePaint = Paint()
      ..color = const Color(0xFF3D4557)
      ..strokeWidth = 2;

    final baseStyle =
        TextStyle(color: const Color(0xFF9EA6B8), fontSize: 22 * textScale);

    // Nearest pickup (hint) and target floor for highlighting.
    final nextPickup = logic.nextPickupFloor();
    final target = logic.targetFloor;

    for (var i = 0; i < TowerLogic.floorCount; i++) {
      final y = hudTop + i * floorH;
      final isTarget = i == target && logic.moving;
      final isNext = i == nextPickup;
      // Floor band + highlight.
      if (isTarget || isNext) {
        canvas.drawRect(
          Rect.fromLTRB(20, y - 2, w - 20, y + floorH - 2),
          Paint()
            ..color = (isTarget ? const Color(0xFFF2BF3F) : const Color(0xFF6EC1FF))
                .withValues(alpha: 0.12),
        );
      }
      canvas.drawLine(Offset(40, y), Offset(w - 40, y), linePaint);
      final tp = TextPainter(
        text: TextSpan(style: baseStyle, text: '${i + 1}'),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(24, y + 8));
      if (isNext) {
        // A small "pickup" dot marker on the left of the floor.
        canvas.drawCircle(
          Offset(64, y + floorH * 0.5),
          6,
          Paint()..color = const Color(0xFF6EC1FF),
        );
      }
    }

    // Elevator car (rounded, with a window), with arrival pulse scale.
    final carH = floorH * 0.62;
    final here = logic.floorPos.round();
    final cy = hudTop + here * floorH - carH * 0.5;
    final scale = 1.0 + pulse * 0.08;
    final carRect = Rect.fromCenter(
      center: Offset(cx, cy + carH / 2),
      width: 120 * scale,
      height: carH * scale,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(carRect, const Radius.circular(10)),
      Paint()..color = const Color(0xFFF2BF3F),
    );
    // Window.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        carRect.deflate(14.0),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFFFFF3D6),
    );
    // Door line.
    canvas.drawLine(
      Offset(cx, carRect.top + 10),
      Offset(cx, carRect.bottom - 10),
      Paint()
        ..color = const Color(0xFFC99A2E)
        ..strokeWidth = 3,
    );

    // Win ring burst: expanding, fading rings from the car.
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

    // People waiting at their floor (simple figures: head + body), gentle bob.
    final bob = math.sin(feelClock * 3.0) * 2.0;
    for (final p in logic.people) {
      if (p.inCar) continue;
      final y = hudTop + p.from * floorH + bob;
      final cxp = w - 120;
      // Head.
      canvas.drawCircle(
        Offset(cxp, y - 8),
        7,
        Paint()..color = _hslColor((p.id * 0.61803398875) % 1.0, 0.6, 0.62),
      );
      // Body.
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(cxp, y + 8),
          width: 12.0,
          height: 16.0,
        ),
        Paint()..color = _hslColor((p.id * 0.61803398875) % 1.0, 0.5, 0.5),
      );
    }

    // People inside the car (figures).
    var slot = 0;
    for (final p in logic.people) {
      if (!p.inCar) continue;
      final off = (slot % 3) * 22.0 - 22.0;
      final px = cx - 40 + off;
      final py = cy + carH * 0.3;
      canvas.drawCircle(Offset(px, py - 6), 5, Paint()..color = Colors.white);
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(px, py + 5),
          width: 9.0,
          height: 11.0,
        ),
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