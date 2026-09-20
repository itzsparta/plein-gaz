import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/station.dart';
import '../models/trip.dart';
import '../services/price_history.dart';
import 'prefilled_trip_page.dart';

/// Bottom sheet for a single station: prices, amenities, and a local
/// price-evolution chart built from [StationPriceHistory] snapshots.
class StationSheet extends StatefulWidget {
  final Station station;
  final String initialFuel;
  final VoidCallback onItinerary;

  const StationSheet({
    super.key,
    required this.station,
    required this.initialFuel,
    required this.onItinerary,
  });

  @override
  State<StationSheet> createState() => _StationSheetState();
}

class _StationSheetState extends State<StationSheet> {
  late String _fuel;
  List<PriceSnapshot>? _history;

  @override
  void initState() {
    super.initState();
    _fuel = widget.station.prices.containsKey(widget.initialFuel)
        ? widget.initialFuel
        : widget.station.prices.keys.first;
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    final local = await StationPriceHistory.loadFor(widget.station.id);
    final s = widget.station;
    // Seed from the API's lastUpdate timestamp when no local history yet.
    // Gives an immediate first data point without any extra network call.
    final seeded = (local.isEmpty && s.lastUpdate != null)
        ? [PriceSnapshot(s.lastUpdate!, Map.of(s.prices)), ...local]
        : local;
    if (!mounted) return;
    setState(() => _history = seeded);
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.station;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.6,
      minChildSize: 0.35,
      maxChildSize: 0.92,
      builder: (_, scrollCtrl) => SingleChildScrollView(
        controller: scrollCtrl,
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.local_gas_station,
                  size: 18,
                  color: Color(0xFF10B981),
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
              s.adresse.isEmpty ? '${s.cp} ${s.ville}' : s.adresse,
              style: TextStyle(color: context.txtMuted, fontSize: 13),
            ),
            Text(
              '${s.cp} ${s.ville} • ${s.distanceKm} km',
              style: TextStyle(color: context.txtDim, fontSize: 12),
            ),
            const SizedBox(height: 14),

            // ── Prices (tap to switch the history chart) ───────────────
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: stationFuelOrder.where(s.prices.containsKey).map((f) {
                final selected = f == _fuel;
                final fuelColor = Color(stationFuelColors[f] ?? 0xFFFFFFFF);
                return InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _fuel = f),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: context.field,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected ? fuelColor : context.border,
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$f ',
                          style: TextStyle(
                            color: context.readableOn(fuelColor, context.field),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${s.prices[f]!.toStringAsFixed(3)}€',
                          style: TextStyle(
                            color: context.txt,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),

            // ── Amenities ───────────────────────────────────────────────
            if (s.amenities.isNotEmpty) ...[
              const SizedBox(height: 18),
              _sectionLabel(context, 'Services sur place'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: s.amenities
                    .map((a) => _amenityChip(context, a))
                    .toList(),
              ),
            ],

            // ── Price history chart ─────────────────────────────────────
            const SizedBox(height: 18),
            _sectionLabel(context, 'Évolution du prix — $_fuel'),
            const SizedBox(height: 8),
            _historyChart(context),

            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: widget.onItinerary,
                    icon: const Icon(Icons.navigation),
                    label: const Text('Itinéraire'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF10B981),
                      foregroundColor: context.onColor(const Color(0xFF10B981)),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _logTrip(context),
                    icon: const Icon(Icons.add),
                    label: const Text('Plein ici'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF3B82F6),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _logTrip(BuildContext context) {
    final s = widget.station;
    final price = s.prices[_fuel];
    if (price == null) return;
    final trip = Trip(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
      km: 0,
      litres: 0,
      priceLitre: price,
      fuel: _fuel,
      stationName: s.displayName,
    );
    Navigator.pop(context);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PrefilledTripPage(template: trip),
      ),
    );
  }

  Widget _sectionLabel(BuildContext context, String text) => Text(
    text.toUpperCase(),
    style: TextStyle(
      color: context.txtDim,
      fontSize: 10,
      fontWeight: FontWeight.w800,
      letterSpacing: 0.8,
    ),
  );

  Widget _amenityChip(BuildContext context, String key) {
    const meta = <String, (IconData, String)>{
      'wc': (Icons.wc, 'Toilettes'),
      'shop': (Icons.storefront, 'Boutique'),
      'restaurant': (Icons.restaurant, 'Restauration'),
      'cb': (Icons.credit_card, 'Carte bancaire'),
      'wash': (Icons.local_car_wash, 'Lavage'),
      'air': (Icons.air, 'Gonflage'),
      'shower': (Icons.shower, 'Douches'),
      'wifi': (Icons.wifi, 'Wi-Fi'),
      'atm': (Icons.atm, 'Distributeur'),
      'service': (Icons.build, 'Entretien'),
      'truck': (Icons.local_shipping, 'Poids lourds'),
    };
    final (icon, label) = meta[key] ?? (Icons.check_circle_outline, key);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: context.field,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: context.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: context.txtMuted),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: context.txt,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _historyChart(BuildContext context) {
    final hist = _history;
    if (hist == null) {
      return Column(
        children: [
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              color: context.txtDim,
              backgroundColor: context.field,
              minHeight: 3,
            ),
          ),
          const SizedBox(height: 109),
        ],
      );
    }
    final pts = <PriceSnapshot>[
      for (final s in hist)
        if (s.prices.containsKey(_fuel)) s,
    ];
    if (pts.length < 2) {
      final fuelC = Color(stationFuelColors[_fuel] ?? 0xFF3B82F6);
      if (pts.length == 1) {
        // Single point: show current price card with timestamp and context.
        final snap = pts.first;
        final price = snap.prices[_fuel]!;
        String two(int n) => n.toString().padLeft(2, '0');
        final l = snap.time.toLocal();
        final label =
            '${two(l.day)}/${two(l.month)}/${l.year} ${two(l.hour)}h${two(l.minute)}';
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: context.field,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: fuelC.withValues(alpha: 0.35)),
          ),
          child: Row(
            children: [
              Container(
                width: 4,
                height: 40,
                decoration: BoxDecoration(
                  color: fuelC,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${price.toStringAsFixed(3)} €',
                      style: TextStyle(
                        color: context.txt,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      'Relevé le $label',
                      style: TextStyle(color: context.txtDim, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Text(
                'Historique en cours\nde construction',
                textAlign: TextAlign.right,
                style: TextStyle(
                  color: context.txtFaint,
                  fontSize: 10,
                  height: 1.4,
                ),
              ),
            ],
          ),
        );
      }
      return Container(
        height: 80,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: context.field,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.border),
        ),
        child: Text(
          'Pas encore de données pour $_fuel.',
          style: TextStyle(color: context.txtDim, fontSize: 12),
        ),
      );
    }
    final fuelColor = Color(stationFuelColors[_fuel] ?? 0xFF3B82F6);
    final lineColor = context.readableOn(fuelColor, context.card);
    final spots = <FlSpot>[
      for (var i = 0; i < pts.length; i++)
        FlSpot(i.toDouble(), pts[i].prices[_fuel]!),
    ];
    final ys = spots.map((s) => s.y).toList();
    final minY = ys.reduce((a, b) => a < b ? a : b);
    final maxY = ys.reduce((a, b) => a > b ? a : b);
    final pad = (maxY - minY).abs() < 0.01 ? 0.02 : (maxY - minY) * 0.2;
    final first = pts.first.prices[_fuel]!;
    final last = pts.last.prices[_fuel]!;
    final delta = last - first;
    final deltaColor = delta > 0
        ? const Color(0xFFEF4444)
        : (delta < 0 ? const Color(0xFF10B981) : context.txtDim);
    final deltaLabel = delta == 0
        ? '= 0,000 €'
        : '${delta > 0 ? '+' : ''}${delta.toStringAsFixed(3)} €';

    String two(int n) => n.toString().padLeft(2, '0');
    String fmt(DateTime d) {
      final l = d.toLocal();
      return '${two(l.day)}/${two(l.month)} ${two(l.hour)}:${two(l.minute)}';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              '${pts.length} relevé${pts.length > 1 ? 's' : ''}',
              style: TextStyle(color: context.txtDim, fontSize: 11),
            ),
            const Spacer(),
            Text(
              deltaLabel,
              style: TextStyle(
                color: context.readableOn(deltaColor, context.card),
                fontSize: 11,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        SizedBox(
          height: 140,
          child: LineChart(
            LineChartData(
              minY: minY - pad,
              maxY: maxY + pad,
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (_) =>
                    FlLine(color: context.border, strokeWidth: 1),
              ),
              titlesData: FlTitlesData(
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 40,
                    getTitlesWidget: (v, _) => Text(
                      v.toStringAsFixed(3),
                      style: TextStyle(color: context.txtDim, fontSize: 9),
                    ),
                  ),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                bottomTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
              ),
              borderData: FlBorderData(show: false),
              extraLinesData: ExtraLinesData(
                horizontalLines: [
                  HorizontalLine(
                    y: last,
                    color: lineColor.withValues(alpha: 0.45),
                    strokeWidth: 1,
                    dashArray: [4, 4],
                    label: HorizontalLineLabel(
                      show: true,
                      alignment: Alignment.topRight,
                      labelResolver: (_) => last.toStringAsFixed(3),
                      style: TextStyle(
                        color: context.txtDim,
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              lineTouchData: LineTouchData(
                touchTooltipData: LineTouchTooltipData(
                  getTooltipItems: (items) => items.map((it) {
                    final i = it.x.toInt().clamp(0, pts.length - 1);
                    return LineTooltipItem(
                      '${fmt(pts[i].time)}\n${it.y.toStringAsFixed(3)} €',
                      TextStyle(
                        color: context.txt,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    );
                  }).toList(),
                ),
              ),
              lineBarsData: [
                LineChartBarData(
                  spots: spots,
                  isCurved: true,
                  curveSmoothness: 0.25,
                  color: lineColor,
                  barWidth: 2.5,
                  dotData: FlDotData(
                    show: true,
                    getDotPainter: (spot, a, b, c) => FlDotCirclePainter(
                      radius: 3,
                      color: lineColor,
                      strokeWidth: 0,
                    ),
                  ),
                  belowBarData: BarAreaData(
                    show: true,
                    color: lineColor.withValues(alpha: 0.12),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Text(
              fmt(pts.first.time),
              style: TextStyle(color: context.txtFaint, fontSize: 9),
            ),
            const Spacer(),
            Text(
              fmt(pts.last.time),
              style: TextStyle(color: context.txtFaint, fontSize: 9),
            ),
          ],
        ),
      ],
    );
  }
}
