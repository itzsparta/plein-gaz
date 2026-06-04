// lib/widgets/profile/fuel_card.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app_theme.dart';
import '../../constants.dart';
import 'section_card.dart';

class FuelCard extends StatelessWidget {
  const FuelCard({
    super.key,
    required this.selectedFuel,
    required this.consoCtrl,
    required this.kmCtrl,
    required this.onFuelChanged,
    required this.onConsoDecrement,
    required this.onConsoIncrement,
    required this.onKmDecrement,
    required this.onKmIncrement,
  });

  final String selectedFuel;
  final TextEditingController consoCtrl;
  final TextEditingController kmCtrl;
  final void Function(String) onFuelChanged;
  final VoidCallback onConsoDecrement;
  final VoidCallback onConsoIncrement;
  final VoidCallback onKmDecrement;
  final VoidCallback onKmIncrement;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      icon: Icons.local_gas_station_outlined,
      title: 'Carburant & consommation',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _fuelChips(context),
          const SizedBox(height: 12),
          _stepperRow(
            context,
            label: 'Consommation',
            controller: consoCtrl,
            unit: 'L/100',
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

  Widget _fuelChips(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: fuels.map((f) {
          final selected = selectedFuel == f;
          final color = Color(fuelColors[f]!);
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
                fontWeight:
                    selected ? FontWeight.w700 : FontWeight.normal,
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
        Text(
          label,
          style: TextStyle(fontSize: 12, color: context.txt),
        ),
        const Spacer(),
        _StepBtn(icon: Icons.remove, onPressed: onDecrement),
        const SizedBox(width: 4),
        SizedBox(
          width: 80,
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
            decoration: const InputDecoration(
              border: InputBorder.none,
              isDense: true,
              contentPadding: EdgeInsets.symmetric(vertical: 6),
            ),
          ),
        ),
        SizedBox(
          width: 44,
          child: Text(
            unit,
            style: TextStyle(fontSize: 12, color: context.txtDim),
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
