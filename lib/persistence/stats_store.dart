import 'package:shared_preferences/shared_preferences.dart';

/// Cumulative play stats (rounds played, wins). Kept separate from the best-score
/// [Progression] so the best-score logic/tests are untouched.
class Stats {
  const Stats({required this.rounds, required this.wins});

  final int rounds;
  final int wins;

  Stats recordRound({required bool won}) => Stats(
        rounds: rounds + 1,
        wins: wins + (won ? 1 : 0),
      );
}

class StatsStore {
  static const _roundsKey = 'stats_rounds';
  static const _winsKey = 'stats_wins';

  static Future<Stats> load() async {
    final prefs = await SharedPreferences.getInstance();
    return Stats(
      rounds: prefs.getInt(_roundsKey) ?? 0,
      wins: prefs.getInt(_winsKey) ?? 0,
    );
  }

  static Future<void> save(Stats s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_roundsKey, s.rounds);
    await prefs.setInt(_winsKey, s.wins);
  }
}