import 'package:audioplayers/audioplayers.dart';

/// Tiny sound-effect wrapper over bundled WAV assets.
/// Failures are swallowed and playback can be disabled (tests) — audio must
/// never break or stall a round.
class Sfx {
  static final AudioPlayer _player = AudioPlayer();

  /// Set to false in widget tests so no platform audio is attempted.
  static bool soundEnabled = true;

  static Future<void> _play(String asset) async {
    if (!soundEnabled) return;
    try {
      await _player.play(AssetSource('audio/$asset'));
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