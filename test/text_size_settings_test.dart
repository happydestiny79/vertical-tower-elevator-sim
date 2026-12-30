import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_tower_flutter/main.dart';
import 'package:vertical_tower_flutter/persistence/settings_store.dart';
import 'package:vertical_tower_flutter/ui/main_menu_screen.dart';

/// Text-size settings: persistence + clamp, the menu control reflects/changes
/// it, and the app loads the saved scale into the menu.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SettingsStore textScale', () {
    test('defaults to 1.0 and round-trips', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await SettingsStore.loadTextScale(), 1.0);
      await SettingsStore.setTextScale(1.5);
      expect(await SettingsStore.loadTextScale(), 1.5);
    });

    test('clamps to the allowed range', () async {
      SharedPreferences.setMockInitialValues({});
      await SettingsStore.setTextScale(5.0);
      expect(await SettingsStore.loadTextScale(), SettingsStore.maxTextScale);
      await SettingsStore.setTextScale(0.1);
      expect(await SettingsStore.loadTextScale(), SettingsStore.minTextScale);
    });
  });

  testWidgets('menu text-size control reflects the scale and changes it',
      (tester) async {
    SharedPreferences.setMockInitialValues({'textScale': 1.5});
    double? changed;
    await tester.pumpWidget(
      MaterialApp(
        home: MainMenuScreen(
          bestDeliveries: 0,
          muted: false,
          onToggleMute: () {},
          textScale: 1.5,
          onTextScaleChanged: (v) => changed = v,
        ),
      ),
    );

    final dropdown = tester.widget<DropdownButton<double>>(
      find.byKey(const Key('text_size_dropdown')),
    );
    expect(dropdown.value, 1.5);

    // Open the dropdown and pick 200%.
    await tester.tap(find.byKey(const Key('text_size_dropdown')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('200%').last);
    await tester.pumpAndSettle();
    expect(changed, 2.0);
  });

  testWidgets('app loads the saved text scale into the menu', (tester) async {
    SharedPreferences.setMockInitialValues({'textScale': 1.5});
    await tester.pumpWidget(const TowerApp());
    await tester.pumpAndSettle();
    final dropdown = tester.widget<DropdownButton<double>>(
      find.byKey(const Key('text_size_dropdown')),
    );
    expect(dropdown.value, 1.5);
  });
}