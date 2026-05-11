import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/station.dart';
import '../../models/trip.dart';
import '../../models/vehicles_store.dart';

/// Returns a human-friendly relative date label.
String _relativeDate(DateTime d) {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dDay = DateTime(d.year, d.month, d.day);
  final diff = today.difference(dDay).inDays;
  const months = [
    'jan.', 'fév.', 'mar.', 'avr.', 'mai', 'juin',
    'juil.', 'août', 'sep.', 'oct.', 'nov.', 'déc.'
  ];
  if (diff == 0) return "Aujourd'hui";
  if (diff == 1) return 'Hier';
  if (diff < 7) return 'Il y a ${diff}j';
  if (d.year == now.year) return '${d.day} ${months[d.month - 1]}';
  return '${d.day} ${months[d.month - 1]} ${d.year}';
}

class TripTile extends StatelessWidget {
  final Trip trip;
  final List<Vehicle> vehicles;
  final ValueChanged<Trip> onEdit;
  final ValueChanged<Trip> onDelete;

  const TripTile({
    super.key,
    required this.trip,
    required this.vehicles,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final t = trip;
    final fuelColor = Color(stationFuelColors[t.fuel] ?? 0xFF3B82F6);
    final vehicle = t.vehicleId != null
        ? vehicles.where((v) => v.id == t.vehicleId).firstOrNull
        : null;

    final dateStr = _relativeDate(t.date.toLocal());

    return Dismissible(
      key: ValueKey(t.id),
      direction: DismissDirection.horizontal,
      background: Container(
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.only(left: 20),
        decoration: BoxDecoration(
          color: kBlue,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.edit_outlined,
            color: Colors.white, size: 22),
      ),
      secondaryBackground: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: kRed,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete_outline,
            color: Colors.white, size: 22),
      ),
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          onEdit(t);
        } else {
          onDelete(t);
        }
        return false;
      },
      child: GestureDetector(
        onTap: () => onEdit(t),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: context.card,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: context.border),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: fuelColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(Icons.local_gas_station,
                    size: 18,
                    color: context.readableOn(fuelColor, context.card)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          '${t.litres.toStringAsFixed(1)} L ${t.fuel}',
                          style: TextStyle(
                              color: context.txt,
                              fontSize: 13,
                              fontWeight: FontWeight.w700),
                        ),
                        if (t.stationName != null &&
                            t.stationName!.isNotEmpty) ...[
                          Text(' · ',
                              style: TextStyle(
                                  color: context.txtFaint,
                                  fontSize: 12)),
                          Expanded(
                            child: Text(
                              t.stationName!,
                              style: TextStyle(
                                  color: context.txtMuted,
                                  fontSize: 12),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ] else
                          const Spacer(),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      [
                        if (t.km > 0) '${t.km.toStringAsFixed(0)} km',
                        '${t.priceLitre.toStringAsFixed(3)} €/L',
                        dateStr,
                      ].join(' · '),
                      style: TextStyle(
                          color: context.txtDim, fontSize: 11),
                    ),
                    if (vehicle != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: kBlue.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.directions_car,
                                  size: 10, color: kBlue),
                              const SizedBox(width: 3),
                              Text(vehicle.name,
                                  style: const TextStyle(
                                      color: kBlue,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    if (t.note != null && t.note!.isNotEmpty)
                      Text(t.note!,
                          style: TextStyle(
                              color: context.txtFaint,
                              fontSize: 11,
                              fontStyle: FontStyle.italic)),
                    // ── Swipe hint ────────────────────────────────────
                    Padding(
                      padding: const EdgeInsets.only(top: 5),
                      child: Row(
                        children: [
                          Icon(Icons.arrow_forward_ios_rounded,
                              size: 8,
                              color: kBlue.withValues(alpha: 0.3)),
                          const SizedBox(width: 2),
                          Text('éditer',
                              style: TextStyle(
                                  fontSize: 8,
                                  color: context.txtFaint
                                      .withValues(alpha: 0.45))),
                          const Spacer(),
                          Text('suppr.',
                              style: TextStyle(
                                  fontSize: 8,
                                  color: context.txtFaint
                                      .withValues(alpha: 0.45))),
                          const SizedBox(width: 2),
                          Icon(Icons.arrow_back_ios_new_rounded,
                              size: 8,
                              color: kRed.withValues(alpha: 0.3)),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${t.cost.toStringAsFixed(2)} €',
                    style: TextStyle(
                        color: context.txt,
                        fontSize: 14,
                        fontWeight: FontWeight.w800),
                  ),
                  if (t.km > 0)
                    Text(
                      '${t.consoL100.toStringAsFixed(1)} L/100',
                      style: TextStyle(
                          color: context.txtDim, fontSize: 10),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
