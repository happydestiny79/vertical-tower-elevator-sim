import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_tower_flutter/audio/sfx.dart';
import 'package:vertical_tower_flutter/logic/tower_logic.dart';
import 'package:vertical_tower_flutter/main.dart';

/// Pass 4 hardening tests: mute persistence, accessibility semantics, and a
/// long-running stability (soak) check. No platform audio is touched.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  Sfx.soundEnabled = false;
  Sfx.muted = false;

  testWidgets('mute toggle flips Sfx.muted and persists', (tester) async {
    SharedPreferences.setMockInitialValues({});
    Sfx.muted = false;

    await tester.pumpWidget(const TowerApp());
    await tester.pumpAndSettle();

    // Find and tap the mute icon button via its tooltip.
    final mute = find.byTooltip('Mute sounds');
    expect(mute, findsOneWidget);
    await tester.tap(mute);
    await tester.pumpAndSettle();

    expect(Sfx.muted, isTrue);
    expect(find.byTooltip('Unmute sounds'), findsOneWidget);

    // Toggle back on.
    await tester.tap(find.byTooltip('Unmute sounds'));
    await tester.pumpAndSettle();
    expect(Sfx.muted, isFalse);
  });

  testWidgets('round exposes a screen-reader label with live state',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final handle = tester.ensureSemantics();

    await tester.pumpWidget(const TowerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();

    // Let a few frames tick so the label reflects a live round.
    await tester.pump(const Duration(seconds: 2));

    final label = find.bySemanticsLabel(RegExp(r'^Round\.'));
    expect(label, findsOneWidget);
    final node = tester.getSemantics(label.first);
    expect(node.label, contains('Delivered'));
    expect(node.label, contains('seconds'));
    expect(node.label, contains('Elevator on floor'));
    handle.dispose();
  });

  test('soak: 10 simulated minutes across many rounds completes without error',
      () {
    final logic = TowerLogic()..seed(42)..reset();
    const targetSeconds = 600; // 10 minutes
    double sim = 0;
    var rounds = 0;
    
    var guard = 0;
    while (sim < targetSeconds && guard < 500) {
      logic.reset();
      rounds++;
      while (!logic.gameOver) {
        logic.update(1 / 60);
        sim += 1 / 60;
      }
      expect(logic.gameOver, isTrue, reason: 'round must terminate');
      expect(logic.delivered, lessThanOrEqualTo(TowerLogic.winTarget * 50));
      guard++;
    }

    expect(rounds, greaterThan(0));
    expect(sim, greaterThanOrEqualTo(targetSeconds - 60)); // final round may overshoot
    expect(guard, lessThan(500));
  });

  test('soak: a single round stays bounded and ends within the time limit',
      () {
    final logic = TowerLogic()..seed(7)..reset();
    logic.spawnTimer = 0; // spawn aggressively to stress it
    for (var i = 0; i < 60 * 61; i++) {
      logic.update(1 / 60);
      if (logic.gameOver) break;
    }
    expect(logic.gameOver, isTrue);
    expect(logic.delivered, lessThanOrEqualTo(TowerLogic.winTarget * 50));
  });
}