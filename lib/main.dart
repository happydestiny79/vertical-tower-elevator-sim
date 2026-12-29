import 'package:flutter/material.dart';

import 'audio/sfx.dart';
import 'logic/progression.dart';
import 'logic/round_result.dart';
import 'persistence/progression_store.dart';
import 'persistence/settings_store.dart';
import 'ui/main_menu_screen.dart';
import 'ui/results_screen.dart';
import 'ui/round_screen.dart';

/// Entry point for the Vertical Tower & Elevator Sim (Flutter/Android).

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TowerApp());
}

class TowerApp extends StatelessWidget {
  const TowerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Vertical Tower & Elevator Sim',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFF2BF3F),
          brightness: Brightness.dark,
        ),
      ),
      home: const _MenuGate(),
      routes: {
        '/round': (_) => const RoundScreen(),
        '/results': (context) {
          final args =
              ModalRoute.of(context)!.settings.arguments as RoundResult?;
          if (args == null) return const _MenuGate();
          return ResultsScreen(result: args);
        },
      },
    );
  }
}

/// Loads the persisted best + mute + volume, then shows the menu. Mute/volume
/// are applied to [Sfx] as soon as they load so the first tap is already honored.
class _MenuGate extends StatefulWidget {
  const _MenuGate();

  @override
  State<_MenuGate> createState() => _MenuGateState();
}

class _MenuGateState extends State<_MenuGate> {
  late final Future<Progression> _best = ProgressionStore.load();
  bool? _muted;
  double? _volume;
  bool? _musicEnabled;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final muted = await SettingsStore.loadMuted();
    final volume = await SettingsStore.loadVolume();
    final music = await SettingsStore.loadMusicEnabled();
    if (!mounted) return;
    Sfx.muted = muted;
    Sfx.volume = volume;
    Sfx.musicEnabled = music;
    await Sfx.sync(); // apply to players at startup (no persistence)
    setState(() {
      _muted = muted;
      _volume = volume;
      _musicEnabled = music;
    });
  }

  Future<void> _toggleMute() async {
    final next = !(_muted ?? false);
    setState(() => _muted = next);
    await Sfx.setMuted(next);
  }

  Future<void> _setVolume(double value) async {
    final clamped = value.clamp(0.0, 1.0);
    setState(() => _volume = clamped);
    await Sfx.setVolume(clamped);
    await SettingsStore.setVolume(clamped);
  }

  Future<void> _toggleMusic() async {
    final next = !(_musicEnabled ?? true);
    setState(() => _musicEnabled = next);
    await Sfx.setMusicEnabled(next);
    await SettingsStore.setMusicEnabled(next);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Progression>(
      future: _best,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return MainMenuScreen(
          bestDeliveries: snapshot.data!.bestDeliveries,
          muted: _muted ?? false,
          volume: _volume ?? 1.0,
          onToggleMute: _toggleMute,
          onVolumeChanged: _setVolume,
          musicEnabled: _musicEnabled ?? true,
          onToggleMusic: _toggleMusic,
        );
      },
    );
  }
}