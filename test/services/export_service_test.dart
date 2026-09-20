import 'package:flutter_test/flutter_test.dart';
import 'package:pleingaz/models/trip.dart';
import 'package:pleingaz/services/export_service.dart';

void main() {
  final trips = [
    Trip(
      id: '1',
      date: DateTime(2026, 1, 15),
      km: 45.0,
      litres: 30.0,
      priceLitre: 1.789,
      fuel: 'SP95',
      vehicleId: 'v1',
      stationName: 'Total Paris',
      note: null,
    ),
    Trip(
      id: '2',
      date: DateTime(2026, 1, 10),
      km: 120.0,
      litres: 50.0,
      priceLitre: 1.750,
      fuel: 'SP95',
      vehicleId: 'v1',
      stationName: 'Leclerc Lyon',
      note: 'plein complet',
    ),
  ];

  group('ExportService.buildCsvRows', () {
    test('première ligne = en-têtes', () {
      final rows = ExportService.buildCsvRows(trips);
      expect(
        rows.first,
        equals([
          'Date',
          'Km',
          'Litres',
          'Prix/L (€)',
          'Station',
          'Coût (€)',
          'Carburant',
          'Plein complet',
          'Odomètre (km)',
          'Note',
        ]),
      );
    });

    test('données du premier trajet correctes', () {
      final rows = ExportService.buildCsvRows(trips);
      expect(rows[1][0], equals('15/01/2026'));
      expect(rows[1][1], equals('45.0'));
      expect(rows[1][4], equals('Total Paris'));
    });

    test('note null → chaîne vide', () {
      final rows = ExportService.buildCsvRows(trips);
      expect(rows[1][9], equals(''));
    });

    test('note non-null → valeur présente', () {
      final rows = ExportService.buildCsvRows(trips);
      expect(rows[2][9], equals('plein complet'));
    });

    test('fullTank true → "Oui"', () {
      final rows = ExportService.buildCsvRows(trips);
      expect(rows[1][7], equals('Oui'));
    });

    test('odometer null → chaîne vide', () {
      final rows = ExportService.buildCsvRows(trips);
      expect(rows[1][8], equals(''));
    });
  });
}
