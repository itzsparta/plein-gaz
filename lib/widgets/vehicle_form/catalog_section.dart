import 'package:flutter/material.dart';

import '../../app_theme.dart';
import 'vehicle_type_ui.dart';

class VehicleCatalogSection extends StatelessWidget {
  final TextEditingController marqueCtrl;
  final TextEditingController modeleCtrl;
  final TextEditingController versionCtrl;
  final List<String> marques;
  final List<String> modeles;
  final List<String> versions;
  final String? selectedMarque;
  final String? selectedModele;
  final ValueChanged<String?> onMarqueSelected;
  final ValueChanged<String?> onModeleSelected;
  final ValueChanged<String?> onVersionSelected;

  const VehicleCatalogSection({
    super.key,
    required this.marqueCtrl,
    required this.modeleCtrl,
    required this.versionCtrl,
    required this.marques,
    required this.modeles,
    required this.versions,
    required this.selectedMarque,
    required this.selectedModele,
    required this.onMarqueSelected,
    required this.onModeleSelected,
    required this.onVersionSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: context.field,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(13)),
              border: Border(bottom: BorderSide(color: context.border)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.menu_book_outlined,
                  size: 15,
                  color: context.txtMuted,
                ),
                const SizedBox(width: 6),
                Text(
                  'CATALOGUE ADEME',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: context.txtMuted,
                    letterSpacing: 0.6,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _SearchableDropdown(
                  controller: marqueCtrl,
                  label: 'Marque',
                  enabled: true,
                  entries: marques,
                  onSelected: onMarqueSelected,
                ),
                const SizedBox(height: 10),
                _SearchableDropdown(
                  controller: modeleCtrl,
                  label: 'Modèle',
                  enabled: selectedMarque != null,
                  entries: modeles,
                  onSelected: onModeleSelected,
                ),
                const SizedBox(height: 10),
                _SearchableDropdown(
                  controller: versionCtrl,
                  label: 'Motorisation',
                  enabled: selectedModele != null,
                  entries: versions,
                  stripPrefix: selectedModele,
                  onSelected: onVersionSelected,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SearchableDropdown extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool enabled;
  final List<String> entries;
  final ValueChanged<String?> onSelected;
  final String? stripPrefix;

  const _SearchableDropdown({
    required this.controller,
    required this.label,
    required this.enabled,
    required this.entries,
    required this.onSelected,
    this.stripPrefix,
  });

  @override
  Widget build(BuildContext context) {
    return DropdownMenu<String>(
      expandedInsets: EdgeInsets.zero,
      controller: controller,
      enabled: enabled,
      enableFilter: true,
      enableSearch: true,
      label: Text(label, style: const TextStyle(fontSize: 13)),
      requestFocusOnTap: true,
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        isDense: true,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        filled: !enabled,
        fillColor: enabled ? null : context.field,
        labelStyle: TextStyle(
          color: enabled ? context.txtMuted : context.txtFaint,
        ),
      ),
      dropdownMenuEntries: entries
          .map(
            (e) => DropdownMenuEntry<String>(
              value: e,
              label: stripPrefix != null
                  ? stripModelPrefix(e, stripPrefix)
                  : e,
            ),
          )
          .toList(),
      onSelected: onSelected,
    );
  }
}
