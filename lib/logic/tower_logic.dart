import 'dart:math';

/// Pure game logic for the Vertical Tower & Elevator Sim.
/// No rendering, no widgets, no I/O — unit-testable in Dart.

class Person {
  final int id;
  final int from;
  final int to;
  bool inCar = false;

  Person(this.id, this.from, this.to);
}

class TowerLogic {
  static const int floorCount = 10;
  static const int capacity = 4;
  static const double speed = 2.2; // floors per second
  static const int winTarget = 12;
  static const double startTime = 60.0;

  Random _rng = Random(0);

  int floors = floorCount;
  int capacityLimit = capacity;
  int targetToWin = winTarget;

  double floorPos = 0.0; // continuous position, floors are 0-indexed
  int targetFloor = 0;
  bool moving = false;

  List<Person> people = [];
  int nextId = 1;

  double elapsed = 0.0;
  double timeLeft = startTime;
  int delivered = 0;
  bool gameOver = false;
  bool won = false;

  double spawnTimer = 0.0;

  /// Seeds the RNG. Re-seedable so tests/retries get reproducible runs.
  void seed(int s) => _rng = Random(s);

  void reset() {
    floorPos = 0.0;
    targetFloor = 0;
    moving = false;
    people.clear();
    nextId = 1;
    elapsed = 0.0;
    timeLeft = startTime;
    delivered = 0;
    gameOver = false;
    won = false;
    spawnTimer = 0.0;
  }

  void moveToFloor(int f) {
    if (gameOver) return;
    targetFloor = f.clamp(0, floors - 1);
    moving = (floorPos - targetFloor).abs() > 0.001;
  }

  int waitingCount() => people.where((p) => !p.inCar).length;

  int inCarCount() => people.where((p) => p.inCar).length;

  void update(double delta) {
    if (gameOver) return;

    elapsed += delta;
    timeLeft -= delta;
    if (timeLeft <= 0.0) {
      timeLeft = 0.0;
      gameOver = true;
      won = false;
      return;
    }

    if (moving) {
      final step = speed * delta;
      final diff = targetFloor - floorPos;
      if (diff.abs() <= step) {
        floorPos = targetFloor.toDouble();
        moving = false;
      } else {
        floorPos += diff.sign * step;
      }
    }

    _atFloor();

    spawnTimer -= delta;
    if (spawnTimer <= 0.0) {
      _spawn();
      final t = (elapsed / 60.0).clamp(0.0, 1.0);
      spawnTimer = 0.9 - 0.45 * t;
    }

    if (delivered >= targetToWin) {
      gameOver = true;
      won = true;
    }
  }

  void _atFloor() {
    final here = floorPos.round();

    // Alight everyone whose destination is this floor.
    for (final p in people) {
      if (p.inCar && p.to == here) {
        p.inCar = false;
        delivered++;
      }
    }

    // Board everyone waiting here, up to capacity.
    for (final p in people) {
      if (!p.inCar && p.from == here) {
        if (inCarCount() < capacityLimit) p.inCar = true;
      }
    }
  }

  void _spawn() {
    final from = _rng.nextInt(floors);
    var to = _rng.nextInt(floors);
    if (to == from) to = (to + 1) % floors;
    people.add(Person(nextId, from, to));
    nextId++;
  }

  // Nearest floor with waiting people (for an in-round hint / highlight).
  /// Returns -1 if nobody is waiting. Ties broken by the most waiting.
  int nextPickupFloor() {
    final counts = <int, int>{};
    for (final p in people) {
      if (p.inCar) continue;
      counts[p.from] = (counts[p.from] ?? 0) + 1;
    }
    if (counts.isEmpty) return -1;
    final candidates = counts.keys.toList();
    candidates.sort((a, b) {
      final da = (a - floorPos).abs();
      final db = (b - floorPos).abs();
      if ((da - db).abs() > 0.001) return da.compareTo(db);
      return (counts[b] ?? 0).compareTo(counts[a] ?? 0);
    });
    return candidates.first;
  }

  // Test helpers (not part of the runtime API).
  void testAddPerson(int from, int to) {
    people.add(Person(nextId, from, to));
    nextId++;
  }
}
