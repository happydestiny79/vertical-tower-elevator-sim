import 'package:flutter/material.dart';

/// Main menu: title, Play, current best, mute + volume controls, and the
/// one-line rule.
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
  });

  final int bestDeliveries;
  final bool muted;
  final VoidCallback onToggleMute;
  final double volume;
  final ValueChanged<double>? onVolumeChanged;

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
              child: Semantics(
                label: muted ? 'Unmute sounds' : 'Mute sounds',
                container: true,
                child: IconButton(
                  tooltip: muted ? 'Unmute sounds' : 'Mute sounds',
                  isSelected: muted,
                  icon: Icon(muted ? Icons.volume_off : Icons.volume_up),
                  onPressed: onToggleMute,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}