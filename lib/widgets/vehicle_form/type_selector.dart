import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/vehicles_store.dart';
import 'vehicle_type_ui.dart';

class VehicleTypeSelector extends StatelessWidget {
  final VehicleType selected;
  final ValueChanged<VehicleType> onChanged;

  const VehicleTypeSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (int i = 0; i < VehicleType.values.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: _TypeButton(
              type: VehicleType.values[i],
              selected: selected == VehicleType.values[i],
              onTap: () => onChanged(VehicleType.values[i]),
            ),
          ),
        ],
      ],
    );
  }
}

class _TypeButton extends StatelessWidget {
  final VehicleType type;
  final bool selected;
  final VoidCallback onTap;

  const _TypeButton({
    required this.type,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = type.color;
    final l10n = AppL10n.of(context);
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: selected ? color : context.field,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? color : context.border,
            width: selected ? 1.5 : 1.0,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: color.withAlpha(80),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              type.icon,
              size: 24,
              color: selected ? Colors.white : context.txtMuted,
            ),
            const SizedBox(height: 4),
            Text(
              type.localizedLabel(l10n),
              style: TextStyle(
                fontSize: 10,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                color: selected ? Colors.white : context.txtMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
