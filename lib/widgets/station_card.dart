import 'package:flutter/material.dart';
import '../models/station.dart';
import '../app_theme.dart';

/// A card displaying a single fuel station in the list view.
///
/// Extracted from `_StationsPageState._stationCard` so the widget tree stays
/// readable as the page grows.
class StationCard extends StatelessWidget {
  final Station station;
  final Map<String, double> cheapest;
  final int rank;
  final String sortFuel;
  final VoidCallback onTap;
  final VoidCallback onItinerary;

  const StationCard({
    super.key,
    required this.station,
    required this.cheapest,
    required this.rank,
    required this.sortFuel,
    required this.onTap,
    required this.onItinerary,
  });

  @override
  Widget build(BuildContext context) {
    final s = station;
    final sortPrice = s.prices[sortFuel];
    final isCheapest = sortPrice != null && sortPrice == cheapest[sortFuel];
    final fuelColor = Color(stationFuelColors[sortFuel] ?? 0xFF3B82F6);
    final accent = isCheapest ? const Color(0xFF10B981) : fuelColor;
    final accentOnCard = context.readableOn(accent, context.card);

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
              colors: isCheapest
                  ? [
                      context.isDark
                          ? const Color(0xFF132A22)
                          : const Color(0xFFECFDF5),
                      context.card,
                    ]
                  : [
                      context.isDark
                          ? const Color(0xFF151C36)
                          : const Color(0xFFF8FAFC),
                      context.card,
                    ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isCheapest ? const Color(0x8810B981) : context.border,
              width: isCheapest ? 1.5 : 1,
            ),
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
                // ── Header row: rank + badges + distance ───────────────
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
                    const SizedBox(width: 8),
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          if (isCheapest)
                            _chip(
                              context,
                              '★ MOINS CHER',
                              const Color(0xFF10B981),
                              filled: true,
                            ),
                          if (s.automate24)
                            _chip(
                              context,
                              '24/24',
                              const Color(0xFF3B82F6),
                              icon: Icons.access_time,
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(Icons.near_me, size: 13, color: accentOnCard),
                    const SizedBox(width: 4),
                    Text(
                      '${s.distanceKm} km',
                      style: TextStyle(
                        color: accentOnCard,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // ── Main row: big price + address ──────────────────────
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Featured price block
                      Container(
                        width: 92,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: accent.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: accent.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              sortFuel,
                              style: TextStyle(
                                color: accent,
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              sortPrice != null
                                  ? sortPrice.toStringAsFixed(3)
                                  : '—',
                              style: TextStyle(
                                color: context.txt,
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                                height: 1.1,
                              ),
                            ),
                            Text(
                              '€ / L',
                              style: TextStyle(
                                color: context.txtDim,
                                fontSize: 10,
                              ),
                            ),
                            if (s.lastUpdate != null)
                              Text(
                                _freshnessLabel(s.lastUpdate!),
                                style: TextStyle(
                                  color: _freshnessColor(
                                    context,
                                    s.lastUpdate!,
                                  ),
                                  fontSize: 8,
                                  height: 1.4,
                                ),
                                textAlign: TextAlign.center,
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Name + address block
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.local_gas_station,
                                  size: 14,
                                  color: accentOnCard,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    s.displayName,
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
                              s.adresse.isEmpty
                                  ? 'Adresse inconnue'
                                  : s.adresse,
                              style: TextStyle(
                                color: context.txtMuted,
                                fontSize: 12,
                                height: 1.25,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            Text(
                              '${s.cp} ${s.ville}',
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

                // ── Other fuels ─────────────────────────────────────────
                Row(
                  children: [
                    Expanded(
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: stationFuelOrder
                            .where(
                              (f) => f != sortFuel && s.prices.containsKey(f),
                            )
                            .map((f) {
                              final p = s.prices[f]!;
                              final lowest = p == cheapest[f];
                              final c = Color(
                                stationFuelColors[f] ?? 0xFFFFFFFF,
                              );
                              final lowBg = lowest
                                  ? const Color(0x2210B981)
                                  : context.bg;
                              final lowBgSolid = lowest
                                  ? context.composite(lowBg, context.card)
                                  : lowBg;
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: lowBg,
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: lowest
                                        ? const Color(0x7710B981)
                                        : context.border,
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: c,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      f,
                                      style: TextStyle(
                                        color: context.txtMuted,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      p.toStringAsFixed(3),
                                      style: TextStyle(
                                        color: lowest
                                            ? context.readableOn(
                                                const Color(0xFF10B981),
                                                lowBgSolid,
                                              )
                                            : context.txt,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    if (cheapest.containsKey(f)) ...[
                                      const SizedBox(width: 3),
                                      Text(
                                        lowest
                                            ? '★'
                                            : '+${(p - cheapest[f]!).toStringAsFixed(3)}',
                                        style: TextStyle(
                                          color: lowest
                                              ? const Color(0xFF10B981)
                                              : const Color(0xFFEF4444),
                                          fontSize: 9,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            })
                            .toList(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    _itineraryButton(context),
                  ],
                ),
                if (s.amenities.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  _amenityIcons(context),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _freshnessLabel(DateTime t) {
    final age = DateTime.now().difference(t);
    if (age.inMinutes < 1) return 'À l\'instant';
    if (age.inMinutes < 60) return 'MAJ ${age.inMinutes}min';
    if (age.inHours < 24) return 'MAJ ${age.inHours}h';
    if (age.inDays == 1) return 'MAJ hier';
    return 'MAJ ${age.inDays}j';
  }

  static Color _freshnessColor(BuildContext context, DateTime t) {
    final age = DateTime.now().difference(t);
    if (age.inHours >= 48) return const Color(0xFFEF4444);
    if (age.inHours >= 24) return const Color(0xFFF59E0B);
    return context.txtFaint;
  }

  static const _amenityPriority = [
    'cb',
    'wash',
    'air',
    'shop',
    'restaurant',
    'wc',
    'atm',
    'wifi',
    'service',
    'truck',
    'shower',
  ];

  static const _amenityIconMap = <String, IconData>{
    'cb': Icons.credit_card,
    'wash': Icons.local_car_wash,
    'air': Icons.air,
    'shop': Icons.storefront,
    'restaurant': Icons.restaurant,
    'wc': Icons.wc,
    'atm': Icons.atm,
    'wifi': Icons.wifi,
    'service': Icons.build,
    'truck': Icons.local_shipping,
    'shower': Icons.shower,
  };

  static const _amenityLabels = <String, String>{
    'cb': 'Carte bancaire',
    'wash': 'Lavage',
    'air': 'Gonflage',
    'shop': 'Boutique',
    'restaurant': 'Restauration',
    'wc': 'Toilettes',
    'atm': 'Distributeur',
    'wifi': 'Wi-Fi',
    'service': 'Entretien',
    'truck': 'Poids lourds',
    'shower': 'Douches',
  };

  Widget _amenityIcons(BuildContext context) {
    final toShow = _amenityPriority
        .where((k) => station.amenities.contains(k))
        .take(6)
        .toList();
    return Wrap(
      spacing: 10,
      children: toShow
          .map(
            (k) => Tooltip(
              message: _amenityLabels[k] ?? k,
              child: Icon(
                _amenityIconMap[k] ?? Icons.check_circle_outline,
                size: 14,
                color: context.txtMuted,
              ),
            ),
          )
          .toList(),
    );
  }

  Widget _chip(
    BuildContext context,
    String label,
    Color color, {
    bool filled = false,
    IconData? icon,
  }) {
    final bg = filled ? color : color.withValues(alpha: 0.18);
    final fg = filled ? context.onColor(bg) : context.readableOn(color, bg);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: filled ? null : Border.all(color: color.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 10, color: fg),
            const SizedBox(width: 3),
          ],
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.3,
            ),
          ),
        ],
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
