import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/vehicles_store.dart';
import 'trip_period.dart';

/// Single horizontal scrollable bar combining period filter + vehicle filter.
/// Replaces the two stacked filter bars to save vertical space.
class CombinedFilterBar extends StatelessWidget {
  final TripPeriod selectedPeriod;
  final ValueChanged<TripPeriod> onPeriodChanged;
  final List<Vehicle> vehicles;
  final String? selectedVehicle;
  final ValueChanged<String?> onVehicleChanged;

  const CombinedFilterBar({
    super.key,
    required this.selectedPeriod,
    required this.onPeriodChanged,
    required this.onVehicleChanged,
    this.vehicles = const [],
    this.selectedVehicle,
  });

  Widget _chip({
    required BuildContext context,
    required bool selected,
    required String label,
    IconData? icon,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: selected ? Colors.white : context.txtMuted,
          ),
        ),
        avatar: icon != null
            ? Icon(
                icon,
                size: 14,
                color: selected ? Colors.white : context.txtMuted,
              )
            : null,
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: kBlue,
        backgroundColor: context.field,
        side: BorderSide(color: selected ? kBlue : context.border),
        visualDensity: VisualDensity.compact,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
        children: [
          // ── Period chips ────────────────────────────────────────────
          ...TripPeriod.values.map(
            (p) => _chip(
              context: context,
              selected: selectedPeriod == p,
              label: p.label,
              onTap: () => onPeriodChanged(p),
            ),
          ),

          // ── Separator + vehicle chips (only when vehicles exist) ────
          if (vehicles.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: VerticalDivider(
                width: 1,
                color: context.border,
                indent: 6,
                endIndent: 6,
              ),
            ),
            _chip(
              context: context,
              selected: selectedVehicle == null,
              label: 'Tous',
              icon: Icons.all_inclusive,
              onTap: () => onVehicleChanged(null),
            ),
            ...vehicles.map(
              (v) => _chip(
                context: context,
                selected: selectedVehicle == v.id,
                label: v.name,
                icon: Icons.directions_car,
                onTap: () => onVehicleChanged(v.id),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
