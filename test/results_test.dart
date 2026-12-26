import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_tower_flutter/logic/round_result.dart';
import 'package:vertical_tower_flutter/ui/results_screen.dart';
import 'package:vertical_tower_flutter/ui/round_screen.dart';

/// Pass 6: the end-of-round screen (win/lose, best, new-best, actions) must not
/// overflow at large text / small sizes and its actions must navigate correctly.
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => binding.platformDispatcher.textScaleFactorTestValue = 1.0);
  tearDown(() => binding.platformDispatcher.textScaleFactorTestValue = 1.0);

  Widget host(RoundResult r, {double scale = 2.0, Size size = const Size(320, 480)}) {
    return MaterialApp(
      home: ResultsScreen(result: r),
    );
  }

  testWidgets('win renders without overflow at 2x text on a small screen',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1.0;
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(host(const RoundResult(
      won: true,
      delivered: 12,
      bestBefore: 0,
    )));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('You win!'), findsOneWidget);
    expect(find.text('12 delivered'), findsOneWidget);
    expect(find.text('New best!'), findsOneWidget);
  });

  testWidgets('loss renders without overflow at 2x text on a small screen',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1.0;
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(host(const RoundResult(
      won: false,
      delivered: 5,
      bestBefore: 9,
    )));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text("Time's up"), findsOneWidget);
    expect(find.text('5 delivered'), findsOneWidget);
    expect(find.text('New best!'), findsNothing);
  });

  testWidgets('results: Play again starts a round', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final won = const RoundResult(won: true, delivered: 12, bestBefore: 0);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ResultsScreen(result: won)),
              ),
              child: const Text('Open results'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open results'));
    await tester.pumpAndSettle();
    expect(find.text('You win!'), findsOneWidget);

    await tester.tap(find.text('Play again'));
    await tester.pumpAndSettle();
    expect(find.byType(RoundScreen), findsOneWidget);
  });

  testWidgets('results: Main menu returns to the previous route',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final won = const RoundResult(won: true, delivered: 12, bestBefore: 0);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => ResultsScreen(result: won)),
              ),
              child: const Text('Open results'),
            ),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Open results'));
    await tester.pumpAndSettle();
    expect(find.text('You win!'), findsOneWidget);

    await tester.tap(find.text('Main menu'));
    await tester.pumpAndSettle();
    expect(find.text('Open results'), findsOneWidget); // back on the home route
  });
}