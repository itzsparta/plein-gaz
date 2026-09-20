// lib/models/geocoded_address.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'geocoded_address.freezed.dart';

@freezed
abstract class GeocodedAddress with _$GeocodedAddress {
  const GeocodedAddress._();

  const factory GeocodedAddress({
    required double lat,
    required double lon,
    required String label,

    /// ISO-3166-1 alpha-2 country code (e.g. "fr", "be").
    required String countryCode,
    @Default('') String subtitle,
  }) = _GeocodedAddress;
}

/// Returns `true` when [lat]/[lon] falls within metropolitan France (approx).
bool isInFrance(double lat, double lon) =>
    lat >= 41.3 && lat <= 51.1 && lon >= -5.2 && lon <= 9.6;
