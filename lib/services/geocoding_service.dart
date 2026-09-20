// lib/services/geocoding_service.dart
import 'dart:convert';

import '../models/geocoded_address.dart';
import 'http_retry.dart';

/// Searches Nominatim for [query], restricted to France.
/// Returns up to [limit] results sorted by Nominatim relevance.
Future<List<GeocodedAddress>> geocodeAddress(
  String query, {
  int limit = 5,
}) async {
  if (query.trim().length < 3) return const [];
  final uri = Uri.parse(
    'https://nominatim.openstreetmap.org/search'
    '?q=${Uri.encodeQueryComponent(query)}'
    '&format=json&addressdetails=1&limit=$limit&countrycodes=fr',
  );
  final res = await httpGetRetry(uri, timeout: const Duration(seconds: 10));
  if (res.statusCode != 200) return const [];
  final list = (jsonDecode(res.body) as List).cast<Map<String, dynamic>>();
  return list.map((r) {
    final addr = (r['address'] as Map?) ?? {};
    final cc = (addr['country_code']?.toString() ?? '').toLowerCase();
    final displayName = r['display_name']?.toString() ?? '';
    final label = _buildShortLabel(addr, displayName);
    final subtitle = _buildGeoSubtitle(addr);
    return GeocodedAddress(
      lat: double.tryParse('${r['lat']}') ?? 0,
      lon: double.tryParse('${r['lon']}') ?? 0,
      label: label,
      countryCode: cc,
      subtitle: subtitle,
    );
  }).toList();
}

String _buildShortLabel(Map addr, String displayName) {
  final parts = <String>[];
  final road = addr['road']?.toString();
  final house = addr['house_number']?.toString();
  final city =
      (addr['city'] ?? addr['town'] ?? addr['village'] ?? addr['municipality'])
          ?.toString();
  final county = addr['county']?.toString();
  if (road != null) {
    parts.add(house != null ? '$house $road' : road);
  }
  if (city != null) parts.add(city);
  if (parts.isEmpty && county != null) parts.add(county);
  return parts.isNotEmpty ? parts.join(', ') : displayName.split(',').first;
}

String _buildGeoSubtitle(Map addr) {
  final city =
      (addr['city'] ?? addr['town'] ?? addr['village'] ?? addr['municipality'])
          ?.toString();
  final county = addr['county']?.toString();
  final parts = <String>[?city, ?county];
  return parts.join(', ');
}
