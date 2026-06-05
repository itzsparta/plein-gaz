// lib/widgets/profile/vehicle_fuel_card.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app_theme.dart';
import '../../constants.dart';
import '../../models/vehicles_store.dart';
import 'section_card.dart';

/// Carte unique véhicule + carburant + consommation.
/// Fusionne l'ancienne paire VehicleCard / FuelCard (carburant dupliqué).
class VehicleFuelCard extends StatelessWidget {
  const VehicleFuelCard({
    super.key,
    required this.vehicles,
    required this.activeVehicleId,
    required this.selectedFuel,
    required this.consoCtrl,
    required this.kmCtrl,
    required this.onSelectVehicle,
    required this.onAddVehicle,
    required this.onFuelChanged,
    required this.onConsoDecrement,
    required this.onConsoIncrement,
    required this.onKmDecrement,
    required this.onKmIncrement,
  });

  final List<Vehicle> vehicles;
  final String? activeVehicleId;
  final String selectedFuel;
  final TextEditingController consoCtrl;
  final TextEditingController kmCtrl;
  final void Function(Vehicle) onSelectVehicle;
  final VoidCallback onAddVehicle;
  final void Function(String) onFuelChanged;
  final VoidCallback onConsoDecrement;
  final VoidCallback onConsoIncrement;
  final VoidCallback onKmDecrement;
  final VoidCallback onKmIncrement;

  bool get _isElectric => selectedFuel == 'Electricite';

  @override
  Widget build(BuildContext context) {
    final hasVehicles = vehicles.isNotEmpty;
    return SectionCard(
      icon: Icons.directions_car_outlined,
      title: 'Mon véhicule',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _vehicleChips(context),
          // Carburant : chips visibles uniquement sans véhicule (saisie
          // manuelle). Avec un véhicule, le carburant est déduit du choix.
          if (!hasVehicles) ...[
            const SizedBox(height: 12),
            _fuelChips(context),
          ],
          const SizedBox(height: 14),
          _stepperRow(
            context,
            label: 'Consommation',
            controller: consoCtrl,
            unit: _isElectric ? 'kWh/100' : 'L/100',
            keyboardType:
                const TextInputType.numberWithOptions(decimal: true),
            onDecrement: onConsoDecrement,
            onIncrement: onConsoIncrement,
          ),
          const SizedBox(height: 8),
          _stepperRow(
            context,
            label: 'Kilométrage annuel',
            controller: kmCtrl,
            unit: 'km',
            keyboardType: TextInputType.number,
            onDecrement: onKmDecrement,
            onIncrement: onKmIncrement,
          ),
        ],
      ),
    );
  }

  Widget _vehicleChips(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      children: [
        ...vehicles.map((v) {
          final active = v.id == activeVehicleId;
          return ChoiceChip(
            label: Text(
              v.modele ?? v.name,
              style: TextStyle(
                fontSize: 12,
                color: active ? kBlue : context.txt,
                fontWeight: active ? FontWeight.w700 : FontWeight.normal,
              ),
            ),
            selected: active,
            selectedColor: kBlue.withValues(alpha: 0.12),
            side: BorderSide(
              color: active ? kBlue : context.border,
              width: active ? 1.5 : 1,
            ),
            onSelected: (_) => onSelectVehicle(v),
          );
        }),
        ActionChip(
          avatar: Icon(Icons.add, size: 14, color: context.txtDim),
          label: Text(
            'Ajouter',
            style: TextStyle(fontSize: 12, color: context.txtDim),
          ),
          onPressed: onAddVehicle,
          backgroundColor: Colors.transparent,
          side: BorderSide(color: context.border),
        ),
      ],
    );
  }

  Widget _fuelChips(BuildContext context) {
    const options = [...fuels, Fuels.electricite];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: options.map((f) {
          final selected = selectedFuel == f;
          final color = Color(fuelColors[f] ?? 0xFF22C55E);
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(f),
              selected: selected,
              avatar: CircleAvatar(backgroundColor: color, radius: 7),
              selectedColor: color.withAlpha(40),
              side: BorderSide(
                color: selected ? color : context.border,
                width: selected ? 2 : 1,
              ),
              labelStyle: TextStyle(
                color: selected ? color : context.txtMuted,
                fontWeight: selected ? FontWeight.w700 : FontWeight.normal,
                fontSize: 13,
              ),
              onSelected: (_) {
                HapticFeedback.selectionClick();
                onFuelChanged(f);
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _stepperRow(
    BuildContext context, {
    required String label,
    required TextEditingController controller,
    required String unit,
    required TextInputType keyboardType,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(fontSize: 12, color: context.txt),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 4),
        _StepBtn(icon: Icons.remove, onPressed: onDecrement),
        const SizedBox(width: 4),
        SizedBox(
          width: 64,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 6),
            ),
          ),
        ),
        SizedBox(
          width: 50,
          child: Text(
            unit,
            style: TextStyle(fontSize: 11, color: context.txtDim),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        _StepBtn(icon: Icons.add, onPressed: onIncrement),
      ],
    );
  }
}

class _StepBtn extends StatelessWidget {
  const _StepBtn({required this.icon, required this.onPressed});
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: OutlinedButton(
        onPressed: () {
          HapticFeedback.lightImpact();
          onPressed();
        },
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: BorderSide(color: context.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Icon(icon, size: 15),
      ),
    );
  }
}
