import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_tower_flutter/logic/round_result.dart';
import 'package:vertical_tower_flutter/persistence/stats_store.dart';
import 'package:vertical_tower_flutter/ui/results_screen.dart';

/// Stats (rounds/wins): store default/round-trip, the recordRound increment,
/// and the results card showing (or omitting) the cumulative line.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Stats', () {
    test('recordRound increments rounds and wins', () {
      const s = Stats(rounds: 3, wins: 1);
      expect(s.recordRound(won: true).rounds, 4);
      expect(s.recordRound(won: true).wins, 2);
      expect(s.recordRound(won: false).rounds, 4);
      expect(s.recordRound(won: false).wins, 1); // unchanged
    });

    test('StatsStore defaults to 0/0 and round-trips', () async {
      SharedPreferences.setMockInitialValues({});
      expect((await StatsStore.load()).rounds, 0);
      expect((await StatsStore.load()).wins, 0);
      await StatsStore.save(const Stats(rounds: 7, wins: 3));
      final s = await StatsStore.load();
      expect(s.rounds, 7);
      expect(s.wins, 3);
    });
  });

  testWidgets('results screen shows cumulative stats when provided', (t) async {
    SharedPreferences.setMockInitialValues({});
    final result = RoundResult(won: true, delivered: 12, bestBefore: 0);
    await t.pumpWidget(MaterialApp(
      home: ResultsScreen(
        result: result,
        stats: const Stats(rounds: 5, wins: 2),
      ),
    ));
    await t.pumpAndSettle();
    expect(find.textContaining('Rounds: 5'), findsOneWidget);
    expect(find.textContaining('Wins: 2'), findsOneWidget);
  });

  testWidgets('results screen omits stats line when stats not provided', (t) async {
    SharedPreferences.setMockInitialValues({});
    final result = RoundResult(won: true, delivered: 12, bestBefore: 0);
    await t.pumpWidget(MaterialApp(home: ResultsScreen(result: result)));
    await t.pumpAndSettle();
    expect(find.textContaining('Rounds:'), findsNothing);
    expect(find.textContaining('Wins:'), findsNothing);
  });
}