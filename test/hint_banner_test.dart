import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_tower_flutter/logic/tower_logic.dart';
import 'package:vertical_tower_flutter/ui/round_screen.dart';

/// One-time guided hint banner on the round: shows before first play, is
/// non-blocking (floor taps still work), and persists after dismissal.
void main() {
  testWidgets('hint banner shows before first play and dismisses + persists', (t) async {
    SharedPreferences.setMockInitialValues({});
    final logic = TowerLogic()..seed(1)..reset();
    await t.pumpWidget(MaterialApp(
      home: RoundScreen(logic: logic),
    ));
    // Let the pref load.
    await t.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Tap a floor to move the car'), findsOneWidget);

    // Floor tap still works while the banner is shown (non-blocking).
    final size = t.getSize(find.byType(CustomPaint).first);
    await t.tapAt(Offset(size.width * 0.5, size.height * 0.6));
    await t.pump(const Duration(milliseconds: 300));
    // Car moved toward that floor (target set) — banner still there (not dismissed).
    expect(find.textContaining('Tap a floor to move the car'), findsOneWidget);

    // Dismiss it.
    await t.tap(find.textContaining('Tap a floor to move the car'));
    await t.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Tap a floor to move the car'), findsNothing);

    // Persisted.
    final prefs = await SharedPreferences.getInstance();
    final played = prefs.getBool('howto_played');
    expect(played, isTrue);
  });
}