import 'dart:async';
import 'dart:convert';

import '../constants.dart'; // Pour VehicleCatalog
import 'app_logger.dart';
import 'fuel_history_api.dart'; // Pour kFuelHistoryWorkerUrl
import 'http_retry.dart';

class VehicleLookupResult {
  final String marque;
  final String modele;
  final String? version;
  final String fuel;
  final double? conso;
  final int? co2;
  final int? puissance;
  final String? vin;

  VehicleLookupResult({
    required this.marque,
    required this.modele,
    this.version,
    required this.fuel,
    this.conso,
    this.co2,
    this.puissance,
    this.vin,
  });

  @override
  String toString() => '$marque $modele ${version ?? ''} ($fuel)';
}

class VehicleLookupService {
  /// Normalise une plaque française au format sans séparateurs (ex: "AB123CD").
  static String _normalize(String plaque) =>
      plaque.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');

  /// SIV (post-2009) : 2 lettres, 3 chiffres, 2 lettres.
  /// FNI (ancien) : 1-4 chiffres, 1-3 lettres, 2 chiffres.
  static final _reSiv = RegExp(r'^[A-Z]{2}[0-9]{3}[A-Z]{2}$');
  static final _reFni = RegExp(r'^[0-9]{1,4}[A-Z]{1,3}[0-9]{1,2}$');

  /// Vérifie qu'une plaque (normalisée ou non) a un format FR plausible.
  static bool isValidFrenchPlate(String plaque) {
    final p = _normalize(plaque);
    return _reSiv.hasMatch(p) || _reFni.hasMatch(p);
  }

  /// Mappe les codes énergie SIV vers les carburants de l'appli.
  static String _mapFuel(String? energie) {
    if (energie == null) return 'SP95';
    final e = energie.toUpperCase();
    if (e.contains('GAZOLE') || e.contains('DIESEL') || e == 'GO') {
      return 'Gazole';
    }
    if (e.contains('ELECTR')) return 'Électrique';
    if (e.contains('HYBRIDE') || e.contains('HYBRID')) return 'SP95-E10';
    if (e.contains('GPL') || e.contains('GNV')) return 'GPL';
    if (e.contains('E85') || e.contains('ETHANOL')) return 'E85';
    return 'SP95';
  }

  /// Recherche les informations d'un véhicule par sa plaque d'immatriculation.
  ///
  /// Utilise le proxy Cloudflare qui cascade sur plusieurs fournisseurs (ApiPlaque, Automotiv, etc.)
  static Future<VehicleLookupResult?> lookup(String plaque) async {
    final p = _normalize(plaque);
    if (p.isEmpty) return null;
    if (!isValidFrenchPlate(plaque)) {
      appLog.fine('Plaque invalide: "$plaque"');
      return null;
    }

    // S'assurer que le catalogue ADEME local est chargé pour l'enrichissement
    if (VehicleCatalog.shared.data.isEmpty) {
      await VehicleCatalog.load();
    }

    // Tentative via le proxy (Scraping)
    final remote = await _lookupProxy(p);
    if (remote != null) {
      // Enrichissement via catalogue local Ademe si conso manquante
      if (remote.conso == null) {
        final match = VehicleCatalog.shared.findMatch(
          remote.marque,
          remote.modele,
          fuel: remote.fuel,
        );
        if (match != null) {
          return VehicleLookupResult(
            marque: remote.marque,
            modele: remote.modele,
            version: remote.version,
            fuel: remote.fuel,
            conso: match.conso,
            co2: remote.co2,
            puissance: remote.puissance,
            vin: remote.vin,
          );
        }
      }
      return remote;
    }

    // Fallback Démo
    return _lookupDemo(p);
  }

  static Future<VehicleLookupResult?> _lookupProxy(String p) async {
    try {
      final uri = Uri.parse('$kFuelHistoryWorkerUrl/plaque?plate=$p');
      final response = await httpGetRetry(
        uri,
        headers: const {'Accept': 'application/json'},
      );

      if (response.statusCode != 200) return null;

      final data = jsonDecode(response.body) as Map<String, dynamic>;

      return VehicleLookupResult(
        marque: (data['marque'] as String? ?? '').toUpperCase(),
        modele: data['modele'] as String? ?? '',
        version: data['version'] as String?,
        fuel: _mapFuel(data['fuel'] as String?),
        conso: (data['conso'] as num?)?.toDouble(),
        co2: data['co2'] as int?,
        puissance: data['puissance'] as int?,
        vin: data['vin'] as String?,
      );
    } catch (e) {
      appLog.warning('VehicleLookupService proxy error: $e');
      return null;
    }
  }

  /// Données de démonstration utilisées quand aucune clé API n'est configurée.
  static Future<VehicleLookupResult?> _lookupDemo(String p) async {
    await Future<void>.delayed(const Duration(milliseconds: 800));
    return switch (p) {
      'AA123AA' => VehicleLookupResult(
          marque: 'AUDI',
          modele: 'A3',
          version: 'A3 1.6 TDI 105ch',
          fuel: 'Gazole',
          conso: 3.8,
          co2: 99,
          puissance: 105,
        ),
      'AA123BB' => VehicleLookupResult(
          marque: 'AUDI',
          modele: 'A3',
          version: 'A3 1.4 TFSI 125ch',
          fuel: 'SP95',
          conso: 5.3,
          co2: 124,
          puissance: 125,
        ),
      'BB456BB' => VehicleLookupResult(
          marque: 'MERCEDES',
          modele: 'Slk 200',
          version: 'SLK 200k Kompressor 163ch',
          fuel: 'SP95',
          conso: 8.9,
          co2: 211,
          puissance: 163,
          vin: 'WDD1710421F******',
        ),
      'CC789CC' => VehicleLookupResult(
          marque: 'RENAULT',
          modele: 'Clio',
          version: 'CLIO IV 1.5 dCi 90ch eco2',
          fuel: 'Gazole',
          conso: 3.4,
          co2: 90,
          puissance: 90,
          vin: 'VF15RFL0E********',
        ),
      'CL110IO' => VehicleLookupResult(
          marque: 'RENAULT',
          modele: 'Clio',
          version: 'CLIO III 1.2 16V 75ch',
          fuel: 'SP95',
          conso: 5.9,
          co2: 139,
          puissance: 75,
        ),
      'DD000EE' => VehicleLookupResult(
          marque: 'PEUGEOT',
          modele: '208',
          version: 'e-208 136ch',
          fuel: 'Électrique',
          conso: null,
          co2: 0,
          puissance: 136,
          vin: 'VR3UPZKNB********',
        ),
      'VW999GO' => VehicleLookupResult(
          marque: 'VOLKSWAGEN',
          modele: 'Golf',
          version: 'GOLF VII 1.6 TDI 105ch BlueMotion',
          fuel: 'Gazole',
          conso: 3.8,
          co2: 99,
          puissance: 105,
        ),
      _ => null,
    };
  }
}
