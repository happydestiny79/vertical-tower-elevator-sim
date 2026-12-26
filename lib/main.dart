import 'package:flutter/material.dart';

import 'logic/progression.dart';
import 'logic/round_result.dart';
import 'persistence/progression_store.dart';
import 'ui/main_menu_screen.dart';
import 'ui/results_screen.dart';
import 'ui/round_screen.dart';

/// Entry point for the Vertical Tower & Elevator Sim (Flutter/Android).

Future<Progression> _loadBest() => ProgressionStore.load();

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

/// Loads the persisted best and shows the menu once ready.
class _MenuGate extends StatefulWidget {
  const _MenuGate();

  @override
  State<_MenuGate> createState() => _MenuGateState();
}

class _MenuGateState extends State<_MenuGate> {
  late final Future<Progression> _best = _loadBest();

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
        );
      },
    );
  }
}