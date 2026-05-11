import 'package:flutter/material.dart';

import '../../app_theme.dart';
import 'vehicle_type_ui.dart';

class VehiclePlaqueSection extends StatelessWidget {
  final TextEditingController controller;
  final bool isSearching;
  final VoidCallback onLookup;
  final String? selectedMarque;
  final String? selectedModele;
  final int? co2;
  final int? puissance;
  final String? vinBatch;

  const VehiclePlaqueSection({
    super.key,
    required this.controller,
    required this.isSearching,
    required this.onLookup,
    required this.selectedMarque,
    required this.selectedModele,
    required this.co2,
    required this.puissance,
    required this.vinBatch,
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
          _buildHeader(),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildInputRow(context),
                if (selectedMarque != null && selectedModele != null) ...[
                  const SizedBox(height: 10),
                  _buildChips(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: kBlue.withAlpha(15),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
        border: Border(bottom: BorderSide(color: kBlue.withAlpha(40))),
      ),
      child: Row(
        children: [
          const Icon(Icons.search, size: 15, color: kBlue),
          const SizedBox(width: 6),
          const Text(
            'RECHERCHE PAR PLAQUE',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: kBlue,
              letterSpacing: 0.6,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: kBlue,
              borderRadius: BorderRadius.circular(4),
            ),
            child: const Text(
              'BETA',
              style: TextStyle(
                fontSize: 9,
                color: Colors.white,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputRow(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
              fontSize: 15,
            ),
            decoration: InputDecoration(
              hintText: 'AB-123-CD',
              hintStyle: const TextStyle(
                letterSpacing: 1,
                fontWeight: FontWeight.normal,
              ),
              prefixIcon: const Icon(Icons.credit_card, size: 18),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              filled: true,
              fillColor: context.card,
            ),
            textCapitalization: TextCapitalization.characters,
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          height: 46,
          width: 46,
          child: Material(
            color: kBlue,
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: isSearching ? null : onLookup,
              child: Center(
                child: isSearching
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.search,
                        color: Colors.white,
                        size: 22,
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildChips() {
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        if (co2 != null)
          InfoChip(
            icon: Icons.eco_outlined,
            label: '$co2 g/km',
            color: co2! < 120
                ? Colors.green
                : (co2! > 180 ? Colors.red : Colors.orange),
          ),
        if (puissance != null)
          InfoChip(
            icon: Icons.bolt,
            label: '$puissance ch',
            color: kBlue,
          ),
        if (vinBatch != null)
          Tooltip(
            message: 'VIN identifié partiellement',
            child: InfoChip(
              icon: Icons.fingerprint,
              label: vinBatch!,
              color: Colors.grey,
            ),
          ),
      ],
    );
  }
}

class InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;

  const InfoChip({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withAlpha(76)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color.darken(0.15),
            ),
          ),
        ],
      ),
    );
  }
}
