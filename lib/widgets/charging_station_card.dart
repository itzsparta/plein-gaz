import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/charging_station.dart';
import 'station_price_marker.dart';

class ChargingStationCard extends StatelessWidget {
  final ChargingStation station;
  final int rank;
  final VoidCallback onTap;
  final VoidCallback onItinerary;

  const ChargingStationCard({
    super.key,
    required this.station,
    required this.rank,
    required this.onTap,
    required this.onItinerary,
  });

  static const _priseColors = {
    'EF': Color(0xFF94A3B8),
    'T2': Color(0xFF3B82F6),
    'CCS': Color(0xFFF97316),
    'CHAdeMO': Color(0xFF8B5CF6),
  };

  @override
  Widget build(BuildContext context) {
    final cs = station;
    final tierColor = chargingMarkerColor(cs.puissanceMax);
    final accentOnCard = context.readableOn(tierColor, context.card);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                context.isDark
                    ? const Color(0xFF132A22)
                    : const Color(0xFFECFDF5),
                context.card,
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0x8822C55E), width: 1.5),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33000000),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Header: rank + distance ──────────────────────────
                Row(
                  children: [
                    Container(
                      width: 26,
                      height: 26,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: context.bg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: context.border),
                      ),
                      child: Text(
                        '$rank',
                        style: TextStyle(
                          color: context.txtMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (cs.distanceKm > 0) ...[
                      Icon(Icons.near_me, size: 13, color: accentOnCard),
                      const SizedBox(width: 4),
                      Text(
                        cs.distanceKm < 1.0
                            ? '${(cs.distanceKm * 1000).round()} m'
                            : '${cs.distanceKm.toStringAsFixed(1)} km',
                        style: TextStyle(
                          color: accentOnCard,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 12),

                // ── Main row: power block + name/address ─────────────
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 92,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: tierColor.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: tierColor.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              cs.puissanceMax.toStringAsFixed(0),
                              style: TextStyle(
                                color: tierColor,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                              ),
                            ),
                            Text(
                              'kW',
                              style: TextStyle(
                                color: context.txtDim,
                                fontSize: 10,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${cs.nbPrises} prise${cs.nbPrises > 1 ? 's' : ''}',
                              style: TextStyle(
                                color: context.txtMuted,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.electric_bolt,
                                  size: 14,
                                  color: tierColor,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    cs.displayName,
                                    style: TextStyle(
                                      color: context.txt,
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      height: 1.2,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              cs.adresse.isEmpty
                                  ? 'Adresse inconnue'
                                  : cs.adresse,
                              style: TextStyle(
                                color: context.txtMuted,
                                fontSize: 12,
                                height: 1.25,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              cs.ville,
                              style: TextStyle(
                                color: context.txtFaint,
                                fontSize: 11,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 12),
                Divider(color: context.border, height: 1),
                const SizedBox(height: 10),

                // ── Bottom: prise chips + tarif badge + Y aller ───────
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          ...cs.priseTypes.map((t) => _priseChip(context, t)),
                          if (cs.tarification.isNotEmpty)
                            _tarifBadge(context, cs.tarification, cs.accesFee),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    _itineraryButton(context),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _priseChip(BuildContext context, String type) {
    final color = _priseColors[type] ?? const Color(0xFF94A3B8);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Text(
        type,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget _tarifBadge(BuildContext context, String tarification, bool accesFee) {
    final isGratuit = !accesFee;
    final color = isGratuit ? const Color(0xFF10B981) : context.txtMuted;
    final bg = isGratuit ? const Color(0x2210B981) : context.bg;
    final label = tarification.length > 14
        ? '${tarification.substring(0, 14)}…'
        : tarification;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: isGratuit ? const Color(0x7710B981) : context.border,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _itineraryButton(BuildContext context) {
    const itineraryColor = Color(0xFF10B981);
    final itineraryFg = context.onColor(itineraryColor);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onItinerary,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF10B981), Color(0xFF059669)],
            ),
            borderRadius: BorderRadius.circular(10),
            boxShadow: const [
              BoxShadow(
                color: Color(0x5510B981),
                blurRadius: 8,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.navigation, size: 14, color: itineraryFg),
              const SizedBox(width: 4),
              Text(
                'Y aller',
                style: TextStyle(
                  color: itineraryFg,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
