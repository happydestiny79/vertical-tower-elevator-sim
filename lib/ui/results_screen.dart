import 'package:flutter/material.dart';

import '../logic/round_result.dart';
import '../persistence/stats_store.dart';
import 'round_screen.dart';

/// End-of-round card: win/lose, deliveries, best, a new-best badge, and the
/// cumulative stats (rounds/wins). Enters with a quick scale+fade so the result
/// feels like an event — unless [reduceMotion] is on (accessibility), in which
/// case it appears statically (Key 'results_static') with no animation; the
/// animated path is wrapped in Key 'results_animated'. [textScale] is applied
/// once via a [MediaQuery] text scaler and passed to "Play again".
class ResultsScreen extends StatefulWidget {
  const ResultsScreen({
    super.key,
    required this.result,
    this.textScale = 1.0,
    this.reduceMotion = false,
    this.stats,
  });

  final RoundResult result;
  final double textScale;
  final bool reduceMotion;
  final Stats? stats;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

class _ResultsScreenState extends State<ResultsScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  late final Animation<double> _fade;
  late final Animation<double> _pop;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
    _fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    _pop = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _c, curve: Curves.easeOutBack),
    );
    // Respect the reduce-motion setting: skip the entrance animation entirely.
    if (!widget.reduceMotion) _c.forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
      child: widget.reduceMotion
          ? KeyedSubtree(
              key: const Key('results_static'),
              child: _ResultsBody(
                result: widget.result,
                textScale: widget.textScale,
                stats: widget.stats,
              ),
            )
          : KeyedSubtree(
              key: const Key('results_animated'),
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, child) => Transform.scale(
                  scale: _pop.value,
                  child: FadeTransition(opacity: _fade, child: child),
                ),
                child: _ResultsBody(
                  result: widget.result,
                  textScale: widget.textScale,
                  stats: widget.stats,
                ),
              ),
            ),
    );

    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(widget.textScale),
      ),
      child: Scaffold(
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Center(child: content),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResultsBody extends StatelessWidget {
  const _ResultsBody({
    required this.result,
    this.textScale = 1.0,
    this.stats,
  });

  final RoundResult result;
  final double textScale;
  final Stats? stats;

  @override
  Widget build(BuildContext context) {
    final best = result.updated.bestDeliveries;
    final title = result.won ? 'You win!' : "Time's up";
    final titleColor = result.won
        ? const Color(0xFF99E6A6)
        : const Color(0xFFE07A7A);

    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 38,
            fontWeight: FontWeight.w700,
            color: titleColor,
          ),
        ),
        const SizedBox(height: 24),
        Text(
          '${result.delivered} delivered',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            color: Color(0xFFEBF0FF),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Best: $best',
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 18,
            color: Color(0xFF9EA6B8),
          ),
        ),
        if (stats != null) ...[
          const SizedBox(height: 8),
          Text(
            'Rounds: ${stats!.rounds}    Wins: ${stats!.wins}',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 16,
              color: Color(0xFF9EA6B8),
            ),
          ),
        ],
        if (result.improved && result.delivered > 0) ...[
          const SizedBox(height: 12),
          const Text(
            'New best!',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xFFF2BF3F),
            ),
          ),
        ],
        const SizedBox(height: 40),
        FilledButton(
          onPressed: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => RoundScreen(textScale: textScale),
            ),
          ),
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(60),
            textStyle: const TextStyle(fontSize: 20),
          ),
          child: const Text('Play again'),
        ),
        const SizedBox(height: 12),
        OutlinedButton(
          onPressed: () => Navigator.of(context).popUntil((r) => r.isFirst),
          style: OutlinedButton.styleFrom(
            minimumSize: const Size.fromHeight(56),
          ),
          child: const Text('Main menu'),
        ),
      ],
    );
  }
}