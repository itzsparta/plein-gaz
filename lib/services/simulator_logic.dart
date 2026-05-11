import 'package:fl_chart/fl_chart.dart';
import '../constants.dart';

/// Result of the amortization simulation.
class SimResult {
  final double months;
  final double savings;
  final double curAnnual;
  final double newAnnual;
  SimResult(this.months, this.savings, this.curAnnual, this.newAnnual);
}

/// Result of the retroactivity trajectory calculation.
typedef RetroResult = ({
  List<FlSpot> projection,
  List<FlSpot> historique,
  List<FlSpot> envelopeHi,
  List<FlSpot> envelopeLo,
  int weeks,
  int? projBreakEvenWeek,
  int? histBreakEvenWeek,
  double cumulEnd,
  double monthlyAvg,
  double maxDivergence,
});

/// Computes the basic amortization simulation from current parameters.
SimResult? computeSim({
  required HistoryData? hist,
  required String curFuel,
  required String newFuel,
  required double curConso,
  required double newConso,
  required double annualKm,
  required double newCost,
}) {
  if (hist == null) return null;
  final p1 = hist.currentPrices[curFuel] ??
      hist.currentPrices.values.reduce((a, b) => a < b ? a : b);
  final p2 = hist.currentPrices[newFuel] ??
      hist.currentPrices.values.reduce((a, b) => a < b ? a : b);
  final curAnn = (curConso * p1 * annualKm) / 100;
  final newAnn = (newConso * p2 * annualKm) / 100;
  final savings = curAnn - newAnn;
  double months = -1;
  if (savings > 0 && newCost > 0) months = (newCost / savings) * 12;
  return SimResult(months, savings, curAnn, newAnn);
}

/// Computes the retroactivity trajectory series for the chart.
///
/// * `projection` : constant-slope line based on **current prices**.
/// * `historique` : actual balance using **real weekly prices**.
/// * `envelopeHi` / `envelopeLo` : ±10% sensitivity band around projection.
RetroResult computeRetroSeries({
  required HistoryData? hist,
  required int? simRangeWeeks,
  required String curFuel,
  required String newFuel,
  required double curConso,
  required double newConso,
  required double annualKm,
  required double newCost,
}) {
  if (hist == null) {
    return (
      projection: const [],
      historique: const [],
      envelopeHi: const [],
      envelopeLo: const [],
      weeks: 0,
      projBreakEvenWeek: null,
      histBreakEvenWeek: null,
      cumulEnd: 0,
      monthlyAvg: 0,
      maxDivergence: 0,
    );
  }
  final n = simRangeWeeks == null
      ? hist.history.length
      : simRangeWeeks.clamp(0, hist.history.length);
  final weeks = n < 2 ? 2 : n;

  // 1) Projection aux prix actuels.
  final p1Now = hist.currentPrices[curFuel] ??
      hist.currentPrices.values.reduce((a, b) => a < b ? a : b);
  final p2Now = hist.currentPrices[newFuel] ??
      hist.currentPrices.values.reduce((a, b) => a < b ? a : b);
  final curAnn = (curConso * p1Now * annualKm) / 100;
  final newAnn = (newConso * p2Now * annualKm) / 100;
  final weeklySavings = (curAnn - newAnn) / 52;

  // Sensitivity envelope: ±10 % on both fuel prices.
  final curAnnHi = (curConso * p1Now * 1.10 * annualKm) / 100;
  final newAnnHi = (newConso * p2Now * 1.10 * annualKm) / 100;
  final curAnnLo = (curConso * p1Now * 0.90 * annualKm) / 100;
  final newAnnLo = (newConso * p2Now * 0.90 * annualKm) / 100;
  // Best case: current fuel goes up, new fuel goes down → max savings.
  final weeklyHi = (curAnnHi - newAnnLo) / 52;
  // Worst case: current fuel goes down, new fuel goes up → min savings.
  final weeklyLo = (curAnnLo - newAnnHi) / 52;

  final projection = <FlSpot>[];
  final envelopeHi = <FlSpot>[];
  final envelopeLo = <FlSpot>[];
  int? projBreakEvenWeek;
  for (int i = 0; i < weeks; i++) {
    final y = -newCost + i * weeklySavings;
    projection.add(FlSpot(i.toDouble(), y));
    envelopeHi.add(FlSpot(i.toDouble(), -newCost + i * weeklyHi));
    envelopeLo.add(FlSpot(i.toDouble(), -newCost + i * weeklyLo));
    if (projBreakEvenWeek == null && y >= 0) projBreakEvenWeek = i;
  }

  // 2) Historique réel.
  final realSlice = hist.history.sublist(hist.history.length - n);
  final kmWeek = annualKm / 52;
  final historique = <FlSpot>[];
  double cum = -newCost;
  int? histBreakEvenWeek;
  double maxDiv = 0;
  for (int i = 0; i < realSlice.length; i++) {
    final w = realSlice[i];
    final p1 = w.prices[curFuel] ?? p1Now;
    final p2 = w.prices[newFuel] ?? p2Now;
    final costCur = kmWeek * (curConso / 100) * p1;
    final costNew = kmWeek * (newConso / 100) * p2;
    cum += (costCur - costNew);
    historique.add(FlSpot(i.toDouble(), cum));
    if (histBreakEvenWeek == null && cum >= 0) histBreakEvenWeek = i;
    // Track max divergence between projection and historique.
    if (i < projection.length) {
      final div = (cum - projection[i].y).abs();
      if (div > maxDiv) maxDiv = div;
    }
  }

  final cumulEnd =
      historique.isNotEmpty ? historique.last.y : projection.last.y;
  final monthlyAvg =
      weeks > 0 ? (cumulEnd + newCost) / (weeks / 4.33) : 0.0;

  return (
    projection: projection,
    historique: historique,
    envelopeHi: envelopeHi,
    envelopeLo: envelopeLo,
    weeks: weeks,
    projBreakEvenWeek: projBreakEvenWeek,
    histBreakEvenWeek: histBreakEvenWeek,
    cumulEnd: cumulEnd,
    monthlyAvg: monthlyAvg,
    maxDivergence: maxDiv,
  );
}

/// Formats a week count as "X ans Y mois".
String fmtWeeksHuman(int w) {
  final y = w ~/ 52;
  final m = ((w % 52) / 4.33).round();
  if (y == 0) return '$m mois';
  if (m == 0) return '$y an${y > 1 ? 's' : ''}';
  return '$y an${y > 1 ? 's' : ''} $m mois';
}

/// Formats a euro amount (compact form for large values).
String fmtEuro(double v) {
  final abs = v.abs();
  if (abs >= 1000) {
    return '${v < 0 ? '-' : ''}${(abs / 1000).toStringAsFixed(abs >= 10000 ? 0 : 1)}k€';
  }
  return '${v.toStringAsFixed(0)}€';
}

/// Returns the eco-score label comparing consumption to fleet average.
String ecoLabel(double conso, double fleetAverage) {
  final diff = ((conso - fleetAverage) / fleetAverage) * 100;
  if (diff > 15) {
    return '↳ Surconsomme de ${diff.toStringAsFixed(0)}% (moy ${fleetAverage.toStringAsFixed(1)}L)';
  }
  if (diff < -15) {
    return '↳ Très économe (${diff.abs().toStringAsFixed(0)}% sous la moy.)';
  }
  return '↳ Dans la moyenne';
}

/// Returns the consumption diff percentage vs fleet average.
///
/// Positive = overconsumption, negative = economical.
/// Use this to pick the appropriate UI color.
double ecoDiffPercent(double conso, double fleetAverage) {
  return ((conso - fleetAverage) / fleetAverage) * 100;
}
