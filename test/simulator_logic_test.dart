import 'package:pleingaz/constants.dart';
import 'package:pleingaz/services/simulator_logic.dart';
import 'package:flutter_test/flutter_test.dart';

HistoryData _makeHist({int weeks = 4, double p1 = 1.8, double p2 = 0.9}) {
  final history = List.generate(
    weeks,
    (i) => WeekPoint('W$i', {'Gazole': p1, 'E85': p2}),
  );
  return HistoryData(history, {'Gazole': p1, 'E85': p2});
}

void main() {
  // ────────────────────────────────────────────────────────────
  // computeSim
  // ────────────────────────────────────────────────────────────
  group('computeSim', () {
    test('retourne null quand hist est null', () {
      final r = computeSim(
        hist: null,
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 7,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
      );
      expect(r, isNull);
    });

    test('calcule correctement curAnnual et newAnnual', () {
      // curAnn = 7 * 1.80 * 15000 / 100 = 1890
      // newAnn = 10 * 0.90 * 15000 / 100 = 1350
      final r = computeSim(
        hist: _makeHist(),
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 7,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
      )!;
      expect(r.curAnnual, closeTo(1890, 0.01));
      expect(r.newAnnual, closeTo(1350, 0.01));
    });

    test('calcule le nombre de mois d\'amortissement', () {
      // savings = 540 €/an → months = 5000 / 540 * 12 ≈ 111.1
      final r = computeSim(
        hist: _makeHist(),
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 7,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
      )!;
      expect(r.months, closeTo((5000 / 540) * 12, 0.01));
    });

    test('months == -1 quand l\'économie est négative', () {
      // newFuel plus cher à l'usage
      final r = computeSim(
        hist: _makeHist(p1: 1.0, p2: 2.0),
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 6,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
      )!;
      expect(r.months, equals(-1));
    });

    test('months == 0 quand investissement net nul (rentable immédiat)', () {
      // newCost == 0 et pas de coûts annexes → netInvest == 0, savings > 0.
      final r = computeSim(
        hist: _makeHist(),
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 7,
        newConso: 10,
        annualKm: 15000,
        newCost: 0,
      )!;
      expect(r.months, equals(0));
    });

    test('netInvest = achat + ponctuels - revente', () {
      final r = computeSim(
        hist: _makeHist(),
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 7,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
        extras: (
          curServicingPerYear: 0,
          newServicingPerYear: 0,
          oneShotCosts: 800,
          resaleValue: 2000,
          elecPrice: kDefaultElecPrice,
          trend: false,
        ),
      )!;
      expect(r.netInvest, closeTo(5000 + 800 - 2000, 0.01));
    });

    test('savings totale intègre le delta entretien/assurance', () {
      // fuel savings = 540 ; delta servicing = 600 - 200 = 400 → savings = 940
      final r = computeSim(
        hist: _makeHist(),
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 7,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
        extras: (
          curServicingPerYear: 600,
          newServicingPerYear: 200,
          oneShotCosts: 0,
          resaleValue: 0,
          elecPrice: kDefaultElecPrice,
          trend: false,
        ),
      )!;
      expect(r.fuelSavings, closeTo(540, 0.01));
      expect(r.savings, closeTo(940, 0.01));
    });

    test('co2Saved positif quand la cible pollue moins', () {
      // Gazole (2.51) vs E85 (1.06) → CO2 évité positif
      final r = computeSim(
        hist: _makeHist(),
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 7,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
      )!;
      expect(r.co2Saved, greaterThan(0));
    });

    test('savings = curAnnual - newAnnual', () {
      final r = computeSim(
        hist: _makeHist(),
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 7,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
      )!;
      expect(r.savings, closeTo(r.curAnnual - r.newAnnual, 0.01));
    });
  });

  // ────────────────────────────────────────────────────────────
  // fmtWeeksHuman
  // ────────────────────────────────────────────────────────────
  group('fmtWeeksHuman', () {
    test('0 semaines → "0 mois"', () => expect(fmtWeeksHuman(0), '0 mois'));
    test('4 semaines → "1 mois"', () => expect(fmtWeeksHuman(4), '1 mois'));
    test('26 semaines → "6 mois"', () => expect(fmtWeeksHuman(26), '6 mois'));
    test('52 semaines → "1 an"', () => expect(fmtWeeksHuman(52), '1 an'));
    test('104 semaines → "2 ans"', () => expect(fmtWeeksHuman(104), '2 ans'));
    test('56 semaines → "1 an 1 mois"', () {
      expect(fmtWeeksHuman(56), '1 an 1 mois');
    });
    test('156 semaines → "3 ans"', () => expect(fmtWeeksHuman(156), '3 ans'));
  });

  // ────────────────────────────────────────────────────────────
  // fmtEuro
  // ────────────────────────────────────────────────────────────
  group('fmtEuro', () {
    test('0 → "0€"', () => expect(fmtEuro(0), '0€'));
    test('250 → "250€"', () => expect(fmtEuro(250), '250€'));
    test('999 → "999€"', () => expect(fmtEuro(999), '999€'));
    test('1000 → "1.0k€"', () => expect(fmtEuro(1000), '1.0k€'));
    test('5500 → "5.5k€"', () => expect(fmtEuro(5500), '5.5k€'));
    test(
      '10000 → "10k€" (sans décimale)',
      () => expect(fmtEuro(10000), '10k€'),
    );
    test('25000 → "25k€"', () => expect(fmtEuro(25000), '25k€'));
    test('-250 → "-250€"', () => expect(fmtEuro(-250), '-250€'));
    test('-1500 → "-1.5k€"', () => expect(fmtEuro(-1500), '-1.5k€'));
  });

  // ────────────────────────────────────────────────────────────
  // ecoLabel
  // ────────────────────────────────────────────────────────────
  group('ecoLabel', () {
    test('+20% au-dessus → Surconsomme', () {
      // 6.5 * 1.20 = 7.8
      expect(ecoLabel(7.8, 6.5), contains('Surconsomme'));
    });

    test('-20% en dessous → Très économe', () {
      // 6.5 * 0.80 = 5.2
      expect(ecoLabel(5.2, 6.5), contains('Très économe'));
    });

    test('identique → Dans la moyenne', () {
      expect(ecoLabel(6.5, 6.5), contains('Dans la moyenne'));
    });

    test('+10% → Dans la moyenne', () {
      expect(ecoLabel(6.5 * 1.10, 6.5), contains('Dans la moyenne'));
    });

    test('exactement +15% → Dans la moyenne (limite exclue)', () {
      // diff == 15 → condition est > 15, donc reste dans la moyenne
      expect(ecoLabel(6.5 * 1.15, 6.5), contains('Dans la moyenne'));
    });

    test('exactement -14% → Dans la moyenne', () {
      // -14% est clairement dans la zone neutre (condition : < -15)
      expect(ecoLabel(6.5 * 0.86, 6.5), contains('Dans la moyenne'));
    });

    test('label Surconsomme inclut le pourcentage et la moy', () {
      final label = ecoLabel(8.0, 6.5);
      expect(label, contains('%'));
      expect(label, contains('moy'));
    });

    test('label Très économe inclut le pourcentage', () {
      final label = ecoLabel(5.0, 6.5);
      expect(label, contains('%'));
    });
  });

  // ────────────────────────────────────────────────────────────
  // ecoDiffPercent
  // ────────────────────────────────────────────────────────────
  group('ecoDiffPercent', () {
    test('même conso → 0%', () {
      expect(ecoDiffPercent(6.5, 6.5), closeTo(0, 0.001));
    });

    test('10L vs 8L → +25%', () {
      expect(ecoDiffPercent(10, 8), closeTo(25, 0.001));
    });

    test('6L vs 8L → -25%', () {
      expect(ecoDiffPercent(6, 8), closeTo(-25, 0.001));
    });

    test('valeur positive = surconsommation', () {
      expect(ecoDiffPercent(7.0, 6.5), greaterThan(0));
    });

    test('valeur négative = économe', () {
      expect(ecoDiffPercent(6.0, 6.5), lessThan(0));
    });
  });

  // ────────────────────────────────────────────────────────────
  // computeRetroSeries
  // ────────────────────────────────────────────────────────────
  group('computeRetroSeries', () {
    test('retourne des séries vides si hist est null', () {
      final r = computeRetroSeries(
        hist: null,
        simRangeWeeks: null,
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 7,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
      );
      expect(r.projection, isEmpty);
      expect(r.historique, isEmpty);
      expect(r.envelopeHi, isEmpty);
      expect(r.envelopeLo, isEmpty);
      expect(r.weeks, 0);
    });

    test('projection[0].y == -newCost (départ = coût du véhicule)', () {
      final r = computeRetroSeries(
        hist: _makeHist(weeks: 10),
        simRangeWeeks: null,
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 7,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
      );
      expect(r.projection.first.y, closeTo(-5000, 0.01));
    });

    test('envelopeHi >= projection >= envelopeLo en chaque point', () {
      final r = computeRetroSeries(
        hist: _makeHist(weeks: 10),
        simRangeWeeks: null,
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 7,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
      );
      for (int i = 0; i < r.projection.length; i++) {
        expect(
          r.envelopeHi[i].y,
          greaterThanOrEqualTo(r.projection[i].y - 0.001),
          reason: 'envelopeHi doit être >= projection à i=$i',
        );
        expect(
          r.envelopeLo[i].y,
          lessThanOrEqualTo(r.projection[i].y + 0.001),
          reason: 'envelopeLo doit être <= projection à i=$i',
        );
      }
    });

    test('projBreakEvenWeek est null quand les économies sont négatives', () {
      // Nouveau carburant plus cher → jamais amorti
      final r = computeRetroSeries(
        hist: _makeHist(weeks: 10, p1: 1.0, p2: 2.0),
        simRangeWeeks: null,
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 6,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
      );
      expect(r.projBreakEvenWeek, isNull);
    });

    test('simRangeWeeks limite la longueur de historique', () {
      final r = computeRetroSeries(
        hist: _makeHist(weeks: 20),
        simRangeWeeks: 5,
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 7,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
      );
      expect(r.historique.length, 5);
    });

    test('historique a la même longueur que l\'historique complet', () {
      final r = computeRetroSeries(
        hist: _makeHist(weeks: 8),
        simRangeWeeks: null,
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 7,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
      );
      expect(r.historique.length, 8);
    });

    test('les coordonnées x sont des entiers croissants (0, 1, 2, ...)', () {
      final r = computeRetroSeries(
        hist: _makeHist(weeks: 5),
        simRangeWeeks: null,
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 7,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
      );
      for (int i = 0; i < r.projection.length; i++) {
        expect(r.projection[i].x, closeTo(i.toDouble(), 0.001));
      }
    });

    test('maxDivergence est non-négatif', () {
      final r = computeRetroSeries(
        hist: _makeHist(weeks: 10),
        simRangeWeeks: null,
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 7,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
      );
      expect(r.maxDivergence, greaterThanOrEqualTo(0));
    });

    test('cumulEnd = dernière valeur de historique', () {
      final r = computeRetroSeries(
        hist: _makeHist(weeks: 8),
        simRangeWeeks: null,
        curFuel: 'Gazole',
        newFuel: 'E85',
        curConso: 7,
        newConso: 10,
        annualKm: 15000,
        newCost: 5000,
      );
      expect(r.cumulEnd, closeTo(r.historique.last.y, 0.001));
    });
  });
}
