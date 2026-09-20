import 'package:flutter/material.dart';
import '../../app_theme.dart';
import 'trip_period.dart';

class TripMonthHeader extends StatelessWidget {
  final TripMonthGroup group;
  final double? prevCost;
  final VoidCallback? onExport;

  const TripMonthHeader({
    super.key,
    required this.group,
    this.prevCost,
    this.onExport,
  });

  @override
  Widget build(BuildContext context) {
    final title = '${tripMonthNames[group.month]} ${group.year}';
    final cost = group.totalCost;
    final km = group.totalKm;
    final avgConso = group.avgConso;
    final unit =
        group.trips.isNotEmpty &&
            group.trips.every((t) => t.fuel == 'Electricite')
        ? 'kWh/100'
        : 'L/100';

    String? trendStr;
    Color? trendColor;
    if (prevCost != null && prevCost! > 0) {
      final pct = (cost - prevCost!) / prevCost! * 100;
      trendStr = '${pct >= 0 ? '+' : ''}${pct.toStringAsFixed(0)} %';
      trendColor = pct > 0 ? kRed : kGreen;
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 14, 8, 6),
      child: Row(
        children: [
          Container(
            width: 3,
            height: 16,
            decoration: BoxDecoration(
              color: kBlue,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: context.txt,
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (km > 0) ...[
            Text(
              '${km.toStringAsFixed(0)} km',
              style: TextStyle(color: context.txtDim, fontSize: 11),
            ),
            if (avgConso > 0)
              Text(
                '  ·  ${avgConso.toStringAsFixed(1)} $unit',
                style: TextStyle(color: context.txtFaint, fontSize: 11),
              ),
            Text(
              '  ·  ',
              style: TextStyle(color: context.txtFaint, fontSize: 11),
            ),
          ],
          Text(
            '${cost.toStringAsFixed(2)} €',
            style: TextStyle(
              color: context.txtMuted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (trendStr != null) ...[
            const SizedBox(width: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: trendColor!.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                trendStr,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: trendColor,
                ),
              ),
            ),
          ],
          if (onExport != null) ...[
            const SizedBox(width: 2),
            SizedBox(
              width: 28,
              height: 28,
              child: IconButton(
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.file_download_outlined,
                  size: 15,
                  color: context.txtFaint,
                ),
                tooltip: 'Exporter ce mois',
                onPressed: onExport,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
