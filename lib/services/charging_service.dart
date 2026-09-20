// lib/services/charging_service.dart
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;

import '../models/charging_station.dart';

const _kBase =
    'https://odre.opendatasoft.com/api/explore/v2.1/catalog/datasets'
    '/bornes-irve/records';

const _kSelectFields =
    'id_station_itinerance,adresse_station,consolidated_commune,'
    'consolidated_longitude,consolidated_latitude,nom_operateur,'
    'puissance_nominale,nbre_pdc,prise_type_2,prise_type_combo_ccs,'
    'prise_type_chademo,prise_type_ef,tarification';

// ── Cache par cellules géographiques ~500m ────────────────────────────────────

class _CacheEntry {
  final List<ChargingStation> stations;
  final DateTime savedAt;
  _CacheEntry(this.stations) : savedAt = DateTime.now();
  bool get isStale =>
      DateTime.now().difference(savedAt) > const Duration(minutes: 30);
}

final _cache = <String, _CacheEntry>{};

/// Clé de cellule ~500m (0.005° ≈ 555m en latitude).
String _cellKey(double lat, double lon) =>
    '${(lat / 0.005).floor()}_${(lon / 0.005).floor()}';

/// Retourne toutes les clés de cellules couvertes par la bbox.
Set<String> _bboxCells(LatLngBounds bbox) {
  final cells = <String>{};
  var lat = (bbox.south / 0.005).floor() * 0.005;
  while (lat <= bbox.north) {
    var lon = (bbox.west / 0.005).floor() * 0.005;
    while (lon <= bbox.east) {
      cells.add(_cellKey(lat, lon));
      lon += 0.005;
    }
    lat += 0.005;
  }
  return cells;
}

// Fonctions exposées pour les tests unitaires uniquement.
String cellKeyForTest(double lat, double lon) => _cellKey(lat, lon);
Set<String> bboxCellsForTest(LatLngBounds bbox) => _bboxCells(bbox);

// ── Fetch ─────────────────────────────────────────────────────────────────────

double _haversine(double lat1, double lon1, double lat2, double lon2) {
  const r = 6371.0;
  final dLat = (lat2 - lat1) * math.pi / 180;
  final dLon = (lon2 - lon1) * math.pi / 180;
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(lat1 * math.pi / 180) *
          math.cos(lat2 * math.pi / 180) *
          math.sin(dLon / 2) *
          math.sin(dLon / 2);
  return r * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
}

/// Fetch les bornes IRVE pour une bbox.
///
/// - Si toutes les cellules sont en cache frais : retour immédiat.
/// - Si toutes les cellules sont en cache (même périmé) : retour immédiat des
///   données périmées + refresh en arrière-plan via [onStale].
/// - Sinon : fetch réseau complet.
///
/// [onPartial] est appelé après chaque page réseau reçue.
/// [onProgress] reçoit une valeur 0.0–1.0 à chaque page.
/// [onStale] est appelé quand les données retournées sont périmées.
Future<List<ChargingStation>> fetchChargingInBbox({
  required LatLngBounds bbox,
  required double userLat,
  required double userLon,
  void Function(List<ChargingStation>)? onPartial,
  void Function(double)? onProgress,
  void Function()? onStale,
}) async {
  final cells = _bboxCells(bbox);
  final allCached = cells.every((k) => _cache.containsKey(k));

  if (allCached) {
    final merged = _mergeCells(cells, userLat, userLon);
    final anyStale = cells.any((k) => _cache[k]!.isStale);
    if (anyStale) {
      // onStale signals that returned data is from cache.
      // Caller must NOT call notifyListeners() here — stations aren't updated yet.
      onStale?.call();
      unawaited(
        _fetchAndCacheBbox(
          bbox: bbox,
          cells: cells,
          userLat: userLat,
          userLon: userLon,
        ),
      );
    }
    return merged;
  }

  // Fetch réseau complet.
  return _fetchAndCacheBbox(
    bbox: bbox,
    cells: cells,
    userLat: userLat,
    userLon: userLon,
    onPartial: onPartial,
    onProgress: onProgress,
  );
}

List<ChargingStation> _mergeCells(
  Set<String> cells,
  double userLat,
  double userLon,
) {
  final seen = <String>{};
  final out = <ChargingStation>[];
  for (final key in cells) {
    final entry = _cache[key];
    if (entry == null) continue;
    for (final s in entry.stations) {
      if (seen.add(s.id)) out.add(s);
    }
  }
  out.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
  return List.unmodifiable(out);
}

Future<List<ChargingStation>> _fetchAndCacheBbox({
  required LatLngBounds bbox,
  required Set<String> cells,
  required double userLat,
  required double userLon,
  void Function(List<ChargingStation>)? onPartial,
  void Function(double)? onProgress,
}) async {
  final w = bbox.west.toStringAsFixed(6);
  final e = bbox.east.toStringAsFixed(6);
  final s = bbox.south.toStringAsFixed(6);
  final n = bbox.north.toStringAsFixed(6);
  final where =
      "consolidated_latitude >= $s "
      "AND consolidated_latitude <= $n "
      "AND consolidated_longitude >= $w "
      "AND consolidated_longitude <= $e "
      "AND consolidated_latitude IS NOT NULL "
      "AND consolidated_longitude IS NOT NULL";

  const pageSize = 100;
  final selectEnc = Uri.encodeQueryComponent(_kSelectFields);

  Future<Map<String, dynamic>> fetchPage(int offset) async {
    final uri = Uri.parse(
      '$_kBase?where=${Uri.encodeQueryComponent(where)}'
      '&select=$selectEnc&limit=$pageSize&offset=$offset',
    );
    final res = await http.get(uri).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) throw Exception('IRVE HTTP ${res.statusCode}');
    return jsonDecode(res.body) as Map<String, dynamic>;
  }

  final accumulated = <ChargingStation>[];

  void ingest(List<Map<String, dynamic>> records) {
    for (final r in records) {
      try {
        var cs = ChargingStation.fromJson(r);
        if (cs.lat == 0 && cs.lon == 0) continue;
        final dist = _haversine(userLat, userLon, cs.lat, cs.lon);
        cs = cs.copyWith(distanceKm: double.parse(dist.toStringAsFixed(1)));
        accumulated.add(cs);
      } catch (_) {}
    }
    accumulated.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
  }

  final firstData = await fetchPage(0);
  final firstRecords = (firstData['results'] as List? ?? [])
      .cast<Map<String, dynamic>>();
  final total =
      (firstData['total_count'] as num?)?.toInt() ?? firstRecords.length;
  final pages = math.min(10, ((total + pageSize - 1) / pageSize).ceil());

  ingest(firstRecords);
  onProgress?.call(1 / pages);
  onPartial?.call(List.unmodifiable(accumulated));

  if (pages > 1 && firstRecords.length >= pageSize) {
    for (int p = 1; p < pages; p++) {
      final data = await fetchPage(p * pageSize);
      final records = (data['results'] as List? ?? [])
          .cast<Map<String, dynamic>>();
      ingest(records);
      onProgress?.call((p + 1) / pages);
      onPartial?.call(List.unmodifiable(accumulated));
    }
  }

  final result = List<ChargingStation>.unmodifiable(accumulated);

  // Mettre en cache par cellule (chaque cellule ne contient que ses propres stations).
  for (final key in cells) {
    final parts = key.split('_');
    final cellLat = int.parse(parts[0]) * 0.005;
    final cellLon = int.parse(parts[1]) * 0.005;
    final cellStations = result
        .where(
          (s) =>
              s.lat >= cellLat &&
              s.lat < cellLat + 0.005 &&
              s.lon >= cellLon &&
              s.lon < cellLon + 0.005,
        )
        .toList();
    _cache[key] = _CacheEntry(cellStations);
  }

  return result;
}

void clearChargingCache() => _cache.clear();
