import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:pleingaz/models/station.dart';
import 'package:pleingaz/models/trip_plan.dart';

Station _station(String id, {double lat = 46, double lon = 2}) => Station(
      id: id,
      lat: lat,
      lon: lon,
      cp: '',
      adresse: '',
      ville: '',
      brand: 'B$id',
      prices: const {'Gazole': 1.8},
      automate24: false,
      lastUpdate: null,
    );

TripStop _stop(String id, double price, {double detourCost = 0}) => TripStop(
      station: _station(id),
      detourKm: detourCost > 0 ? 10 : 0,
      pricePerL: price,
      detourCostEur: detourCost,
    );

void main() {
  group('TripStop.effectivePricePerL', () {
    test('égale le prix pompe quand aucun détour', () {
      expect(_stop('a', 1.8).effectivePricePerL(), 1.8);
    });

    test('ajoute le coût détour amorti sur refLiters', () {
      // 0.80 € de détour étalé sur 40 L = +0.02 €/L.
      final s = _stop('a', 1.8, detourCost: 0.80);
      expect(s.effectivePricePerL(refLiters: 40), closeTo(1.82, 1e-9));
    });

    test('refLiters nul ne divise pas par zéro', () {
      final s = _stop('a', 1.8, detourCost: 0.80);
      expect(s.effectivePricePerL(refLiters: 0), 1.8);
    });
  });

  group('TripPlanState autonomie', () {
    const base = TripPlanState(tankLiters: 50);

    test('rangeKm = tank / conso * 100', () {
      expect(base.rangeKm(10), 500); // 50 L à 10 L/100 → 500 km
      expect(base.rangeKm(0), 0); // garde contre division par zéro
    });

    test('needsRefuel vrai seulement si distance > autonomie', () {
      expect(base.copyWith(distanceKm: 300).needsRefuel(10), isFalse);
      expect(base.copyWith(distanceKm: 600).needsRefuel(10), isTrue);
      expect(base.needsRefuel(10), isFalse); // distance null
    });
  });

  group('TripPlanState résolution de stop', () {
    final stops = [_stop('a', 1.5), _stop('b', 1.6)];

    test('bestStop résout via bestStopId', () {
      final s = TripPlanState(stops: stops, bestStopId: 'b');
      expect(s.bestStop?.station.id, 'b');
    });

    test('selectedStop retombe sur bestStop quand rien de sélectionné', () {
      final s = TripPlanState(stops: stops, bestStopId: 'a');
      expect(s.selectedStop?.station.id, 'a');
    });

    test('selectedStop prioritaire sur bestStop', () {
      final s =
          TripPlanState(stops: stops, bestStopId: 'a', selectedStopId: 'b');
      expect(s.selectedStop?.station.id, 'b');
    });
  });

  test('LatLng sanity (latlong2 importé)', () {
    expect(const LatLng(0, 0).latitude, 0);
  });
}
