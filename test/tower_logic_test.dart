import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:vertical_tower_flutter/logic/tower_logic.dart';

/// Unit tests for the pure tower logic — mirrors the Godot headless suite.

void main() {
  late TowerLogic logic;

  setUp(() {
    logic = TowerLogic()..seed(12345)..reset();
    logic.spawnTimer = 100000; // suppress background spawns for determinism
  });

  void advance(TowerLogic l, double seconds) {
    l.spawnTimer = 100000;
    final steps = max(1, (seconds / 0.05).ceil());
    final dt = seconds / steps;
    for (var i = 0; i < steps; i++) {
      l.update(dt);
    }
  }

  group('moveToFloor', () {
    test('sets target and moving flag', () {
      logic.moveToFloor(3);
      logic.moveToFloor(3);
      expect(logic.targetFloor, 3);
      expect(logic.moving, isTrue);
    });
  });

  group('car arrives and delivers', () {
    test('boards at origin and drops at destination', () {
      logic.testAddPerson(0, 3);
      logic.testAddPerson(0, 3);
      logic.moveToFloor(0);
      expect(logic.waitingCount(), 2);
      expect(logic.inCarCount(), 0);

      advance(logic, 0.5);
      expect(logic.inCarCount(), 2);
      expect(logic.waitingCount(), 0);

      logic.moveToFloor(3);
      advance(logic, 2.5);
      expect((logic.floorPos - 3.0).abs(), lessThan(0.001));
      expect(logic.delivered, 2);
    });
  });

  group('capacity limit', () {
    test('boards at most capacity', () {
      logic.capacityLimit = 2;
      for (var i = 0; i < 3; i++) {
        logic.testAddPerson(0, 9);
      }
      logic.moveToFloor(0);
      advance(logic, 0.5);
      expect(logic.inCarCount(), 2);
      expect(logic.waitingCount(), 1);
    });
  });

  group('win condition', () {
    test('wins when target reached and stops', () {
      logic.targetToWin = 2;
      logic.testAddPerson(0, 1);
      logic.testAddPerson(1, 0);
      logic.moveToFloor(1);
      advance(logic, 2.0);
      logic.moveToFloor(0);
      advance(logic, 2.0);
      expect(logic.won, isTrue);
      expect(logic.gameOver, isTrue);
    });
  });

  group('time limit', () {
    test('game over when time expires, not won', () {
      logic.timeLeft = 1.0;
      advance(logic, 1.5);
      expect(logic.gameOver, isTrue);
      expect(logic.won, isFalse);
    });
  });

  group('spawn validity', () {
    test('spawned people have valid distinct floors', () {
      logic.spawnTimer = 0.0;
      logic.targetToWin = 1000;
      logic.timeLeft = 1000.0;
      logic.update(0.0);
      advance(logic, 12.0);
      expect(logic.people, isNotEmpty);
      for (final p in logic.people) {
        expect(p.from, isNot(p.to), reason: 'spawned person must have distinct floors');
        expect(p.from, inInclusiveRange(0, TowerLogic.floorCount - 1));
        expect(p.to, inInclusiveRange(0, TowerLogic.floorCount - 1));
      }
    });
  });
}
