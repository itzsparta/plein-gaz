import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/trip.dart';

class TripsSummaryCard extends StatelessWidget {
  final List<Trip> trips;

  /// Titre optionnel affiché en haut de la carte (« Total », « Electricite »…).
  final String? title;

  /// Pastille couleur affichée à côté du titre (couleur du carburant).
  final Color? titleColor;

  const TripsSummaryCard({
    super.key,
    required this.trips,
    this.title,
    this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    // Coût / distance / volume : agrégés sur tous les trajets (argent et
    // kilomètres restent additionnables quel que soit le carburant).
    final totalCost = trips.fold<double>(0, (s, t) => s + t.cost);
    final totalKm = trips.fold<double>(0, (s, t) => s + t.km);
    final costPer100km = totalKm > 0 ? (totalCost / totalKm * 100) : 0.0;
    final count = trips.length;

    // Unité : kWh si 100 % électrique, sinon L.
    final allElectric =
        trips.isNotEmpty && trips.every((t) => t.fuel == 'Electricite');
    final unit = allElectric ? 'kWh/100' : 'L/100';
    final priceUnit = allElectric ? '€/kWh' : '€/L';
    final countLabel = allElectric ? 'Charges' : 'Pleins';

    // Prix moyen / conso : exprimés dans une seule unité. Sur une page
    // mixte (TOTAL avec thermique + électrique), on restreint aux trajets
    // thermiques pour rester cohérent avec l'unité L / €/L affichée
    // (additionner litres et kWh n'a pas de sens).
    final priceBasis = allElectric
        ? trips
        : trips.where((t) => t.fuel != 'Electricite').toList();
    final basisCost = priceBasis.fold<double>(0, (s, t) => s + t.cost);
    final basisLitres = priceBasis.fold<double>(0, (s, t) => s + t.litres);
    final avgPrice = basisLitres > 0 ? (basisCost / basisLitres) : 0.0;

    // Conso moyenne : méthode fill-to-fill valide uniquement sur pleins
    // complets (sinon les litres ne couvrent pas la distance parcourue).
    // Même filtre que TripMonthGroup.avgConso et VehicleComparisonCard.
    final consoTrips = priceBasis.where((t) => t.km > 0 && t.fullTank).toList();
    final consoKm = consoTrips.fold<double>(0, (s, t) => s + t.km);
    final consoLitres = consoTrips.fold<double>(0, (s, t) => s + t.litres);
    final avgConso = consoKm > 0 ? (consoLitres / consoKm * 100) : 0.0;

    // Records (sur la même base que le prix moyen).
    final bestConsoTrip = consoTrips.isEmpty
        ? null
        : consoTrips.reduce((a, b) => a.consoL100 < b.consoL100 ? a : b);
    final bestPriceTrip = priceBasis.isEmpty
        ? null
        : priceBasis.reduce((a, b) => a.priceLitre < b.priceLitre ? a : b);

    // Coût / semaine
    String? costPerWeek;
    if (trips.length >= 2) {
      final oldest = trips.last.date;
      final newest = trips.first.date;
      final weeks = newest.difference(oldest).inDays / 7.0;
      if (weeks >= 1) {
        final cw = totalCost / weeks;
        costPerWeek = '${cw.toStringAsFixed(0)} €/sem.';
      }
    }

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.border),
      ),
      child: Column(
        children: [
          if (title != null) ...[
            Row(
              children: [
                if (titleColor != null) ...[
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: titleColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  title!,
                  style: TextStyle(
                    color: context.txtMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
          // ── Row 1 : Total · Distance · Pleins ────────────────────────
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _stat(
                    context,
                    'Total',
                    '${totalCost.toStringAsFixed(2)} €',
                    kBlue,
                  ),
                ),
                _vdivider(context),
                Expanded(
                  child: _stat(
                    context,
                    'Distance',
                    '${totalKm.toStringAsFixed(0)} km',
                    kGreen,
                  ),
                ),
                _vdivider(context),
                Expanded(child: _stat(context, countLabel, '$count', kAmber)),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Divider(height: 1, color: context.border),
          const SizedBox(height: 10),
          // ── Row 2 : Conso · €/100 km · Prix moy. ────────────────────
          IntrinsicHeight(
            child: Row(
              children: [
                Expanded(
                  child: _stat(
                    context,
                    'Conso moy.',
                    '${avgConso.toStringAsFixed(1)} $unit',
                    kCyan,
                  ),
                ),
                _vdivider(context),
                Expanded(
                  child: _stat(
                    context,
                    '€/100 km',
                    '${costPer100km.toStringAsFixed(2)} €',
                    kPurple,
                  ),
                ),
                _vdivider(context),
                Expanded(
                  child: _stat(
                    context,
                    'Prix moy.',
                    '${avgPrice.toStringAsFixed(3)} $priceUnit',
                    kBlue,
                  ),
                ),
              ],
            ),
          ),
          if (bestPriceTrip != null || costPerWeek != null) ...[
            const SizedBox(height: 10),
            Divider(height: 1, color: context.border),
            const SizedBox(height: 10),
            IntrinsicHeight(
              child: Row(
                children: [
                  if (bestPriceTrip != null)
                    Expanded(
                      child: _stat(
                        context,
                        'Meilleur prix',
                        '${bestPriceTrip.priceLitre.toStringAsFixed(3)} $priceUnit',
                        kGreen,
                        icon: Icons.arrow_downward_rounded,
                      ),
                    ),
                  if (bestPriceTrip != null && bestConsoTrip != null)
                    _vdivider(context),
                  if (bestConsoTrip != null)
                    Expanded(
                      child: _stat(
                        context,
                        'Meilleure conso',
                        '${bestConsoTrip.consoL100.toStringAsFixed(1)} $unit',
                        kCyan,
                        icon: Icons.eco_outlined,
                      ),
                    ),
                  if (costPerWeek != null &&
                      (bestPriceTrip != null || bestConsoTrip != null))
                    _vdivider(context),
                  if (costPerWeek != null)
                    Expanded(
                      child: _stat(
                        context,
                        'Rythme',
                        costPerWeek,
                        kAmber,
                        icon: Icons.calendar_today_outlined,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _vdivider(BuildContext context) =>
      Container(width: 1, color: context.border);

  Widget _stat(
    BuildContext context,
    String label,
    String value,
    Color accent, {
    IconData? icon,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(
                icon,
                size: 10,
                color: context.readableOn(accent, context.card),
              ),
              const SizedBox(width: 3),
            ],
            Text(
              value,
              style: TextStyle(
                color: context.readableOn(accent, context.card),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(label, style: TextStyle(color: context.txtDim, fontSize: 10)),
      ],
    );
  }
}
