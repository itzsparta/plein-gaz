import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../constants.dart';
import '../app_theme.dart';
import '../services/simulator_logic.dart';

/// Line chart showing historical fuel prices over a given time window.
class FuelHistoryChart extends StatelessWidget {
  final List<WeekPoint> slice;
  final Set<String> visibleFuels;

  const FuelHistoryChart({
    super.key,
    required this.slice,
    required this.visibleFuels,
  });

  @override
  Widget build(BuildContext context) {
    final lines = <LineChartBarData>[];
    double minY = double.infinity, maxY = -double.infinity;
    for (final f in fuels) {
      if (!visibleFuels.contains(f)) continue;
      final spots = <FlSpot>[];
      for (int i = 0; i < slice.length; i++) {
        final v = slice[i].prices[f];
        if (v != null) {
          spots.add(FlSpot(i.toDouble(), v));
          if (v < minY) minY = v;
          if (v > maxY) maxY = v;
        }
      }
      if (spots.isEmpty) continue;
      lines.add(
        LineChartBarData(
          spots: spots,
          isCurved: false,
          color: Color(fuelColors[f]!),
          barWidth: 2,
          dotData: const FlDotData(show: false),
        ),
      );
    }
    if (lines.isEmpty) {
      return const Center(child: Text('Aucune donnée'));
    }
    final pad = (maxY - minY) * 0.1;
    return LineChart(
      LineChartData(
        lineBarsData: lines,
        minY: minY - pad,
        maxY: maxY + pad,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: context.isDark
                ? const Color(0x1FFFFFFF)
                : context.border.withValues(alpha: 0.9),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (v, _) => Text(
                '€${v.toStringAsFixed(2)}',
                style: TextStyle(color: context.txtDim, fontSize: 10),
              ),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 22,
              interval: (slice.length / 4).clamp(1, double.infinity),
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                if (i < 0 || i >= slice.length) return const SizedBox.shrink();
                return Text(
                  slice[i].name.split('-').first,
                  style: TextStyle(color: context.txtDim, fontSize: 10),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: true),
      ),
    );
  }
}

/// Line chart showing the retroactivity / break-even trajectory.
class RetroTrajectoryChart extends StatelessWidget {
  final RetroResult retro;
  final Set<String> visibleRetro;

  const RetroTrajectoryChart({
    super.key,
    required this.retro,
    required this.visibleRetro,
  });

  @override
  Widget build(BuildContext context) {
    final weeks = retro.weeks;
    if (weeks == 0) return const SizedBox.shrink();

    final projection = retro.projection;
    final historique = retro.historique;
    final envelopeHi = retro.envelopeHi;
    final envelopeLo = retro.envelopeLo;

    // Collect visible points for Y range.
    final visible = <FlSpot>[];
    if (visibleRetro.contains('projection')) visible.addAll(projection);
    if (visibleRetro.contains('historique')) visible.addAll(historique);
    if (visibleRetro.contains('envelope')) {
      visible.addAll(envelopeHi);
      visible.addAll(envelopeLo);
    }
    if (visible.isEmpty) {
      return Center(
        child: Text(
          'Sélectionne au moins une courbe',
          style: TextStyle(color: context.txtDim, fontSize: 12),
        ),
      );
    }

    double dataMin = visible.first.y, dataMax = visible.first.y;
    for (final s in visible) {
      if (s.y < dataMin) dataMin = s.y;
      if (s.y > dataMax) dataMax = s.y;
    }
    final lo = math.min(0.0, dataMin);
    final hi = math.max(0.0, dataMax);
    final span = (hi - lo).abs();
    final pad = (span * 0.12).clamp(5.0, double.infinity);
    final minY = lo - pad;
    final maxY = hi + pad;

    // X axis: 0 = purchase, then 1a, 2a, … (≤ 6 labels).
    final totalYears = (weeks / 52).ceil();
    final yearStep = (totalYears / 6).ceil().clamp(1, totalYears).toInt();
    final yearIndices = <int, String>{};
    for (int y = 0; y <= totalYears; y += yearStep) {
      final idx = y * 52;
      if (idx < weeks) {
        yearIndices[idx] = y == 0 ? 'Achat' : '${y}a';
      }
    }

    final bars = <LineChartBarData>[];

    // Sensitivity envelope.
    if (visibleRetro.contains('envelope') &&
        envelopeHi.isNotEmpty &&
        envelopeLo.isNotEmpty) {
      bars.add(
        LineChartBarData(
          spots: envelopeHi,
          isCurved: false,
          color: Colors.transparent,
          barWidth: 0,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: const Color(0xFF10B981).withValues(alpha: 0.08),
            cutOffY: 0,
            applyCutOffY: false,
          ),
        ),
      );
      bars.add(
        LineChartBarData(
          spots: envelopeLo,
          isCurved: false,
          color: Colors.transparent,
          barWidth: 0,
          dotData: const FlDotData(show: false),
          aboveBarData: BarAreaData(
            show: true,
            color: const Color(0xFF10B981).withValues(alpha: 0.08),
            cutOffY: 0,
            applyCutOffY: false,
          ),
        ),
      );
    }

    // Historique line with gain/loss colored zones.
    if (visibleRetro.contains('historique') && historique.isNotEmpty) {
      bars.add(
        LineChartBarData(
          spots: historique,
          isCurved: false,
          color: const Color(0xFF3B82F6),
          barWidth: 2,
          dotData: const FlDotData(show: false),
          belowBarData: BarAreaData(
            show: true,
            color: const Color(0xFF3B82F6).withValues(alpha: 0.08),
            cutOffY: 0,
            applyCutOffY: true,
          ),
          aboveBarData: BarAreaData(
            show: true,
            color: const Color(0xFFEF4444).withValues(alpha: 0.06),
            cutOffY: 0,
            applyCutOffY: true,
          ),
        ),
      );
    }

    // Projection line with gain/loss colored zones.
    if (visibleRetro.contains('projection') && projection.isNotEmpty) {
      bars.add(
        LineChartBarData(
          spots: projection,
          isCurved: false,
          color: const Color(0xFF10B981),
          barWidth: 2.5,
          dotData: const FlDotData(show: false),
          dashArray: visibleRetro.contains('historique') ? [6, 4] : null,
          belowBarData: BarAreaData(
            show: !visibleRetro.contains('historique'),
            color: const Color(0xFF10B981).withValues(alpha: 0.08),
            cutOffY: 0,
            applyCutOffY: true,
          ),
          aboveBarData: BarAreaData(
            show: !visibleRetro.contains('historique'),
            color: const Color(0xFFEF4444).withValues(alpha: 0.06),
            cutOffY: 0,
            applyCutOffY: true,
          ),
        ),
      );
    }

    // Break-even vertical annotations.
    final verticalLines = <VerticalLine>[];
    if (visibleRetro.contains('projection') &&
        retro.projBreakEvenWeek != null) {
      verticalLines.add(
        VerticalLine(
          x: retro.projBreakEvenWeek!.toDouble(),
          color: const Color(0xFF10B981).withValues(alpha: 0.6),
          strokeWidth: 1.5,
          dashArray: [4, 3],
          label: VerticalLineLabel(
            show: true,
            alignment: Alignment.topRight,
            style: TextStyle(
              color: context.readableOn(const Color(0xFF10B981), context.card),
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
            labelResolver: (_) =>
                'Rentable : ${fmtWeeksHuman(retro.projBreakEvenWeek!)}',
          ),
        ),
      );
    }
    if (visibleRetro.contains('historique') &&
        retro.histBreakEvenWeek != null &&
        retro.histBreakEvenWeek != retro.projBreakEvenWeek) {
      verticalLines.add(
        VerticalLine(
          x: retro.histBreakEvenWeek!.toDouble(),
          color: const Color(0xFF3B82F6).withValues(alpha: 0.6),
          strokeWidth: 1.5,
          dashArray: [4, 3],
          label: VerticalLineLabel(
            show: true,
            alignment: Alignment.bottomRight,
            style: TextStyle(
              color: context.readableOn(const Color(0xFF3B82F6), context.card),
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
            labelResolver: (_) =>
                'Rentable (réel) : ${fmtWeeksHuman(retro.histBreakEvenWeek!)}',
          ),
        ),
      );
    }

    return LineChart(
      LineChartData(
        minX: 0,
        maxX: (weeks - 1).toDouble(),
        minY: minY,
        maxY: maxY,
        lineBarsData: bars,
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: 0,
              color: context.txtDim,
              strokeWidth: 1,
              dashArray: [4, 4],
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.centerLeft,
                style: TextStyle(
                  color: context.txtDim,
                  fontSize: 9,
                  fontWeight: FontWeight.w600,
                ),
                labelResolver: (_) => ' Seuil de rentabilité',
              ),
            ),
          ],
          verticalLines: verticalLines,
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          verticalInterval: 52,
          getDrawingHorizontalLine: (_) => FlLine(
            color: context.isDark
                ? const Color(0x1FFFFFFF)
                : context.border.withValues(alpha: 0.9),
            strokeWidth: 1,
          ),
          getDrawingVerticalLine: (_) => FlLine(
            color: context.isDark
                ? const Color(0x14FFFFFF)
                : context.border.withValues(alpha: 0.7),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              interval: 1,
              getTitlesWidget: (v, _) {
                final i = v.toInt();
                final label = yearIndices[i];
                if (label == null) return const SizedBox.shrink();
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    label,
                    style: TextStyle(color: context.txtDim, fontSize: 10),
                  ),
                );
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 48,
              getTitlesWidget: (v, _) => Text(
                fmtEuro(v),
                style: TextStyle(color: context.txtDim, fontSize: 10),
              ),
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((spot) {
                final weekIdx = spot.x.toInt();
                final years = weekIdx ~/ 52;
                final months = ((weekIdx % 52) / 4.33).round();
                final timeLabel = years == 0
                    ? 'Mois $months'
                    : 'Année $years${months > 0 ? ', mois $months' : ''}';
                final isProj = spot.bar.color == const Color(0xFF10B981);
                final isHist = spot.bar.color == const Color(0xFF3B82F6);
                final curveLabel = isProj
                    ? 'Projection'
                    : (isHist ? 'Historique' : '');
                // Show delta between projection and historique if both visible.
                String extra = '';
                if (isHist &&
                    visibleRetro.contains('projection') &&
                    weekIdx < projection.length) {
                  final delta = spot.y - projection[weekIdx].y;
                  final sign = delta >= 0 ? '+' : '';
                  extra =
                      '\nDelta vs proj. : $sign${delta.toStringAsFixed(0)} €';
                }
                return LineTooltipItem(
                  '$timeLabel\n$curveLabel : ${fmtEuro(spot.y)}$extra',
                  TextStyle(
                    color: context.txt,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                );
              }).toList();
            },
          ),
        ),
      ),
    );
  }
}
