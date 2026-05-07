import 'dart:convert';

import 'package:freezed_annotation/freezed_annotation.dart';

import '../services/app_prefs.dart';
import '../services/stations_service.dart';

part 'vehicles_store.freezed.dart';

enum VehicleType {
  voiture,
  moto,
  utilitaire,
  autre;

  String get label => switch (this) {
        VehicleType.voiture => 'Voiture',
        VehicleType.moto => 'Moto',
        VehicleType.utilitaire => 'Utilitaire',
        VehicleType.autre => 'Autre',
      };

  static VehicleType fromString(String? value) => switch (value) {
        'moto' => VehicleType.moto,
        'utilitaire' => VehicleType.utilitaire,
        'autre' => VehicleType.autre,
        _ => VehicleType.voiture,
      };
}

@freezed
abstract class Vehicle with _$Vehicle {
  const Vehicle._();

  const factory Vehicle({
    required String id,
    required String name,
    required String fuel,
    @Default(VehicleType.voiture) VehicleType vehicleType,
    String? marque,
    String? modele,
    String? version,
    String? plaque,
    double? conso,
  }) = _Vehicle;

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Véhicule',
      fuel: json['fuel']?.toString() ?? stationFuelOrder.first,
      vehicleType: VehicleType.fromString(json['vehicleType']?.toString()),
      marque: json['marque']?.toString(),
      modele: json['modele']?.toString(),
      version: json['version']?.toString(),
      plaque: json['plaque']?.toString(),
      conso: (json['conso'] as num?)?.toDouble(),
    );
  }

  String get subtitle {
    final parts = [marque, version ?? modele].whereType<String>().toList();
    final base = parts.isEmpty ? fuel : '${parts.join(' ')} · $fuel';
    if (conso != null) return '$base · ${conso!.toStringAsFixed(1)} L/100';
    return base;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'fuel': fuel,
        'vehicleType': vehicleType.name,
        'marque': marque,
        'modele': modele,
        'version': version,
        'plaque': plaque,
        'conso': conso,
      };
}

class VehicleStore {
  static Future<List<Vehicle>> loadAll() async {
    try {
      final raw = await AppPrefs.instance.readVehiclesRaw();
      if (raw == null || raw.isEmpty) return [];
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      return list.map(Vehicle.fromJson).toList();
    } catch (_) {
      return [];
    }
  }

  static Future<void> _persist(List<Vehicle> list) => AppPrefs.instance
      .writeVehiclesRaw(jsonEncode(list.map((v) => v.toJson()).toList()));

  static Future<void> saveAll(List<Vehicle> vehicles) => _persist(vehicles);

  static Future<void> add(Vehicle v) async {
    final list = await loadAll();
    list.add(v);
    await _persist(list);
  }

  static Future<void> update(Vehicle v) async {
    final list = await loadAll();
    final i = list.indexWhere((x) => x.id == v.id);
    if (i >= 0) list[i] = v;
    await _persist(list);
  }

  static Future<void> remove(String id) async {
    final list = await loadAll();
    list.removeWhere((v) => v.id == id);
    await _persist(list);
  }
}
