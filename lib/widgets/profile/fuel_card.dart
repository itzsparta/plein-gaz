import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app_theme.dart';
import '../../constants.dart';
import 'section_card.dart';

/// Carte carburant : ChoiceChips + champs consommation et kilométrage avec ±.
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
          Text(
            'Carburant habituel',
            style: TextStyle(fontSize: 12, color: context.txtDim),
          ),
          const SizedBox(height: 8),
          _fuelChips(context),
          const SizedBox(height: 16),
          _numericField(
            context,
            controller: consoCtrl,
            label: 'Consommation',
            unit: 'L/100',
            icon: Icons.opacity,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            onDecrement: onConsoDecrement,
            onIncrement: onConsoIncrement,
          ),
          const SizedBox(height: 12),
          _numericField(
            context,
            controller: kmCtrl,
            label: 'Kilométrage annuel',
            unit: 'km',
            icon: Icons.speed,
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

  Widget _numericField(
    BuildContext context, {
    required TextEditingController controller,
    required String label,
    required String unit,
    required IconData icon,
    required TextInputType keyboardType,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
  }) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              labelText: '$label ($unit)',
              prefixIcon: Icon(icon, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: context.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: context.border),
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        _adjustButton(context, icon: Icons.remove, onPressed: onDecrement),
        const SizedBox(width: 6),
        _adjustButton(context, icon: Icons.add, onPressed: onIncrement),
      ],
    );
  }

  Widget _adjustButton(
    BuildContext context, {
    required IconData icon,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 40,
      height: 40,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          padding: EdgeInsets.zero,
          side: BorderSide(color: context.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        child: Icon(icon, size: 18),
      ),
    );
  }
}
