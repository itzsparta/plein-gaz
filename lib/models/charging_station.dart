// lib/models/charging_station.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'charging_station.freezed.dart';

@freezed
abstract class ChargingStation with _$ChargingStation {
  const ChargingStation._();

  const factory ChargingStation({
    required String id,
    required double lat,
    required double lon,
    required String adresse,
    required String ville,
    required String operateur,
    required double puissanceMax,
    required int nbPrises,
    @Default([]) List<String> priseTypes,
    @Default(false) bool accesFee,
    @Default('') String tarification,
    @Default(0.0) double distanceKm,
  }) = _ChargingStation;

  factory ChargingStation.fromJson(Map<String, dynamic> r) {
    final lat = (r['consolidated_latitude'] as num?)?.toDouble() ?? 0;
    final lon = (r['consolidated_longitude'] as num?)?.toDouble() ?? 0;
    return ChargingStation(
      id: r['id_station_itinerance']?.toString() ?? '',
      lat: lat,
      lon: lon,
      adresse: r['adresse_station']?.toString() ?? '',
      ville: r['consolidated_commune']?.toString() ?? '',
      operateur: r['nom_operateur']?.toString() ?? '',
      puissanceMax: (r['puissance_nominale'] as num?)?.toDouble() ?? 0,
      nbPrises: (r['nbre_pdc'] as num?)?.toInt() ?? 1,
      priseTypes: _parsePrises(r),
      accesFee: _parseAccesFee(r['tarification']?.toString()),
      tarification: r['tarification']?.toString() ?? '',
    );
  }

  String get displayName =>
      operateur.isNotEmpty ? operateur : 'Borne de recharge';
}

List<String> _parsePrises(Map<String, dynamic> r) {
  bool b(dynamic v) => v == true || v == 'true' || v == 'Oui';
  final out = <String>[];
  if (b(r['prise_type_ef'])) out.add('EF');
  if (b(r['prise_type_2'])) out.add('T2');
  if (b(r['prise_type_combo_ccs'])) out.add('CCS');
  if (b(r['prise_type_chademo'])) out.add('CHAdeMO');
  return out;
}

bool _parseAccesFee(String? tarif) {
  if (tarif == null || tarif.isEmpty) return false;
  final lower = tarif.toLowerCase();
  return !lower.contains('gratuit') && !lower.contains('free');
}
