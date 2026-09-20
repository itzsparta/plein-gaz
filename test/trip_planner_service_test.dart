import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:latlong2/latlong.dart';
import 'package:pleingaz/models/station.dart';
import 'package:pleingaz/models/trip_plan.dart';
import 'package:pleingaz/services/trip_planner_service.dart';

Station _station(String id, double routeIndependentPrice) => Station(
      id: id,
      lat: 46,
      lon: 2,
      cp: '',
      adresse: '',
      ville: '',
      brand: 'B$id',
      prices: {'Gazole': routeIndependentPrice},
      automate24: false,
      lastUpdate: null,
    );

TripStop _stop(String id, {required double routeKm, required double price}) =>
    TripStop(
      station: _station(id, price),
      detourKm: 0,
      pricePerL: price,
      routeKm: routeKm,
    );

void main() {
  group('geocode (MockClient)', () {
    test('parse le premier résultat et minuscule le countrycode', () async {
      late Uri captured;
      final svc = TripPlannerService(
        client: MockClient((req) async {
          captured = req.url;
          return http.Response(
            jsonEncode([
              {'lat': '48.8566', 'lon': '2.3522', 'display_name': 'Paris'}
            ]),
            200,
          );
        }),
      );
      final r = await svc.geocode('paris', country: 'FR');
      expect(r, isNotNull);
      expect(r!.point.latitude, closeTo(48.8566, 1e-6));
      expect(r.label, 'Paris');
      expect(captured.queryParameters['countrycodes'], 'fr');
      svc.dispose();
    });

    test('retourne null quand aucun résultat', () async {
      final svc = TripPlannerService(
        client: MockClient((_) async => http.Response('[]', 200)),
      );
      expect(await svc.geocode('zzz'), isNull);
      svc.dispose();
    });

    test('geocodeSuggestions respecte la limite passée', () async {
      late Uri captured;
      final svc = TripPlannerService(
        client: MockClient((req) async {
          captured = req.url;
          return http.Response(
            jsonEncode([
              {'lat': '1', 'lon': '1', 'display_name': 'a'},
              {'lat': '2', 'lon': '2', 'display_name': 'b'},
            ]),
            200,
          );
        }),
      );
      final res = await svc.geocodeSuggestions('rue', limit: 2);
      expect(res, hasLength(2));
      expect(captured.queryParameters['limit'], '2');
      svc.dispose();
    });
  });

  group('getRoute (MockClient)', () {
    String osrmBody() => jsonEncode({
          'routes': [
            {
              'distance': 12000, // 12 km
              'geometry': {
                'coordinates': [
                  [2.0, 46.0],
                  [2.1, 46.1],
                ],
              },
            }
          ],
        });

    test('parse polyline (lat/lon) et distance en km', () async {
      final svc = TripPlannerService(
        client: MockClient((_) async => http.Response(osrmBody(), 200)),
      );
      final r = await svc.getRoute(const LatLng(46, 2), const LatLng(46.1, 2.1));
      expect(r.distanceKm, 12);
      expect(r.polyline.first, const LatLng(46.0, 2.0));
      expect(r.polyline.last, const LatLng(46.1, 2.1));
      svc.dispose();
    });

    test('insère les waypoints dans la requête OSRM', () async {
      late Uri captured;
      final svc = TripPlannerService(
        client: MockClient((req) async {
          captured = req.url;
          return http.Response(osrmBody(), 200);
        }),
      );
      await svc.getRoute(
        const LatLng(46, 2),
        const LatLng(48, 4),
        waypoints: const [LatLng(47, 3)],
      );
      // from;waypoint;to → trois paires lon,lat dans le path.
      expect(captured.path, contains('3.0,47.0'));
      expect(captured.path.split(';').length, 3);
      svc.dispose();
    });
  });

  group('retry HTTP', () {
    test('réessaie après un 500 puis réussit', () async {
      var calls = 0;
      final svc = TripPlannerService(
        client: MockClient((_) async {
          calls++;
          if (calls == 1) return http.Response('boom', 500);
          return http.Response('[]', 200);
        }),
      );
      expect(await svc.geocode('x'), isNull);
      expect(calls, 2);
      svc.dispose();
    });

    test('réessaie après un 429 puis réussit', () async {
      var calls = 0;
      final svc = TripPlannerService(
        client: MockClient((_) async {
          calls++;
          if (calls == 1) return http.Response('slow down', 429);
          return http.Response('[]', 200);
        }),
      );
      expect(await svc.geocode('x'), isNull);
      expect(calls, 2);
      svc.dispose();
    });
  });

  group('buildRefuelPlan', () {
    final svc = TripPlannerService(client: MockClient((_) async {
      return http.Response('[]', 200);
    }));

    test('vide quand le trajet tient dans le réservoir', () {
      final plan = svc.buildRefuelPlan(
        [_stop('a', routeKm: 100, price: 1.5)],
        distanceKm: 300,
        rangeKm: 500,
        conso: 10,
        tankLiters: 50,
      );
      expect(plan, isEmpty);
    });

    test('choisit la station la moins chère atteignable', () {
      final plan = svc.buildRefuelPlan(
        [
          _stop('cher', routeKm: 100, price: 1.8),
          _stop('pas_cher', routeKm: 400, price: 1.5),
          _stop('moyen', routeKm: 450, price: 1.6),
        ],
        distanceKm: 600,
        rangeKm: 500,
        conso: 10,
        tankLiters: 50,
      );
      expect(plan, hasLength(1));
      expect(plan.first.station.id, 'pas_cher');
      // Litres = conso du tronçon restant (600-400)/100*10 = 20, capé au tank.
      expect(plan.first.litersToFill, 20);
    });

    test('enchaîne plusieurs pleins sur long trajet', () {
      final plan = svc.buildRefuelPlan(
        [
          _stop('s100', routeKm: 100, price: 1.8),
          _stop('s400', routeKm: 400, price: 1.5),
          _stop('s700', routeKm: 700, price: 1.6),
          _stop('s900', routeKm: 900, price: 1.4),
          _stop('s1100', routeKm: 1100, price: 1.7),
        ],
        distanceKm: 1200,
        rangeKm: 500,
        conso: 10,
        tankLiters: 50,
      );
      expect(plan.map((s) => s.station.id), ['s400', 's900']);
    });

    test('s\'arrête si un trou ne peut être couvert', () {
      final plan = svc.buildRefuelPlan(
        [_stop('s100', routeKm: 100, price: 1.5)],
        distanceKm: 1200,
        rangeKm: 500,
        conso: 10,
        tankLiters: 50,
      );
      // Atteint s100 puis plus aucune station avant la panne → plan partiel.
      expect(plan, hasLength(1));
      expect(plan.first.station.id, 's100');
    });
  });

  group('averagePrice & samplePolyline', () {
    final svc = TripPlannerService(client: MockClient((_) async {
      return http.Response('[]', 200);
    }));

    test('averagePrice = moyenne des prix, null si vide', () {
      expect(svc.averagePrice([]), isNull);
      final avg = svc.averagePrice([
        _stop('a', routeKm: 0, price: 1.4),
        _stop('b', routeKm: 0, price: 1.6),
      ]);
      expect(avg, closeTo(1.5, 1e-9));
    });

    test('samplePolyline garde départ et arrivée', () {
      final line = [
        const LatLng(46.0, 2.0),
        const LatLng(46.5, 2.0),
        const LatLng(47.0, 2.0),
      ];
      final s = svc.samplePolyline(line, intervalKm: 20);
      expect(s.first, line.first);
      expect(s.last, line.last);
      expect(s.length, greaterThanOrEqualTo(2));
    });
  });
}
