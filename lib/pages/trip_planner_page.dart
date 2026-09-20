// lib/pages/trip_planner_page.dart
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_theme.dart';
import '../models/trip_plan.dart';
import '../providers/trip_planner_controller.dart';
import '../providers/user_profile_provider.dart';
import '../services/map_tile_cache.dart';
import '../services/trip_planner_service.dart';

class TripPlannerPage extends ConsumerStatefulWidget {
  const TripPlannerPage({super.key});

  @override
  ConsumerState<TripPlannerPage> createState() => _TripPlannerPageState();
}

class _TripPlannerPageState extends ConsumerState<TripPlannerPage> {
  final _mapController = MapController();
  final _depCtrl = TextEditingController();
  final _destCtrl = TextEditingController();
  double _zoom = 5;
  bool _showAllStops = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _setGpsAsDeparture());
  }

  @override
  void dispose() {
    _depCtrl.dispose();
    _destCtrl.dispose();
    super.dispose();
  }

  TripPlannerController get _ctrl =>
      ref.read(tripPlannerControllerProvider.notifier);

  Future<void> _setGpsAsDeparture() async {
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
        ),
      );
      _ctrl.setDeparture(
        LatLng(pos.latitude, pos.longitude),
        label: 'Position actuelle',
      );
    } catch (_) {}
  }

  Future<void> _onMapTap(TapPosition _, LatLng point) async {
    final state = ref.read(tripPlannerControllerProvider);
    if (state.departure == null) {
      _ctrl.setDeparture(point);
      return;
    }
    if (state.destination == null) {
      _ctrl.setDestination(point);
      return;
    }
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.my_location),
            title: const Text('Définir comme départ'),
            onTap: () => Navigator.pop(context, 'departure'),
          ),
          ListTile(
            leading: const Icon(Icons.location_on, color: Colors.red),
            title: const Text('Définir comme arrivée'),
            onTap: () => Navigator.pop(context, 'destination'),
          ),
        ],
      ),
    );
    if (choice == 'departure') {
      _ctrl.setDeparture(point);
    } else if (choice == 'destination') {
      _ctrl.setDestination(point);
    }
  }

  void _onSuggestionPicked(GeocodeResult result, {required bool asDeparture}) {
    _ctrl.applySuggestion(result, asDeparture: asDeparture);
    (asDeparture ? _depCtrl : _destCtrl).text = result.label;
    _mapController.move(result.point, 12);
    FocusScope.of(context).unfocus();
  }

  Future<void> _calculate() async {
    setState(() => _showAllStops = false);
    await _ctrl.calculate();
    final poly = ref.read(tripPlannerControllerProvider).polyline;
    if (poly.isNotEmpty) {
      _mapController.fitCamera(
        CameraFit.bounds(
          bounds: LatLngBounds.fromPoints(poly),
          padding: const EdgeInsets.all(48),
        ),
      );
    }
  }

  Future<void> _navigateTo(TripStop stop) async {
    final s = stop.station;
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1'
      '&destination=${s.lat},${s.lon}&travelmode=driving',
    );
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir la navigation')),
        );
      }
    }
  }

  Future<void> _saveStop(TripStop stop, double legKm) async {
    await _ctrl.saveTripFromStop(stop, legKm: legKm);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Plein enregistré : ${stop.station.displayName}'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(tripPlannerControllerProvider);
    final best = state.bestStop;
    final selected = state.selectedStop;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Trip Planner'),
        actions: [
          IconButton(
            icon: const Icon(Icons.restart_alt),
            tooltip: 'Réinitialiser',
            onPressed: () {
              _depCtrl.clear();
              _destCtrl.clear();
              setState(() => _showAllStops = false);
              _ctrl.reset();
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: state.departure ?? const LatLng(46.5, 2.5),
              initialZoom: state.departure != null ? 12 : 5,
              onTap: _onMapTap,
              onPositionChanged: (camera, _) {
                if ((camera.zoom - _zoom).abs() > 0.5) {
                  setState(() => _zoom = camera.zoom);
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.pleingaz.app',
                tileProvider: CachedMapTileProvider(),
              ),
              if (state.polyline.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: state.polyline,
                      color: kBlue,
                      strokeWidth: 4,
                    ),
                  ],
                ),
              MarkerLayer(markers: _buildMarkers(state, best, selected)),
            ],
          ),
          Positioned(
            top: 8,
            left: 8,
            right: 8,
            child: _SearchBar(
              depCtrl: _depCtrl,
              destCtrl: _destCtrl,
              onPicked: _onSuggestionPicked,
            ),
          ),
          DraggableScrollableSheet(
            initialChildSize: 0.40,
            minChildSize: 0.12,
            maxChildSize: 0.85,
            snap: true,
            snapSizes: const [0.12, 0.40, 0.85],
            builder: (context, scrollController) => _Panel(
              state: state,
              scrollController: scrollController,
              showAllStops: _showAllStops,
              onToggleShowAll: () =>
                  setState(() => _showAllStops = !_showAllStops),
              onCalculate: _calculate,
              onTankChanged: _ctrl.setTankLiters,
              onSelectStop: _ctrl.selectStop,
              onNavigate: _navigateTo,
              onSave: _saveStop,
            ),
          ),
        ],
      ),
    );
  }

  List<Marker> _buildMarkers(
    TripPlanState state,
    TripStop? best,
    TripStop? selected,
  ) {
    final markers = <Marker>[
      if (state.departure != null)
        Marker(
          point: state.departure!,
          child: const Icon(Icons.my_location, color: Colors.blue, size: 32),
        ),
      if (state.destination != null)
        Marker(
          point: state.destination!,
          child: const Icon(Icons.location_on, color: Colors.red, size: 32),
        ),
    ];

    final refuelIds = state.refuelPlan.map((s) => s.station.id).toSet();
    // Best / selected / mandatory-refuel stops always render individually.
    final pinned = <TripStop>[];
    final clusterable = <TripStop>[];
    for (final stop in state.stops) {
      final id = stop.station.id;
      if (id == best?.station.id ||
          id == selected?.station.id ||
          refuelIds.contains(id)) {
        pinned.add(stop);
      } else {
        clusterable.add(stop);
      }
    }

    // Grid clustering: cell size shrinks with zoom so dense corridors collapse
    // into a counted badge at low zoom and expand to pins when zoomed in.
    final cellDeg = 60.0 / math.pow(2, _zoom);
    final cells = <String, List<TripStop>>{};
    for (final stop in clusterable) {
      final s = stop.station;
      final key = '${(s.lat / cellDeg).floor()}:${(s.lon / cellDeg).floor()}';
      (cells[key] ??= []).add(stop);
    }

    for (final group in cells.values) {
      if (group.length == 1) {
        markers.add(_stopMarker(group.first, best, selected, refuelIds));
      } else {
        final lat =
            group.map((s) => s.station.lat).reduce((a, b) => a + b) /
            group.length;
        final lon =
            group.map((s) => s.station.lon).reduce((a, b) => a + b) /
            group.length;
        markers.add(_clusterMarker(LatLng(lat, lon), group.length));
      }
    }

    for (final stop in pinned) {
      markers.add(_stopMarker(stop, best, selected, refuelIds));
    }
    return markers;
  }

  Marker _clusterMarker(LatLng center, int count) {
    return Marker(
      point: center,
      width: 36,
      height: 36,
      child: GestureDetector(
        onTap: () => _mapController.move(center, _zoom + 2),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: kBlue.withValues(alpha: 0.85),
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ),
      ),
    );
  }

  Marker _stopMarker(
    TripStop stop,
    TripStop? best,
    TripStop? selected,
    Set<String> refuelIds,
  ) {
    final s = stop.station;
    final isBest = s.id == best?.station.id;
    final isSelected = s.id == selected?.station.id;
    final isRefuel = refuelIds.contains(s.id);
    final size = isBest ? 40.0 : (isSelected ? 32.0 : 26.0);
    return Marker(
      point: LatLng(s.lat, s.lon),
      width: size,
      height: size,
      child: GestureDetector(
        onTap: () => _ctrl.selectStop(s.id),
        child: Icon(
          isBest ? Icons.star_rounded : Icons.local_gas_station,
          color: isBest
              ? kGreen
              : (isSelected
                    ? kAmber
                    : (isRefuel ? kBlue : Colors.green.shade700)),
          size: size,
        ),
      ),
    );
  }
}

// ── Search bar with autocomplete ────────────────────────────────────────────

class _SearchBar extends ConsumerStatefulWidget {
  final TextEditingController depCtrl;
  final TextEditingController destCtrl;
  final void Function(GeocodeResult, {required bool asDeparture}) onPicked;

  const _SearchBar({
    required this.depCtrl,
    required this.destCtrl,
    required this.onPicked,
  });

  @override
  ConsumerState<_SearchBar> createState() => _SearchBarState();
}

class _SearchBarState extends ConsumerState<_SearchBar> {
  Timer? _debounce;
  List<GeocodeResult> _suggestions = const [];
  bool? _activeIsDeparture; // which field drives the suggestions list

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onChanged(String value, {required bool asDeparture}) {
    _debounce?.cancel();
    // Nominatim allows ~1 req/s — debounce 700 ms.
    _debounce = Timer(const Duration(milliseconds: 700), () async {
      final results = await ref
          .read(tripPlannerControllerProvider.notifier)
          .suggest(value);
      if (!mounted) return;
      setState(() {
        _suggestions = results;
        _activeIsDeparture = asDeparture;
      });
    });
  }

  void _pick(GeocodeResult r) {
    widget.onPicked(r, asDeparture: _activeIsDeparture ?? true);
    setState(() {
      _suggestions = const [];
      _activeIsDeparture = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _field(
              ctrl: widget.depCtrl,
              hint: 'Départ (adresse)',
              icon: Icons.my_location,
              color: Colors.blue,
              asDeparture: true,
            ),
            const Divider(height: 1),
            _field(
              ctrl: widget.destCtrl,
              hint: 'Arrivée (adresse)',
              icon: Icons.location_on,
              color: Colors.red,
              asDeparture: false,
            ),
            if (_suggestions.isNotEmpty)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: _suggestions.length,
                  itemBuilder: (_, i) {
                    final r = _suggestions[i];
                    return ListTile(
                      dense: true,
                      leading: const Icon(Icons.place_outlined, size: 18),
                      title: Text(
                        r.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                      onTap: () => _pick(r),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController ctrl,
    required String hint,
    required IconData icon,
    required Color color,
    required bool asDeparture,
  }) {
    return TextField(
      controller: ctrl,
      textInputAction: TextInputAction.search,
      onChanged: (v) => _onChanged(v, asDeparture: asDeparture),
      decoration: InputDecoration(
        isDense: true,
        border: InputBorder.none,
        hintText: hint,
        prefixIcon: Icon(icon, color: color, size: 20),
      ),
    );
  }
}

// ── Bottom panel ──────────────────────────────────────────────────────────

class _Panel extends ConsumerWidget {
  final TripPlanState state;
  final ScrollController scrollController;
  final bool showAllStops;
  final VoidCallback onToggleShowAll;
  final Future<void> Function() onCalculate;
  final void Function(double) onTankChanged;
  final void Function(String?) onSelectStop;
  final Future<void> Function(TripStop) onNavigate;
  final Future<void> Function(TripStop, double) onSave;

  const _Panel({
    required this.state,
    required this.scrollController,
    required this.showAllStops,
    required this.onToggleShowAll,
    required this.onCalculate,
    required this.onTankChanged,
    required this.onSelectStop,
    required this.onNavigate,
    required this.onSave,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final conso = ref.watch(userProfileProvider).value?.conso ?? 6.5;
    final distance = state.distanceKm;
    final best = state.bestStop;
    final selected = state.selectedStop;

    final rangeKm = state.rangeKm(conso);
    final needsRefuel = state.needsRefuel(conso);
    final tripCost = (distance != null && best != null)
        ? (distance / 100) * conso * best.pricePerL
        : null;
    final savingsCtPerL = (best != null && state.avgPriceCorridor != null)
        ? (state.avgPriceCorridor! - best.pricePerL) * 100
        : null;

    final visibleStops = showAllStops
        ? state.stops
        : state.stops.take(3).toList();

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
        boxShadow: [
          BoxShadow(blurRadius: 8, color: Colors.black.withValues(alpha: 0.1)),
        ],
      ),
      child: SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Poignée de glisse — descends la feuille pour dégager la carte.
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: context.txtDim.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            _PointRow(
              icon: Icons.my_location,
              color: Colors.blue,
              label:
                  state.departureLabel ??
                  _coords(state.departure) ??
                  'Tap carte ou recherche pour le départ',
            ),
            const SizedBox(height: 4),
            _PointRow(
              icon: Icons.location_on,
              color: Colors.red,
              label:
                  state.destinationLabel ??
                  _coords(state.destination) ??
                  'Tap carte ou recherche pour l\'arrivée',
            ),

            // Tank / autonomy
            const SizedBox(height: 8),
            Row(
              children: [
                const Icon(Icons.local_gas_station, size: 16),
                const SizedBox(width: 8),
                Text('Réservoir', style: Theme.of(context).textTheme.bodySmall),
                const Spacer(),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.remove_circle_outline, size: 20),
                  onPressed: () => onTankChanged(state.tankLiters - 5),
                ),
                Text('${state.tankLiters.toStringAsFixed(0)} L'),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.add_circle_outline, size: 20),
                  onPressed: () => onTankChanged(state.tankLiters + 5),
                ),
                Text(
                  '· ~${rangeKm.toStringAsFixed(0)} km',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),

            if (state.error != null) ...[
              const SizedBox(height: 8),
              Text(
                state.error!,
                style: const TextStyle(color: Colors.red, fontSize: 12),
              ),
            ],

            if (distance != null) ...[
              const SizedBox(height: 8),
              Text(
                '${distance.toStringAsFixed(0)} km'
                '${tripCost != null ? ' — ${tripCost.toStringAsFixed(2)} € (au meilleur prix)' : ''}',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              Row(
                children: [
                  Text(
                    '${state.stops.length} stations sur le trajet',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (savingsCtPerL != null && savingsCtPerL > 0.1) ...[
                    const SizedBox(width: 6),
                    Text(
                      '· -${savingsCtPerL.toStringAsFixed(1)} ct/L vs moyenne',
                      style: TextStyle(fontSize: 12, color: kGreen),
                    ),
                  ],
                ],
              ),
            ],

            // Mandatory refuel plan
            if (state.refuelPlan.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.route, size: 16, color: kBlue),
                  const SizedBox(width: 6),
                  Text(
                    'Plan de pleins (${state.refuelPlan.length})',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              ...state.refuelPlan.asMap().entries.map(
                (e) => _RefuelTile(
                  index: e.key + 1,
                  stop: e.value,
                  onTap: () => onSelectStop(e.value.station.id),
                ),
              ),
            ] else if (needsRefuel) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(Icons.warning_amber_rounded, size: 16, color: kAmber),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Trajet > autonomie, mais aucune station connue ne couvre '
                      'le besoin. Prévois un plein.',
                      style: TextStyle(fontSize: 12, color: kAmber),
                    ),
                  ),
                ],
              ),
            ],

            // Cheapest stations list
            if (state.stops.isNotEmpty) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  const Text(
                    'Stations les moins chères',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  if (state.stops.length > 3)
                    TextButton(
                      onPressed: onToggleShowAll,
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                      child: Text(
                        showAllStops
                            ? 'Réduire'
                            : 'Voir les ${state.stops.length}',
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              ...visibleStops.map((stop) {
                final isSel =
                    stop.station.id ==
                    (selected?.station.id ?? best?.station.id);
                return _StopTile(
                  stop: stop,
                  isBest: stop.station.id == best?.station.id,
                  isSelected: isSel,
                  onTap: () => onSelectStop(stop.station.id),
                );
              }),
              const SizedBox(height: 8),
              if (selected != null)
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => onNavigate(selected),
                        icon: const Icon(Icons.navigation, size: 18),
                        label: const Text('Naviguer'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => onSave(selected, distance ?? 0),
                        icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                        label: const Text('Enregistrer'),
                      ),
                    ),
                  ],
                ),
            ],

            const SizedBox(height: 12),
            state.loading
                ? Center(
                    child: Column(
                      children: [
                        const CircularProgressIndicator(),
                        const SizedBox(height: 8),
                        Text(
                          _phaseLabel(state.phase),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  )
                : SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: state.canCalculate ? onCalculate : null,
                      icon: const Icon(Icons.route),
                      label: const Text('Calculer itinéraire'),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  static String _phaseLabel(TripPhase phase) {
    switch (phase) {
      case TripPhase.geocoding:
        return 'Recherche de l\'adresse…';
      case TripPhase.routing:
        return 'Calcul de l\'itinéraire…';
      case TripPhase.stations:
        return 'Recherche des stations…';
      case TripPhase.planning:
        return 'Optimisation des pleins…';
      case TripPhase.idle:
        return 'Chargement…';
    }
  }

  String? _coords(LatLng? p) => p == null
      ? null
      : '${p.latitude.toStringAsFixed(4)}, ${p.longitude.toStringAsFixed(4)}';
}

class _RefuelTile extends StatelessWidget {
  final int index;
  final TripStop stop;
  final VoidCallback onTap;

  const _RefuelTile({
    required this.index,
    required this.stop,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = stop.station;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            CircleAvatar(
              radius: 11,
              backgroundColor: kBlue,
              child: Text(
                '$index',
                style: const TextStyle(color: Colors.white, fontSize: 12),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'km ${stop.routeKm.toStringAsFixed(0)}'
                    '${stop.litersToFill != null ? ' · ~${stop.litersToFill!.toStringAsFixed(0)} L' : ''}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Text(
              '${stop.pricePerL.toStringAsFixed(3)} €',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}

class _StopTile extends StatelessWidget {
  final TripStop stop;
  final bool isBest;
  final bool isSelected;
  final VoidCallback onTap;

  const _StopTile({
    required this.stop,
    required this.isBest,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = stop.station;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? kBlue : Colors.transparent),
        ),
        child: Row(
          children: [
            Icon(
              isBest ? Icons.star_rounded : Icons.local_gas_station,
              size: 18,
              color: isBest ? kGreen : context.txtDim,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    s.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    'Détour ${stop.detourKm.toStringAsFixed(1)} km'
                    '${stop.detourCostEur > 0 ? ' (+${stop.detourCostEur.toStringAsFixed(2)} €)' : ''}'
                    '${s.ville.isNotEmpty ? ' · ${s.ville}' : ''}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Text(
              '${stop.pricePerL.toStringAsFixed(3)} €',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: isBest ? kGreen : context.txt,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PointRow extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String label;

  const _PointRow({
    required this.icon,
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 16, color: color),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ),
    ],
  );
}
