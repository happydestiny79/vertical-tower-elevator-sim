// Pure progression rules for the Vertical Tower & Elevator Sim.
// No I/O, no widgets — unit-testable in Dart.

class Progression {
  const Progression({required this.bestDeliveries});

  /// Highest single-round deliveries achieved so far.
  final int bestDeliveries;

  /// Applies [delivered] to the record.
  ///
  /// Returns the updated progression and whether this round set a new best.
  ({Progression progression, bool improved}) submit(int delivered) {
    final improved = delivered > bestDeliveries;
    return (
      progression: Progression(bestDeliveries: improved ? delivered : bestDeliveries),
      improved: improved,
    );
  }
}