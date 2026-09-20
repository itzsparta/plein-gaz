// lib/providers/trip_planner_controller.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../models/trip.dart';
import '../models/trip_plan.dart';
import '../services/trip_planner_service.dart';
import 'user_profile_provider.dart';

final tripPlannerControllerProvider =
    NotifierProvider<TripPlannerController, TripPlanState>(
      TripPlannerController.new,
    );

class TripPlannerController extends Notifier<TripPlanState> {
  late final TripPlannerService _service;

  @override
  TripPlanState build() {
    _service = TripPlannerService();
    ref.onDispose(_service.dispose);
    return const TripPlanState();
  }

  String get _country => ref.read(userProfileProvider).value?.country ?? 'FR';

  void setDeparture(LatLng point, {String? label}) {
    state = state.copyWith(
      departure: point,
      departureLabel: label,
      polyline: const [],
      stops: const [],
      refuelPlan: const [],
      distanceKm: null,
      avgPriceCorridor: null,
      bestStopId: null,
      selectedStopId: null,
      error: null,
    );
  }

  void setDestination(LatLng point, {String? label}) {
    state = state.copyWith(
      destination: point,
      destinationLabel: label,
      polyline: const [],
      stops: const [],
      refuelPlan: const [],
      distanceKm: null,
      avgPriceCorridor: null,
      bestStopId: null,
      selectedStopId: null,
      error: null,
    );
  }

  /// Toggles the selection: tapping the already-selected stop clears it.
  void selectStop(String? id) => state = state.copyWith(
    selectedStopId: state.selectedStopId == id ? null : id,
  );

  void setTankLiters(double liters) =>
      state = state.copyWith(tankLiters: liters.clamp(10, 200));

  void reset() => state = const TripPlanState();

  /// Address autocomplete candidates for [query], scoped to the user's country.
  /// Failures resolve to an empty list — suggestions are best-effort UI sugar.
  Future<List<GeocodeResult>> suggest(String query) async {
    if (query.trim().length < 3) return const [];
    try {
      return await _service.geocodeSuggestions(query, country: _country);
    } catch (_) {
      return const [];
    }
  }

  /// Geocodes [query] and sets it as departure/destination.
  /// Returns the resolved point, or `null` if not found.
  Future<LatLng?> search(String query, {required bool asDeparture}) async {
    if (query.trim().isEmpty) return null;
    state = state.copyWith(
      loading: true,
      phase: TripPhase.geocoding,
      error: null,
    );
    try {
      final result = await _service.geocode(query, country: _country);
      if (result == null) {
        state = state.copyWith(
          loading: false,
          phase: TripPhase.idle,
          error: 'Adresse introuvable.',
        );
        return null;
      }
      state = state.copyWith(loading: false, phase: TripPhase.idle);
      if (asDeparture) {
        setDeparture(result.point, label: result.label);
      } else {
        setDestination(result.point, label: result.label);
      }
      return result.point;
    } catch (e) {
      state = state.copyWith(
        loading: false,
        phase: TripPhase.idle,
        error: _friendly(e),
      );
      return null;
    }
  }

  /// Sets a resolved candidate directly (from the autocomplete list), skipping
  /// a second geocoding round-trip.
  void applySuggestion(GeocodeResult result, {required bool asDeparture}) {
    if (asDeparture) {
      setDeparture(result.point, label: result.label);
    } else {
      setDestination(result.point, label: result.label);
    }
  }

  Future<void> calculate() async {
    final dep = state.departure;
    final dest = state.destination;
    if (dep == null || dest == null) return;

    state = state.copyWith(
      loading: true,
      phase: TripPhase.routing,
      error: null,
    );
    try {
      final profile = await ref.read(userProfileProvider.future);
      final fuel = profile.fuel;
      final conso = profile.conso;

      var route = await _service.getRoute(dep, dest);

      state = state.copyWith(phase: TripPhase.stations);
      final stops = await _service.findStopsAlongRoute(
        route.polyline,
        fuel,
        conso,
      );

      state = state.copyWith(phase: TripPhase.planning);
      final rangeKm = state.rangeKm(conso);
      final plan = _service.buildRefuelPlan(
        stops,
        distanceKm: route.distanceKm,
        rangeKm: rangeKm,
        conso: conso,
        tankLiters: state.tankLiters,
      );

      // Thread the route through the mandatory refuel stops so the drawn path
      // and distance reflect the real detours.
      if (plan.isNotEmpty) {
        try {
          route = await _service.getRoute(
            dep,
            dest,
            waypoints: plan
                .map((s) => LatLng(s.station.lat, s.station.lon))
                .toList(),
          );
        } catch (_) {
          // Keep the direct route if the waypointed re-route fails.
        }
      }

      state = state.copyWith(
        loading: false,
        phase: TripPhase.idle,
        polyline: route.polyline,
        distanceKm: route.distanceKm,
        stops: stops,
        refuelPlan: plan,
        avgPriceCorridor: _service.averagePrice(stops),
        bestStopId: stops.isNotEmpty ? stops.first.station.id : null,
        selectedStopId: null,
      );
    } catch (e) {
      state = state.copyWith(
        loading: false,
        phase: TripPhase.idle,
        error: _friendly(e),
      );
    }
  }

  /// Logs a fill-up in the trips journal from [stop]. [legKm] is the distance
  /// covered for that leg and [litres] the amount filled (falls back to the
  /// stop's planned litres or the leg's consumption).
  Future<void> saveTripFromStop(TripStop stop, {required double legKm}) async {
    final profile = await ref.read(userProfileProvider.future);
    final litres = stop.litersToFill ?? (legKm / 100 * profile.conso);
    final trip = Trip(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      date: DateTime.now(),
      km: double.parse(legKm.toStringAsFixed(1)),
      litres: double.parse(litres.toStringAsFixed(2)),
      priceLitre: stop.pricePerL,
      fuel: profile.fuel,
      vehicleId: profile.activeVehicleId,
      stationName: stop.station.displayName,
    );
    await TripStore.add(trip);
  }

  String _friendly(Object e) {
    final msg = e.toString().replaceFirst('Exception: ', '');
    if (msg.contains('SocketException') || msg.contains('Handshake')) {
      return 'Pas de connexion. Réessaie plus tard.';
    }
    return msg;
  }
}
