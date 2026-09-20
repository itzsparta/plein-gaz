import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app_theme.dart';
import '../services/simulator_logic.dart';
import 'fuel_history_chart.dart';

/// Displays the amortization result, trajectory chart, KPIs and legend.
///
/// All state is owned by the parent; this widget only displays values and fires
/// callbacks when the user interacts with toggle chips or range buttons.
class SimulationResultCard extends StatelessWidget {
  const SimulationResultCard({
    super.key,
    required this.sim,
    required this.retro,
    required this.newCost,
    required this.curFuel,
    required this.newFuel,
    required this.currentPrices,
    required this.simRangeWeeks,
    required this.onSimRangeChanged,
    required this.visibleRetro,
    required this.onRetroToggled,
    required this.trend,
    required this.onTrendChanged,
    this.hideHero = false,
  });

  final SimResult sim;
  final RetroResult retro;
  final double newCost;
  final String curFuel;
  final String newFuel;
  final Map<String, double> currentPrices;
  final int? simRangeWeeks;
  final ValueChanged<int?> onSimRangeChanged;
  final Set<String> visibleRetro;
  final ValueChanged<String> onRetroToggled;
  final bool trend;
  final ValueChanged<bool> onTrendChanged;
  final bool hideHero;

  @override
  Widget build(BuildContext context) {
    final isNeg = sim.months < 0;
    final hasInvest = sim.netInvest > 0;
    final hasRetro =
        retro.weeks > 0 &&
        (retro.projection.isNotEmpty || retro.historique.isNotEmpty);
    final successBg = context.isDark
        ? const Color(0x2210B981)
        : const Color(0xFFD1FAE5);
    final dangerBg = context.isDark
        ? const Color(0x22EF4444)
        : const Color(0xFFFEE2E2);
    final bg = isNeg ? dangerBg : successBg;
    const successAccent = Color(0xFF10B981);
    const dangerAccent = Color(0xFFEF4444);
    final successFg = context.readableOn(successAccent, bg);
    final dangerFg = context.readableOn(dangerAccent, bg);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isNeg ? const Color(0x55EF4444) : const Color(0x5510B981),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (isNeg) ...[
            Text(
              'Opération non rentable',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: dangerFg,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Le nouveau véhicule coûterait ${sim.savings.abs().toStringAsFixed(0)} € de plus par an.',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.txtMuted, fontSize: 13),
            ),
          ] else ...[
            Text(
              hasInvest
                  ? 'Investissement rentabilisé en'
                  : 'Économies annuelles',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.txtMuted),
            ),
            const SizedBox(height: 4),
            Text(
              hasInvest
                  ? '${(sim.months / 12).floor()} ans et ${(sim.months % 12).round()} mois'
                  : '${sim.savings.toStringAsFixed(0)} € / an',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: successFg,
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 6),
            if (hasInvest)
              Text(
                'Coût total actuel : ${sim.curAnnualTotal.toStringAsFixed(0)} €/an vs cible : ${sim.newAnnualTotal.toStringAsFixed(0)} €/an (${sim.savings.toStringAsFixed(0)} € / an d\'économie)',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.txtMuted, fontSize: 12),
              ),
            if (hasRetro && hasInvest) ...[
              const SizedBox(height: 20),
              Text(
                'Trajectoire de rentabilité',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: context.txt,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: context.field.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    _legendRow(
                      context,
                      const Color(0xFF10B981),
                      'Projection',
                      'Économies estimées si les prix restent aux niveaux actuels ($curFuel à ${currentPrices[curFuel]?.toStringAsFixed(3) ?? '?'} €, $newFuel à ${currentPrices[newFuel]?.toStringAsFixed(3) ?? '?'} €).',
                    ),
                    const SizedBox(height: 6),
                    _legendRow(
                      context,
                      const Color(0xFF3B82F6),
                      'Historique réel',
                      'Économies qu\'on aurait réellement faites en utilisant les prix passés de chaque semaine sur la période.',
                    ),
                    const SizedBox(height: 6),
                    _legendRow(
                      context,
                      const Color(0xFF10B981).withValues(alpha: 0.25),
                      'Sensibilité ±${(retro.volPct * 100).toStringAsFixed(0)} %',
                      'Enveloppe fondée sur la volatilité réelle des prix observée sur l\'historique.',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              _trendToggle(context),
              const SizedBox(height: 10),
              rangeButtons(
                context: context,
                current: simRangeWeeks,
                onSelect: onSimRangeChanged,
                options: const [
                  ('1 An', 52),
                  ('5 Ans', 260),
                  ('10 Ans', 520),
                  ('Max', null),
                ],
              ),
              const SizedBox(height: 8),
              _retroToggleChips(context),
              const SizedBox(height: 12),
              SizedBox(
                height: 300,
                child: RetroTrajectoryChart(
                  retro: retro,
                  visibleRetro: visibleRetro,
                ),
              ),
              const SizedBox(height: 14),
              _kpiRow(context),
            ],
          ],
        ],
      ),
    );
  }

  Widget _trendToggle(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: () => onTrendChanged(!trend),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: context.field.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: context.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.show_chart,
              size: 16,
              color: trend ? const Color(0xFF10B981) : context.txtDim,
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Projeter selon la tendance des prix',
                style: TextStyle(fontSize: 12, color: context.txt),
              ),
            ),
            const SizedBox(width: 8),
            Switch.adaptive(
              value: trend,
              activeThumbColor: const Color(0xFF10B981),
              onChanged: onTrendChanged,
            ),
          ],
        ),
      ),
    );
  }

  Widget _retroToggleChips(BuildContext context) {
    final entries = <(String, String, Color)>[
      (
        'projection',
        trend ? 'Projection (tendance)' : 'Projection (prix actuels)',
        const Color(0xFF10B981),
      ),
      ('historique', 'Historique (prix réels)', const Color(0xFF3B82F6)),
      (
        'envelope',
        'Sensibilité ±${(retro.volPct * 100).toStringAsFixed(0)} %',
        const Color(0xFF10B981),
      ),
    ];
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      children: entries.map((e) {
        final key = e.$1;
        final label = e.$2;
        final color = e.$3;
        final selected = visibleRetro.contains(key);
        final chipBg = key == 'envelope'
            ? color.withValues(alpha: 0.10)
            : color.withValues(alpha: 0.25);
        final chipBgSolid = context.composite(chipBg, context.card);
        return FilterChip(
          label: Text(label),
          selected: selected,
          onSelected: (_) {
            HapticFeedback.selectionClick();
            onRetroToggled(key);
          },
          showCheckmark: false,
          avatar: key == 'envelope'
              ? null
              : CircleAvatar(
                  radius: 6,
                  backgroundColor: selected
                      ? color
                      : color.withValues(alpha: 0.3),
                ),
          selectedColor: chipBg,
          backgroundColor: context.field,
          labelStyle: TextStyle(
            color: selected
                ? context.readableOn(color, chipBgSolid)
                : context.txtDim,
            fontSize: 11,
          ),
          side: BorderSide(color: selected ? color : context.border, width: 1),
        );
      }).toList(),
    );
  }

  Widget _kpiRow(BuildContext context) {
    final windowLabel = simRangeWeeks == null
        ? 'max'
        : fmtWeeksHuman(simRangeWeeks!);
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        _kpiTile(
          context,
          'Solde à $windowLabel',
          fmtEuro(retro.cumulEnd),
          retro.cumulEnd >= 0
              ? const Color(0xFF10B981)
              : const Color(0xFFEF4444),
        ),
        _kpiTile(
          context,
          'Éco. / mois',
          '${retro.monthlyAvg.toStringAsFixed(0)} €',
          retro.monthlyAvg >= 0
              ? const Color(0xFF10B981)
              : const Color(0xFFEF4444),
        ),
        if (retro.maxDivergence > 0)
          _kpiTile(
            context,
            'Écart max proj./réel',
            fmtEuro(retro.maxDivergence),
            const Color(0xFFF59E0B),
          ),
        _kpiTile(
          context,
          'CO₂ évité / an',
          fmtCo2(sim.co2Saved),
          sim.co2Saved >= 0 ? const Color(0xFF10B981) : const Color(0xFFEF4444),
        ),
        _kpiTile(
          context,
          'TCO $windowLabel',
          '${fmtEuro(sim.curAnnualTotal * _windowYears)} → ${fmtEuro(sim.newAnnualTotal * _windowYears + sim.netInvest)}',
          const Color(0xFF3B82F6),
        ),
      ],
    );
  }

  /// Durée de la fenêtre en années (pour le calcul du TCO cumulé).
  double get _windowYears => retro.weeks / 52;
}

// ---------------------------------------------------------------------------
// Shared helpers
// ---------------------------------------------------------------------------

Widget _legendRow(
  BuildContext context,
  Color color,
  String title,
  String description,
) {
  return Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Container(
        width: 10,
        height: 10,
        margin: const EdgeInsets.only(top: 3),
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 8),
      Expanded(
        child: RichText(
          text: TextSpan(
            style: TextStyle(fontSize: 11, color: context.txtDim, height: 1.35),
            children: [
              TextSpan(
                text: '$title : ',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: context.txt,
                ),
              ),
              TextSpan(text: description),
            ],
          ),
        ),
      ),
    ],
  );
}

Widget _kpiTile(
  BuildContext context,
  String label,
  String value,
  Color accent,
) {
  return Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: context.field.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: context.border),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: TextStyle(color: context.txtDim, fontSize: 10)),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            color: context.readableOn(accent, context.card),
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    ),
  );
}

/// Range-button row shared between the history section and the result card.
Widget rangeButtons({
  required BuildContext context,
  required int? current,
  required ValueChanged<int?> onSelect,
  required List<(String, int?)> options,
}) {
  return Wrap(
    spacing: 6,
    runSpacing: 6,
    alignment: WrapAlignment.center,
    children: options.map((o) {
      final selected = current == o.$2;
      return ChoiceChip(
        label: Text(o.$1),
        selected: selected,
        onSelected: (_) {
          HapticFeedback.selectionClick();
          onSelect(o.$2);
        },
        selectedColor: const Color(0xFF3B82F6),
        backgroundColor: context.field,
        labelStyle: TextStyle(
          color: selected
              ? context.onColor(const Color(0xFF3B82F6))
              : context.txtDim,
          fontSize: 12,
        ),
        side: BorderSide(color: context.border),
      );
    }).toList(),
  );
}
