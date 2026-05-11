import 'package:pleingaz/services/stations_service.dart';
import 'package:flutter_test/flutter_test.dart';

Station _makeStation({
  String id = '1',
  String brand = '',
  String ville = '',
  Map<String, double> prices = const {'Gazole': 1.8},
  double distanceKm = 0,
}) =>
    Station(
      id: id,
      lat: 48.85,
      lon: 2.35,
      cp: '75001',
      adresse: '',
      ville: ville,
      brand: brand,
      prices: prices,
      automate24: false,
      lastUpdate: null,
      distanceKm: distanceKm,
    );

void main() {
  // ────────────────────────────────────────────────────────────
  // isInFrance
  // ────────────────────────────────────────────────────────────
  group('isInFrance', () {
    test('Paris → true', () => expect(isInFrance(48.85, 2.35), isTrue));
    test('Lyon → true', () => expect(isInFrance(45.74, 4.83), isTrue));
    test('Strasbourg → true', () => expect(isInFrance(48.57, 7.75), isTrue));
    // Bruxelles (50.85, 4.35) est DANS la bounding box approx de la France —
    // isInFrance utilise un rectangle, pas les vraies frontières.
    test('Bruxelles → true (dans la bounding box approx)', () {
      expect(isInFrance(50.85, 4.35), isTrue);
    });
    test('Amsterdam → false (lat > 51.1)', () {
      expect(isInFrance(52.37, 4.90), isFalse);
    });
    test('Londres → false', () => expect(isInFrance(51.5, -0.12), isFalse));
    test('Madrid → false', () => expect(isInFrance(40.4, -3.7), isFalse));
    test('Berlin → false', () => expect(isInFrance(52.5, 13.4), isFalse));
    test('limite nord (51.1) → inclus', () {
      expect(isInFrance(51.1, 2.35), isTrue);
    });
    test('au-dessus de la limite nord → false', () {
      expect(isInFrance(51.2, 2.35), isFalse);
    });
  });

  // ────────────────────────────────────────────────────────────
  // parseAmenities
  // ────────────────────────────────────────────────────────────
  group('parseAmenities', () {
    test('chaîne vide → liste vide', () {
      expect(parseAmenities(''), isEmpty);
    });

    test('détecte wc (toilettes)', () {
      expect(parseAmenities('Toilettes disponibles'), contains('wc'));
    });

    test('détecte wc (sanitaire)', () {
      expect(parseAmenities('Sanitaires ouverts 24h'), contains('wc'));
    });

    test('détecte shop (boutique)', () {
      expect(parseAmenities('Boutique alimentaire'), contains('shop'));
    });

    test('détecte shop (épicerie)', () {
      expect(parseAmenities('Épicerie en libre service'), contains('shop'));
    });

    test('détecte restaurant', () {
      expect(parseAmenities('Restauration rapide'), contains('restaurant'));
    });

    test('détecte snack', () {
      expect(parseAmenities('Snack bar ouvert'), contains('restaurant'));
    });

    test('détecte wash (lavage)', () {
      expect(parseAmenities('Station de lavage automatique'), contains('wash'));
    });

    test('détecte air (gonflage)', () {
      expect(parseAmenities('Gonflage pneus gratuit'), contains('air'));
    });

    test('détecte wifi', () {
      expect(parseAmenities('WiFi gratuit en salle'), contains('wifi'));
    });

    test('détecte wifi (wi-fi)', () {
      expect(parseAmenities('Accès Wi-Fi'), contains('wifi'));
    });

    test('détecte atm (DAB)', () {
      expect(parseAmenities('DAB disponible'), contains('atm'));
    });

    test('détecte shower (douche)', () {
      expect(parseAmenities('Douches pour routiers'), contains('shower'));
    });

    test('pas de doublons si plusieurs mots-clés wc', () {
      final r = parseAmenities('Toilettes WC sanitaires');
      expect(r.where((e) => e == 'wc').length, 1);
    });

    test('insensible à la casse', () {
      expect(parseAmenities('LAVAGE'), contains('wash'));
      expect(parseAmenities('boutique'), contains('shop'));
    });

    test('plusieurs services détectés en même temps', () {
      final r = parseAmenities('Toilettes, boutique, WiFi, lavage');
      expect(r, containsAll(['wc', 'shop', 'wifi', 'wash']));
    });
  });

  // ────────────────────────────────────────────────────────────
  // Station.displayName
  // ────────────────────────────────────────────────────────────
  group('Station.displayName', () {
    test('brand non vide → brand', () {
      expect(_makeStation(brand: 'Total').displayName, 'Total');
    });

    test('brand vide + ville → "Station <ville>"', () {
      expect(_makeStation(ville: 'Paris').displayName, 'Station Paris');
    });

    test('brand et ville vides → "Station"', () {
      expect(_makeStation().displayName, 'Station');
    });

    test('brand a priorité sur ville', () {
      expect(
        _makeStation(brand: 'Shell', ville: 'Lyon').displayName,
        'Shell',
      );
    });
  });

  // ────────────────────────────────────────────────────────────
  // Station.toJson / fromJson
  // ────────────────────────────────────────────────────────────
  group('Station sérialisation', () {
    test('toJson/fromJson round-trip conserve les prix', () {
      final s = _makeStation(prices: {'Gazole': 1.799, 'SP95': 1.899});
      final s2 = Station.fromJson(s.toJson());
      expect(s2.prices['Gazole'], closeTo(1.799, 0.001));
      expect(s2.prices['SP95'], closeTo(1.899, 0.001));
    });

    test('toJson/fromJson round-trip conserve la distance', () {
      final s = _makeStation(distanceKm: 3.5);
      final s2 = Station.fromJson(s.toJson());
      expect(s2.distanceKm, closeTo(3.5, 0.01));
    });

    test('fromJson tolère un lastUpdate null', () {
      final json = _makeStation().toJson()..['lastUpdate'] = null;
      final s2 = Station.fromJson(json);
      expect(s2.lastUpdate, isNull);
    });
  });

  // ────────────────────────────────────────────────────────────
  // Trip
  // ────────────────────────────────────────────────────────────
  group('Trip', () {
    Trip makeTrip({
      double km = 100,
      double litres = 7,
      double priceLitre = 1.8,
    }) =>
        Trip(
          id: '1',
          date: DateTime(2024),
          km: km,
          litres: litres,
          priceLitre: priceLitre,
          fuel: 'Gazole',
        );

    test('cost = litres * priceLitre', () {
      expect(makeTrip(litres: 7, priceLitre: 1.8).cost, closeTo(12.6, 0.001));
    });

    test('consoL100 = litres / km * 100', () {
      expect(makeTrip(km: 100, litres: 7).consoL100, closeTo(7.0, 0.001));
    });

    test('consoL100 = 0 quand km = 0', () {
      expect(makeTrip(km: 0).consoL100, 0);
    });

    test('cost = 0 quand litres = 0', () {
      expect(makeTrip(litres: 0).cost, 0);
    });

    test('toJson/fromJson round-trip', () {
      final t = makeTrip(km: 150, litres: 10, priceLitre: 1.95);
      final t2 = Trip.fromJson(t.toJson());
      expect(t2.km, closeTo(150, 0.001));
      expect(t2.litres, closeTo(10, 0.001));
      expect(t2.priceLitre, closeTo(1.95, 0.001));
      expect(t2.fuel, 'Gazole');
    });

    test('fromJson tolère des champs manquants', () {
      final t = Trip.fromJson({'id': '42', 'fuel': 'SP95', 'date': '2024-01-01T00:00:00.000'});
      expect(t.km, 0);
      expect(t.litres, 0);
      expect(t.priceLitre, 0);
      expect(t.cost, 0);
    });
  });
}
