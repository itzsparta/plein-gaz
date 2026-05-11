import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/trip.dart';

class TripsSummaryCard extends StatelessWidget {
  final List<Trip> trips;
  const TripsSummaryCard({super.key, required this.trips});

  @override
  Widget build(BuildContext context) {
    final totalCost =
        trips.fold<double>(0, (s, t) => s + t.cost);
    final totalKm =
        trips.fold<double>(0, (s, t) => s + t.km);
    final totalLitres =
        trips.fold<double>(0, (s, t) => s + t.litres);
    final avgConso =
        totalKm > 0 ? (totalLitres / totalKm * 100) : 0.0;
    final avgPrice =
        totalLitres > 0 ? (totalCost / totalLitres) : 0.0;
    final costPer100km =
        totalKm > 0 ? (totalCost / totalKm * 100) : 0.0;
    final count = trips.length;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.border),
      ),
      child: Column(
        children: [
          // ── Row 1 : Total · Distance · Pleins ────────────────────────
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                    child: _stat(context, 'Total',
                        '${totalCost.toStringAsFixed(2)} €', kBlue)),
                _vdivider(context),
                Expanded(
                    child: _stat(context, 'Distance',
                        '${totalKm.toStringAsFixed(0)} km', kGreen)),
                _vdivider(context),
                Expanded(
                    child: _stat(
                        context, 'Pleins', '$count', kAmber)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: context.border),
          const SizedBox(height: 10),
          // ── Row 2 : Conso · €/100 km · Prix moy. ────────────────────
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                    child: _stat(context, 'Conso moy.',
                        '${avgConso.toStringAsFixed(1)} L/100',
                        kCyan)),
                _vdivider(context),
                Expanded(
                    child: _stat(context, '€/100 km',
                        '${costPer100km.toStringAsFixed(2)} €',
                        kPurple)),
                _vdivider(context),
                Expanded(
                    child: _stat(context, 'Prix moy.',
                        '${avgPrice.toStringAsFixed(3)} €/L',
                        kBlue)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _vdivider(BuildContext context) => Container(
        width: 1,
        color: context.border,
      );

  Widget _stat(
      BuildContext context, String label, String value, Color accent) {
    return Column(
      children: [
        Text(value,
            style: TextStyle(
                color: context.readableOn(accent, context.card),
                fontSize: 13,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 2),
        Text(label,
            style: TextStyle(color: context.txtDim, fontSize: 10)),
      ],
    );
  }
}
