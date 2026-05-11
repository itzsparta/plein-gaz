import 'package:flutter/material.dart';
import '../../app_theme.dart';
import 'section_card.dart';

/// Carte paramètres hors-ligne (rayon du cache stations).
class OfflineCard extends StatelessWidget {
  const OfflineCard({
    super.key,
    required this.cacheRadiusKm,
    required this.onChanged,
  });

  final double cacheRadiusKm;
  final void Function(double?) onChanged;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      icon: Icons.cloud_off_outlined,
      title: 'Hors-ligne',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<double>(
            initialValue: cacheRadiusKm,
            decoration: InputDecoration(
              labelText: 'Rayon du cache',
              prefixIcon: const Icon(Icons.radar, size: 20),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: context.border),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: context.border),
              ),
            ),
            isExpanded: true,
            items: const [5, 10, 15, 25, 50]
                .map((r) => DropdownMenuItem<double>(
                      value: r.toDouble(),
                      child: Text('$r km'),
                    ))
                .toList(),
            onChanged: onChanged,
          ),
          const SizedBox(height: 6),
          Text(
            'Un rayon plus petit accélère le chargement initial.',
            style: TextStyle(color: context.txtDim, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
