import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../models/station.dart';
import 'fuel_fetcher.dart';

class RouteResult {
  final List<LatLng> polyline;
  final double distanceKm;
  const RouteResult({required this.polyline, required this.distanceKm});
}

class TripPlannerService {
  static const _osrmBase =
      'https://router.project-osrm.org/route/v1/driving';
  final http.Client _client;

  TripPlannerService({http.Client? client})
      : _client = client ?? http.Client();

  Future<RouteResult> getRoute(LatLng from, LatLng to) async {
    final url = Uri.parse(
      '$_osrmBase/${from.longitude},${from.latitude}'
      ';${to.longitude},${to.latitude}'
      '?overview=full&geometries=geojson',
    );
    final response = await _client.get(url);
    if (response.statusCode != 200) {
      throw Exception('OSRM error ${response.statusCode}');
    }
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final route = data['routes'][0] as Map<String, dynamic>;
    final coords =
        (route['geometry']['coordinates'] as List).cast<List<dynamic>>();
    final polyline = coords
        .map((c) => LatLng(
              (c[1] as num).toDouble(),
              (c[0] as num).toDouble(),
            ))
        .toList();
    final distanceKm = (route['distance'] as num).toDouble() / 1000;
    return RouteResult(polyline: polyline, distanceKm: distanceKm);
  }

  List<LatLng> samplePolyline(List<LatLng> polyline,
      {double intervalKm = 20}) {
    if (polyline.isEmpty) return [];
    final samples = [polyline.first];
    double accumulated = 0;
    for (int i = 1; i < polyline.length; i++) {
      accumulated += _distanceKm(polyline[i - 1], polyline[i]);
      if (accumulated >= intervalKm) {
        samples.add(polyline[i]);
        accumulated = 0;
      }
    }
    if (samples.last != polyline.last) samples.add(polyline.last);
    return samples;
  }

  Future<List<Station>> findStationsAlongRoute(
    List<LatLng> polyline,
    String fuel, {
    double intervalKm = 20,
    double radiusKm = 5,
  }) async {
    final points = samplePolyline(polyline, intervalKm: intervalKm);
    final stationLists = await Future.wait(
      points.map((p) => fetchStationsNearby(
            lat: p.latitude,
            lon: p.longitude,
            radiusKm: radiusKm,
          )),
    );
    final seen = <String>{};
    return stationLists
        .expand((s) => s)
        .where((s) => seen.add(s.id))
        .toList();
  }

  double _distanceKm(LatLng a, LatLng b) {
    const R = 6371.0;
    final dLat = _rad(b.latitude - a.latitude);
    final dLon = _rad(b.longitude - a.longitude);
    final h = sin(dLat / 2) * sin(dLat / 2) +
        cos(_rad(a.latitude)) *
            cos(_rad(b.latitude)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    return 2 * R * asin(sqrt(h));
  }

  double _rad(double deg) => deg * pi / 180;
}
