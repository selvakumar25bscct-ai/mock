import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/rainwater_calculation.dart';

/// Offline-first persistence for saved rainwater calculations using SharedPreferences.
class HistoryStorageService {
  static const String _historyKey = 'rainwater_history_v1';

  Future<List<RainwaterCalculation>> loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_historyKey);
    if (raw == null || raw.isEmpty) {
      return const [];
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) {
        return const [];
      }
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(RainwaterCalculation.tryFromJson)
          .whereType<RainwaterCalculation>()
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  Future<void> saveHistory(List<RainwaterCalculation> items) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(items.map((item) => item.toJson()).toList());
    await prefs.setString(_historyKey, encoded);
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_historyKey);
  }
}
