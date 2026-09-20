// lib/models/trip_plan.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:latlong2/latlong.dart';

import 'station.dart';

part 'trip_plan.freezed.dart';

/// Distinct phases of a trip computation, surfaced to the UI so the loading
/// indicator can name what is currently running instead of a generic spinner.
enum TripPhase {
  idle,
  geocoding,
  routing,
  stations,
  planning,
}

/// A fuel station candidate along a planned route, with the off-route detour
/// already factored in.
@freezed
abstract class TripStop with _$TripStop {
  const TripStop._();

  const factory TripStop({
    required Station station,

    /// Round-trip extra distance (km) to leave the route, refuel and rejoin.
    required double detourKm,

    /// Price per litre for the selected fuel at this station.
    required double pricePerL,

    /// Distance (km) from the departure to this station's projection on the
    /// route — used to order stations and to build the refuel plan.
    @Default(0) double routeKm,

    /// Extra fuel cost (€) caused by the round-trip detour, given the vehicle's
    /// consumption. Computed by the service so ranking reflects real money.
    @Default(0) double detourCostEur,

    /// Litres to fill at this stop when it is part of the mandatory refuel
    /// plan. `null` for a plain corridor candidate.
    double? litersToFill,
  }) = _TripStop;

  /// Effective €/L equivalent: pump price plus the detour's fuel cost spread
  /// over a reference fill of [refLiters]. Lower is better. Lets a marginally
  /// pricier but on-route station beat a cheaper one behind a long detour.
  double effectivePricePerL({double refLiters = 40}) =>
      pricePerL + (refLiters > 0 ? detourCostEur / refLiters : 0);
}

@freezed
abstract class TripPlanState with _$TripPlanState {
  const TripPlanState._();

  const factory TripPlanState({
    LatLng? departure,
    LatLng? destination,
    String? departureLabel,
    String? destinationLabel,
    @Default(<LatLng>[]) List<LatLng> polyline,
    @Default(<TripStop>[]) List<TripStop> stops,

    /// Ordered mandatory refuel stops when the trip exceeds tank autonomy.
    @Default(<TripStop>[]) List<TripStop> refuelPlan,
    double? distanceKm,

    /// Mean corridor price for the selected fuel — basis for the savings hint.
    double? avgPriceCorridor,
    String? bestStopId,
    String? selectedStopId,
    @Default(50) double tankLiters,
    @Default(false) bool loading,
    @Default(TripPhase.idle) TripPhase phase,
    String? error,
  }) = _TripPlanState;

  bool get canCalculate => departure != null && destination != null;

  /// Tank autonomy in km for a given consumption (L/100 km).
  double rangeKm(double conso) => conso > 0 ? tankLiters / conso * 100 : 0;

  /// Whether the trip distance exceeds tank autonomy and a plan is required.
  bool needsRefuel(double conso) {
    final d = distanceKm;
    return d != null && d > rangeKm(conso);
  }

  TripStop? get bestStop {
    if (bestStopId == null) return null;
    for (final s in stops) {
      if (s.station.id == bestStopId) return s;
    }
    return null;
  }

  TripStop? get selectedStop {
    final id = selectedStopId ?? bestStopId;
    if (id == null) return null;
    for (final s in stops) {
      if (s.station.id == id) return s;
    }
    return null;
  }
}
