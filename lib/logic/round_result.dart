import 'progression.dart';

/// The outcome of one finished round, compared against the prior best.
class RoundResult {
  const RoundResult({
    required this.won,
    required this.delivered,
    required this.bestBefore,
  });

  final bool won;
  final int delivered;
  final int bestBefore;

  Progression get updated =>
      Progression(bestDeliveries: bestBefore).submit(delivered).progression;

  bool get improved => delivered > bestBefore;
}