import 'package:flutter/material.dart';

import 'how_to_play_dialog.dart';

/// Main menu: title, Play, current best, cumulative stats, mute + volume
/// controls, text-size, reduce-motion, haptics, and the one-line rule.
///
/// The content is wrapped in a scroll view (centered when it fits, scrollable
/// when it doesn't) so it stays reachable at large text sizes / short screens
/// instead of overflowing.
class MainMenuScreen extends StatelessWidget {
  const MainMenuScreen({
    super.key,
    required this.bestDeliveries,
    required this.muted,
    required this.onToggleMute,
    this.volume = 1.0,
    this.onVolumeChanged,
    this.musicEnabled = true,
    this.onToggleMusic,
    this.textScale = 1.0,
    this.onTextScaleChanged,
    this.reduceMotion = false,
    this.onToggleReduceMotion,
    this.hapticsEnabled = true,
    this.onToggleHaptics,
    this.rounds = 0,
    this.wins = 0,
  });

  final int bestDeliveries;
  final bool muted;
  final VoidCallback onToggleMute;
  final double volume;
  final ValueChanged<double>? onVolumeChanged;
  final bool musicEnabled;
  final VoidCallback? onToggleMusic;
  final double textScale;
  final ValueChanged<double>? onTextScaleChanged;
  final bool reduceMotion;
  final ValueChanged<bool>? onToggleReduceMotion;
  final bool hapticsEnabled;
  final ValueChanged<bool>? onToggleHaptics;
  final int rounds;
  final int wins;

  void _play(BuildContext context) {
    Navigator.of(context).pushNamed('/round');
  }

  Widget _volumeControl() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Volume',
          style: TextStyle(fontSize: 14, color: Color(0xFFB3BDE0)),
        ),
        const SizedBox(height: 4),
        Semantics(
          label: 'Volume',
          child: Slider(
            value: volume.clamp(0.0, 1.0),
            min: 0,
            max: 1,
            onChanged: onVolumeChanged,
            semanticFormatterCallback: (v) => '${(v * 100).round()}%',
          ),
        ),
      ],
    );
  }

  /// Discrete text sizes. A dropdown (not a slider) so the menu keeps a single
  /// slider, and so the value is always one of the listed sizes.
  Widget _textSizeControl() {
    final sizes = <double>[1.0, 1.25, 1.5, 1.75, 2.0];
    if (!sizes.contains(textScale)) {
      sizes..add(textScale)..sort();
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Text size',
          style: TextStyle(fontSize: 14, color: Color(0xFFB3BDE0)),
        ),
        const SizedBox(height: 4),
        Semantics(
          label: 'Text size',
          child: DropdownButton<double>(
            key: const Key('text_size_dropdown'),
            value: textScale,
            isExpanded: true,
            items: sizes
                .map((s) => DropdownMenuItem<double>(
                      value: s,
                      child: Text('${(s * 100).round()}%'),
                    ))
                .toList(),
            onChanged: onTextScaleChanged == null
                ? null
                : (v) {
                    if (v != null) onTextScaleChanged!(v);
                  },
          ),
        ),
      ],
    );
  }

  /// Accessibility toggle: when on, non-essential entrance animations are
  /// skipped. A Switch (not a slider) so the menu keeps a single slider.
  Widget _reduceMotionControl() {
    return Row(
      children: [
        const Text(
          'Reduce motion',
          style: TextStyle(fontSize: 14, color: Color(0xFFB3BDE0)),
        ),
        const Spacer(),
        Semantics(
          label: reduceMotion ? 'Animation on' : 'Reduce motion on',
          child: Switch(
            key: const Key('reduce_motion_switch'),
            value: reduceMotion,
            onChanged: onToggleReduceMotion,
          ),
        ),
      ],
    );
  }

  /// Comfort/accessibility toggle: when off, haptic feedback is skipped. A
  /// Switch (not a slider), defaulting to on (current behavior).
  Widget _hapticsControl() {
    return Row(
      children: [
        const Text(
          'Haptics',
          style: TextStyle(fontSize: 14, color: Color(0xFFB3BDE0)),
        ),
        const Spacer(),
        Semantics(
          label: hapticsEnabled ? 'Haptics on' : 'Haptics off',
          child: Switch(
            key: const Key('haptics_switch'),
            value: hapticsEnabled,
            onChanged: onToggleHaptics,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 24,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const Icon(
                            Icons.apartment,
                            size: 72,
                            color: Color(0xFFF2BF3F),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Vertical Tower',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 34,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFFEBF0FF),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Elevator Sim',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              color: Color(0xFF9EA6B8),
                            ),
                          ),
                          const SizedBox(height: 32),
                          if (bestDeliveries > 0)
                            Text(
                              'Best: $bestDeliveries delivered',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xFF99E6A6),
                              ),
                            ),
                          if (rounds > 0)
                            Text(
                              'Rounds: $rounds    Wins: $wins',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16,
                                color: Color(0xFF9EA6B8),
                              ),
                            ),
                          const SizedBox(height: 24),
                          FilledButton(
                            onPressed: () => _play(context),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(60),
                              textStyle: const TextStyle(fontSize: 20),
                            ),
                            child: const Text('Play'),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Route the car. Deliver 12 people in 60 seconds.\n'
                            'Tap a floor to move the elevator.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFFB3BDE0),
                            ),
                          ),
                          const SizedBox(height: 24),
                          if (onVolumeChanged != null) _volumeControl(),
                          if (onTextScaleChanged != null) _textSizeControl(),
                          if (onToggleReduceMotion != null) _reduceMotionControl(),
                          if (onToggleHaptics != null) _hapticsControl(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    label: muted ? 'Unmute sounds' : 'Mute sounds',
                    child: IconButton(
                      tooltip: muted ? 'Unmute sounds' : 'Mute sounds',
                      isSelected: muted,
                      icon: Icon(muted ? Icons.volume_off : Icons.volume_up),
                      onPressed: onToggleMute,
                    ),
                  ),
                  if (onToggleMusic != null)
                    Semantics(
                      label: musicEnabled ? 'Turn music off' : 'Turn music on',
                      child: IconButton(
                        key: const Key('music_toggle'),
                        tooltip: musicEnabled ? 'Turn music off' : 'Turn music on',
                        isSelected: musicEnabled,
                        icon: Icon(musicEnabled ? Icons.music_note : Icons.music_off),
                        onPressed: onToggleMusic,
                      ),
                    ),
                  Semantics(
                    label: 'How to play',
                    child: IconButton(
                      key: const Key('how_to_play'),
                      tooltip: 'How to play',
                      icon: const Icon(Icons.help_outline),
                      onPressed: () => showHowToPlay(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}