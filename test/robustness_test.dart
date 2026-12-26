import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_tower_flutter/audio/sfx.dart';
import 'package:vertical_tower_flutter/logic/progression.dart';
import 'package:vertical_tower_flutter/main.dart';
import 'package:vertical_tower_flutter/persistence/progression_store.dart';
import 'package:vertical_tower_flutter/persistence/settings_store.dart';

/// Pass 5: robustness (large text / small / landscape) + accessibility labels
/// + persistence-across-restart. Headless only (no device).
void main() {
  final binding = TestWidgetsFlutterBinding.ensureInitialized();
  Sfx.soundEnabled = false;
  Sfx.muted = false;

  // Reset global text scale between tests (it is process-wide).
  setUp(() => binding.platformDispatcher.textScaleFactorTestValue = 1.0);
  tearDown(() => binding.platformDispatcher.textScaleFactorTestValue = 1.0);

  testWidgets('menu survives large text scale on a small screen',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(320, 480);
    tester.view.devicePixelRatio = 1.0;
    tester.binding.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const TowerApp());
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Play'), findsOneWidget);
  });

  testWidgets('round survives large text scale in landscape',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(800, 360); // landscape
    tester.view.devicePixelRatio = 1.0;
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const TowerApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play'));
    // The round has a live ticker, so do not pumpAndSettle here.
    await tester.pump(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
  });

  testWidgets('round frame-soak: many frames with no exception',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const TowerApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Play'));
    await tester.pump(const Duration(milliseconds: 300)); // route transition

    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(milliseconds: 16));
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('mute button exposes a screen-reader label', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const TowerApp());
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('Mute sounds'), findsOneWidget);
    handle.dispose();
  });

  test('persistence restores best and mute across a restart', () async {
    SharedPreferences.setMockInitialValues({
      'best_deliveries': 9,
      'muted': true,
    });

    final best = await ProgressionStore.load();
    final muted = await SettingsStore.loadMuted();
    expect(best.bestDeliveries, 9);
    expect(muted, isTrue);

    // And a save/load roundtrip through a fresh instance (as a restart would).
    await ProgressionStore.save(const Progression(bestDeliveries: 12));
    await SettingsStore.setMuted(false);
    final reloaded = await ProgressionStore.load();
    final reloadedMuted = await SettingsStore.loadMuted();
    expect(reloaded.bestDeliveries, 12);
    expect(reloadedMuted, isFalse);
  });
}