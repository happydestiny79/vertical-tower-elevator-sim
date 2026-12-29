import 'package:flutter_test/flutter_test.dart';
import 'package:vertical_tower_flutter/audio/sfx.dart';

/// Guards the sound asset key. The release APK's AssetManifest.bin lists these
/// exact keys (the `assets/audio/` prefix plus filename); a bare `audio/...`
/// key would silently fail to load, so we pin the mapping.
void main() {
  test('every sound maps to the bundled assets/audio/ key', () {
    expect(Sfx.assetKey('tap.wav'), 'assets/audio/tap.wav');
    expect(Sfx.assetKey('deliver.wav'), 'assets/audio/deliver.wav');
    expect(Sfx.assetKey('win.wav'), 'assets/audio/win.wav');
    expect(Sfx.assetKey('lose.wav'), 'assets/audio/lose.wav');
    expect(Sfx.assetKey('music_loop.wav'), 'assets/audio/music_loop.wav');
  });

  test('asset keys share one directory prefix (no bare-name keys)', () {
    for (final f in ['tap.wav', 'deliver.wav', 'win.wav', 'lose.wav', 'music_loop.wav']) {
      expect(Sfx.assetKey(f), startsWith('assets/audio/'));
    }
  });
}