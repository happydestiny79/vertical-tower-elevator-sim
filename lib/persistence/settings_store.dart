import 'package:shared_preferences/shared_preferences.dart';

/// Persistence for small UI settings (mute + volume).
/// Thin wrapper so callers stay testable without platform channels.
class SettingsStore {
  static const _mutedKey = 'muted';
  static const _volumeKey = 'volume';

  static Future<bool> loadMuted() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_mutedKey) ?? false;
  }

  static Future<void> setMuted(bool muted) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_mutedKey, muted);
  }

  static Future<double> loadVolume() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getDouble(_volumeKey) ?? 1.0;
  }

  static Future<void> setVolume(double volume) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_volumeKey, volume.clamp(0.0, 1.0));
  }

  static const _musicKey = 'musicEnabled';

  static Future<bool> loadMusicEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_musicKey) ?? true;
  }

  static Future<void> setMusicEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_musicKey, value);
  }

  // Text size (accessibility). Multiplicative scale on top of the base text
  // styles; clamped to a sane range. Default 1.0 = system/asset sizes.
  static const double minTextScale = 0.8;
  static const double maxTextScale = 2.0;
  static const _textScaleKey = 'textScale';

  static Future<double> loadTextScale() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getDouble(_textScaleKey) ?? 1.0)
        .clamp(minTextScale, maxTextScale);
  }

  static Future<void> setTextScale(double value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(_textScaleKey, value.clamp(minTextScale, maxTextScale));
  }

  // Reduce motion (accessibility). When true, non-essential entrance
  // animations are skipped. Default false (animations on).
  static const _reduceMotionKey = 'reduceMotion';

  static Future<bool> loadReduceMotion() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_reduceMotionKey) ?? false;
  }

  static Future<void> setReduceMotion(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_reduceMotionKey, value);
  }

  // Haptics (comfort/accessibility). When false, haptic feedback is skipped.
  // Default true (haptics on), preserving current behavior.
  static const _hapticsKey = 'hapticsEnabled';

  static Future<bool> loadHapticsEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_hapticsKey) ?? true;
  }

  static Future<void> setHapticsEnabled(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_hapticsKey, value);
  }
}