import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../app_theme.dart';
import '../models/station.dart';

// ── Glassmorphism helper ──────────────────────────────────────────────────────

/// Frosted-glass surface used by all map overlay buttons.
Widget mapGlass({
  required Widget child,
  required VoidCallback? onTap,
  required bool mapDark,
  double radius = 22,
  bool circle = true,
  EdgeInsets? padding,
}) {
  final bgColor = (mapDark ? Colors.black : Colors.white).withValues(alpha: 0.60);
  final shape = circle
      ? const CircleBorder()
      : RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius));

  return ClipRRect(
    borderRadius: BorderRadius.circular(circle ? 44 : radius),
    child: BackdropFilter(
      filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: Material(
        color: bgColor,
        shape: shape,
        elevation: 0,
        child: InkWell(
          customBorder: shape,
          onTap: onTap,
          child: padding != null ? Padding(padding: padding, child: child) : child,
        ),
      ),
    ),
  );
}

// ── Individual buttons ────────────────────────────────────────────────────────

class MapDarkModeButton extends StatelessWidget {
  final bool mapDark;
  final VoidCallback onToggle;

  const MapDarkModeButton({
    super.key,
    required this.mapDark,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return mapGlass(
      mapDark: mapDark,
      onTap: onToggle,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Icon(
          mapDark ? Icons.light_mode : Icons.dark_mode,
          size: 20,
          color: mapDark ? Colors.white70 : Colors.black54,
        ),
      ),
    );
  }
}

class MapCompassButton extends StatelessWidget {
  final double mapRotation;
  final bool mapDark;
  final MapController mapController;
  final ValueChanged<double> onRotationChanged;

  const MapCompassButton({
    super.key,
    required this.mapRotation,
    required this.mapDark,
    required this.mapController,
    required this.onRotationChanged,
  });

  @override
  Widget build(BuildContext context) {
    final shown = mapRotation.abs() > 0.5;
    return AnimatedOpacity(
      opacity: shown ? 1 : 0,
      duration: const Duration(milliseconds: 200),
      child: IgnorePointer(
        ignoring: !shown,
        child: mapGlass(
          mapDark: mapDark,
          onTap: () {
            mapController.rotate(0);
            onRotationChanged(0);
          },
          child: SizedBox(
            width: 44,
            height: 44,
            child: Transform.rotate(
              angle: -mapRotation * math.pi / 180,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(Icons.navigation, color: Color(0xFFEF4444), size: 26),
                  Positioned(
                    top: 2,
                    child: Text(
                      'N',
                      style: TextStyle(
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                        color: context.onColor(const Color(0xFFEF4444)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MapZoomButtons extends StatelessWidget {
  final bool mapDark;
  final MapController mapController;

  const MapZoomButtons({
    super.key,
    required this.mapDark,
    required this.mapController,
  });

  @override
  Widget build(BuildContext context) {
    final iconColor = mapDark ? Colors.white70 : Colors.black87;
    final glassColor = (mapDark ? Colors.black : Colors.white).withValues(alpha: 0.60);

    Widget btn(IconData icon, VoidCallback onTap) => InkWell(
          onTap: onTap,
          child: SizedBox(
            width: 44,
            height: 40,
            child: Icon(icon, size: 20, color: iconColor),
          ),
        );

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: glassColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: mapDark ? Colors.white12 : Colors.black12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              btn(Icons.add, () {
                final cam = mapController.camera;
                mapController.move(cam.center, cam.zoom + 1);
              }),
              Divider(
                height: 1,
                thickness: 1,
                color: mapDark ? Colors.white12 : Colors.black12,
              ),
              btn(Icons.remove, () {
                final cam = mapController.camera;
                mapController.move(cam.center, cam.zoom - 1);
              }),
            ],
          ),
        ),
      ),
    );
  }
}

class MapMyLocationButton extends StatelessWidget {
  final LatLng? userPos;
  final bool mapDark;
  final MapController mapController;

  const MapMyLocationButton({
    super.key,
    required this.userPos,
    required this.mapDark,
    required this.mapController,
  });

  @override
  Widget build(BuildContext context) {
    return mapGlass(
      mapDark: mapDark,
      onTap: () {
        if (userPos != null) mapController.move(userPos!, 13);
      },
      child: SizedBox(
        width: 48,
        height: 48,
        child: Icon(
          Icons.my_location,
          color: mapDark ? Colors.white70 : kBlue,
          size: 22,
        ),
      ),
    );
  }
}

// ── Station count badge + refresh ─────────────────────────────────────────────

class MapStationCountBadge extends StatelessWidget {
  final List<Station> stations;
  final String sortFuel;
  final Map<String, double> cheapest;
  final bool mapDark;
  final VoidCallback? onBadgeTap;
  final int? chargingCount;

  const MapStationCountBadge({
    super.key,
    required this.stations,
    required this.sortFuel,
    required this.cheapest,
    required this.mapDark,
    this.onBadgeTap,
    this.chargingCount,
  });

  @override
  Widget build(BuildContext context) {
    final glassColor =
        (mapDark ? Colors.black : Colors.white).withValues(alpha: 0.60);

    // Mode IRVE
    if (chargingCount != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Material(
            color: glassColor,
            borderRadius: BorderRadius.circular(20),
            elevation: 0,
            child: InkWell(
              onTap: onBadgeTap,
              borderRadius: BorderRadius.circular(20),
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.electric_bolt,
                      size: 13,
                      color: mapDark
                          ? Colors.white54
                          : const Color(0xFF64748B),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      '$chargingCount borne${chargingCount! > 1 ? 's' : ''}',
                      style: TextStyle(
                        color: mapDark
                            ? Colors.white
                            : const Color(0xFF0F172A),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (onBadgeTap != null) ...[
                      const SizedBox(width: 6),
                      Icon(
                        Icons.format_list_bulleted,
                        size: 12,
                        color: mapDark
                            ? Colors.white38
                            : const Color(0xFF94A3B8),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    // Mode carburant (inchangé)
    final count = stations.length;
    final minPrice = cheapest[sortFuel];

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ui.ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: glassColor,
          borderRadius: BorderRadius.circular(20),
          elevation: 0,
          child: InkWell(
            onTap: onBadgeTap,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.local_gas_station,
                    size: 13,
                    color: mapDark
                        ? Colors.white54
                        : const Color(0xFF64748B),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    '$count station${count > 1 ? 's' : ''}',
                    style: TextStyle(
                      color:
                          mapDark ? Colors.white : const Color(0xFF0F172A),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (minPrice != null) ...[
                    Container(
                      width: 1,
                      height: 12,
                      margin: const EdgeInsets.symmetric(horizontal: 8),
                      color: mapDark ? Colors.white24 : Colors.black12,
                    ),
                    Text(
                      'min ',
                      style: TextStyle(
                        color: mapDark
                            ? Colors.white38
                            : const Color(0xFF94A3B8),
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      '${minPrice.toStringAsFixed(3)} €',
                      style: const TextStyle(
                        color: kGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  if (onBadgeTap != null) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.format_list_bulleted,
                      size: 12,
                      color: mapDark
                          ? Colors.white38
                          : const Color(0xFF94A3B8),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class MapRefreshButton extends StatelessWidget {
  final bool loading;
  final bool mapDark;
  final VoidCallback? onRefresh;

  const MapRefreshButton({
    super.key,
    required this.loading,
    required this.mapDark,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    return mapGlass(
      mapDark: mapDark,
      onTap: loading ? null : onRefresh,
      child: SizedBox(
        width: 36,
        height: 36,
        child: loading
            ? Padding(
                padding: const EdgeInsets.all(10),
                child: CircularProgressIndicator(
                  strokeWidth: 1.5,
                  color: mapDark ? Colors.white54 : kBlue,
                ),
              )
            : Icon(
                Icons.refresh,
                size: 18,
                color: mapDark ? Colors.white70 : const Color(0xFF475569),
              ),
      ),
    );
  }
}
