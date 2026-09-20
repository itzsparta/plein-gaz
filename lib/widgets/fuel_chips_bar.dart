import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../models/station.dart';

/// Horizontal scrolling row of fuel-type filter chips with cheapest price.
class FuelChipsBar extends StatelessWidget {
  final String sortFuel;
  final Map<String, double> cheapest;
  final ValueChanged<String> onFuelChanged;

  const FuelChipsBar({
    super.key,
    required this.sortFuel,
    required this.cheapest,
    required this.onFuelChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: Row(
        children: stationFuelOrder.map((f) {
          final selected = sortFuel == f;
          final color = Color(stationFuelColors[f] ?? 0xFF3B82F6);
          final minPrice = cheapest[f];
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: GestureDetector(
              onTap: () => onFuelChanged(f),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? color.withValues(alpha: 0.15)
                      : context.field,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: selected ? color : context.border,
                    width: selected ? 1.5 : 1,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      f,
                      style: TextStyle(
                        color: selected
                            ? context.readableOn(color, context.field)
                            : context.txtMuted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (minPrice != null) ...[
                      const SizedBox(width: 5),
                      Text(
                        minPrice.toStringAsFixed(3),
                        style: TextStyle(
                          color: selected
                              ? context
                                    .readableOn(color, context.field)
                                    .withValues(alpha: 0.75)
                              : context.txtFaint,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
