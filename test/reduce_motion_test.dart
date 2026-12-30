import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_tower_flutter/logic/round_result.dart';
import 'package:vertical_tower_flutter/persistence/settings_store.dart';
import 'package:vertical_tower_flutter/ui/main_menu_screen.dart';
import 'package:vertical_tower_flutter/ui/results_screen.dart';

/// Reduce motion (accessibility): persistence, the menu toggle, and the
/// results card swapping between a static (results_static) and animated
/// (results_animated) form based on the setting. Keys are used (rather than
/// inspecting Transform/AnimatedBuilder) because the framework injects its own.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SettingsStore reduceMotion', () {
    test('defaults to false and round-trips', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await SettingsStore.loadReduceMotion(), false);
      await SettingsStore.setReduceMotion(true);
      expect(await SettingsStore.loadReduceMotion(), true);
    });
  });

  testWidgets('results card is static (results_static) when reduceMotion is on',
      (t) async {
    SharedPreferences.setMockInitialValues({});
    final result = RoundResult(won: true, delivered: 12, bestBefore: 0);
    await t.pumpWidget(MaterialApp(
      home: ResultsScreen(
        result: result,
        textScale: 1.0,
        reduceMotion: true,
      ),
    ));
    await t.pumpAndSettle();
    expect(find.text('You win!'), findsOneWidget);
    expect(find.byKey(const Key('results_static')), findsOneWidget);
    expect(find.byKey(const Key('results_animated')), findsNothing);
  });

  testWidgets('results card is animated (results_animated) when reduceMotion is off',
      (t) async {
    SharedPreferences.setMockInitialValues({});
    final result = RoundResult(won: true, delivered: 12, bestBefore: 0);
    await t.pumpWidget(MaterialApp(
      home: ResultsScreen(
        result: result,
        textScale: 1.0,
        reduceMotion: false,
      ),
    ));
    await t.pumpAndSettle();
    expect(find.text('You win!'), findsOneWidget);
    expect(find.byKey(const Key('results_animated')), findsOneWidget);
    expect(find.byKey(const Key('results_static')), findsNothing);
  });

  testWidgets('menu reduce-motion switch reflects state and calls back', (t) async {
    SharedPreferences.setMockInitialValues({});
    bool? toggled;
    await t.pumpWidget(MaterialApp(
      home: MainMenuScreen(
        bestDeliveries: 0,
        muted: false,
        onToggleMute: () {},
        onVolumeChanged: (_) {},
        onToggleMusic: () {},
        onTextScaleChanged: (_) {},
        reduceMotion: false,
        onToggleReduceMotion: (v) => toggled = v,
      ),
    ));
    expect(
      t.widget<Switch>(find.byKey(const Key('reduce_motion_switch'))).value,
      false,
    );
    await t.ensureVisible(find.byKey(const Key('reduce_motion_switch')));
    await t.tap(find.byKey(const Key('reduce_motion_switch')));
    await t.pump();
    expect(toggled, true);
  });

  testWidgets('menu reduce-motion switch shows on when reduceMotion is true',
      (t) async {
    SharedPreferences.setMockInitialValues({});
    await t.pumpWidget(MaterialApp(
      home: MainMenuScreen(
        bestDeliveries: 0,
        muted: false,
        onToggleMute: () {},
        onVolumeChanged: (_) {},
        onToggleMusic: () {},
        onTextScaleChanged: (_) {},
        reduceMotion: true,
        onToggleReduceMotion: (_) {},
      ),
    ));
    expect(
      t.widget<Switch>(find.byKey(const Key('reduce_motion_switch'))).value,
      true,
    );
  });
}