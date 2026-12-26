import 'package:shared_preferences/shared_preferences.dart';

/// Persistence for small UI settings (currently just the mute toggle).
/// Thin wrapper so callers stay testable without platform channels.
class SettingsStore {
  static const _mutedKey = 'muted';

  static Future<bool> loadMuted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_mutedKey) ?? false;
  }

  static Future<void> setMuted(bool muted) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_mutedKey, muted);
  }
}