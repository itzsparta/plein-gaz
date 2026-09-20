import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/vehicles_store.dart';

class VehicleFilterBar extends StatelessWidget {
  final List<Vehicle> vehicles;
  final String? selected;
  final ValueChanged<String?> onChanged;

  const VehicleFilterBar({
    super.key,
    required this.vehicles,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 4, 8, 4),
        children: [
          _chip(context, null, 'Tous', Icons.all_inclusive),
          ...vehicles.map(
            (v) => _chip(context, v.id, v.name, Icons.directions_car),
          ),
        ],
      ),
    );
  }

  Widget _chip(BuildContext context, String? id, String label, IconData icon) {
    final sel = selected == id;
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ChoiceChip(
        label: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: sel ? Colors.white : context.txtMuted,
          ),
        ),
        avatar: Icon(
          icon,
          size: 14,
          color: sel ? Colors.white : context.txtMuted,
        ),
        selected: sel,
        onSelected: (_) => onChanged(id),
        selectedColor: kBlue,
        backgroundColor: context.field,
        side: BorderSide(color: sel ? kBlue : context.border),
        visualDensity: VisualDensity.compact,
        showCheckmark: false,
        padding: const EdgeInsets.symmetric(horizontal: 2),
      ),
    );
  }
}
