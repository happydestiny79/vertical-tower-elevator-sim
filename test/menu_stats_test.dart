import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_tower_flutter/main.dart';
import 'package:vertical_tower_flutter/ui/main_menu_screen.dart';

/// Menu stats display: the menu shows cumulative rounds/wins when played, and
/// omits the line before any round; an app-level test confirms the _MenuGate
/// loads and passes the stored stats to the menu.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('menu shows cumulative rounds/wins when rounds > 0', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(MaterialApp(
      home: MainMenuScreen(
        bestDeliveries: 0,
        muted: false,
        onToggleMute: () {},
        rounds: 7,
        wins: 3,
      ),
    ));
    expect(find.textContaining('Rounds: 7'), findsOneWidget);
    expect(find.textContaining('Wins: 3'), findsOneWidget);
  });

  testWidgets('menu omits the stats line before any round', (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(MaterialApp(
      home: MainMenuScreen(
        bestDeliveries: 0,
        muted: false,
        onToggleMute: () {},
        rounds: 0,
        wins: 0,
      ),
    ));
    expect(find.textContaining('Rounds:'), findsNothing);
  });

  testWidgets('app loads stored stats and shows them on the menu', (t) async {
    SharedPreferences.setMockInitialValues({
      'stats_rounds': 7,
      'stats_wins': 3,
    });
    await t.pumpWidget(const TowerApp());
    await t.pumpAndSettle();
    expect(find.textContaining('Rounds: 7'), findsOneWidget);
    expect(find.textContaining('Wins: 3'), findsOneWidget);
  });
}