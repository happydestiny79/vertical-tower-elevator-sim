import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_tower_flutter/audio/sfx.dart';
import 'package:vertical_tower_flutter/main.dart';

/// Widget tests for the menu → round shell.
/// Renders the real app; RoundScreen is canvas-drawn so we assert on the
/// menu being replaced, not on in-tree HUD text.

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  // No platform audio in tests; feedback is covered by logic/presentation tests.
  Sfx.soundEnabled = false;

  testWidgets('menu shows the persisted best and Play opens the round',
      (tester) async {
    SharedPreferences.setMockInitialValues({'best_deliveries': 9});

    await tester.pumpWidget(const TowerApp());
    await tester.pumpAndSettle();

    expect(find.text('Vertical Tower'), findsOneWidget);
    expect(find.text('Best: 9 delivered'), findsOneWidget);

    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();

    // Menu replaced by the round screen.
    expect(find.text('Vertical Tower'), findsNothing);
    expect(find.text('Best: 9 delivered'), findsNothing);
  });

  testWidgets('menu without a best omits the best line', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const TowerApp());
    await tester.pumpAndSettle();

    expect(find.text('Vertical Tower'), findsOneWidget);
    expect(find.textContaining('Best:'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Play'), findsOneWidget);
  });

  testWidgets('a full round ends and shows the results card', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const TowerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Play'));
    await tester.pumpAndSettle();

    // Run the round to its time limit on the virtual clock.
    await tester.pump(const Duration(seconds: 61));
    await tester.pumpAndSettle();

    expect(find.textContaining('delivered'), findsOneWidget);
    expect(find.textContaining('Best:'), findsOneWidget);
  });

  testWidgets('volume slider changes audio volume and persists',
      (tester) async {
    SharedPreferences.setMockInitialValues({'volume': 0.4});

    await tester.pumpWidget(const TowerApp());
    await tester.pumpAndSettle();
    await tester.pump();
    await tester.pumpAndSettle();

    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.value, closeTo(0.4, 0.001));

    // Drag the thumb up to a louder volume.
    await tester.drag(find.byType(Slider), const Offset(120, 0));
    await tester.pumpAndSettle();

    expect(Sfx.volume, greaterThan(0.4)); // the slider changed the audio volume

    // Wait for the async persistence to land, then verify it.
    var prefs = await SharedPreferences.getInstance();
    for (var i = 0; i < 30 && prefs.getDouble('volume') != Sfx.volume; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      prefs = await SharedPreferences.getInstance();
    }
    expect(prefs.getDouble('volume'), closeTo(Sfx.volume, 0.001)); // persisted
  });

  testWidgets('music toggle turns music on and persists', (tester) async {
    SharedPreferences.setMockInitialValues({'musicEnabled': false});

    await tester.pumpWidget(const TowerApp());
    await tester.pumpAndSettle();
    await tester.pump();
    await tester.pumpAndSettle();

    expect(Sfx.musicEnabled, isFalse); // initial off from prefs
    expect(find.byKey(const Key('music_toggle')), findsOneWidget);

    // Tap to turn music on; the icon should reflect it.
    await tester.tap(find.byKey(const Key('music_toggle')));
    await tester.pumpAndSettle();

    expect(Sfx.musicEnabled, isTrue);
    expect(find.byIcon(Icons.music_note), findsOneWidget);

    // Wait for the async persistence to land, then verify it.
    var prefs = await SharedPreferences.getInstance();
    for (var i = 0; i < 30 && prefs.getBool('musicEnabled') != Sfx.musicEnabled; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      prefs = await SharedPreferences.getInstance();
    }
    expect(prefs.getBool('musicEnabled'), isTrue); // persisted
  });
}