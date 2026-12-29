import 'package:audioplayers/audioplayers.dart';

import '../persistence/settings_store.dart';

/// Tiny sound-effect wrapper over bundled WAV assets.
/// Failures are swallowed and playback can be disabled (tests) — audio must
/// never break or stall a round.
class Sfx {
  static final AudioPlayer _player = AudioPlayer(); // one-shots (SFX)
  static final AudioPlayer _music = AudioPlayer(); // looping ambient bed

  /// Set to false in widget tests so no platform audio is attempted.
  static bool soundEnabled = true;

  /// When true, no sound is played (persisted via SettingsStore).
  static bool muted = false;

  /// Playback volume 0.0..1.0 (persisted via SettingsStore). Applies to both
  /// SFX and the music bed (master volume).
  static double volume = 1.0;

  /// When true, the ambient music bed loops (persisted via SettingsStore).
  static bool musicEnabled = true;

  /// Directory prefix for bundled sounds. The key is the pubspec asset path
  /// (verified against the release APK's AssetManifest.bin: the `assets/audio/`
  /// prefix plus the filename), NOT the bare filename.
  static const String assetDir = 'assets/audio/';

  static String assetKey(String file) => '$assetDir$file';

  /// Looping ambient bed asset (generated for this project).
  static const String musicFile = 'music_loop.wav';

  static Future<void> _startMusic() async {
    if (!soundEnabled || muted || !musicEnabled) return;
    try {
      await _music.setReleaseMode(ReleaseMode.loop);
      await _music.setVolume(volume);
      await _music.play(AssetSource(assetKey(musicFile)));
    } catch (_) {
      // Ignore missing/unsupported audio; the game remains fully playable.
    }
  }

  static Future<void> _stopMusic() async {
    if (!soundEnabled) return;
    try {
      await _music.stop();
    } catch (_) {}
  }

  static Future<void> setMuted(bool value) async {
    muted = value;
    if (value) {
      await _player.stop();
      await _stopMusic();
    } else if (musicEnabled) {
      await _startMusic();
    }
    await SettingsStore.setMuted(value);
  }

  static Future<void> setVolume(double value) async {
    volume = value.clamp(0.0, 1.0);
    if (!soundEnabled) return; // tests: no platform audio; level + pref still persist
    try {
      await _player.setVolume(volume);
      await _music.setVolume(volume);
    } catch (_) {
      // Audio not initialized yet; the volume still applies on the next play.
    }
  }

  static Future<void> setMusicEnabled(bool value) async {
    musicEnabled = value;
    if (!soundEnabled) return; // tests: no platform audio; flag persists via SettingsStore
    if (value) {
      await _startMusic();
    } else {
      await _stopMusic();
    }
  }

  /// Apply the loaded settings to the players at startup (no persistence).
  static Future<void> sync() async {
    if (!soundEnabled) return;
    try {
      await _player.setVolume(volume);
      await _music.setVolume(volume);
    } catch (_) {}
    if (muted || !musicEnabled) {
      await _stopMusic();
    } else {
      await _startMusic();
    }
  }

  static Future<void> _play(String asset) async {
    if (!soundEnabled || muted) return;
    try {
      await _player.play(AssetSource(assetKey(asset)));
      await _player.setVolume(volume);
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
