import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../app_theme.dart';
import '../models/charging_station.dart';
import '../models/station.dart';

/// Color of the EV charging marker based on nominal power.
///
/// - ≥50kW → green
/// - 11–49kW → blue
/// - <11kW → gray
Color chargingMarkerColor(double puissance) {
  if (puissance >= 50) return const Color(0xFF22C55E);
  if (puissance >= 11) return const Color(0xFF3B82F6);
  return const Color(0xFF94A3B8);
}

/// Builds the [Marker] list for the station layer.
///
/// - No price → small dimmed dot.
/// - zoom < 10 → simple coloured dot with pop animation.
/// - zoom ≥ 10 → price bubble with tail arrow and pop animation.
List<Marker> buildStationMarkers({
  required BuildContext context,
  required List<Station> stations,
  required String sortFuel,
  required Map<String, double> cheapest,
  required String? selectedStationId,
  required double zoom,
  required bool mapDark,
  required ValueChanged<Station> onStationTap,
}) {
  return stations.asMap().entries.map((entry) {
    final i = entry.key;
    final s = entry.value;
    final price = s.prices[sortFuel];
    final isCheapest = price != null && price == cheapest[sortFuel];
    final isSelected = s.id == selectedStationId;
    final color = isCheapest
        ? kGreen
        : Color(stationFuelColors[sortFuel] ?? 0xFF3B82F6);

    // No price for selected fuel → small dimmed dot.
    if (price == null) {
      return Marker(
        point: LatLng(s.lat, s.lon),
        width: 9,
        height: 9,
        child: GestureDetector(
          onTap: () => onStationTap(s),
          child: Container(
            decoration: BoxDecoration(
              color: mapDark
                  ? Colors.white.withValues(alpha: 0.18)
                  : Colors.black.withValues(alpha: 0.18),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withValues(alpha: 0.35),
                width: 0.5,
              ),
            ),
          ),
        ),
      );
    }

    // Low zoom — simple dot, no text.
    if (zoom < 10) {
      final dotSize = isSelected ? 14.0 : 9.0;
      return Marker(
        point: LatLng(s.lat, s.lon),
        width: dotSize,
        height: dotSize,
        child: TweenAnimationBuilder<double>(
          key: ValueKey('dot_${s.id}'),
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 250 + (i * 12).clamp(0, 360)),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: GestureDetector(
            onTap: () => onStationTap(s),
            child: Container(
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: isSelected ? 2.5 : 1,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x88000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Normal zoom — price bubble with tail arrow.
    final markerTextColor = context.onColor(color);
    return Marker(
      point: LatLng(s.lat, s.lon),
      width: 68,
      height: 52,
      alignment: Alignment.topCenter,
      child: TweenAnimationBuilder<double>(
        key: ValueKey('bubble_${s.id}'),
        tween: Tween(begin: 0.0, end: 1.0),
        duration: Duration(milliseconds: 280 + (i * 12).clamp(0, 360)),
        curve: Curves.elasticOut,
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: GestureDetector(
          onTap: () => onStationTap(s),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.white,
                    width: isSelected ? 2.5 : 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.55),
                            blurRadius: 14,
                            spreadRadius: 2,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : const [
                          BoxShadow(
                            color: Color(0x88000000),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                ),
                child: Text(
                  price.toStringAsFixed(3),
                  style: TextStyle(
                    color: markerTextColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              CustomPaint(
                size: const Size(10, 6),
                painter: TrianglePainter(color),
              ),
            ],
          ),
        ),
      ),
    );
  }).toList();
}

// ── Tail arrow painter ────────────────────────────────────────────────────────

class TrianglePainter extends CustomPainter {
  final Color color;
  const TrianglePainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = ui.Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(size.width / 2, size.height)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant TrianglePainter old) => old.color != color;
}

List<Marker> buildChargingMarkers({
  required BuildContext context,
  required List<ChargingStation> stations,
  required String? selectedStationId,
  required double zoom,
  required bool mapDark,
  required ValueChanged<ChargingStation> onTap,
}) {
  return stations.asMap().entries.map((entry) {
    final i = entry.key;
    final cs = entry.value;
    final color = chargingMarkerColor(cs.puissanceMax);
    final isSelected = cs.id == selectedStationId;

    if (zoom < 10) {
      final dotSize = isSelected ? 14.0 : 9.0;
      return Marker(
        point: LatLng(cs.lat, cs.lon),
        width: dotSize,
        height: dotSize,
        child: TweenAnimationBuilder<double>(
          key: ValueKey('cs_dot_${cs.id}'),
          tween: Tween(begin: 0.0, end: 1.0),
          duration: Duration(milliseconds: 250 + (i * 12).clamp(0, 360)),
          curve: Curves.elasticOut,
          builder: (_, v, child) => Transform.scale(scale: v, child: child),
          child: GestureDetector(
            onTap: () => onTap(cs),
            child: Container(
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: isSelected ? 2.5 : 1,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x88000000),
                    blurRadius: 4,
                    offset: Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final markerTextColor = context.onColor(color);
    final label = '${cs.puissanceMax.toStringAsFixed(0)} kW';
    return Marker(
      point: LatLng(cs.lat, cs.lon),
      width: 64,
      height: 48,
      alignment: Alignment.topCenter,
      child: TweenAnimationBuilder<double>(
        key: ValueKey('cs_bubble_${cs.id}'),
        tween: Tween(begin: 0.0, end: 1.0),
        duration: Duration(milliseconds: 280 + (i * 12).clamp(0, 360)),
        curve: Curves.elasticOut,
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: GestureDetector(
          onTap: () => onTap(cs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: Colors.white,
                    width: isSelected ? 2.5 : 1.5,
                  ),
                  boxShadow: isSelected
                      ? [
                          BoxShadow(
                            color: color.withValues(alpha: 0.55),
                            blurRadius: 14,
                            spreadRadius: 2,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : const [
                          BoxShadow(
                            color: Color(0x88000000),
                            blurRadius: 6,
                            offset: Offset(0, 2),
                          ),
                        ],
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: markerTextColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              CustomPaint(
                size: const Size(10, 6),
                painter: TrianglePainter(color),
              ),
            ],
          ),
        ),
      ),
    );
  }).toList();
}
