import 'package:flutter_test/flutter_test.dart';
import 'package:vertical_tower_flutter/logic/progression.dart';
import 'package:vertical_tower_flutter/logic/round_result.dart';

/// Unit tests for pure progression rules (no platform channels).

void main() {
  group('Progression.submit', () {
    test('zero best accepts any positive round', () {
      final p = const Progression(bestDeliveries: 0).submit(12);
      expect(p.progression.bestDeliveries, 12);
      expect(p.improved, isTrue);
    });

    test('lower round does not lower the best', () {
      final p = const Progression(bestDeliveries: 20).submit(5);
      expect(p.progression.bestDeliveries, 20);
      expect(p.improved, isFalse);
    });

    test('equal round is not an improvement', () {
      final p = const Progression(bestDeliveries: 20).submit(20);
      expect(p.progression.bestDeliveries, 20);
      expect(p.improved, isFalse);
    });

    test('higher round sets a new best', () {
      final p = const Progression(bestDeliveries: 20).submit(21);
      expect(p.progression.bestDeliveries, 21);
      expect(p.improved, isTrue);
    });

    test('a zero-delivery loss does not beat a positive best', () {
      final p = const Progression(bestDeliveries: 7).submit(0);
      expect(p.progression.bestDeliveries, 7);
      expect(p.improved, isFalse);
    });
  });

  group('RoundResult', () {
    test('updated reflects the new best and improved flags the win', () {
      final r = RoundResult(won: true, delivered: 15, bestBefore: 12);
      expect(r.improved, isTrue);
      expect(r.updated.bestDeliveries, 15);
    });

    test('improved is false when the round matches the prior best', () {
      final r = RoundResult(won: false, delivered: 12, bestBefore: 12);
      expect(r.improved, isFalse);
      expect(r.updated.bestDeliveries, 12);
    });

    test('a loss with a new personal count still records it', () {
      final r = RoundResult(won: false, delivered: 9, bestBefore: 5);
      expect(r.improved, isTrue);
      expect(r.updated.bestDeliveries, 9);
    });
  });
}