import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../models/station.dart';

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

/// Offline cache for the last successful `fetchStationsInBbox` call.
///
/// Stored as a JSON file in the app support directory — faster than
/// SharedPreferences for large blobs and has no size limit.
class StationsCache {
  static Future<File> _file() async {
    final dir = await getApplicationSupportDirectory();
    return File('${dir.path}/stations_cache_v1.json');
  }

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
      final file = await _file();
      await file.writeAsString(jsonEncode(payload));
    } catch (_) {
      // Non-fatal: caching is best-effort.
    }
  }

  static Future<CachedStations?> load() async {
    try {
      final file = await _file();
      if (!file.existsSync()) return null;
      final raw = await file.readAsString();
      if (raw.isEmpty) return null;
      final j = jsonDecode(raw) as Map<String, dynamic>;
      final list = (j['stations'] as List? ?? const [])
          .cast<Map<String, dynamic>>()
          .map(Station.fromJson)
          .toList();
      return CachedStations(
        savedAt:
            DateTime.tryParse(j['savedAt']?.toString() ?? '') ??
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
      final file = await _file();
      if (file.existsSync()) await file.delete();
    } catch (_) {}
  }
}
