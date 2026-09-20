// lib/widgets/stations_map.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../app_theme.dart';
import '../models/charging_station.dart';
import '../models/station.dart';
import '../services/map_tile_cache.dart';
import 'map_controls.dart';
import 'station_price_marker.dart';

/// The map view showing fuel stations as price markers.
class StationsMap extends StatefulWidget {
  final MapController mapController;
  final LatLng? userPos;
  final bool mapDark;
  final double mapRotation;
  final String sortFuel;
  final List<Station> stations;
  final Map<String, double> cheapest;
  final String? selectedStationId;
  final bool loading;
  final bool belowThreshold;
  final double bottomPadding;
  final double topPadding;
  final ValueChanged<double> onRotationChanged;
  final ValueChanged<(LatLngBounds, double)> onMapMoved;
  final ValueChanged<Station> onStationTap;
  final VoidCallback onDarkToggled;
  final VoidCallback? onRefresh;
  final VoidCallback? onBadgeTap;
  final List<ChargingStation> chargingStations;
  final ValueChanged<ChargingStation> onChargingTap;
  final String? selectedChargingStationId;

  const StationsMap({
    super.key,
    required this.mapController,
    required this.userPos,
    required this.mapDark,
    required this.mapRotation,
    required this.sortFuel,
    required this.stations,
    required this.cheapest,
    required this.onRotationChanged,
    required this.onMapMoved,
    required this.onStationTap,
    required this.onDarkToggled,
    required this.chargingStations,
    required this.onChargingTap,
    this.selectedStationId,
    this.selectedChargingStationId,
    this.loading = false,
    this.belowThreshold = false,
    this.bottomPadding = 0,
    this.topPadding = 0,
    this.onRefresh,
    this.onBadgeTap,
  });

  @override
  State<StationsMap> createState() => _StationsMapState();
}

class _StationsMapState extends State<StationsMap> {
  double _zoom = 12;

  // ── Marker cache ──────────────────────────────────────────────────────────
  List<Marker> _stationMarkers = [];
  List<Station>? _prevStations;
  String? _prevSortFuel;
  String? _prevSelectedStationId;
  double _prevZoomBucket = -1;
  bool? _prevMapDark;

  List<Marker> _chargingMarkers = [];
  List<ChargingStation>? _prevChargingStations;
  String? _prevSelectedChargingStationId;

  // Quantize zoom to nearest 0.5 — markers only change appearance at discrete levels.
  double get _zoomBucket => (_zoom * 2).roundToDouble() / 2;

  void _rebuildMarkersIfNeeded(BuildContext context) {
    final zb = _zoomBucket;
    final dark = widget.mapDark;

    if (!identical(widget.stations, _prevStations) ||
        widget.sortFuel != _prevSortFuel ||
        widget.selectedStationId != _prevSelectedStationId ||
        zb != _prevZoomBucket ||
        dark != _prevMapDark) {
      _stationMarkers = buildStationMarkers(
        context: context,
        stations: widget.stations,
        sortFuel: widget.sortFuel,
        cheapest: widget.cheapest,
        selectedStationId: widget.selectedStationId,
        zoom: _zoom,
        mapDark: dark,
        onStationTap: widget.onStationTap,
      );
      _prevStations = widget.stations;
      _prevSortFuel = widget.sortFuel;
      _prevSelectedStationId = widget.selectedStationId;
      _prevZoomBucket = zb;
      _prevMapDark = dark;
    }

    if (!identical(widget.chargingStations, _prevChargingStations) ||
        widget.selectedChargingStationId != _prevSelectedChargingStationId ||
        zb != _prevZoomBucket ||
        dark != _prevMapDark) {
      _chargingMarkers = widget.chargingStations.isEmpty
          ? const []
          : buildChargingMarkers(
              context: context,
              stations: widget.chargingStations,
              selectedStationId: widget.selectedChargingStationId,
              zoom: _zoom,
              mapDark: dark,
              onTap: widget.onChargingTap,
            );
      _prevChargingStations = widget.chargingStations;
      _prevSelectedChargingStationId = widget.selectedChargingStationId;
    }
  }

  @override
  Widget build(BuildContext context) {
    _rebuildMarkersIfNeeded(context);

    final center = widget.userPos ?? const LatLng(46.7, 2.3);
    final hasLocation = widget.userPos != null;

    return Stack(
      children: [
        // ── Map ────────────────────────────────────────────────────────────
        FlutterMap(
          mapController: widget.mapController,
          options: MapOptions(
            initialCenter: center,
            initialZoom: hasLocation ? 12 : 5.5,
            onMapEvent: (evt) {
              final r = evt.camera.rotation;
              if ((r - widget.mapRotation).abs() > 0.1) {
                widget.onRotationChanged(r);
              }
              final z = evt.camera.zoom;
              if ((z - _zoom).abs() > 0.15) {
                setState(() => _zoom = z);
              }
              widget.onMapMoved((evt.camera.visibleBounds, z));
            },
          ),
          children: [
            TileLayer(
              urlTemplate: widget.mapDark
                  ? 'https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}@2x.png'
                  : 'https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}@2x.png',
              subdomains: const ['a', 'b', 'c', 'd'],
              userAgentPackageName: 'com.pleingaz.app',
              retinaMode: true,
              maxNativeZoom: 20,
              tileProvider: CachedMapTileProvider(),
            ),
            if (hasLocation)
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: widget.userPos!,
                    color: const Color(0x553B82F6),
                    borderColor: const Color(0xFF3B82F6),
                    borderStrokeWidth: 2,
                    radius: 10,
                    useRadiusInMeter: false,
                  ),
                ],
              ),
            RepaintBoundary(child: MarkerLayer(markers: _stationMarkers)),
            if (_chargingMarkers.isNotEmpty)
              RepaintBoundary(child: MarkerLayer(markers: _chargingMarkers)),
            const SimpleAttributionWidget(
              source: Text(
                '© OpenStreetMap contributors © CARTO',
                style: TextStyle(fontSize: 10),
              ),
            ),
          ],
        ),

        // ── Overlays ───────────────────────────────────────────────────────
        if (widget.loading)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: LinearProgressIndicator(
              color: kBlue,
              backgroundColor: kBlue.withValues(alpha: 0.15),
              minHeight: 3,
            ),
          ),

        Positioned(
          top: 12 + widget.topPadding,
          left: 12,
          child: MapDarkModeButton(
            mapDark: widget.mapDark,
            onToggle: widget.onDarkToggled,
          ),
        ),

        Positioned(
          top: 12 + widget.topPadding,
          right: 12,
          child: MapCompassButton(
            mapRotation: widget.mapRotation,
            mapDark: widget.mapDark,
            mapController: widget.mapController,
            onRotationChanged: widget.onRotationChanged,
          ),
        ),

        Positioned(
          right: 12,
          bottom: (hasLocation ? 76 : 16) + widget.bottomPadding,
          child: MapZoomButtons(
            mapDark: widget.mapDark,
            mapController: widget.mapController,
          ),
        ),

        if (hasLocation)
          Positioned(
            bottom: 16 + widget.bottomPadding,
            right: 12,
            child: MapMyLocationButton(
              userPos: widget.userPos,
              mapDark: widget.mapDark,
              mapController: widget.mapController,
            ),
          ),

        if (widget.stations.isNotEmpty || widget.chargingStations.isNotEmpty)
          Positioned(
            bottom: 16 + widget.bottomPadding,
            left: 12,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MapStationCountBadge(
                  stations: widget.stations,
                  sortFuel: widget.sortFuel,
                  cheapest: widget.cheapest,
                  mapDark: widget.mapDark,
                  onBadgeTap: widget.onBadgeTap,
                  chargingCount: widget.chargingStations.isNotEmpty
                      ? widget.chargingStations.length
                      : null,
                ),
                if (widget.onRefresh != null) ...[
                  const SizedBox(width: 8),
                  MapRefreshButton(
                    loading: widget.loading,
                    mapDark: widget.mapDark,
                    onRefresh: widget.onRefresh,
                  ),
                ],
              ],
            ),
          ),

        if (widget.belowThreshold)
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: Container(
                  margin: EdgeInsets.only(top: widget.topPadding),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: widget.mapDark
                        ? const Color(0xCC1e1e2e)
                        : const Color(0xCCFFFFFF),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 8,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.zoom_in_rounded,
                        size: 16,
                        color: widget.mapDark ? Colors.white70 : Colors.black54,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Zoomez pour voir les stations',
                        style: TextStyle(
                          fontSize: 13,
                          color: widget.mapDark
                              ? Colors.white70
                              : Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
