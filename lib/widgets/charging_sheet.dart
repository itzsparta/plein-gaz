// lib/widgets/charging_sheet.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_theme.dart';
import '../models/charging_station.dart';

class ChargingSheet extends StatelessWidget {
  const ChargingSheet({super.key, required this.station});

  final ChargingStation station;

  @override
  Widget build(BuildContext context) {
    final s = station;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.45,
      minChildSize: 0.3,
      maxChildSize: 0.85,
      builder: (_, ctrl) => SingleChildScrollView(
        controller: ctrl,
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.electric_bolt,
                  size: 18,
                  color: Color(0xFF22C55E),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    s.displayName,
                    style: TextStyle(
                      color: context.txt,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              s.adresse.isEmpty ? s.ville : s.adresse,
              style: TextStyle(color: context.txtMuted, fontSize: 13),
            ),
            Text(
              '${s.ville} · ${s.distanceKm.toStringAsFixed(1)} km',
              style: TextStyle(color: context.txtDim, fontSize: 12),
            ),
            const SizedBox(height: 14),
            _infoRow(
              context,
              Icons.bolt,
              'Puissance max',
              '${s.puissanceMax.toStringAsFixed(0)} kW',
            ),
            _infoRow(
              context,
              Icons.electrical_services,
              'Points de charge',
              '${s.nbPrises}',
            ),
            if (s.priseTypes.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Icon(Icons.cable, size: 16, color: context.txtDim),
                    const SizedBox(width: 8),
                    Text(
                      'Prises : ',
                      style: TextStyle(fontSize: 13, color: context.txtDim),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        children: s.priseTypes
                            .map((t) => _priseChip(context, t))
                            .toList(),
                      ),
                    ),
                  ],
                ),
              ),
            _infoRow(
              context,
              s.accesFee ? Icons.euro : Icons.lock_open,
              'Tarification',
              s.tarification.isNotEmpty
                  ? s.tarification
                  : (s.accesFee ? 'Payant' : 'Gratuit'),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () async {
                    final uri = Uri.parse(
                      'https://www.google.com/maps/dir/?api=1&destination=${s.lat},${s.lon}',
                    );
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(
                        uri,
                        mode: LaunchMode.externalApplication,
                      );
                    }
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF10B981), Color(0xFF059669)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x5510B981),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Builder(
                      builder: (ctx) {
                        final buttonFg = ctx.onColor(const Color(0xFF10B981));
                        return Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.navigation, size: 16, color: buttonFg),
                            const SizedBox(width: 6),
                            Text(
                              'Y aller',
                              style: TextStyle(
                                color: buttonFg,
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 16, color: context.txtDim),
          const SizedBox(width: 8),
          Text(
            '$label : ',
            style: TextStyle(fontSize: 13, color: context.txtDim),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                color: context.txt,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  static const _priseColors = {
    'EF': Color(0xFF94A3B8),
    'T2': Color(0xFF3B82F6),
    'CCS': Color(0xFFF97316),
    'CHAdeMO': Color(0xFF8B5CF6),
  };

  Widget _priseChip(BuildContext context, String type) {
    final color = _priseColors[type] ?? const Color(0xFF94A3B8);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        type,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
