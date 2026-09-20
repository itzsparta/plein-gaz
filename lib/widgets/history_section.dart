import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../app_theme.dart';
import '../constants.dart';
import 'fuel_history_chart.dart';
import 'simulation_result_card.dart'; // for rangeButtons

/// Self-contained section displaying historical fuel prices.
///
/// Owns the range-filter and per-fuel visibility toggle state;
/// [hist] is provided by the parent (which handles loading).
class HistorySectionWidget extends StatefulWidget {
  const HistorySectionWidget({super.key, required this.hist});

  final HistoryData hist;

  @override
  State<HistorySectionWidget> createState() => _HistorySectionWidgetState();
}

class _HistorySectionWidgetState extends State<HistorySectionWidget> {
  int? _rangeWeeks = 520;
  final Set<String> _visibleFuels = {...fuels};

  @override
  Widget build(BuildContext context) {
    final h = widget.hist;
    final slice = _rangeWeeks == null
        ? h.history
        : h.history.sublist(
            h.history.length - _rangeWeeks!.clamp(0, h.history.length),
          );

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.show_chart, color: kBlue),
                SizedBox(width: 8),
                Text(
                  'Analyse historique des prix',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            rangeButtons(
              context: context,
              current: _rangeWeeks,
              onSelect: (w) => setState(() => _rangeWeeks = w),
              options: const [
                ('1 An', 52),
                ('5 Ans', 260),
                ('10 Ans', 520),
                ('Max', null),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Icon(
                  Icons.touch_app_outlined,
                  size: 12,
                  color: context.txtFaint,
                ),
                const SizedBox(width: 4),
                Text(
                  'Appuyer pour filtrer',
                  style: TextStyle(fontSize: 11, color: context.txtFaint),
                ),
              ],
            ),
            const SizedBox(height: 6),
            _currentPricesGrid(h.currentPrices),
            const SizedBox(height: 12),
            SizedBox(
              height: (MediaQuery.of(context).size.height * 0.42).clamp(
                280,
                520,
              ),
              child: FuelHistoryChart(
                slice: slice,
                visibleFuels: _visibleFuels,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _currentPricesGrid(Map<String, double> cur) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: fuels.where(cur.containsKey).map((f) {
        final color = Color(fuelColors[f]!);
        final selected = _visibleFuels.contains(f);
        final tileBg = selected ? color.withValues(alpha: 0.12) : context.field;
        final tileBgSolid = selected
            ? context.composite(tileBg, context.card)
            : tileBg;
        final readableFuel = context.readableOn(color, tileBgSolid);
        return InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: () {
            HapticFeedback.selectionClick();
            setState(() {
              if (selected) {
                _visibleFuels.remove(f);
              } else {
                _visibleFuels.add(f);
              }
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: tileBg,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? color : context.border,
                width: selected ? 1.5 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? color : color.withValues(alpha: 0.3),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      f,
                      style: TextStyle(
                        fontSize: 11,
                        color: selected ? readableFuel : context.txtDim,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${cur[f]!.toStringAsFixed(3)} €',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: selected ? readableFuel : context.txtMuted,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }
}
