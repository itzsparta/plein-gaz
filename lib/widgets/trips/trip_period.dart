import '../../models/trip.dart';

enum TripPeriod { month30, month3, year1, all }

extension TripPeriodExt on TripPeriod {
  String get label {
    switch (this) {
      case TripPeriod.month30:
        return '30 j';
      case TripPeriod.month3:
        return '3 mois';
      case TripPeriod.year1:
        return '1 an';
      case TripPeriod.all:
        return 'Tout';
    }
  }
}

class TripMonthGroup {
  final int year;
  final int month;
  final List<Trip> trips;

  const TripMonthGroup({
    required this.year,
    required this.month,
    required this.trips,
  });

  double get totalCost => trips.fold(0.0, (s, t) => s + t.cost);
  double get totalKm => trips.fold(0.0, (s, t) => s + t.km);
  double get totalLitres => trips.fold(0.0, (s, t) => s + t.litres);

  double get avgConso {
    final valid = trips.where((t) => t.km > 0 && t.fullTank).toList();
    if (valid.isEmpty) return 0;
    final totalKm = valid.fold(0.0, (s, t) => s + t.km);
    final totalL = valid.fold(0.0, (s, t) => s + t.litres);
    return totalKm > 0 ? totalL / totalKm * 100 : 0;
  }
}

const tripMonthNames = [
  '',
  'Janvier',
  'Février',
  'Mars',
  'Avril',
  'Mai',
  'Juin',
  'Juillet',
  'Août',
  'Septembre',
  'Octobre',
  'Novembre',
  'Décembre',
];
