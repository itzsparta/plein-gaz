import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../models/trip.dart';
import '../../models/vehicles_store.dart';

class VehicleComparisonCard extends StatelessWidget {
  final List<Trip> trips;
  final List<Vehicle> vehicles;

  const VehicleComparisonCard({
    super.key,
    required this.trips,
    required this.vehicles,
  });

  @override
  Widget build(BuildContext context) {
    // Build per-vehicle stats
    final stats = <String, _VehicleStat>{};
    for (final t in trips) {
      if (t.vehicleId == null || !t.fullTank || t.km <= 0) continue;
      final s = stats.putIfAbsent(
          t.vehicleId!, () => _VehicleStat());
      s.totalKm += t.km;
      s.totalLitres += t.litres;
      s.totalCost += t.cost;
      s.count++;
    }

    if (stats.length < 2) return const SizedBox.shrink();

    final entries = stats.entries
        .where((e) => e.value.totalKm > 0)
        .toList()
      ..sort((a, b) => a.value.conso.compareTo(b.value.conso));

    if (entries.length < 2) return const SizedBox.shrink();

    final maxConso =
        entries.map((e) => e.value.conso).reduce(math.max);

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'COMPARAISON VÉHICULES',
            style: TextStyle(
              color: context.txtDim,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          for (final e in entries) ...[
            _vehicleRow(context, e.key, e.value, maxConso),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }

  Widget _vehicleRow(BuildContext context, String vehicleId,
      _VehicleStat stat, double maxConso) {
    final vehicle =
        vehicles.where((v) => v.id == vehicleId).firstOrNull;
    final name = vehicle?.name ?? vehicleId;
    final unit = vehicle?.fuel == 'Electricite' ? 'kWh/100' : 'L/100';
    final conso = stat.conso;
    final ratio = maxConso > 0 ? conso / maxConso : 0.0;

    return Row(
      children: [
        SizedBox(
          width: 90,
          child: Text(
            name,
            style: TextStyle(
                color: context.txt,
                fontSize: 11,
                fontWeight: FontWeight.w600),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: ratio,
              backgroundColor: context.field,
              color: _barColor(ratio),
              minHeight: 8,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          '${conso.toStringAsFixed(1)} $unit',
          style: TextStyle(
              color: context.txtMuted,
              fontSize: 11,
              fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Color _barColor(double ratio) {
    if (ratio < 0.6) return kGreen;
    if (ratio < 0.85) return kAmber;
    return kRed;
  }
}

class _VehicleStat {
  double totalKm = 0;
  double totalLitres = 0;
  double totalCost = 0;
  int count = 0;

  double get conso => totalKm > 0 ? totalLitres / totalKm * 100 : 0;
}
