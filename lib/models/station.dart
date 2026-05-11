import 'package:freezed_annotation/freezed_annotation.dart';

part 'station.freezed.dart';

const stationFuelOrder = ['E85', 'Gazole', 'E10', 'SP95', 'SP98', 'GPLc', 'Electricite'];

const stationFuelColors = <String, int>{
  'Gazole': 0xFFF59E0B,
  'SP95': 0xFF3B82F6,
  'E10': 0xFFD946EF,
  'SP98': 0xFFEF4444,
  'E85': 0xFF10B981,
  'GPLc': 0xFF06B6D4,
  'Electricite': 0xFF22C55E,
};

@freezed
abstract class Station with _$Station {
  const Station._();

  const factory Station({
    required String id,
    required double lat,
    required double lon,
    required String cp,
    required String adresse,
    required String ville,
    required String brand,
    required Map<String, double> prices,
    required bool automate24,
    required DateTime? lastUpdate,
    @Default([]) List<String> amenities,
    @Default(0) double distanceKm,
  }) = _Station;

  factory Station.fromJson(Map<String, dynamic> json) {
    return Station(
      id: json['id']?.toString() ?? '',
      lat: (json['lat'] as num).toDouble(),
      lon: (json['lon'] as num).toDouble(),
      cp: json['cp']?.toString() ?? '',
      adresse: json['adresse']?.toString() ?? '',
      ville: json['ville']?.toString() ?? '',
      brand: json['brand']?.toString() ?? '',
      prices: ((json['prices'] as Map?) ?? const {})
          .map((k, v) => MapEntry(k.toString(), (v as num).toDouble())),
      automate24: json['automate24'] == true,
      lastUpdate: json['lastUpdate'] == null
          ? null
          : DateTime.tryParse(json['lastUpdate'].toString()),
      amenities: ((json['amenities'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      distanceKm: (json['distanceKm'] as num?)?.toDouble() ?? 0,
    );
  }

  /// Display name: brand if detected, else fallback to `Station <ville>`.
  String get displayName => brand.isNotEmpty
      ? brand
      : (ville.isNotEmpty ? 'Station $ville' : 'Station');

  Map<String, dynamic> toJson() => {
        'id': id,
        'lat': lat,
        'lon': lon,
        'cp': cp,
        'adresse': adresse,
        'ville': ville,
        'brand': brand,
        'prices': prices,
        'automate24': automate24,
        'lastUpdate': lastUpdate?.toIso8601String(),
        'amenities': amenities,
        'distanceKm': distanceKm,
      };
}

/// Parses the raw `services` string returned by Opendatasoft into a
/// de-duplicated list of normalised amenity keys.
List<String> parseAmenities(String services) {
  if (services.isEmpty) return const [];
  final s = services.toLowerCase();
  final out = <String>{};
  if (RegExp(r'toilette|wc\b|sanitaire').hasMatch(s)) out.add('wc');
  if (RegExp(r'boutique|alimentaire|épicerie|epicerie|supérette|superette')
      .hasMatch(s)) {
    out.add('shop');
  }
  if (RegExp(r'restaurant|restauration|snack|sandwich|brasserie')
      .hasMatch(s)) {
    out.add('restaurant');
  }
  if (RegExp(r'\bcb\b|carte\s*bancaire|bancaire|paiement').hasMatch(s)) {
    out.add('cb');
  }
  if (RegExp(r'lavage|station\s*de\s*lavage').hasMatch(s)) out.add('wash');
  if (RegExp(r'gonflage|pression|air').hasMatch(s)) out.add('air');
  if (RegExp(r'douche').hasMatch(s)) out.add('shower');
  if (RegExp(r'wifi|wi-fi').hasMatch(s)) out.add('wifi');
  if (RegExp(r'\bdab\b|distributeur\s*(de)?\s*billets|\batm\b').hasMatch(s)) {
    out.add('atm');
  }
  if (RegExp(r'vidange|entretien|garage').hasMatch(s)) out.add('service');
  if (RegExp(r'poids\s*lourd').hasMatch(s)) out.add('truck');
  return out.toList();
}
