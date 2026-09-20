import 'dart:convert';

import '../models/station.dart';
import 'app_prefs.dart';

class PriceSnapshot {
  final DateTime time;
  final Map<String, double> prices;
  PriceSnapshot(this.time, this.prices);
}

/// Per-station local price history. The Opendatasoft dataset only exposes
/// the *current* price, so we build a rolling log ourselves: on each
/// successful fetch we append `(timestamp, prices)` for every station that
/// was seen. Capped per station to keep `shared_preferences` bounded.
class StationPriceHistory {
  static const _maxEntriesPerStation = 30;
  static const _maxStations = 500;

  /// Appends a snapshot for every station in [stations]. Existing entries
  /// with the same timestamp (to the minute) are skipped so rapid refreshes
  /// don't pollute the log.
  static Future<void> recordSnapshot(List<Station> stations) async {
    if (stations.isEmpty) return;
    try {
      final raw = await AppPrefs.instance.readPriceHistoryRaw();
      final map = <String, List<Map<String, dynamic>>>{};
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw) as Map<String, dynamic>;
        decoded.forEach((k, v) {
          map[k] = (v as List).cast<Map<String, dynamic>>();
        });
      }
      final nowIso = DateTime.now().toIso8601String();
      final bucket = nowIso.substring(0, 16); // minute granularity
      for (final s in stations) {
        if (s.id.isEmpty || s.prices.isEmpty) continue;
        final entries = map[s.id] ?? <Map<String, dynamic>>[];
        final lastTs = entries.isEmpty
            ? ''
            : (entries.last['t']?.toString() ?? '');
        if (lastTs.startsWith(bucket)) continue;
        // Skip if prices are identical to the last entry (no change).
        if (entries.isNotEmpty) {
          final lastPrices =
              (entries.last['p'] as Map?)?.cast<String, dynamic>() ?? const {};
          bool same = lastPrices.length == s.prices.length;
          if (same) {
            for (final e in s.prices.entries) {
              final prev = (lastPrices[e.key] as num?)?.toDouble();
              if (prev == null || prev != e.value) {
                same = false;
                break;
              }
            }
          }
          if (same) continue;
        }
        entries.add({'t': nowIso, 'p': s.prices});
        if (entries.length > _maxEntriesPerStation) {
          entries.removeRange(0, entries.length - _maxEntriesPerStation);
        }
        map[s.id] = entries;
      }
      // Bound total stations stored (drop the least-recently updated).
      if (map.length > _maxStations) {
        final keys = map.keys.toList();
        keys.sort((a, b) {
          final ta = map[a]?.last['t']?.toString() ?? '';
          final tb = map[b]?.last['t']?.toString() ?? '';
          return ta.compareTo(tb);
        });
        for (final k in keys.take(map.length - _maxStations)) {
          map.remove(k);
        }
      }
      await AppPrefs.instance.writePriceHistoryRaw(jsonEncode(map));
    } catch (_) {
      // best-effort
    }
  }

  /// Returns the history for [stationId], oldest first. Empty if none.
  static Future<List<PriceSnapshot>> loadFor(String stationId) async {
    try {
      final raw = await AppPrefs.instance.readPriceHistoryRaw();
      if (raw == null || raw.isEmpty) return const [];
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final entries = (decoded[stationId] as List?) ?? const [];
      return entries.cast<Map<String, dynamic>>().map((e) {
        final t =
            DateTime.tryParse(e['t']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0);
        final p = ((e['p'] as Map?) ?? const {}).map(
          (k, v) => MapEntry(k.toString(), (v as num).toDouble()),
        );
        return PriceSnapshot(t, p);
      }).toList();
    } catch (_) {
      return const [];
    }
  }

  static Future<void> clear() async {
    try {
      await AppPrefs.instance.clearPriceHistory();
    } catch (_) {}
  }
}
