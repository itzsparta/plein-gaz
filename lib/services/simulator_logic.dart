import 'dart:math' as math;
import 'package:fl_chart/fl_chart.dart';
import '../constants.dart';

// ---------------------------------------------------------------------------
// Domain constants (emissions, E85, electricity)
// ---------------------------------------------------------------------------

/// CO2 emitted per litre burned (kg CO2 / L, tank-to-wheel).
/// E85 only counts the fossil share (~ 1/3 essence), d'où la valeur basse.
const fuelCo2PerLitre = <String, double>{
  Fuels.gazole: 2.51,
  Fuels.sp95: 2.28,
  Fuels.e10: 2.21,
  Fuels.sp98: 2.28,
  Fuels.e85: 1.06,
};

/// CO2 du kWh électrique (mix France, kg CO2 / kWh).
const kElectricityCo2PerKwh = 0.06;

/// Surconsommation E85 vs moteur essence équivalent (+25 %).
const kE85OverconsumptionFactor = 1.25;

/// Prix électricité par défaut (€/kWh) — recharge domicile heures pleines.
const kDefaultElecPrice = 0.20;

// ---------------------------------------------------------------------------
// Advanced inputs (TCO, EV, trend) bundled to avoid param explosion
// ---------------------------------------------------------------------------

/// Coûts annexes + options de modélisation partagés par [computeSim] et
/// [computeRetroSeries].
typedef SimExtras = ({
  /// Entretien + assurance annuels du véhicule actuel (€/an).
  double curServicingPerYear,

  /// Entretien + assurance annuels du véhicule cible (€/an).
  double newServicingPerYear,

  /// Coûts ponctuels à l'achat de la cible : malus + carte grise + kit (€).
  double oneShotCosts,

  /// Valeur de revente du véhicule actuel, déduite de l'investissement (€).
  double resaleValue,

  /// Prix de l'électricité (€/kWh), utilisé quand un carburant = Electricite.
  double elecPrice,

  /// Si vrai, la projection suit la tendance historique des prix (régression)
  /// au lieu de geler les prix actuels.
  bool trend,
});

const SimExtras kDefaultExtras = (
  curServicingPerYear: 0,
  newServicingPerYear: 0,
  oneShotCosts: 0,
  resaleValue: 0,
  elecPrice: kDefaultElecPrice,
  trend: false,
);

// ---------------------------------------------------------------------------
// Results
// ---------------------------------------------------------------------------

/// Result of the amortization simulation.
class SimResult {
  /// Mois pour rentabiliser l'investissement net. `-1` si non rentable.
  final double months;

  /// Économie annuelle TOTALE (carburant + entretien/assurance). €/an.
  final double savings;

  /// Économie annuelle carburant seul (legacy, conservé pour l'affichage). €/an.
  final double fuelSavings;

  /// Budget carburant annuel actuel / cible. €/an.
  final double curAnnual;
  final double newAnnual;

  /// Coût annuel TOTAL (carburant + annexes). €/an.
  final double curAnnualTotal;
  final double newAnnualTotal;

  /// Investissement net = achat + ponctuels − revente. €.
  final double netInvest;

  /// Émissions CO2 annuelles actuelles / cible. kg/an.
  final double co2Current;
  final double co2New;

  const SimResult({
    required this.months,
    required this.savings,
    required this.fuelSavings,
    required this.curAnnual,
    required this.newAnnual,
    required this.curAnnualTotal,
    required this.newAnnualTotal,
    required this.netInvest,
    required this.co2Current,
    required this.co2New,
  });

  /// CO2 évité par an (positif = la cible pollue moins). kg/an.
  double get co2Saved => co2Current - co2New;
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

  /// Volatilité relative historique utilisée pour l'enveloppe (ex. 0.10 = ±10 %).
  double volPct,
});

// ---------------------------------------------------------------------------
// Price helpers (empty-map safe, EV aware)
// ---------------------------------------------------------------------------

/// Résout le prix d'un carburant. Pour l'électricité, renvoie [elecPrice].
/// Ne lève jamais d'exception même si [prices] est vide.
double _resolvePrice(
  String fuel,
  Map<String, double> prices,
  double elecPrice,
) {
  if (fuel == Fuels.electricite) return elecPrice;
  final p = prices[fuel];
  if (p != null) return p;
  if (prices.isEmpty) return 0;
  return prices.values.reduce((a, b) => a < b ? a : b);
}

/// CO2 par unité de carburant (kg/L, ou kg/kWh pour l'électricité).
double _co2PerUnit(String fuel) {
  if (fuel == Fuels.electricite) return kElectricityCo2PerKwh;
  return fuelCo2PerLitre[fuel] ?? 2.3;
}

/// Pente de prix par semaine (régression linéaire moindres carrés).
double _slopePerWeek(List<WeekPoint> hist, String fuel) {
  double n = 0, sx = 0, sy = 0, sxy = 0, sxx = 0;
  for (int i = 0; i < hist.length; i++) {
    final v = hist[i].prices[fuel];
    if (v == null) continue;
    n++;
    sx += i;
    sy += v;
    sxy += i * v;
    sxx += i * i;
  }
  if (n < 2) return 0;
  final d = n * sxx - sx * sx;
  if (d == 0) return 0;
  return (n * sxy - sx * sy) / d;
}

/// Volatilité relative (écart-type / moyenne) des prix historiques d'un carburant.
double _relVol(List<WeekPoint> hist, String fuel) {
  final xs = <double>[];
  for (final w in hist) {
    final v = w.prices[fuel];
    if (v != null) xs.add(v);
  }
  if (xs.length < 2) return 0;
  final mean = xs.reduce((a, b) => a + b) / xs.length;
  if (mean == 0) return 0;
  double s = 0;
  for (final x in xs) {
    s += (x - mean) * (x - mean);
  }
  final sd = math.sqrt(s / xs.length);
  return sd / mean;
}

// ---------------------------------------------------------------------------
// Core simulation
// ---------------------------------------------------------------------------

/// Computes the basic amortization simulation from current parameters.
SimResult? computeSim({
  required HistoryData? hist,
  required String curFuel,
  required String newFuel,
  required double curConso,
  required double newConso,
  required double annualKm,
  required double newCost,
  SimExtras extras = kDefaultExtras,
}) {
  if (hist == null) return null;
  final p1 = _resolvePrice(curFuel, hist.currentPrices, extras.elecPrice);
  final p2 = _resolvePrice(newFuel, hist.currentPrices, extras.elecPrice);

  final curAnn = (curConso * p1 * annualKm) / 100;
  final newAnn = (newConso * p2 * annualKm) / 100;
  final fuelSavings = curAnn - newAnn;

  final curTotal = curAnn + extras.curServicingPerYear;
  final newTotal = newAnn + extras.newServicingPerYear;
  final savings = curTotal - newTotal;

  final netInvest = newCost + extras.oneShotCosts - extras.resaleValue;

  double months = -1;
  if (savings > 0) {
    months = netInvest <= 0 ? 0 : (netInvest / savings) * 12;
  }

  final co2Cur = (curConso / 100) * annualKm * _co2PerUnit(curFuel);
  final co2New = (newConso / 100) * annualKm * _co2PerUnit(newFuel);

  return SimResult(
    months: months,
    savings: savings,
    fuelSavings: fuelSavings,
    curAnnual: curAnn,
    newAnnual: newAnn,
    curAnnualTotal: curTotal,
    newAnnualTotal: newTotal,
    netInvest: netInvest,
    co2Current: co2Cur,
    co2New: co2New,
  );
}

/// Computes the retroactivity trajectory series for the chart.
///
/// * `projection` : ligne aux **prix actuels** (ou suivant la tendance si
///   `extras.trend`), incluant le delta entretien/assurance.
/// * `historique` : solde réel aux **prix hebdo réels**.
/// * `envelopeHi` / `envelopeLo` : bande de sensibilité fondée sur la
///   **volatilité historique réelle** (`volPct`), pas un ±10 % arbitraire.
RetroResult computeRetroSeries({
  required HistoryData? hist,
  required int? simRangeWeeks,
  required String curFuel,
  required String newFuel,
  required double curConso,
  required double newConso,
  required double annualKm,
  required double newCost,
  SimExtras extras = kDefaultExtras,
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
      volPct: 0,
    );
  }
  final n = simRangeWeeks == null
      ? hist.history.length
      : simRangeWeeks.clamp(0, hist.history.length);
  final weeks = n < 2 ? 2 : n;

  final p1Now = _resolvePrice(curFuel, hist.currentPrices, extras.elecPrice);
  final p2Now = _resolvePrice(newFuel, hist.currentPrices, extras.elecPrice);

  final netInvest = newCost + extras.oneShotCosts - extras.resaleValue;
  final kmWeek = annualKm / 52;
  final weeklyServDelta =
      (extras.curServicingPerYear - extras.newServicingPerYear) / 52;

  // Tendance : pente €/semaine (0 si désactivé ou pas de données).
  final slopeCur = extras.trend ? _slopePerWeek(hist.history, curFuel) : 0.0;
  final slopeNew = extras.trend ? _slopePerWeek(hist.history, newFuel) : 0.0;

  // Volatilité réelle pour l'enveloppe (max des deux carburants).
  final volPct = math
      .max(_relVol(hist.history, curFuel), _relVol(hist.history, newFuel))
      .clamp(0.03, 0.40);

  final projection = <FlSpot>[];
  final envelopeHi = <FlSpot>[];
  final envelopeLo = <FlSpot>[];
  int? projBreakEvenWeek;

  double cum = -netInvest;
  double cumHi = -netInvest;
  double cumLo = -netInvest;
  for (int i = 0; i < weeks; i++) {
    projection.add(FlSpot(i.toDouble(), cum));
    envelopeHi.add(FlSpot(i.toDouble(), cumHi));
    envelopeLo.add(FlSpot(i.toDouble(), cumLo));
    if (projBreakEvenWeek == null && cum >= 0) projBreakEvenWeek = i;

    final pc = p1Now + slopeCur * i;
    final pn = p2Now + slopeNew * i;
    final wCur = kmWeek * (curConso / 100) * pc;
    final wNew = kmWeek * (newConso / 100) * pn;
    cum += (wCur - wNew) + weeklyServDelta;

    // Best case : carburant actuel cher (+vol), cible bon marché (−vol).
    final wCurHi = kmWeek * (curConso / 100) * pc * (1 + volPct);
    final wNewLo = kmWeek * (newConso / 100) * pn * (1 - volPct);
    cumHi += (wCurHi - wNewLo) + weeklyServDelta;
    // Worst case : inverse.
    final wCurLo = kmWeek * (curConso / 100) * pc * (1 - volPct);
    final wNewHi = kmWeek * (newConso / 100) * pn * (1 + volPct);
    cumLo += (wCurLo - wNewHi) + weeklyServDelta;
  }

  // Historique réel.
  final realSlice = hist.history.sublist(hist.history.length - n);
  final historique = <FlSpot>[];
  double cumH = -netInvest;
  int? histBreakEvenWeek;
  double maxDiv = 0;
  for (int i = 0; i < realSlice.length; i++) {
    final w = realSlice[i];
    final p1 = curFuel == Fuels.electricite
        ? extras.elecPrice
        : (w.prices[curFuel] ?? p1Now);
    final p2 = newFuel == Fuels.electricite
        ? extras.elecPrice
        : (w.prices[newFuel] ?? p2Now);
    final costCur = kmWeek * (curConso / 100) * p1;
    final costNew = kmWeek * (newConso / 100) * p2;
    cumH += (costCur - costNew) + weeklyServDelta;
    historique.add(FlSpot(i.toDouble(), cumH));
    if (histBreakEvenWeek == null && cumH >= 0) histBreakEvenWeek = i;
    if (i < projection.length) {
      final div = (cumH - projection[i].y).abs();
      if (div > maxDiv) maxDiv = div;
    }
  }

  final cumulEnd = historique.isNotEmpty
      ? historique.last.y
      : projection.last.y;
  final monthlyAvg = weeks >= 4 ? (cumulEnd + netInvest) / (weeks / 4.33) : 0.0;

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
    volPct: volPct.toDouble(),
  );
}

// ---------------------------------------------------------------------------
// Formatting helpers
// ---------------------------------------------------------------------------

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

/// Formats a CO2 mass (kg, or t for large values).
String fmtCo2(double kg) {
  final abs = kg.abs();
  if (abs >= 1000) {
    return '${kg < 0 ? '-' : ''}${(abs / 1000).toStringAsFixed(1)} t';
  }
  return '${kg.toStringAsFixed(0)} kg';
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
