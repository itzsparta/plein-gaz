// lib/pages/trip_planner_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import '../app_theme.dart';
import '../services/map_tile_cache.dart';
import '../models/station.dart';
import '../providers/user_profile_provider.dart';
import '../services/trip_planner_service.dart';

class TripPlannerPage extends ConsumerStatefulWidget {
  const TripPlannerPage({super.key});

  @override
  ConsumerState<TripPlannerPage> createState() => _TripPlannerPageState();
}

class _TripPlannerPageState extends ConsumerState<TripPlannerPage> {
  final _mapController = MapController();
  LatLng? _departure;
  LatLng? _destination;
  List<LatLng> _polyline = [];
  List<Station> _stations = [];
  double? _estimatedCost;
  double? _distanceKm;
  bool _loading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _setGpsAsDeparture();
  }

  Future<void> _setGpsAsDeparture() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
          locationSettings:
              const LocationSettings(accuracy: LocationAccuracy.medium));
      if (mounted) {
        setState(() => _departure = LatLng(pos.latitude, pos.longitude));
      }
    } catch (_) {}
  }

  Future<void> _onMapTap(TapPosition _, LatLng point) async {
    if (_departure == null) {
      setState(() {
        _departure = point;
        _polyline = [];
        _stations = [];
        _estimatedCost = null;
        _distanceKm = null;
      });
      return;
    }
    if (_destination == null) {
      setState(() {
        _destination = point;
        _polyline = [];
        _stations = [];
        _estimatedCost = null;
        _distanceKm = null;
      });
      return;
    }
    final ctx = context;
    final choice = await showModalBottomSheet<String>(
      context: ctx,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.my_location),
            title: const Text('Définir comme départ'),
            onTap: () => Navigator.pop(ctx, 'departure'),
          ),
          ListTile(
            leading: const Icon(Icons.location_on, color: Colors.red),
            title: const Text('Définir comme arrivée'),
            onTap: () => Navigator.pop(ctx, 'destination'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (choice == 'departure') {
      setState(() {
        _departure = point;
        _polyline = [];
        _stations = [];
        _estimatedCost = null;
        _distanceKm = null;
      });
    } else if (choice == 'destination') {
      setState(() {
        _destination = point;
        _polyline = [];
        _stations = [];
        _estimatedCost = null;
        _distanceKm = null;
      });
    }
  }

  Future<void> _calculate() async {
    if (_departure == null || _destination == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final profile = await ref.read(userProfileProvider.future);
      final fuel = profile.fuel;
      final conso = profile.conso;

      final service = TripPlannerService();
      final result = await service.getRoute(_departure!, _destination!);
      final stations =
          await service.findStationsAlongRoute(result.polyline, fuel);

      Station? best;
      if (stations.isNotEmpty) {
        best = stations.reduce((a, b) {
          final pa = a.prices[fuel] ?? double.infinity;
          final pb = b.prices[fuel] ?? double.infinity;
          return pa <= pb ? a : b;
        });
      }

      double? cost;
      if (best != null) {
        final price = best.prices[fuel];
        if (price != null) {
          cost = (result.distanceKm / 100) * conso * price;
        }
      }

      setState(() {
        _polyline = result.polyline;
        _distanceKm = result.distanceKm;
        _stations = stations;
        _estimatedCost = cost;
        _loading = false;
      });

      if (result.polyline.isNotEmpty) {
        final bounds = LatLngBounds.fromPoints(result.polyline);
        _mapController.fitCamera(
          CameraFit.bounds(
              bounds: bounds, padding: const EdgeInsets.all(40)),
        );
      }
    } catch (e) {
      setState(() {
        _error = 'Erreur : $e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Trip Planner')),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _departure ?? const LatLng(46.5, 2.5),
              initialZoom: _departure != null ? 12 : 5,
              onTap: _onMapTap,
            ),
            children: [
              TileLayer(
                urlTemplate:
                    'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.pleingaz.app',
                tileProvider: CachedMapTileProvider(),
              ),
              if (_polyline.isNotEmpty)
                PolylineLayer(polylines: [
                  Polyline(
                    points: _polyline,
                    color: kBlue,
                    strokeWidth: 4,
                  ),
                ]),
              MarkerLayer(markers: [
                if (_departure != null)
                  Marker(
                    point: _departure!,
                    child: const Icon(Icons.my_location,
                        color: Colors.blue, size: 32),
                  ),
                if (_destination != null)
                  Marker(
                    point: _destination!,
                    child: const Icon(Icons.location_on,
                        color: Colors.red, size: 32),
                  ),
                ..._stations.map((s) => Marker(
                      point: LatLng(s.lat, s.lon),
                      child: const Icon(Icons.local_gas_station,
                          color: Colors.green, size: 24),
                    )),
              ]),
            ],
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _buildPanel(),
          ),
        ],
      ),
    );
  }

  Widget _buildPanel() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(
              blurRadius: 8,
              color: Colors.black.withValues(alpha: 0.1))
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PointRow(
            icon: Icons.my_location,
            color: Colors.blue,
            label: _departure != null
                ? '${_departure!.latitude.toStringAsFixed(4)}, '
                    '${_departure!.longitude.toStringAsFixed(4)}'
                : 'Tap carte pour départ',
          ),
          const SizedBox(height: 4),
          _PointRow(
            icon: Icons.location_on,
            color: Colors.red,
            label: _destination != null
                ? '${_destination!.latitude.toStringAsFixed(4)}, '
                    '${_destination!.longitude.toStringAsFixed(4)}'
                : 'Tap carte pour arrivée',
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!,
                style:
                    const TextStyle(color: Colors.red, fontSize: 12)),
          ],
          if (_estimatedCost != null) ...[
            const SizedBox(height: 8),
            Text(
              '${_distanceKm!.toStringAsFixed(0)} km — '
              '${_estimatedCost!.toStringAsFixed(2)} € estimés',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text('${_stations.length} stations trouvées sur le trajet',
                style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: 12),
          _loading
              ? const Center(child: CircularProgressIndicator())
              : SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed:
                        (_departure != null && _destination != null)
                            ? _calculate
                            : null,
                    icon: const Icon(Icons.route),
                    label: const Text('Calculer itinéraire'),
                  ),
                ),
        ],
      ),
    );
  }
}

class _PointRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _PointRow(
      {required this.icon, required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Expanded(
              child: Text(label,
                  style: Theme.of(context).textTheme.bodySmall)),
        ],
      );
}
