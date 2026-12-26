import 'package:flutter/material.dart';

import '../logic/round_result.dart';
import '../ui/round_screen.dart';

/// End-of-round card: win/lose, deliveries, best, and a new-best badge.
class ResultsScreen extends StatelessWidget {
  const ResultsScreen({super.key, required this.result});

  final RoundResult result;

  @override
  Widget build(BuildContext context) {
    final best = result.updated.bestDeliveries;
    final title = result.won ? 'You win!' : "Time's up";
    final titleColor = result.won
        ? const Color(0xFF99E6A6)
        : const Color(0xFFE07A7A);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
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
                    MaterialPageRoute<void>(builder: (_) => const RoundScreen()),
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
            ),
          ),
        ),
      ),
    );
  }
}