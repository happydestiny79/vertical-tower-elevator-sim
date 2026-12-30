import 'package:flutter/material.dart';

import 'audio/sfx.dart';
import 'haptics.dart';
import 'logic/progression.dart';
import 'logic/round_result.dart';
import 'persistence/progression_store.dart';
import 'persistence/stats_store.dart';
import 'persistence/settings_store.dart';
import 'ui/main_menu_screen.dart';
import 'ui/results_screen.dart';
import 'ui/round_screen.dart';

/// Entry point for the Vertical Tower & Elevator Sim (Flutter/Android).

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TowerApp());
}

class TowerApp extends StatefulWidget {
  const TowerApp({super.key});

  @override
  State<TowerApp> createState() => _TowerAppState();
}

class _TowerAppState extends State<TowerApp> {
  /// Global text scale (accessibility). Applied to all Material text via a
  /// [MediaQuery] text scaler and passed to the canvas round screen explicitly
  /// (its [TextPainter]s don't read [MediaQuery]).
  double _textScale = 1.0;

  /// Reduce motion (accessibility). When true, non-essential entrance
  /// animations are skipped (e.g. the results card). Persisted.
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _loadTextScale();
    _loadReduceMotion();
  }

  Future<void> _loadTextScale() async {
    final v = await SettingsStore.loadTextScale();
    if (!mounted) return;
    setState(() => _textScale = v);
  }

  Future<void> _setTextScale(double value) async {
    final clamped = value.clamp(SettingsStore.minTextScale, SettingsStore.maxTextScale);
    setState(() => _textScale = clamped);
    await SettingsStore.setTextScale(clamped);
  }

  Future<void> _loadReduceMotion() async {
    final v = await SettingsStore.loadReduceMotion();
    if (!mounted) return;
    setState(() => _reduceMotion = v);
  }

  Future<void> _toggleReduceMotion(bool value) async {
    setState(() => _reduceMotion = value);
    await SettingsStore.setReduceMotion(value);
  }

  @override
  Widget build(BuildContext context) {
    return MediaQuery(
      data: MediaQuery.of(context).copyWith(
        textScaler: TextScaler.linear(_textScale),
      ),
      child: MaterialApp(
        title: 'Vertical Tower & Elevator Sim',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          brightness: Brightness.dark,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFF2BF3F),
            brightness: Brightness.dark,
          ),
        ),
        home: _MenuGate(
          textScale: _textScale,
          onTextScaleChanged: _setTextScale,
          reduceMotion: _reduceMotion,
          onToggleReduceMotion: _toggleReduceMotion,
        ),
        routes: {
          '/round': (_) => RoundScreen(
                textScale: _textScale,
                reduceMotion: _reduceMotion,
              ),
          '/results': (context) {
            final args =
                ModalRoute.of(context)!.settings.arguments as RoundResult?;
            if (args == null) {
              return _MenuGate(
                textScale: _textScale,
                onTextScaleChanged: _setTextScale,
                reduceMotion: _reduceMotion,
                onToggleReduceMotion: _toggleReduceMotion,
              );
            }
            return ResultsScreen(
              result: args,
              textScale: _textScale,
              reduceMotion: _reduceMotion,
            );
          },
        },
      ),
    );
  }
}

/// Loads the persisted best + mute + volume + reduce-motion + haptics, then
/// shows the menu. Mute/volume/haptics are applied to [Sfx]/[Haptics] as soon
/// as they load so the first interaction is already honored. Cumulative stats
/// are loaded and refreshed whenever the menu becomes visible again (so they
/// reflect rounds completed while a round/results screen was on top).
class _MenuGate extends StatefulWidget {
  const _MenuGate({
    required this.textScale,
    required this.onTextScaleChanged,
    required this.reduceMotion,
    required this.onToggleReduceMotion,
  });

  final double textScale;
  final ValueChanged<double> onTextScaleChanged;
  final bool reduceMotion;
  final ValueChanged<bool> onToggleReduceMotion;

  @override
  State<_MenuGate> createState() => _MenuGateState();
}

class _MenuGateState extends State<_MenuGate> {
  late final Future<Progression> _best = ProgressionStore.load();
  bool? _muted;
  double? _volume;
  bool? _musicEnabled;
  bool? _hapticsEnabled;
  Stats _menuStats = const Stats(rounds: 0, wins: 0);
  bool _wasCurrent = false;

  @override
  void initState() {
    super.initState();
    _load();
    _loadStats();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final isCurrent = ModalRoute.of(context)?.isCurrent ?? false;
    if (isCurrent && !_wasCurrent) {
      _wasCurrent = true;
      _loadStats(); // refresh stats each time the menu becomes visible
    } else if (!isCurrent) {
      _wasCurrent = false;
    }
  }

  Future<void> _loadStats() async {
    final s = await StatsStore.load();
    if (!mounted) return;
    setState(() => _menuStats = s);
  }

  Future<void> _load() async {
    final muted = await SettingsStore.loadMuted();
    final volume = await SettingsStore.loadVolume();
    final music = await SettingsStore.loadMusicEnabled();
    final haptics = await SettingsStore.loadHapticsEnabled();
    if (!mounted) return;
    Sfx.muted = muted;
    Sfx.volume = volume;
    Sfx.musicEnabled = music;
    Haptics.enabled = haptics;
    await Sfx.sync(); // apply to players at startup (no persistence)
    setState(() {
      _muted = muted;
      _volume = volume;
      _musicEnabled = music;
      _hapticsEnabled = haptics;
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

  Future<void> _toggleHaptics(bool value) async {
    setState(() => _hapticsEnabled = value);
    Haptics.enabled = value;
    await SettingsStore.setHapticsEnabled(value);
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
          textScale: widget.textScale,
          onTextScaleChanged: widget.onTextScaleChanged,
          reduceMotion: widget.reduceMotion,
          onToggleReduceMotion: widget.onToggleReduceMotion,
          hapticsEnabled: _hapticsEnabled ?? true,
          onToggleHaptics: _toggleHaptics,
          rounds: _menuStats.rounds,
          wins: _menuStats.wins,
        );
      },
    );
  }
}