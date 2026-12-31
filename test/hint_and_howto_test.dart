import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vertical_tower_flutter/logic/tower_logic.dart';
import 'package:vertical_tower_flutter/ui/how_to_play_dialog.dart';

/// In-round hint (nextPickupFloor) + the how-to-play dialog.
void main() {
  group('TowerLogic.nextPickupFloor', () {
    test('returns the nearest floor with waiting people', () {
      final l = TowerLogic()..seed(1)..reset();
      l.testAddPerson(0, 9); // waiting at floor 0 (car starts at 0)
      l.testAddPerson(7, 2); // waiting at floor 7
      expect(l.nextPickupFloor(), 0); // nearest to car at floor 0
    });

    test('prefers the nearest even if another has more waiting', () {
      final l = TowerLogic()..seed(1)..reset();
      l.testAddPerson(0, 5); // floor 0: 1 waiting, nearest
      l.testAddPerson(9, 1);
      l.testAddPerson(9, 2);
      l.testAddPerson(9, 3); // floor 9: 3 waiting, farther
      expect(l.nextPickupFloor(), 0);
    });

    test('tie-breaks by the most waiting', () {
      final l = TowerLogic()..seed(1)..reset();
      l.testAddPerson(5, 1);
      l.testAddPerson(5, 2); // floor 5: 2 waiting
      l.testAddPerson(6, 3); // floor 6: 1 waiting, equidistant (car at 0? no)
      l.floorPos = 5.5; // equidistant from 5 and 6
      expect(l.nextPickupFloor(), 5); // 2 waiting beats 1
    });

    test('returns -1 when nobody is waiting', () {
      final l = TowerLogic()..seed(1)..reset();
      l.testAddPerson(0, 9);
      // Put the only person in the car.
      l.people.first.inCar = true;
      expect(l.nextPickupFloor(), -1);
    });
  });

  testWidgets('how-to-play dialog shows the rules and closes', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showHowToPlay(context),
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await t.tap(find.text('open'));
    await t.pumpAndSettle();
    expect(find.text('How to play'), findsOneWidget);
    expect(find.textContaining('Deliver 12 people'), findsOneWidget);
    await t.tap(find.text('Got it'));
    await t.pumpAndSettle();
    expect(find.text('How to play'), findsNothing);
  });
}