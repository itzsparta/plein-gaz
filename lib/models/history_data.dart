import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

import '../constants.dart';

/// One weekly observation. `prices[fuel]` may be null if missing.
class WeekPoint {
  final String name;
  final Map<String, double?> prices;
  WeekPoint(this.name, this.prices);
}

class HistoryData {
  final List<WeekPoint> history;
  final Map<String, double> currentPrices;
  HistoryData(this.history, this.currentPrices);

  /// Désérialise depuis le format JSON partagé par l'asset FR et le Worker.
  ///
  /// Format attendu :
  /// ```json
  /// { "history": [{"name":"2024-W01","Gazole":1.821,"SP95":null,...},...] }
  /// ```
  static HistoryData fromJson(Map<String, dynamic> json) {
    final list = (json['history'] as List).cast<Map<String, dynamic>>();
    final history = list.map((w) {
      final prices = <String, double?>{};
      for (final f in fuels) {
        final v = w[f];
        prices[f] = v == null ? null : (v as num).toDouble();
      }
      return WeekPoint(w['name'] as String, prices);
    }).toList();

    final current = <String, double>{};
    for (final f in fuels) {
      for (int i = history.length - 1; i >= 0; i--) {
        final v = history[i].prices[f];
        if (v != null) {
          current[f] = v;
          break;
        }
      }
    }
    return HistoryData(history, current);
  }

  /// Charge l'historique France depuis le bundle d'assets (hors-ligne, toujours disponible).
  /// Pour les autres pays, utiliser [FuelHistoryApi.fetch] (lib/services/fuel_history_api.dart).
  static Future<HistoryData> load() async {
    const asset = 'assets/data/history.json';
    try {
      final raw = await rootBundle.loadString(asset);
      return fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (e) {
      throw Exception('Impossible de charger $asset : $e');
    }
  }
}
