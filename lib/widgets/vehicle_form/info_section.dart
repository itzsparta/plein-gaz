import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/vehicles_store.dart';
import '../../services/stations_service.dart';
import 'vehicle_type_ui.dart';

class VehicleInfoSection extends StatelessWidget {
  final TextEditingController nameCtrl;
  final TextEditingController consoCtrl;
  final VehicleType vehicleType;
  final Color typeColor;
  final String fuel;
  final ValueChanged<String> onFuelChanged;

  /// Champs libres marque/modèle, affichés seulement pour une voiture.
  final TextEditingController? marqueCtrl;
  final TextEditingController? modeleCtrl;

  const VehicleInfoSection({
    super.key,
    required this.nameCtrl,
    required this.consoCtrl,
    required this.vehicleType,
    required this.typeColor,
    required this.fuel,
    required this.onFuelChanged,
    this.marqueCtrl,
    this.modeleCtrl,
  });

  InputDecoration _decoration(
    BuildContext context, {
    required String label,
    String? hint,
    Widget? prefixIcon,
    String? suffixText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixText: suffixText,
      prefixIcon: prefixIcon,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: context.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: typeColor, width: 2),
      ),
      isDense: true,
      contentPadding:
          const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showMarqueModele = marqueCtrl != null && modeleCtrl != null;
    final l10n = AppL10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showMarqueModele) ...[
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: marqueCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: _decoration(
                    context,
                    label: l10n.brand,
                    hint: 'Renault',
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: modeleCtrl,
                  textCapitalization: TextCapitalization.words,
                  decoration: _decoration(
                    context,
                    label: l10n.model,
                    hint: 'Clio',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
        TextField(
          controller: nameCtrl,
          autofocus: false,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
          decoration: InputDecoration(
            labelText: l10n.vehicleName,
            hintText: vehicleType.localizedNamePlaceholder(l10n),
            prefixIcon: Icon(vehicleType.icon, size: 20, color: typeColor),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: context.border),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: typeColor, width: 2),
            ),
            isDense: true,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: DropdownButtonFormField<String>(
                key: ValueKey(fuel),
                initialValue: stationFuelOrder.contains(fuel)
                    ? fuel
                    : stationFuelOrder.first,
                isDense: true,
                decoration: InputDecoration(
                  labelText: l10n.vehicleFuel,
                  prefixIcon: const Icon(
                    Icons.local_gas_station_outlined,
                    size: 18,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: context.border),
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                ),
                isExpanded: true,
                items: stationFuelOrder
                    .map(
                      (f) => DropdownMenuItem<String>(
                        value: f,
                        child: Text(
                          f,
                          style: const TextStyle(fontSize: 13),
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) onFuelChanged(v);
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: TextField(
                controller: consoCtrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: InputDecoration(
                  labelText: l10n.vehicleConsumption,
                  hintText: fuel == 'Electricite' ? 'kWh/100' : 'L/100',
                  suffixText: fuel == 'Electricite' ? 'kWh' : 'L',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: context.border),
                  ),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
