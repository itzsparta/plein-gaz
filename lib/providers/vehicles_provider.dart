// lib/providers/vehicles_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/vehicles_store.dart';

final vehiclesProvider =
    AsyncNotifierProvider<VehiclesNotifier, List<Vehicle>>(
  VehiclesNotifier.new,
);

class VehiclesNotifier extends AsyncNotifier<List<Vehicle>> {
  @override
  Future<List<Vehicle>> build() => VehicleStore.loadAll();

  Future<void> add(Vehicle v) async {
    await VehicleStore.add(v);
    state = AsyncData(await VehicleStore.loadAll());
  }

  Future<void> updateVehicle(Vehicle v) async {
    await VehicleStore.update(v);
    state = AsyncData(await VehicleStore.loadAll());
  }

  Future<void> remove(String id) async {
    await VehicleStore.remove(id);
    state = AsyncData(await VehicleStore.loadAll());
  }
}
