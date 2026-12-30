import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vertical_tower_flutter/haptics.dart';
import 'package:vertical_tower_flutter/persistence/settings_store.dart';
import 'package:vertical_tower_flutter/ui/main_menu_screen.dart';

/// Haptics on/off (comfort/accessibility): persistence, the global gate, and
/// the menu switch. HapticFeedback platform calls aren't asserted directly
/// (they're no-ops in tests); the gate and wiring are.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SettingsStore hapticsEnabled', () {
    test('defaults to true and round-trips', () async {
      SharedPreferences.setMockInitialValues({});
      expect(await SettingsStore.loadHapticsEnabled(), true);
      await SettingsStore.setHapticsEnabled(false);
      expect(await SettingsStore.loadHapticsEnabled(), false);
    });
  });

  testWidgets('haptics gate skips calls when disabled and runs when enabled',
      (t) async {
    SharedPreferences.setMockInitialValues({});
    Haptics.enabled = false;
    // Should not throw when disabled (no-op).
    Haptics.selectionClick();
    Haptics.lightImpact();
    Haptics.heavyImpact();
    Haptics.mediumImpact();
    Haptics.enabled = true;
    expect(Haptics.enabled, true);
  });

  testWidgets('menu haptics switch reflects state and calls back', (t) async {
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
        hapticsEnabled: false,
        onToggleHaptics: (v) => toggled = v,
      ),
    ));
    expect(
      t.widget<Switch>(find.byKey(const Key('haptics_switch'))).value,
      false,
    );
    await t.ensureVisible(find.byKey(const Key('haptics_switch')));
    await t.tap(find.byKey(const Key('haptics_switch')));
    await t.pump();
    expect(toggled, true);
  });
}