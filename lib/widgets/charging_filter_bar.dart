// lib/widgets/charging_filter_bar.dart
import 'package:flutter/material.dart';

import '../app_theme.dart';

const kTierRapide = 'Rapide';
const kTierNormal = 'Normal';
const kTierLent = 'Lent';

class ChargingFilterBar extends StatelessWidget {
  final Set<String> priseFilters;
  final Set<String> puissanceFilters;
  final ValueChanged<Set<String>> onPriseChanged;
  final ValueChanged<Set<String>> onPuissanceChanged;
  final VoidCallback onReset;

  const ChargingFilterBar({
    super.key,
    required this.priseFilters,
    required this.puissanceFilters,
    required this.onPriseChanged,
    required this.onPuissanceChanged,
    required this.onReset,
  });

  static const _puissanceChips = [
    (kTierRapide, Color(0xFF22C55E)),
    (kTierNormal, Color(0xFF3B82F6)),
    (kTierLent, Color(0xFF94A3B8)),
  ];

  static const _priseChips = [
    ('T2', Color(0xFF3B82F6)),
    ('CCS', Color(0xFFF97316)),
    ('CHAdeMO', Color(0xFF8B5CF6)),
    ('EF', Color(0xFF94A3B8)),
  ];

  @override
  Widget build(BuildContext context) {
    final hasAny = priseFilters.isNotEmpty || puissanceFilters.isNotEmpty;

    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          ..._puissanceChips.map(
            (e) => _chip(
              context,
              label: e.$1,
              color: e.$2,
              icon: Icons.electric_bolt,
              active: puissanceFilters.contains(e.$1),
              onTap: () {
                final next = Set<String>.from(puissanceFilters);
                if (next.contains(e.$1)) {
                  next.remove(e.$1);
                } else {
                  next.add(e.$1);
                }
                onPuissanceChanged(next);
              },
            ),
          ),
          _separator(context),
          ..._priseChips.map(
            (e) => _chip(
              context,
              label: e.$1,
              color: e.$2,
              icon: Icons.cable,
              active: priseFilters.contains(e.$1),
              onTap: () {
                final next = Set<String>.from(priseFilters);
                if (next.contains(e.$1)) {
                  next.remove(e.$1);
                } else {
                  next.add(e.$1);
                }
                onPriseChanged(next);
              },
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 150),
            child: hasAny
                ? Row(
                    key: const ValueKey('reset'),
                    mainAxisSize: MainAxisSize.min,
                    children: [const SizedBox(width: 6), _resetChip(context)],
                  )
                : const SizedBox.shrink(key: ValueKey('no-reset')),
          ),
        ],
      ),
    );
  }

  Widget _chip(
    BuildContext context, {
    required String label,
    required Color color,
    required IconData icon,
    required bool active,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
          decoration: BoxDecoration(
            color: active ? color.withValues(alpha: 0.15) : Colors.transparent,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: active ? color.withValues(alpha: 0.5) : context.border,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 11, color: active ? color : context.txtDim),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  color: active ? color : context.txtDim,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _separator(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: Container(width: 1, color: context.border),
    );
  }

  Widget _resetChip(BuildContext context) {
    const color = Color(0xFFEF4444);
    return GestureDetector(
      onTap: onReset,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.close, size: 11, color: color),
            const SizedBox(width: 4),
            const Text(
              'Tout',
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
