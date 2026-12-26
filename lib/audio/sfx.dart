import 'package:audioplayers/audioplayers.dart';

import '../persistence/settings_store.dart';

/// Tiny sound-effect wrapper over bundled WAV assets.
/// Failures are swallowed and playback can be disabled (tests) — audio must
/// never break or stall a round.
class Sfx {
  static final AudioPlayer _player = AudioPlayer();

  /// Set to false in widget tests so no platform audio is attempted.
  static bool soundEnabled = true;

  /// When true, no sound is played (persisted via SettingsStore).
  static bool muted = false;

  /// Directory prefix for bundled sounds. The key is the pubspec asset path
  /// (verified against the release APK's AssetManifest.bin: the `assets/audio/`
  /// prefix plus the filename), NOT the bare filename.
  static const String assetDir = 'assets/audio/';

  static String assetKey(String file) => '$assetDir$file';

  static Future<void> setMuted(bool value) async {
    muted = value;
    if (value) await _player.stop();
    await SettingsStore.setMuted(value);
  }

  static Future<void> _play(String asset) async {
    if (!soundEnabled || muted) return;
    try {
      await _player.play(AssetSource(assetKey(asset)));
    } catch (_) {
      // Ignore missing/unsupported audio; the game remains fully playable.
    }
  }

  static Future<void> tap() => _play('tap.wav');
  static Future<void> deliver() => _play('deliver.wav');
  static Future<void> win() => _play('win.wav');
  static Future<void> lose() => _play('lose.wav');

  static Future<void> stop() => _player.stop();
}