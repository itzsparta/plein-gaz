import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants.dart';
import '../app_theme.dart';
import '../models/vehicles_store.dart';
import '../services/simulator_logic.dart';

/// Form containing the vehicle selectors and numeric inputs for the simulator.
///
/// All state is owned by the parent; this widget only displays values and fires
/// callbacks ([ValueChanged]) when the user interacts with a field.
class SimulatorForm extends StatelessWidget {
  const SimulatorForm({
    super.key,
    required this.catalog,
    required this.kmCtrl,
    required this.onAnnualKmChanged,
    required this.curVehicle,
    required this.onCurVehicleChanged,
    required this.curFuel,
    required this.curConsoCtrl,
    required this.onCurFuelChanged,
    required this.onCurConsoChanged,
    required this.newVehicle,
    required this.onNewVehicleChanged,
    required this.newFuel,
    required this.newConsoCtrl,
    required this.onNewFuelChanged,
    required this.onNewConsoChanged,
    required this.newCostCtrl,
    required this.onNewCostChanged,
    this.curFromProfile = false,
  });

  final VehicleCatalog catalog;

  final TextEditingController kmCtrl;
  final ValueChanged<double> onAnnualKmChanged;

  final Vehicle? curVehicle;
  final ValueChanged<Vehicle> onCurVehicleChanged;
  final String curFuel;
  final TextEditingController curConsoCtrl;
  final ValueChanged<String> onCurFuelChanged;
  final ValueChanged<double> onCurConsoChanged;

  final Vehicle? newVehicle;
  final ValueChanged<Vehicle> onNewVehicleChanged;
  final String newFuel;
  final TextEditingController newConsoCtrl;
  final ValueChanged<String> onNewFuelChanged;
  final ValueChanged<double> onNewConsoChanged;
  final TextEditingController newCostCtrl;
  final ValueChanged<double> onNewCostChanged;
  final bool curFromProfile;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _labeledField(
          context,
          'Kilométrage annuel (km)',
          TextField(
            controller: kmCtrl,
            keyboardType: TextInputType.number,
            decoration: _fieldDec(context),
            onChanged: (s) {
              final n = double.tryParse(s);
              if (n != null) onAnnualKmChanged(n);
            },
          ),
        ),
        const SizedBox(height: 20),
        _CarCard(
          title: 'Voiture actuelle',
          titleColor: context.txt,
          catalog: catalog,
          vehicle: curVehicle,
          onVehicleChanged: onCurVehicleChanged,
          fuel: curFuel,
          consoCtrl: curConsoCtrl,
          onFuel: onCurFuelChanged,
          onConso: onCurConsoChanged,
          costCtrl: null,
          onCost: null,
          fromProfile: curFromProfile,
        ),
        const SizedBox(height: 16),
        _CarCard(
          title: 'Voiture cible',
          titleColor:
              context.readableOn(const Color(0xFF10B981), context.field),
          catalog: catalog,
          vehicle: newVehicle,
          onVehicleChanged: onNewVehicleChanged,
          fuel: newFuel,
          consoCtrl: newConsoCtrl,
          onFuel: onNewFuelChanged,
          onConso: onNewConsoChanged,
          costCtrl: newCostCtrl,
          onCost: onNewCostChanged,
        ),
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Private helpers
// ---------------------------------------------------------------------------

class _CarCard extends StatefulWidget {
  const _CarCard({
    required this.title,
    required this.titleColor,
    required this.catalog,
    required this.vehicle,
    required this.onVehicleChanged,
    required this.fuel,
    required this.consoCtrl,
    required this.onFuel,
    required this.onConso,
    required this.costCtrl,
    required this.onCost,
    this.fromProfile = false,
  });

  final String title;
  final Color titleColor;
  final VehicleCatalog catalog;
  final Vehicle? vehicle;
  final ValueChanged<Vehicle> onVehicleChanged;
  final String fuel;
  final TextEditingController consoCtrl;
  final ValueChanged<String> onFuel;
  final ValueChanged<double> onConso;
  final TextEditingController? costCtrl;
  final ValueChanged<double>? onCost;
  final bool fromProfile;

  @override
  State<_CarCard> createState() => _CarCardState();
}

class _CarCardState extends State<_CarCard> {
  String? _selMarque;
  String? _selModele;
  String? _selVersion;

  @override
  void initState() {
    super.initState();
    _selMarque = widget.vehicle?.marque;
    _selModele = widget.vehicle?.modele;
    _selVersion = widget.vehicle?.version;
  }

  @override
  void didUpdateWidget(_CarCard old) {
    super.didUpdateWidget(old);
    if (widget.vehicle != old.vehicle) {
      _selMarque = widget.vehicle?.marque;
      _selModele = widget.vehicle?.modele;
      _selVersion = widget.vehicle?.version;
    }
  }

  void _onMarque(String? v) {
    setState(() {
      _selMarque = v;
      _selModele = null;
      _selVersion = null;
    });
  }

  void _onModele(String? v) {
    setState(() {
      _selModele = v;
      _selVersion = null;
    });
  }

  void _onVersion(String? v) {
    setState(() => _selVersion = v);
    if (v != null && _selMarque != null && _selModele != null) {
      final entry =
          widget.catalog.data[_selMarque]?[_selModele]?[v];
      final conso = entry?.conso;
      final fuelFromCatalog = entry?.fuel ?? widget.fuel;
      final veh = Vehicle(
        id: '${_selMarque}_${_selModele}_$v',
        name: '$_selMarque $_selModele',
        fuel: fuelFromCatalog,
        marque: _selMarque,
        modele: _selModele,
        version: v,
        conso: conso,
      );
      widget.onVehicleChanged(veh);
    }
  }

  @override
  Widget build(BuildContext context) {
    final conso =
        double.tryParse(widget.consoCtrl.text.replaceAll(',', '.')) ?? 0;
    final marques = widget.catalog.data.keys.toList()..sort();
    final modeles = _selMarque == null
        ? <String>[]
        : (widget.catalog.data[_selMarque]?.keys.toList() ?? [])..sort();
    final versions = (_selMarque == null || _selModele == null)
        ? <String>[]
        : (widget.catalog.data[_selMarque]?[_selModele]?.keys.toList() ?? [])..sort();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.field,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: context.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(widget.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: widget.titleColor)),
              if (widget.fromProfile) ...[
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text('profil',
                      style: TextStyle(
                          fontSize: 10, color: Color(0xFF3B82F6))),
                ),
              ],
            ],
          ),
          Divider(color: context.border),
          Text('Recherche (base ADEME)',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 11, color: context.txtDim)),
          const SizedBox(height: 8),
          _dropdown<String>(
            context: context,
            value: _selMarque,
            hint: 'Marque…',
            items: marques,
            onChanged: _onMarque,
          ),
          const SizedBox(height: 8),
          _dropdown<String>(
            context: context,
            value: _selModele,
            hint: 'Modèle…',
            items: modeles,
            onChanged: _selMarque == null ? null : _onModele,
          ),
          const SizedBox(height: 8),
          _dropdown<String>(
            context: context,
            value: _selVersion,
            hint: 'Motorisation…',
            items: versions,
            onChanged: _selModele == null ? null : _onVersion,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _labeledField(
                  context,
                  'Carburant',
                  _dropdown<String>(
                    context: context,
                    value: widget.fuel,
                    items: fuels,
                    onChanged: (x) {
                      if (x != null) widget.onFuel(x);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _labeledField(
                  context,
                  'Conso (L/100)',
                  TextField(
                    controller: widget.consoCtrl,
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    decoration: _fieldDec(context),
                    onChanged: (s) {
                      final n = double.tryParse(s.replaceAll(',', '.'));
                      if (n != null) widget.onConso(n);
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(ecoLabel(conso, widget.catalog.fleetAverage),
              style: TextStyle(fontSize: 12, color: _ecoColor(context, conso))),
          if (widget.costCtrl != null && widget.onCost != null) ...[
            const SizedBox(height: 12),
            _labeledField(
              context,
              "Coût d'achat / reprog (€)",
              TextField(
                controller: widget.costCtrl,
                keyboardType: TextInputType.number,
                decoration: _fieldDec(context),
                onChanged: (s) {
                  final n = double.tryParse(s);
                  if (n != null) widget.onCost!(n);
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Color _ecoColor(BuildContext context, double conso) {
    final diff = ecoDiffPercent(conso, widget.catalog.fleetAverage);
    if (diff > 15) return const Color(0xFFEF4444);
    if (diff < -15) return const Color(0xFF10B981);
    return context.txtDim;
  }
}

// ---------------------------------------------------------------------------
// Shared styling helpers
// ---------------------------------------------------------------------------

InputDecoration _fieldDec(BuildContext context) => InputDecoration(
      filled: true,
      fillColor: context.bg,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: context.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: context.border),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: Color(0xFF3B82F6)),
      ),
    );

Widget _labeledField(BuildContext context, String label, Widget child) =>
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: context.txtDim)),
        const SizedBox(height: 4),
        child,
      ],
    );

Widget _dropdown<T>({
  required BuildContext context,
  required T? value,
  String? hint,
  required List<T> items,
  required ValueChanged<T?>? onChanged,
}) {
  final cb = onChanged;
  return DropdownButtonFormField<T>(
    initialValue: items.contains(value) ? value : null,
    hint: hint == null
        ? null
        : Text(hint, style: TextStyle(color: context.txtFaint)),
    isExpanded: true,
    dropdownColor: context.card,
    decoration: InputDecoration(
      filled: true,
      fillColor: context.bg,
      border: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: context.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(color: context.border),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      isDense: true,
    ),
    items: items
        .map((e) => DropdownMenuItem<T>(
              value: e,
              child: Text(e.toString(),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: context.txt)),
            ))
        .toList(),
    onChanged: cb == null
        ? null
        : (v) {
            HapticFeedback.selectionClick();
            cb(v);
          },
  );
}
