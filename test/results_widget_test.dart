import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vertical_tower_flutter/logic/round_result.dart';
import 'package:vertical_tower_flutter/ui/results_screen.dart';

/// Presentation tests for the end-of-round card and the progression hook.

void main() {
  testWidgets('shows a new-best badge when the round beats the prior best',
      (tester) async {
    final result = RoundResult(won: true, delivered: 15, bestBefore: 12);

    await tester.pumpWidget(
      MaterialApp(home: ResultsScreen(result: result)),
    );
    await tester.pumpAndSettle();

    expect(find.text('You win!'), findsOneWidget);
    expect(find.text('15 delivered'), findsOneWidget);
    expect(find.text('Best: 15'), findsOneWidget);
    expect(find.text('New best!'), findsOneWidget);
  });

  testWidgets('omits the new-best badge when the round is not a record',
      (tester) async {
    final result = RoundResult(won: false, delivered: 5, bestBefore: 12);

    await tester.pumpWidget(
      MaterialApp(home: ResultsScreen(result: result)),
    );
    await tester.pumpAndSettle();

    expect(find.text("Time's up"), findsOneWidget);
    expect(find.text('5 delivered'), findsOneWidget);
    expect(find.text('Best: 12'), findsOneWidget);
    expect(find.text('New best!'), findsNothing);
  });

  testWidgets('Play again and Main menu buttons are present',
      (tester) async {
    final result = RoundResult(won: false, delivered: 3, bestBefore: 10);

    await tester.pumpWidget(
      MaterialApp(home: ResultsScreen(result: result)),
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Play again'), findsOneWidget);
    expect(find.widgetWithText(OutlinedButton, 'Main menu'), findsOneWidget);
  });
}