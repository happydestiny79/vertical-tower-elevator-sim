import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_tower_flutter/audio/sfx.dart';
import 'package:vertical_tower_flutter/logic/tower_logic.dart';
import 'package:vertical_tower_flutter/main.dart';
import 'package:vertical_tower_flutter/persistence/progression_store.dart';
import 'package:vertical_tower_flutter/ui/results_screen.dart';
import 'package:vertical_tower_flutter/ui/round_screen.dart';

/// Pass 7: end-to-end win wiring. A controlled round is driven to a win, the real
/// RoundScreen finishes it, the results screen shows the win + new best, the best
/// is persisted, and a fresh app (restart) restores it on the menu.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Sfx.soundEnabled = false;
  Sfx.muted = false;

  /// Deterministic won state: 12 people all floor 0 -> 9, capacity 4, three
  /// up/down trips. Drives the pure logic directly (no widget timing).
  TowerLogic buildWonLogic() {
    final l = TowerLogic()..seed(1)..reset();
    for (var i = 0; i < 12; i++) {
      l.people.add(Person(i + 1, 0, 9));
    }
    for (var trip = 0; trip < 3; trip++) {
      l.moveToFloor(9);
      var g = 0;
      while (l.moving && g++ < 200000) {
        l.update(1 / 60);
      }
      l.moveToFloor(0);
      g = 0;
      while (l.moving && g++ < 200000) {
        l.update(1 / 60);
      }
    }
    return l;
  }

  testWidgets('win -> results -> best persisted -> menu shows best on restart',
      (tester) async {
    SharedPreferences.setMockInitialValues({});

    final won = buildWonLogic();
    expect(won.won, isTrue);
    expect(won.delivered, 12);

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => RoundScreen(logic: won)),
              ),
              child: const Text('Start round'),
            ),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('Start round'));
    // Wait for the route to push (explicit pumps; avoid pumpAndSettle on the
    // live round ticker).
    for (var i = 0; i < 30 && find.byType(RoundScreen).evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(RoundScreen), findsOneWidget);

    final injected =
        tester.widget<RoundScreen>(find.byType(RoundScreen)).logic;
    expect(injected?.won, isTrue, reason: 'injected logic not used by RoundScreen');

    // Pump through the win celebration (~1.5s) + finish.
    var sawResults = false;
    for (var i = 0; i < 60 && !sawResults; i++) {
      await tester.pump(const Duration(milliseconds: 200));
      sawResults = find.byType(ResultsScreen).evaluate().isNotEmpty;
    }
    expect(sawResults, isTrue, reason: 'round did not finish to results');

    expect(find.text('You win!'), findsOneWidget);
    expect(find.text('New best!'), findsOneWidget);
    expect(find.text('12 delivered'), findsOneWidget);

    // Best persisted to storage.
    final stored = await ProgressionStore.load();
    expect(stored.bestDeliveries, 12);

    // Simulate a restart: fresh app reads the persisted best on the menu.
    await tester.pumpWidget(const TowerApp());
    await tester.pumpAndSettle();
    expect(find.text('Best: 12 delivered'), findsOneWidget);
  });

  testWidgets('idle round times out -> Time.s up, best unchanged, no new best',
      (tester) async {
    SharedPreferences.setMockInitialValues({'best_deliveries': 10});
    // Idle car: never routes, so the round times out with 0 delivered.
    final idle = TowerLogic()..seed(99)..reset();

    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => RoundScreen(logic: idle)),
              ),
              child: const Text('Start round'),
            ),
          ),
        ),
      ),
    ));

    await tester.tap(find.text('Start round'));
    for (var i = 0; i < 30 && find.byType(RoundScreen).evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(RoundScreen), findsOneWidget);

    // Pump through the full 60s + finish (explicit pumps; live ticker).
    var sawResults = false;
    for (var i = 0; i < 140 && !sawResults; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      sawResults = find.byType(ResultsScreen).evaluate().isNotEmpty;
    }
    expect(sawResults, isTrue, reason: 'idle round did not time out to results');

    expect(find.text("Time's up"), findsOneWidget);
    expect(find.text('New best!'), findsNothing);
    expect(find.text('Best: 10'), findsOneWidget);

    // A loss must not lower or reset the best.
    final stored = await ProgressionStore.load();
    expect(stored.bestDeliveries, 10);
  });
}
