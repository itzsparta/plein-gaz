import 'dart:convert';

import 'package:pleingaz/services/fuel_history_api.dart';
import 'package:pleingaz/services/http_retry.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Payload minimal accepté par HistoryData.fromJson.
final _validBody = jsonEncode({
  'country': 'BE',
  'history': [
    {
      'name': '2026-W15',
      'Gazole': 1.80,
      'SP95': 1.95,
      'E10': 1.90,
      'SP98': 2.00,
    },
    {
      'name': '2026-W16',
      'Gazole': 1.82,
      'SP95': 1.97,
      'E10': 1.92,
      'SP98': 2.02,
    },
  ],
});

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  tearDown(() {
    // Restaure un client réel entre les tests pour éviter les fuites.
    setHttpClient(http.Client());
  });

  group('FuelHistoryApi.fetch (avec MockClient)', () {
    test(
      'retourne les données réseau quand cache vide et serveur OK',
      () async {
        setHttpClient(
          MockClient((request) async {
            expect(request.method, 'GET');
            expect(request.url.queryParameters['country'], 'be');
            return http.Response(
              _validBody,
              200,
              headers: {'content-type': 'application/json'},
            );
          }),
        );

        final result = await FuelHistoryApi.fetch('BE');
        expect(result.source, FuelHistorySource.network);
        expect(result.data.history, isNotEmpty);
        expect(result.isStale, isFalse);
      },
    );

    test('relit depuis le cache au 2e appel (source == cache)', () async {
      setHttpClient(MockClient((_) async => http.Response(_validBody, 200)));

      await FuelHistoryApi.fetch('BE');

      // 2e appel : ne doit PAS hit le réseau (le MockClient assert en cas contraire).
      setHttpClient(
        MockClient((_) async {
          fail('Le 2e appel devrait être servi par le cache, pas le réseau.');
        }),
      );

      final result = await FuelHistoryApi.fetch('BE');
      expect(result.source, FuelHistorySource.cache);
    });

    test(
      'sur erreur 500, lève FuelHistoryApiException si pas de cache',
      () async {
        setHttpClient(MockClient((_) async => http.Response('boom', 500)));

        await expectLater(
          FuelHistoryApi.fetch('BE'),
          throwsA(isA<FuelHistoryApiException>()),
        );
      },
    );

    test('JSON malformé lève FuelHistoryApiException', () async {
      setHttpClient(MockClient((_) async => http.Response('not-json', 200)));

      await expectLater(
        FuelHistoryApi.fetch('BE'),
        throwsA(isA<FuelHistoryApiException>()),
      );
    });

    test('clearCache supprime les entrées', () async {
      setHttpClient(MockClient((_) async => http.Response(_validBody, 200)));
      await FuelHistoryApi.fetch('BE');

      await FuelHistoryApi.clearCache('BE');

      // Après clear, un nouvel appel doit re-hit le réseau.
      var hits = 0;
      setHttpClient(
        MockClient((_) async {
          hits++;
          return http.Response(_validBody, 200);
        }),
      );
      await FuelHistoryApi.fetch('BE');
      expect(hits, 1);
    });
  });
}
