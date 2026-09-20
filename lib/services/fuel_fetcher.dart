// lib/services/fuel_fetcher.dart
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;

import '../models/station.dart';
import 'app_prefs.dart';
import 'http_retry.dart';
import 'price_history.dart';

/// Fuel fields exposed by the Opendatasoft "prix-carburants flux instantané v2" dataset.
const _fuelFields = <String, String>{
  'gazole_prix': 'Gazole',
  'e10_prix': 'E10',
  'sp95_prix': 'SP95',
  'sp98_prix': 'SP98',
  'e85_prix': 'E85',
  'gplc_prix': 'GPLc',
};

/// Pre-compiled brand patterns — avoids rebuilding RegExp on every station.
final _brandPatterns = <(RegExp, String)>[
  (RegExp(r'E\.?\s*LECLERC', caseSensitive: false), 'E.Leclerc'),
  (
    RegExp(r'SYST[EÈ]ME\s*U|SUPER\s*U|HYPER\s*U', caseSensitive: false),
    'Système U',
  ),
  (RegExp(r'INTERMARCH[EÉ]', caseSensitive: false), 'Intermarché'),
  (RegExp(r'CARREFOUR\s*MARKET', caseSensitive: false), 'Carrefour Market'),
  (RegExp(r'CARREFOUR\s*CONTACT', caseSensitive: false), 'Carrefour Contact'),
  (RegExp(r'CARREFOUR', caseSensitive: false), 'Carrefour'),
  (RegExp(r'AUCHAN', caseSensitive: false), 'Auchan'),
  (RegExp(r'CASINO', caseSensitive: false), 'Casino'),
  (RegExp(r'CORA', caseSensitive: false), 'Cora'),
  (RegExp(r'LIDL', caseSensitive: false), 'Lidl'),
  (
    RegExp(r'TOTAL\s*ENERGIES|TOTALENERGIES', caseSensitive: false),
    'TotalEnergies',
  ),
  (RegExp(r'TOTAL\s*ACCESS', caseSensitive: false), 'Total Access'),
  (RegExp(r'TOTAL', caseSensitive: false), 'Total'),
  (RegExp(r'ESSO\s*EXPRESS', caseSensitive: false), 'Esso Express'),
  (RegExp(r'ESSO', caseSensitive: false), 'Esso'),
  (RegExp(r'SHELL', caseSensitive: false), 'Shell'),
  (RegExp(r'BP\b', caseSensitive: false), 'BP'),
  (RegExp(r'AVIA', caseSensitive: false), 'Avia'),
  (RegExp(r'DYNEFF', caseSensitive: false), 'Dyneff'),
  (RegExp(r'AGIP|ENI', caseSensitive: false), 'Eni'),
  (RegExp(r'Q8|KUWAIT', caseSensitive: false), 'Q8'),
  (RegExp(r'BOLLOR[EÉ]', caseSensitive: false), 'Bolloré'),
  (RegExp(r'CASTROL', caseSensitive: false), 'Castrol'),
  (RegExp(r'NETTO', caseSensitive: false), 'Netto'),
];

String _extractBrand(String adresse, String services) {
  final haystack = '$adresse $services'.toUpperCase();
  for (final entry in _brandPatterns) {
    if (entry.$1.hasMatch(haystack)) return entry.$2;
  }
  return '';
}

Map<String, dynamic> _decodeJsonMap(String body) =>
    jsonDecode(body) as Map<String, dynamic>;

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

/// Opendatasoft fields we actually read — enumerated in `select=` to shrink
/// payload size (the default response includes dozens of extra fields).
const _selectFields =
    'id,geom,latitude,longitude,cp,adresse,ville,services,horaires_jour,'
    'gazole_prix,e10_prix,sp95_prix,sp98_prix,e85_prix,gplc_prix,'
    'gazole_maj,e10_maj,sp95_maj,sp98_maj,e85_maj,gplc_maj';

Station? _recordToStation(
  Map<String, dynamic> r,
  double userLat,
  double userLon,
) {
  final geom = (r['geom'] as Map?) ?? const {};
  final sLat =
      (geom['lat'] as num?)?.toDouble() ??
      double.tryParse('${r['latitude']}') ??
      double.nan;
  final sLon =
      (geom['lon'] as num?)?.toDouble() ??
      double.tryParse('${r['longitude']}') ??
      double.nan;
  if (!sLat.isFinite || !sLon.isFinite) return null;

  final prices = <String, double>{};
  DateTime? lastUpdate;
  _fuelFields.forEach((field, label) {
    final v = r[field];
    if (v == null || v == '') return;
    final n = v is num ? v.toDouble() : double.tryParse('$v');
    if (n == null || !n.isFinite || n <= 0.3 || n >= 4) return;
    prices[label] = double.parse(n.toStringAsFixed(3));
    final maj = r[field.replaceAll('_prix', '_maj')];
    if (maj is String && maj.isNotEmpty) {
      final t = DateTime.tryParse(maj);
      if (t != null && (lastUpdate == null || t.isAfter(lastUpdate!))) {
        lastUpdate = t;
      }
    }
  });
  if (prices.isEmpty) return null;

  String asStr(dynamic v) => v == null ? '' : v.toString();
  final hours = asStr(r['horaires_jour']);
  final automate24 = RegExp(
    r'24\s*h.*24|24\/24|24\/7',
    caseSensitive: false,
  ).hasMatch(hours);
  final adresse = asStr(r['adresse']).trim();
  final services = asStr(r['services']);

  return Station(
    id: '${r['id']}',
    lat: sLat,
    lon: sLon,
    cp: asStr(r['cp']),
    adresse: adresse,
    ville: asStr(r['ville']).trim(),
    brand: _extractBrand(adresse, services),
    prices: prices,
    automate24: automate24,
    lastUpdate: lastUpdate,
    amenities: parseAmenities(services),
    distanceKm: double.parse(
      _haversine(userLat, userLon, sLat, sLon).toStringAsFixed(1),
    ),
  );
}

/// Shared pagination logic for both radius and bbox queries.
Future<List<Station>> _fetchStationsWhere({
  required String where,
  required double userLat,
  required double userLon,
  void Function(double)? onProgress,
  void Function(List<Station>)? onPartial,
}) async {
  const base =
      'https://data.economie.gouv.fr/api/explore/v2.1/catalog/datasets/'
      'prix-des-carburants-en-france-flux-instantane-v2/records';
  const pageSize = 100;
  const maxPages = 20;
  final selectEnc = Uri.encodeQueryComponent(_selectFields);

  Future<Map<String, dynamic>> fetchPage(int offset) async {
    final uri = Uri.parse(
      '$base?where=${Uri.encodeQueryComponent(where)}'
      '&select=$selectEnc&limit=$pageSize&offset=$offset',
    );
    final res = await httpGetRetry(uri);
    if (res.statusCode != 200) {
      throw Exception('Opendatasoft HTTP ${res.statusCode}');
    }
    return compute(_decodeJsonMap, res.body);
  }

  final stations = <Station>[];

  void ingestPage(List<Map<String, dynamic>> records) {
    for (final r in records) {
      final s = _recordToStation(r, userLat, userLon);
      if (s != null) stations.add(s);
    }
    stations.sort((a, b) => a.distanceKm.compareTo(b.distanceKm));
    onPartial?.call(List.unmodifiable(stations));
  }

  final firstData = await fetchPage(0);
  final firstRecords = (firstData['results'] as List? ?? [])
      .cast<Map<String, dynamic>>();
  final totalCount =
      (firstData['total_count'] as num?)?.toInt() ?? firstRecords.length;
  final totalPagesNeeded = math.min(
    maxPages,
    ((totalCount + pageSize - 1) / pageSize).ceil(),
  );

  ingestPage(firstRecords);
  onProgress?.call(totalPagesNeeded <= 1 ? 1.0 : 1 / totalPagesNeeded);

  if (totalPagesNeeded > 1 && firstRecords.length >= pageSize) {
    var completed = 1;
    final futures = <Future<void>>[];
    for (int page = 1; page < totalPagesNeeded; page++) {
      futures.add(
        fetchPage(page * pageSize).then((data) {
          final records = (data['results'] as List? ?? [])
              .cast<Map<String, dynamic>>();
          ingestPage(records);
          completed++;
          onProgress?.call(completed / totalPagesNeeded);
        }),
      );
    }
    await Future.wait(futures);
  }

  onProgress?.call(1.0);
  unawaited(StationPriceHistory.recordSnapshot(stations));
  return stations;
}

/// Fetches stations within [radiusKm] from the Opendatasoft geo-filtered endpoint.
/// Paginates up to 20 pages (2000 stations). After the first page exposes
/// `total_count`, remaining pages are fetched in parallel.
/// [onProgress] receives values 0.0–1.0 after each page.
/// [onPartial] is called as pages arrive with a growing, distance-sorted list —
/// enables progressive rendering (closest stations shown first, before the
/// whole fetch completes).
/// Brand enrichment via OSM is NOT performed here — call [enrichStationsWithOsm]
/// in the background after rendering.
Future<List<Station>> fetchStationsNearby({
  required double lat,
  required double lon,
  required double radiusKm,
  void Function(double)? onProgress,
  void Function(List<Station>)? onPartial,
}) async {
  final where = "within_distance(geom, geom'POINT($lon $lat)', ${radiusKm}km)";
  return _fetchStationsWhere(
    where: where,
    userLat: lat,
    userLon: lon,
    onProgress: onProgress,
    onPartial: onPartial,
  );
}

/// Fetches stations within the given map bounding box.
/// [userLat]/[userLon] is the map center — used for [Station.distanceKm].
Future<List<Station>> fetchStationsInBbox({
  required LatLngBounds bbox,
  required double userLat,
  required double userLon,
  void Function(double)? onProgress,
  void Function(List<Station>)? onPartial,
}) async {
  final w = bbox.west.toStringAsFixed(6);
  final e = bbox.east.toStringAsFixed(6);
  final s = bbox.south.toStringAsFixed(6);
  final n = bbox.north.toStringAsFixed(6);
  // WKT polygon: lon before lat, closed ring
  final polygon = 'POLYGON(($w $s, $e $s, $e $n, $w $n, $w $s))';
  final where = "within(geom, geom'$polygon')";
  return _fetchStationsWhere(
    where: where,
    userLat: userLat,
    userLon: userLon,
    onProgress: onProgress,
    onPartial: onPartial,
  );
}

Map<String, String>? _osmBrandCache;

Future<Map<String, String>> _loadOsmBrandCache() async {
  if (_osmBrandCache != null) return _osmBrandCache!;
  try {
    final raw = await AppPrefs.instance.readOsmBrandsRaw();
    if (raw == null || raw.isEmpty) {
      _osmBrandCache = {};
    } else {
      final map = (jsonDecode(raw) as Map).cast<String, dynamic>();
      _osmBrandCache = map.map((k, v) => MapEntry(k, v.toString()));
    }
  } catch (_) {
    _osmBrandCache = {};
  }
  return _osmBrandCache!;
}

Future<void> _saveOsmBrandCache() async {
  final c = _osmBrandCache;
  if (c == null) return;
  try {
    await AppPrefs.instance.writeOsmBrandsRaw(jsonEncode(c));
  } catch (_) {}
}

/// Enriches stations with OSM brand/name data. Returns a new list (same order)
/// where matching stations have their `brand` updated.
/// Uses a persistent per-station cache so repeated launches reuse previously
/// resolved brands and only query Overpass for new stations. If all stations
/// are cached, returns synchronously without hitting the network.
Future<List<Station>> enrichStationsWithOsm(
  List<Station> stations,
  double lat,
  double lon,
  double radiusKm,
) async {
  final cache = await _loadOsmBrandCache();
  final working = [...stations];
  var changed = false;

  for (var i = 0; i < working.length; i++) {
    final cached = cache[working[i].id];
    if (cached != null && cached.isNotEmpty && working[i].brand != cached) {
      working[i] = working[i].copyWith(brand: cached);
      changed = true;
    }
  }

  final uncachedCount = working.where((s) => !cache.containsKey(s.id)).length;
  if (uncachedCount == 0) {
    return changed ? working : stations;
  }

  try {
    final beforeBrands = {for (final s in working) s.id: s.brand};
    await _enrichWithOsmBrands(working, lat, lon, radiusKm);
    for (final s in working) {
      if (s.brand != beforeBrands[s.id]) cache[s.id] = s.brand;
    }
    for (final s in stations) {
      cache.putIfAbsent(s.id, () => '');
    }
    unawaited(_saveOsmBrandCache());
  } catch (_) {
    return changed ? working : stations;
  }
  return working;
}

class _OsmFuel {
  final double lat;
  final double lon;
  final String label;
  _OsmFuel(this.lat, this.lon, this.label);
}

/// Queries Overpass API for `amenity=fuel` nodes within [radiusKm] and sets
/// [Station.brand] on the closest match (< 200m). Free, no API key.
Future<void> _enrichWithOsmBrands(
  List<Station> stations,
  double lat,
  double lon,
  double radiusKm,
) async {
  final radiusM = (radiusKm * 1000).round();
  const query = '''[out:json][timeout:20];
node["amenity"="fuel"](around:{R},{LAT},{LON});
way["amenity"="fuel"](around:{R},{LAT},{LON});
out tags center 500;''';
  final body = query
      .replaceAll('{R}', '$radiusM')
      .replaceAll('{LAT}', '$lat')
      .replaceAll('{LON}', '$lon');

  const endpoints = [
    'https://overpass-api.de/api/interpreter',
    'https://overpass.kumi.systems/api/interpreter',
  ];

  http.Response? res;
  for (final ep in endpoints) {
    try {
      res = await httpPostRetry(
        Uri.parse(ep),
        headers: const {'Content-Type': 'application/x-www-form-urlencoded'},
        body: 'data=${Uri.encodeQueryComponent(body)}',
        timeout: const Duration(seconds: 20),
        maxAttempts: 2,
      );
      if (res.statusCode == 200) break;
    } catch (_) {
      res = null;
    }
  }
  if (res == null || res.statusCode != 200) return;

  final data = jsonDecode(res.body) as Map<String, dynamic>;
  final elements = (data['elements'] as List? ?? [])
      .cast<Map<String, dynamic>>();
  final osm = <_OsmFuel>[];

  for (final el in elements) {
    double? elat;
    double? elon;
    if (el['type'] == 'node') {
      elat = (el['lat'] as num?)?.toDouble();
      elon = (el['lon'] as num?)?.toDouble();
    } else if (el['center'] is Map) {
      final c = el['center'] as Map;
      elat = (c['lat'] as num?)?.toDouble();
      elon = (c['lon'] as num?)?.toDouble();
    }
    if (elat == null || elon == null) continue;
    final tags = (el['tags'] as Map?) ?? const {};
    final raw = (tags['brand'] ?? tags['name'] ?? tags['operator'])?.toString();
    if (raw == null || raw.isEmpty) continue;
    osm.add(_OsmFuel(elat, elon, raw));
  }

  for (var i = 0; i < stations.length; i++) {
    final s = stations[i];
    if (s.brand.isNotEmpty) continue;
    double bestDist = 200; // max 200m
    String? bestLabel;
    for (final o in osm) {
      final d = _haversine(s.lat, s.lon, o.lat, o.lon) * 1000;
      if (d < bestDist) {
        bestDist = d;
        bestLabel = o.label;
      }
    }
    if (bestLabel != null) {
      stations[i] = s.copyWith(brand: bestLabel);
    }
  }
}
