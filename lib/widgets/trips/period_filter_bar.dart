import 'package:flutter/material.dart';
import '../../app_theme.dart';
import 'trip_period.dart';

class PeriodFilterBar extends StatelessWidget {
  final TripPeriod selected;
  final ValueChanged<TripPeriod> onChanged;

  const PeriodFilterBar({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
        children: TripPeriod.values
            .map(
              (p) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text(
                    p.label,
                    style: TextStyle(
                      fontSize: 12,
                      color: selected == p ? Colors.white : context.txtMuted,
                    ),
                  ),
                  selected: selected == p,
                  onSelected: (_) => onChanged(p),
                  selectedColor: kBlue,
                  backgroundColor: context.field,
                  side: BorderSide(
                    color: selected == p ? kBlue : context.border,
                  ),
                  visualDensity: VisualDensity.compact,
                  showCheckmark: false,
                ),
              ),
            )
            .toList(),
      ),
    );
  }
}
