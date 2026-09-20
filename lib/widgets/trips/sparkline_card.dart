import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../app_theme.dart';
import '../../models/trip.dart';

class SparklineCard extends StatefulWidget {
  final List<Trip> trips;
  const SparklineCard({super.key, required this.trips});

  @override
  State<SparklineCard> createState() => _SparklineCardState();
}

class _SparklineCardState extends State<SparklineCard> {
  bool _showCost = false;

  Widget _tab(
    BuildContext context,
    String label,
    bool active,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: active ? kBlue : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : context.txtMuted,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sorted = [...widget.trips]..sort((a, b) => a.date.compareTo(b.date));

    final useMonthly = sorted.length > 15;

    // Monthly aggregation
    List<({String label, double value})> monthlyData = [];
    if (useMonthly) {
      final map = <String, List<Trip>>{};
      for (final t in sorted) {
        final key = '${t.date.year}-${t.date.month.toString().padLeft(2, '0')}';
        (map[key] ??= []).add(t);
      }
      final keys = map.keys.toList()..sort();
      monthlyData = keys.map((k) {
        final ts = map[k]!;
        final label = '${k.split('-')[1]}/${k.split('-')[0].substring(2)}';
        // Prix moyen pondéré par le volume (cohérent avec TripsSummaryCard.
        // avgPrice = coût total / litres totaux), pas une moyenne simple.
        final monthLitres = ts.fold(0.0, (s, t) => s + t.litres);
        final monthCost = ts.fold(0.0, (s, t) => s + t.cost);
        final value = _showCost
            ? monthCost
            : (monthLitres > 0 ? monthCost / monthLitres : 0.0);
        return (label: label, value: value);
      }).toList();
    }

    final data = sorted;

    final values = _showCost
        ? data.map((t) => t.cost).toList()
        : data.map((t) => t.priceLitre).toList();

    final displayValues = useMonthly
        ? monthlyData.map((m) => m.value).toList()
        : values;
    final minV = displayValues.reduce(math.min);
    final maxV = displayValues.reduce(math.max);
    final last = displayValues.last;

    final trendPct = displayValues.first > 0
        ? (last - displayValues.first) / displayValues.first * 100
        : 0.0;
    final trendUp = trendPct >= 0;

    String fmt(double v) =>
        _showCost ? '${v.toStringAsFixed(2)} €' : '${v.toStringAsFixed(3)} €';

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 4, 12, 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: context.card,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // ── Metric toggle ────────────────────────────────────────
              Container(
                decoration: BoxDecoration(
                  color: context.field,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: context.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _tab(
                      context,
                      'Prix/L',
                      !_showCost,
                      () => setState(() => _showCost = false),
                    ),
                    _tab(
                      context,
                      'Coût',
                      _showCost,
                      () => setState(() => _showCost = true),
                    ),
                  ],
                ),
              ),
              const Spacer(),
              // ── Trend badge ──────────────────────────────────────────
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: (trendUp ? kRed : kGreen).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      trendUp ? Icons.trending_up : Icons.trending_down,
                      size: 12,
                      color: trendUp ? kRed : kGreen,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${trendUp ? '+' : ''}${trendPct.toStringAsFixed(1)} %',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: trendUp ? kRed : kGreen,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 52,
            child: useMonthly
                ? CustomPaint(
                    size: const Size(double.infinity, 52),
                    painter: MonthlyBarPainter(
                      months: monthlyData,
                      color: kBlue,
                    ),
                  )
                : CustomPaint(
                    size: const Size(double.infinity, 52),
                    painter: SparklinePainter(values: values, color: kBlue),
                  ),
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'min ${fmt(minV)}',
                style: TextStyle(color: context.txtFaint, fontSize: 10),
              ),
              Text(
                'dernier ${fmt(last)}${_showCost ? '' : '/L'}',
                style: const TextStyle(
                  color: kBlue,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                'max ${fmt(maxV)}',
                style: TextStyle(color: context.txtFaint, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class SparklinePainter extends CustomPainter {
  final List<double> values;
  final Color color;

  const SparklinePainter({required this.values, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (values.length < 2) return;

    final minV = values.reduce(math.min);
    final maxV = values.reduce(math.max);
    final range = maxV - minV;

    double x(int i) => i / (values.length - 1) * size.width;
    double y(double v) {
      if (range == 0) return size.height * 0.5;
      return size.height -
          (v - minV) / range * size.height * 0.8 -
          size.height * 0.1;
    }

    final fillPath = Path()..moveTo(x(0), y(values[0]));
    for (int i = 1; i < values.length; i++) {
      fillPath.lineTo(x(i), y(values[i]));
    }
    fillPath
      ..lineTo(x(values.length - 1), size.height)
      ..lineTo(x(0), size.height)
      ..close();

    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.28), color.withValues(alpha: 0.0)],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height)),
    );

    final linePath = Path()..moveTo(x(0), y(values[0]));
    for (int i = 1; i < values.length; i++) {
      linePath.lineTo(x(i), y(values[i]));
    }
    canvas.drawPath(
      linePath,
      Paint()
        ..color = color
        ..strokeWidth = 1.8
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final dotPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    for (int i = 0; i < values.length; i++) {
      canvas.drawCircle(Offset(x(i), y(values[i])), 2.5, dotPaint);
    }

    canvas.drawCircle(
      Offset(x(values.length - 1), y(values.last)),
      4,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      Offset(x(values.length - 1), y(values.last)),
      4,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(SparklinePainter old) => old.values != values;
}

class MonthlyBarPainter extends CustomPainter {
  final List<({String label, double value})> months;
  final Color color;

  const MonthlyBarPainter({required this.months, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    if (months.isEmpty) return;
    final maxV = months.map((m) => m.value).reduce((a, b) => a > b ? a : b);
    if (maxV == 0) return;

    final barWidth = (size.width / months.length) * 0.6;
    final gap = size.width / months.length;

    for (int i = 0; i < months.length; i++) {
      final x = gap * i + gap * 0.2;
      final barH = months[i].value / maxV * size.height * 0.85;
      final rect = Rect.fromLTWH(x, size.height - barH, barWidth, barH);

      final isLast = i == months.length - 1;
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          rect,
          topLeft: const Radius.circular(4),
          topRight: const Radius.circular(4),
        ),
        Paint()..color = isLast ? color : color.withValues(alpha: 0.35),
      );
    }
  }

  @override
  bool shouldRepaint(MonthlyBarPainter old) =>
      old.months != months || old.color != color;
}
