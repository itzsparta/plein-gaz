import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:pleingaz/services/trip_planner_service.dart';

import 'trip_planner_service_test.mocks.dart';

@GenerateMocks([http.Client])
void main() {
  group('samplePolyline', () {
    test('retourne départ et arrivée au minimum', () {
      final service = TripPlannerService();
      final points = [
        const LatLng(48.8566, 2.3522),
        const LatLng(48.8700, 2.3600),
      ];
      final sampled = service.samplePolyline(points, intervalKm: 100);
      expect(sampled.first, equals(points.first));
      expect(sampled.last, equals(points.last));
    });

    test('liste vide → liste vide', () {
      final service = TripPlannerService();
      expect(service.samplePolyline([], intervalKm: 20), isEmpty);
    });
  });

  group('getRoute', () {
    test('parse réponse OSRM correctement', () async {
      final mockClient = MockClient();
      final fakeBody = jsonEncode({
        'routes': [
          {
            'geometry': {
              'coordinates': [
                [2.3522, 48.8566],
                [2.3600, 48.8700],
              ],
            },
            'distance': 2500.0,
          },
        ],
      });
      when(
        mockClient.get(any),
      ).thenAnswer((_) async => http.Response(fakeBody, 200));
      final service = TripPlannerService(client: mockClient);
      final result = await service.getRoute(
        const LatLng(48.8566, 2.3522),
        const LatLng(48.8700, 2.3600),
      );
      expect(result.polyline.length, equals(2));
      expect(result.distanceKm, closeTo(2.5, 0.01));
    });

    test('lève exception si OSRM retourne erreur', () {
      final mockClient = MockClient();
      when(
        mockClient.get(any),
      ).thenAnswer((_) async => http.Response('error', 500));
      final service = TripPlannerService(client: mockClient);
      expect(
        () => service.getRoute(const LatLng(0, 0), const LatLng(1, 1)),
        throwsException,
      );
    });
  });
}
