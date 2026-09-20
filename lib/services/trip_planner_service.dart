import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'package:flutter_map/flutter_map.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../models/trip_plan.dart';
import 'fuel_fetcher.dart';

class RouteResult {
  final List<LatLng> polyline;
  final double distanceKm;
  const RouteResult({required this.polyline, required this.distanceKm});
}

class GeocodeResult {
  final LatLng point;
  final String label;
  const GeocodeResult({required this.point, required this.label});
}

class TripPlannerService {
  static const _osrmBase = 'https://router.project-osrm.org/route/v1/driving';
  static const _nominatim = 'https://nominatim.openstreetmap.org';
  final http.Client _client;

  TripPlannerService({http.Client? client}) : _client = client ?? http.Client();

  /// Releases the underlying HTTP connection pool. Call from the provider's
  /// `onDispose` — never instantiate a service per request without disposing.
  void dispose() => _client.close();

  // ── HTTP with retry ─────────────────────────────────────────────────────

  /// GETs [uri], retrying on transient failures (HTTP 429 / 5xx and network
  /// errors) with linear backoff. The public OSRM/Nominatim demo servers are
  /// rate-limited, so a single 429 should not surface as a hard error.
  Future<http.Response> _getWithRetry(
    Uri uri, {
    Map<String, String>? headers,
    int maxAttempts = 3,
  }) async {
    Object? lastError;
    for (var attempt = 1; attempt <= maxAttempts; attempt++) {
      try {
        final res = await _client.get(uri, headers: headers);
        if (res.statusCode == 429 ||
            (res.statusCode >= 500 && res.statusCode < 600)) {
          lastError = Exception('HTTP ${res.statusCode}');
          if (res.statusCode == 429) {
            // Respect the demo servers' limit (~1 req/s).
            throw _RateLimited();
          }
        } else {
          return res;
        }
      } on _RateLimited {
        lastError = Exception('Trop de requêtes, réessaie dans un instant.');
      } catch (e) {
        lastError = e;
      }
      if (attempt < maxAttempts) {
        await Future<void>.delayed(Duration(milliseconds: 500 * attempt));
      }
    }
    throw lastError ?? Exception('Requête échouée');
  }

  // ── Geocoding (Nominatim, free) ───────────────────────────────────────────

  /// Resolves a free-text address to coordinates. Returns `null` if no match.
  /// [country] is an ISO code (any case); Nominatim expects it lower-cased.
  Future<GeocodeResult?> geocode(String query, {String country = 'fr'}) async {
    final results = await geocodeSuggestions(query, country: country, limit: 1);
    return results.isEmpty ? null : results.first;
  }

  /// Returns up to [limit] geocoding candidates for autocomplete. Empty on no
  /// match. Caller is responsible for debouncing (Nominatim allows ~1 req/s).
  Future<List<GeocodeResult>> geocodeSuggestions(
    String query, {
    String country = 'fr',
    int limit = 5,
  }) async {
    final q = query.trim();
    if (q.isEmpty) return const [];
    final uri = Uri.parse('$_nominatim/search').replace(
      queryParameters: {
        'q': q,
        'format': 'json',
        'limit': '$limit',
        'countrycodes': country.toLowerCase(),
      },
    );
    final res = await _getWithRetry(
      uri,
      headers: const {'User-Agent': 'com.pleingaz.app'},
    );
    if (res.statusCode != 200) {
      throw Exception('Geocoding HTTP ${res.statusCode}');
    }
    final list = jsonDecode(res.body) as List;
    return list.map((e) {
      final m = e as Map<String, dynamic>;
      return GeocodeResult(
        point: LatLng(
          double.parse(m['lat'] as String),
          double.parse(m['lon'] as String),
        ),
        label: (m['display_name'] as String?) ?? q,
      );
    }).toList();
  }

  // ── Routing (OSRM) ────────────────────────────────────────────────────────

  /// Driving route from [from] to [to], optionally threaded through ordered
  /// [waypoints] (e.g. mandatory refuel stops) so the drawn path and distance
  /// reflect the real detours.
  Future<RouteResult> getRoute(
    LatLng from,
    LatLng to, {
    List<LatLng> waypoints = const [],
  }) async {
    final points = <LatLng>[from, ...waypoints, to];
    final coordsParam = points
        .map((p) => '${p.longitude},${p.latitude}')
        .join(';');
    final url = Uri.parse(
      '$_osrmBase/$coordsParam?overview=full&geometries=geojson',
    );
    final response = await _getWithRetry(url);
    if (response.statusCode != 200) {
      throw Exception('OSRM error ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final routes = data['routes'] as List?;
    if (routes == null || routes.isEmpty) {
      throw Exception('Aucun itinéraire trouvé entre ces deux points.');
    }
    final route = routes.first as Map<String, dynamic>;
    final coords = (route['geometry']['coordinates'] as List)
        .cast<List<dynamic>>();
    final polyline = coords
        .map((c) => LatLng((c[1] as num).toDouble(), (c[0] as num).toDouble()))
        .toList();
    final distanceKm = (route['distance'] as num).toDouble() / 1000;
    return RouteResult(polyline: polyline, distanceKm: distanceKm);
  }

  // ── Stations along the corridor ───────────────────────────────────────────

  /// Finds stations within [corridorKm] of the route. Instead of one geo query
  /// per sample point (N calls → rate-limit risk), the route is split into
  /// ~[segmentKm] chunks and a single bbox query is issued per chunk, then
  /// results are filtered to the true corridor and annotated with:
  ///  - `routeKm`  : distance from departure to the station's route projection,
  ///  - `detourKm` : round-trip off-route distance,
  ///  - `detourCostEur` : the extra fuel that detour burns, given [conso].
  ///
  /// Stops are sorted by [TripStop.effectivePricePerL] so ranking is in real
  /// euros, not an arbitrary penalty. The corridor geometry is measured against
  /// a simplified copy of the route ([_simplify]) to keep the per-station
  /// projection cheap on long, vertex-dense polylines.
  Future<List<TripStop>> findStopsAlongRoute(
    List<LatLng> polyline,
    String fuel,
    double conso, {
    double segmentKm = 80,
    double corridorKm = 5,
  }) async {
    if (polyline.isEmpty) return [];
    final route = _simplify(polyline, toleranceKm: 0.5);
    final cumKm = _cumulativeKm(route);
    final bboxes = _segmentBboxes(
      route,
      segmentKm: segmentKm,
      padKm: corridorKm,
    );
    final lists = await Future.wait(
      bboxes.map(
        (b) => fetchStationsInBbox(
          bbox: b,
          userLat: b.center.latitude,
          userLon: b.center.longitude,
        ),
      ),
    );

    final seen = <String>{};
    final stops = <TripStop>[];
    for (final s in lists.expand((e) => e)) {
      if (!seen.add(s.id)) continue;
      final price = s.prices[fuel];
      if (price == null) continue;
      final proj = _projectOntoRoute(LatLng(s.lat, s.lon), route, cumKm);
      if (proj.distanceKm > corridorKm) continue;
      final detourKm = double.parse((proj.distanceKm * 2).toStringAsFixed(1));
      final detourCost = detourKm / 100 * conso * price;
      stops.add(
        TripStop(
          station: s,
          detourKm: detourKm,
          pricePerL: price,
          routeKm: double.parse(proj.alongKm.toStringAsFixed(1)),
          detourCostEur: double.parse(detourCost.toStringAsFixed(2)),
        ),
      );
    }
    stops.sort(
      (a, b) => a.effectivePricePerL().compareTo(b.effectivePricePerL()),
    );
    return stops;
  }

  /// Builds the ordered list of mandatory refuel stops when [distanceKm]
  /// exceeds the tank autonomy ([rangeKm]). Greedy minimum-cost heuristic: at
  /// each leg pick the cheapest station still in reach, then continue with a
  /// full tank. Each chosen stop is annotated with the litres to fill for its
  /// leg (capped at tank capacity). Returns empty when the tank covers the trip
  /// or no reachable station closes a gap.
  List<TripStop> buildRefuelPlan(
    List<TripStop> stops, {
    required double distanceKm,
    required double rangeKm,
    required double conso,
    required double tankLiters,
  }) {
    if (rangeKm <= 0 || distanceKm <= rangeKm) return const [];
    final ahead = [...stops]..sort((a, b) => a.routeKm.compareTo(b.routeKm));

    // 1. Choose stop positions greedily.
    final picks = <TripStop>[];
    var reach = rangeKm;
    var lastKm = 0.0;
    while (reach < distanceKm) {
      final candidates = ahead
          .where((s) => s.routeKm > lastKm && s.routeKm <= reach)
          .toList();
      if (candidates.isEmpty) break; // gap can't be closed with known stations
      candidates.sort((a, b) => a.pricePerL.compareTo(b.pricePerL));
      final pick = candidates.first;
      picks.add(pick);
      lastKm = pick.routeKm;
      reach = pick.routeKm + rangeKm;
    }

    // 2. Compute litres per leg (consumption until the next stop / destination,
    //    capped at tank capacity).
    final plan = <TripStop>[];
    for (var i = 0; i < picks.length; i++) {
      final nextKm = i + 1 < picks.length ? picks[i + 1].routeKm : distanceKm;
      final legKm = (nextKm - picks[i].routeKm).clamp(0, double.infinity);
      final litres = min(tankLiters, legKm / 100 * conso);
      plan.add(
        picks[i].copyWith(
          litersToFill: double.parse(litres.toStringAsFixed(0)),
        ),
      );
    }
    return plan;
  }

  /// Mean price of the corridor [stops], or `null` when empty. Used to express
  /// the savings of the recommended station versus a typical pump.
  double? averagePrice(List<TripStop> stops) {
    if (stops.isEmpty) return null;
    final sum = stops.fold<double>(0, (a, s) => a + s.pricePerL);
    return sum / stops.length;
  }

  /// Samples [polyline] roughly every [intervalKm]. Carries the remainder
  /// forward (`accumulated -= intervalKm`) so spacing stays constant instead of
  /// drifting after each emitted point.
  List<LatLng> samplePolyline(List<LatLng> polyline, {double intervalKm = 20}) {
    if (polyline.isEmpty) return [];
    final samples = [polyline.first];
    double accumulated = 0;
    for (int i = 1; i < polyline.length; i++) {
      accumulated += _distanceKm(polyline[i - 1], polyline[i]);
      while (accumulated >= intervalKm) {
        samples.add(polyline[i]);
        accumulated -= intervalKm;
      }
    }
    if (samples.last != polyline.last) samples.add(polyline.last);
    return samples;
  }

  // ── Geometry helpers ──────────────────────────────────────────────────────

  /// Radial-distance simplification: drops points closer than [toleranceKm] to
  /// the previously kept one. Cheap, order-preserving, and enough to thin an
  /// OSRM `overview=full` geometry for corridor matching without changing shape.
  List<LatLng> _simplify(List<LatLng> poly, {double toleranceKm = 0.5}) {
    if (poly.length < 3) return poly;
    final out = <LatLng>[poly.first];
    for (int i = 1; i < poly.length - 1; i++) {
      if (_distanceKm(out.last, poly[i]) >= toleranceKm) out.add(poly[i]);
    }
    out.add(poly.last);
    return out;
  }

  /// Cumulative along-route distance (km) at each vertex of [poly].
  List<double> _cumulativeKm(List<LatLng> poly) {
    final cum = List<double>.filled(poly.length, 0);
    for (int i = 1; i < poly.length; i++) {
      cum[i] = cum[i - 1] + _distanceKm(poly[i - 1], poly[i]);
    }
    return cum;
  }

  /// Splits [poly] into ~[segmentKm] chunks and returns a padded bbox per chunk.
  List<LatLngBounds> _segmentBboxes(
    List<LatLng> poly, {
    required double segmentKm,
    required double padKm,
  }) {
    final result = <LatLngBounds>[];
    var segStart = 0;
    double acc = 0;
    for (int i = 1; i < poly.length; i++) {
      acc += _distanceKm(poly[i - 1], poly[i]);
      if (acc >= segmentKm || i == poly.length - 1) {
        result.add(_boundsOf(poly.sublist(segStart, i + 1), padKm));
        segStart = i;
        acc = 0;
      }
    }
    if (result.isEmpty) result.add(_boundsOf(poly, padKm));
    return result;
  }

  LatLngBounds _boundsOf(List<LatLng> pts, double padKm) {
    var minLat = pts.first.latitude;
    var maxLat = pts.first.latitude;
    var minLon = pts.first.longitude;
    var maxLon = pts.first.longitude;
    for (final p in pts) {
      minLat = min(minLat, p.latitude);
      maxLat = max(maxLat, p.latitude);
      minLon = min(minLon, p.longitude);
      maxLon = max(maxLon, p.longitude);
    }
    final dLat = padKm / 111.0;
    final dLon = padKm / (111.0 * cos(_rad((minLat + maxLat) / 2)).abs());
    return LatLngBounds(
      LatLng(minLat - dLat, minLon - dLon),
      LatLng(maxLat + dLat, maxLon + dLon),
    );
  }

  /// Projects [p] onto [poly], returning both the shortest distance and the
  /// along-route distance of the projection (using precomputed [cumKm]).
  _Projection _projectOntoRoute(
    LatLng p,
    List<LatLng> poly,
    List<double> cumKm,
  ) {
    var bestDist = double.infinity;
    var bestAlong = 0.0;
    for (int i = 1; i < poly.length; i++) {
      final r = _pointSegment(p, poly[i - 1], poly[i]);
      if (r.distanceKm < bestDist) {
        bestDist = r.distanceKm;
        bestAlong = cumKm[i - 1] + r.alongSegmentKm;
      }
    }
    return _Projection(distanceKm: bestDist, alongKm: bestAlong);
  }

  /// Distance from [p] to segment [a]→[b] plus how far along that segment the
  /// foot of the perpendicular sits, via a local equirectangular projection.
  _SegmentHit _pointSegment(LatLng p, LatLng a, LatLng b) {
    const kmPerDeg = 111.0;
    final cosLat = cos(_rad(p.latitude));
    double px(LatLng q) => (q.longitude - p.longitude) * kmPerDeg * cosLat;
    double py(LatLng q) => (q.latitude - p.latitude) * kmPerDeg;
    final ax = px(a), ay = py(a), bx = px(b), by = py(b);
    final dx = bx - ax, dy = by - ay;
    final len2 = dx * dx + dy * dy;
    var t = len2 == 0 ? 0.0 : -(ax * dx + ay * dy) / len2;
    t = t.clamp(0.0, 1.0);
    final cx = ax + t * dx, cy = ay + t * dy;
    final segLen = sqrt(len2);
    return _SegmentHit(
      distanceKm: sqrt(cx * cx + cy * cy),
      alongSegmentKm: t * segLen,
    );
  }

  double _distanceKm(LatLng a, LatLng b) {
    const r = 6371.0;
    final dLat = _rad(b.latitude - a.latitude);
    final dLon = _rad(b.longitude - a.longitude);
    final h =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_rad(a.latitude)) *
            cos(_rad(b.latitude)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    return 2 * r * asin(sqrt(h));
  }

  double _rad(double deg) => deg * pi / 180;
}

class _Projection {
  final double distanceKm;
  final double alongKm;
  const _Projection({required this.distanceKm, required this.alongKm});
}

class _SegmentHit {
  final double distanceKm;
  final double alongSegmentKm;
  const _SegmentHit({required this.distanceKm, required this.alongSegmentKm});
}

class _RateLimited implements Exception {}
