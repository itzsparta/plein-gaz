import 'package:flutter_test/flutter_test.dart';
import 'package:pleingaz/models/charging_station.dart';
import 'package:pleingaz/pages/stations_page.dart';

ChargingStation _cs({required double kw, List<String> prises = const []}) =>
    ChargingStation(
      id: 'x',
      lat: 0,
      lon: 0,
      adresse: '',
      ville: '',
      operateur: '',
      puissanceMax: kw,
      nbPrises: 1,
      priseTypes: prises,
    );

void main() {
  group('applyChargingFilters', () {
    final rapide = _cs(kw: 100, prises: ['CCS']);
    final normal = _cs(kw: 22, prises: ['T2']);
    final lent = _cs(kw: 7, prises: ['EF']);
    final all = [rapide, normal, lent];

    test('filtres vides — retourne tout', () {
      expect(
        applyChargingFilters(all, puissanceFilters: {}, priseFilters: {}),
        all,
      );
    });

    test('Rapide filtre ≥50 kW', () {
      expect(
        applyChargingFilters(
          all,
          puissanceFilters: {'Rapide'},
          priseFilters: {},
        ),
        [rapide],
      );
    });

    test('Normal filtre 11–49 kW', () {
      expect(
        applyChargingFilters(
          all,
          puissanceFilters: {'Normal'},
          priseFilters: {},
        ),
        [normal],
      );
    });

    test('Lent filtre <11 kW', () {
      expect(
        applyChargingFilters(all, puissanceFilters: {'Lent'}, priseFilters: {}),
        [lent],
      );
    });

    test('OR intra-groupe puissance : Rapide+Lent retourne rapide et lent', () {
      expect(
        applyChargingFilters(
          all,
          puissanceFilters: {'Rapide', 'Lent'},
          priseFilters: {},
        ),
        [rapide, lent],
      );
    });

    test('filtre prise CCS retourne uniquement rapide', () {
      expect(
        applyChargingFilters(all, puissanceFilters: {}, priseFilters: {'CCS'}),
        [rapide],
      );
    });

    test('AND inter-groupes : Rapide+T2 — aucun résultat', () {
      expect(
        applyChargingFilters(
          all,
          puissanceFilters: {'Rapide'},
          priseFilters: {'T2'},
        ),
        isEmpty,
      );
    });

    test('AND inter-groupes : Rapide+CCS — retourne rapide', () {
      expect(
        applyChargingFilters(
          all,
          puissanceFilters: {'Rapide'},
          priseFilters: {'CCS'},
        ),
        [rapide],
      );
    });
  });
}
