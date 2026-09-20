// lib/pages/trips_page.dart
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_theme.dart';
import '../constants.dart';
import '../models/trip.dart';
import '../models/vehicles_store.dart';
import '../providers/user_profile_provider.dart';
import '../providers/vehicles_provider.dart';
import '../widgets/add_trip_sheet.dart';
import '../widgets/trips/combined_filter_bar.dart';
import '../widgets/trips/month_header.dart';
import '../widgets/trips/sparkline_card.dart';
import '../widgets/trips/vehicle_comparison_card.dart';
import '../widgets/trips/trip_period.dart';
import '../widgets/trips/trip_tile.dart';
import '../widgets/trips/trips_summary_carousel.dart';
import '../widgets/paywall_sheet.dart';
import '../widgets/vehicles_manager_sheet.dart';
import '../providers/pro_status_provider.dart';
import '../services/export_service.dart';

class TripsPage extends ConsumerStatefulWidget {
  const TripsPage({super.key});

  @override
  ConsumerState<TripsPage> createState() => _TripsPageState();
}

class _TripsPageState extends ConsumerState<TripsPage> {
  List<Trip>? _trips;
  String? _vehicleFilter;
  TripPeriod _period = TripPeriod.all;
  String? _lastAddedId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final trips = await TripStore.loadAll();
    if (mounted) setState(() => _trips = trips);
  }

  // ── Derived data ─────────────────────────────────────────────────────────

  List<Trip> _filtered(List<Vehicle> vehicles) {
    final all = _trips ?? [];
    final now = DateTime.now();
    DateTime? cutoff;
    switch (_period) {
      case TripPeriod.month30:
        cutoff = now.subtract(const Duration(days: 30));
        break;
      case TripPeriod.month3:
        cutoff = DateTime(now.year, now.month - 3, now.day);
        break;
      case TripPeriod.year1:
        cutoff = DateTime(now.year - 1, now.month, now.day);
        break;
      case TripPeriod.all:
        break;
    }

    // Clear vehicle filter if the vehicle was removed
    if (_vehicleFilter != null &&
        !vehicles.any((v) => v.id == _vehicleFilter)) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => setState(() => _vehicleFilter = null),
      );
    }

    return all.where((t) {
      if (_vehicleFilter != null && t.vehicleId != _vehicleFilter) {
        return false;
      }
      if (cutoff != null && t.date.isBefore(cutoff)) return false;
      return true;
    }).toList();
  }

  List<TripMonthGroup> _buildGroups(List<Trip> trips) {
    final map = <String, List<Trip>>{};
    for (final t in trips) {
      final key = '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}';
      (map[key] ??= []).add(t);
    }
    final keys = map.keys.toList()..sort((a, b) => b.compareTo(a));
    return keys.map((k) {
      final parts = k.split('-');
      return TripMonthGroup(
        year: int.parse(parts[0]),
        month: int.parse(parts[1]),
        trips: map[k]!,
      );
    }).toList();
  }

  // ── Actions ──────────────────────────────────────────────────────────────

  Future<void> _addTrip(List<Vehicle> vehicles) async {
    final result = await showModalBottomSheet<Trip>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => AddTripSheet(
        vehicles: vehicles,
        defaultVehicleId: ref.read(userProfileProvider).value?.activeVehicleId,
        defaultFuel: ref.read(userProfileProvider).value?.fuel ?? Fuels.gazole,
      ),
    );
    if (result != null) {
      await TripStore.add(result);
      setState(() => _lastAddedId = result.id);
      await _load();
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _lastAddedId = null);
      });
    }
  }

  Future<void> _editTrip(Trip t, List<Vehicle> vehicles) async {
    final result = await showModalBottomSheet<Trip>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => AddTripSheet(
        initialTrip: t,
        vehicles: vehicles,
        defaultFuel: ref.read(userProfileProvider).value?.fuel ?? Fuels.gazole,
        onDelete: () async {
          await TripStore.remove(t.id);
          unawaited(_load());
        },
      ),
    );
    if (result != null) {
      await TripStore.update(result);
      unawaited(_load());
    }
  }

  Future<void> _deleteTrip(Trip t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer ce trajet ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Supprimer',
              style: TextStyle(color: Color(0xFFEF4444)),
            ),
          ),
        ],
      ),
    );
    if (ok == true) {
      await TripStore.remove(t.id);
      unawaited(_load());
    }
  }

  Future<void> _manageVehicles() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => const VehiclesManagerSheet(),
    );
  }

  Future<void> _exportMonth(BuildContext ctx, List<Trip> trips) async {
    final isPro = ref.read(proStatusProvider).value ?? false;
    if (!isPro) {
      if (!ctx.mounted) return;
      await PaywallSheet.show(ctx);
      return;
    }
    if (!ctx.mounted) return;
    await showModalBottomSheet(
      context: ctx,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.table_chart),
            title: const Text('Export CSV'),
            onTap: () async {
              Navigator.pop(ctx);
              await ExportService().exportCsv(trips);
            },
          ),
          ListTile(
            leading: const Icon(Icons.picture_as_pdf),
            title: const Text('Export PDF'),
            onTap: () async {
              Navigator.pop(ctx);
              await ExportService().exportPdf(trips);
            },
          ),
        ],
      ),
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final vehicles = ref.watch(vehiclesProvider).value ?? [];
    final trips = _trips;
    final filtered = _filtered(vehicles);

    return Scaffold(
      bottomNavigationBar: SizedBox(
        height: MediaQuery.of(context).viewPadding.bottom + 74,
      ),
      appBar: AppBar(
        title: const Text('Mes trajets'),
        backgroundColor: context.bg,
        actions: [
          Consumer(
            builder: (context, ref, _) {
              return IconButton(
                icon: const Icon(Icons.file_download_outlined),
                tooltip: 'Exporter',
                onPressed: () async {
                  final ctx = context;
                  final isPro = ref.read(proStatusProvider).value ?? false;
                  if (!isPro) {
                    if (!ctx.mounted) return;
                    // ignore: use_build_context_synchronously
                    await PaywallSheet.show(ctx);
                    return;
                  }
                  if (filtered.isEmpty) {
                    if (!ctx.mounted) return;
                    // ignore: use_build_context_synchronously
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(content: Text('Aucun trajet à exporter')),
                    );
                    return;
                  }
                  if (!ctx.mounted) return;
                  // ignore: use_build_context_synchronously
                  await showModalBottomSheet(
                    context: ctx,
                    builder: (_) => Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          leading: const Icon(Icons.table_chart),
                          title: const Text('Export CSV'),
                          onTap: () async {
                            Navigator.pop(ctx);
                            await ExportService().exportCsv(filtered);
                          },
                        ),
                        ListTile(
                          leading: const Icon(Icons.picture_as_pdf),
                          title: const Text('Export PDF'),
                          onTap: () async {
                            Navigator.pop(ctx);
                            await ExportService().exportPdf(filtered);
                          },
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.directions_car_outlined),
            tooltip: 'Gérer les véhicules',
            onPressed: _manageVehicles,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _addTrip(vehicles),
        backgroundColor: const Color(0xFF3B82F6),
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 350),
        transitionBuilder: (child, animation) =>
            FadeTransition(opacity: animation, child: child),
        child: trips == null
            ? Column(
                key: const ValueKey('loading'),
                children: [
                  LinearProgressIndicator(
                    color: const Color(0xFF3B82F6),
                    backgroundColor: context.field,
                  ),
                  const Spacer(),
                ],
              )
            : Column(
                key: const ValueKey('loaded'),
                children: [
                  CombinedFilterBar(
                    selectedPeriod: _period,
                    onPeriodChanged: (p) => setState(() => _period = p),
                    vehicles: vehicles,
                    selectedVehicle: _vehicleFilter,
                    onVehicleChanged: (id) =>
                        setState(() => _vehicleFilter = id),
                  ),
                  Expanded(child: _body(trips, filtered, vehicles)),
                ],
              ),
      ),
    );
  }

  Widget _body(
    List<Trip> allTrips,
    List<Trip> filtered,
    List<Vehicle> vehicles,
  ) {
    if (filtered.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.route, size: 48, color: context.txtFaint),
              const SizedBox(height: 12),
              Text(
                allTrips.isEmpty
                    ? 'Aucun trajet enregistré'
                    : 'Aucun trajet sur cette période',
                style: TextStyle(color: context.txtMuted, fontSize: 15),
              ),
              const SizedBox(height: 6),
              if (allTrips.isEmpty) ...[
                Text(
                  'Ajoute tes pleins et déplacements\npour suivre tes dépenses carburant.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.txtDim, fontSize: 12),
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => _addTrip(vehicles),
                  icon: const Icon(Icons.add),
                  label: const Text('Ajouter mon premier plein'),
                  style: FilledButton.styleFrom(
                    backgroundColor: kBlue,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    final groups = _buildGroups(filtered);

    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(child: TripsSummaryCarousel(trips: filtered)),
        if (filtered.length >= 3)
          SliverToBoxAdapter(child: SparklineCard(trips: filtered)),
        if (vehicles.length >= 2)
          SliverToBoxAdapter(
            child: VehicleComparisonCard(trips: filtered, vehicles: vehicles),
          ),
        for (int gi = 0; gi < groups.length; gi++) ...[
          SliverToBoxAdapter(
            child: TripMonthHeader(
              group: groups[gi],
              prevCost: gi + 1 < groups.length
                  ? groups[gi + 1].totalCost
                  : null,
              onExport: () => _exportMonth(context, groups[gi].trips),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (_, i) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: TripTile(
                    trip: groups[gi].trips[i],
                    vehicles: vehicles,
                    isNew: groups[gi].trips[i].id == _lastAddedId,
                    onEdit: (t) => _editTrip(t, vehicles),
                    onDelete: _deleteTrip,
                  ),
                ),
                childCount: groups[gi].trips.length,
              ),
            ),
          ),
        ],
        const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
      ],
    );
  }
}
