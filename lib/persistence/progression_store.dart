import 'package:shared_preferences/shared_preferences.dart';

import '../logic/progression.dart';

/// Persistence for the best-round record.
/// Thin wrapper so the pure rules stay testable without platform channels.
class ProgressionStore {
  static const _key = 'best_deliveries';

  static Future<Progression> load() async {
    final prefs = await SharedPreferences.getInstance();
    return Progression(bestDeliveries: prefs.getInt(_key) ?? 0);
  }

  static Future<void> save(Progression p) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, p.bestDeliveries);
  }
}