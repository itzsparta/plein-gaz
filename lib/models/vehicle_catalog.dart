import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

/// Vehicle catalog: marque -> modele -> version -> {fuel, conso}
class VehicleCatalog {
  final double fleetAverage;
  final Map<String, Map<String, Map<String, VehicleSpec>>> data;
  VehicleCatalog(this.fleetAverage, this.data);

  static VehicleCatalog? _shared;
  static VehicleCatalog get shared => _shared ?? VehicleCatalog(6.5, {});

  static Future<VehicleCatalog> load() async {
    try {
      final raw = await rootBundle.loadString('assets/data/vehicles.json');
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final avg = (json['fleet_average'] as num?)?.toDouble() ?? 6.5;
      final data = <String, Map<String, Map<String, VehicleSpec>>>{};
      final rawData = (json['data'] as Map?) ?? {};
      rawData.forEach((marque, modeles) {
        final mMap = <String, Map<String, VehicleSpec>>{};
        (modeles as Map).forEach((modele, versions) {
          final vMap = <String, VehicleSpec>{};
          final seenNorm = <String>{};
          (versions as Map).forEach((version, spec) {
            final vStr = version as String;
            final norm = vStr
                .toLowerCase()
                .replaceAll(RegExp(r'\s+'), ' ')
                .trim();
            if (seenNorm.contains(norm)) return;
            seenNorm.add(norm);
            final s = spec as Map;
            vMap[vStr] = VehicleSpec(
              (s['fuel'] as String?) ?? 'Gazole',
              (s['conso'] as num?)?.toDouble() ?? 6.5,
            );
          });
          mMap[modele as String] = vMap;
        });
        data[marque as String] = mMap;
      });
      final cat = VehicleCatalog(avg, data);
      _shared = cat;
      return cat;
    } catch (_) {
      return VehicleCatalog(6.5, {});
    }
  }

  /// Tente de trouver une correspondance technique (conso) pour un véhicule
  /// identifié par sa marque, son modèle et éventuellement sa version/énergie.
  VehicleSpec? findMatch(String marque, String modele, {String? fuel}) {
    final mKey = marque.toUpperCase().trim();
    if (!data.containsKey(mKey)) return null;

    final modeles = data[mKey]!;
    final moKey = _findBestKey(modeles.keys, modele);
    if (moKey == null) return null;

    final versions = modeles[moKey]!;
    if (versions.isEmpty) return null;

    final fuelMatches = fuel == null
        ? versions.values
        : versions.values.where(
            (v) => v.fuel.toLowerCase() == fuel.toLowerCase(),
          );

    if (fuelMatches.isNotEmpty) {
      final avgConso =
          fuelMatches.map((v) => v.conso).reduce((a, b) => a + b) /
          fuelMatches.length;
      return VehicleSpec(fuel ?? versions.values.first.fuel, avgConso);
    }

    return versions.values.first;
  }

  String? _findBestKey(Iterable<String> keys, String query) {
    final q = query.toLowerCase().trim();
    if (keys.any((k) => k.toLowerCase() == q)) {
      return keys.firstWhere((k) => k.toLowerCase() == q);
    }
    for (final k in keys) {
      final kl = k.toLowerCase();
      if (q.contains(kl) || kl.contains(q)) return k;
    }
    return null;
  }
}

class VehicleSpec {
  final String fuel;
  final double conso;
  VehicleSpec(this.fuel, this.conso);
}
