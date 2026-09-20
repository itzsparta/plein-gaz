// lib/widgets/filter_sheet.dart
import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../models/station.dart';

class FilterSheet extends StatefulWidget {
  final String sortFuel;
  final Map<String, double> cheapest;
  final ValueChanged<String> onFuelChanged;

  const FilterSheet({
    super.key,
    required this.sortFuel,
    required this.cheapest,
    required this.onFuelChanged,
  });

  @override
  State<FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<FilterSheet> {
  late String _sortFuel;

  @override
  void initState() {
    super.initState();
    _sortFuel = widget.sortFuel;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        12,
        16,
        16 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: context.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'FILTRES',
            style: TextStyle(
              color: context.txtDim,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),
          _fuelDropdown(context),
          if (widget.cheapest.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'MEILLEURS PRIX',
              style: TextStyle(
                color: context.txtDim,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
              ),
            ),
            const SizedBox(height: 10),
            _cheapestGrid(context),
          ],
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _fuelDropdown(BuildContext context) {
    return DropdownButtonFormField<String>(
      key: ValueKey(_sortFuel),
      initialValue: _sortFuel,
      decoration: InputDecoration(
        labelText: 'Carburant trié',
        labelStyle: TextStyle(color: context.txtDim, fontSize: 12),
        filled: true,
        fillColor: context.field,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: context.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: context.border),
        ),
      ),
      dropdownColor: context.card,
      items: stationFuelOrder
          .map(
            (f) => DropdownMenuItem(
              value: f,
              child: Text(f, style: TextStyle(color: context.txt)),
            ),
          )
          .toList(),
      onChanged: (v) {
        if (v == null) return;
        setState(() => _sortFuel = v);
        widget.onFuelChanged(v);
      },
    );
  }

  Widget _cheapestGrid(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: stationFuelOrder.where(widget.cheapest.containsKey).map((f) {
        final selected = _sortFuel == f;
        final color = Color(stationFuelColors[f] ?? 0xFFFFFFFF);
        final priceColor = context.readableOn(color, context.field);
        return GestureDetector(
          onTap: () {
            setState(() => _sortFuel = f);
            widget.onFuelChanged(f);
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: context.field,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: selected ? color : context.border,
                width: selected ? 2 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Min $f',
                  style: TextStyle(
                    color: context.txtDim,
                    fontSize: 10,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  '${widget.cheapest[f]!.toStringAsFixed(3)} €',
                  style: TextStyle(
                    color: priceColor,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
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
