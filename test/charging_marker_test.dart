import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pleingaz/widgets/station_price_marker.dart';

void main() {
  group('chargingMarkerColor', () {
    test('≥50kW returns green', () {
      expect(chargingMarkerColor(50), const Color(0xFF22C55E));
      expect(chargingMarkerColor(150), const Color(0xFF22C55E));
    });
    test('11–49kW returns blue', () {
      expect(chargingMarkerColor(11), const Color(0xFF3B82F6));
      expect(chargingMarkerColor(22), const Color(0xFF3B82F6));
    });
    test('<11kW returns gray', () {
      expect(chargingMarkerColor(7), const Color(0xFF94A3B8));
      expect(chargingMarkerColor(0), const Color(0xFF94A3B8));
    });
  });
}
