import 'dart:convert';

import '../models/station.dart';
import 'app_prefs.dart';

class CachedStations {
  final DateTime savedAt;
  final double lat;
  final double lon;
  final double radiusKm;
  final List<Station> stations;

  CachedStations({
    required this.savedAt,
    required this.lat,
    required this.lon,
    required this.radiusKm,
    required this.stations,
  });
}

/// Offline cache for the last successful `fetchStationsNearby` call.
///
/// Stored in `shared_preferences` (JSON) so the app can show something useful
/// without network (airplane mode, no signal at a gas station, etc).
class StationsCache {
  static Future<void> save({
    required double lat,
    required double lon,
    required double radiusKm,
    required List<Station> stations,
  }) async {
    try {
      final payload = {
        'savedAt': DateTime.now().toIso8601String(),
        'lat': lat,
        'lon': lon,
        'radiusKm': radiusKm,
        'stations': stations.map((s) => s.toJson()).toList(),
      };
      await AppPrefs.instance.writeStationsCacheRaw(jsonEncode(payload));
    } catch (_) {
      // Non-fatal: caching is best-effort.
    }
  }

  static Future<CachedStations?> load() async {
    try {
      final raw = await AppPrefs.instance.readStationsCacheRaw();
      if (raw == null || raw.isEmpty) return null;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final list = (j['stations'] as List? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(Station.fromJson)
          .toList();
      return CachedStations(
        savedAt: DateTime.tryParse(j['savedAt']?.toString() ?? '') ??
            DateTime.fromMillisecondsSinceEpoch(0),
        lat: (j['lat'] as num?)?.toDouble() ?? 0,
        lon: (j['lon'] as num?)?.toDouble() ?? 0,
        radiusKm: (j['radiusKm'] as num?)?.toDouble() ?? 25,
        stations: list,
      );
    } catch (_) {
      return null;
    }
  }

  static Future<void> clear() async {
    try {
      await AppPrefs.instance.clearStationsCache();
    } catch (_) {}
  }
}
