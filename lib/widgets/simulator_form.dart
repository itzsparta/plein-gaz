import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../constants.dart';
import '../app_theme.dart';
import '../models/vehicles_store.dart';
import '../services/simulator_logic.dart';

/// Carburants sélectionnables dans le simulateur (essences + électrique).
const _simFuels = [...fuels, Fuels.electricite];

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
    required this.curServicingCtrl,
    required this.onCurServicingChanged,
    required this.resaleCtrl,
    required this.onResaleChanged,
    required this.newVehicle,
    required this.onNewVehicleChanged,
    required this.newFuel,
    required this.newConsoCtrl,
    required this.onNewFuelChanged,
    required this.onNewConsoChanged,
    required this.newCostCtrl,
    required this.onNewCostChanged,
    required this.newServicingCtrl,
    required this.onNewServicingChanged,
    required this.feesCtrl,
    required this.onFeesChanged,
    required this.elecCtrl,
    required this.onElecChanged,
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
  final TextEditingController curServicingCtrl;
  final ValueChanged<double> onCurServicingChanged;
  final TextEditingController resaleCtrl;
  final ValueChanged<double> onResaleChanged;

  final Vehicle? newVehicle;
  final ValueChanged<Vehicle> onNewVehicleChanged;
  final String newFuel;
  final TextEditingController newConsoCtrl;
  final ValueChanged<String> onNewFuelChanged;
  final ValueChanged<double> onNewConsoChanged;
  final TextEditingController newCostCtrl;
  final ValueChanged<double> onNewCostChanged;
  final TextEditingController newServicingCtrl;
  final ValueChanged<double> onNewServicingChanged;
  final TextEditingController feesCtrl;
  final ValueChanged<double> onFeesChanged;

  /// Prix de l'électricité (€/kWh), partagé — affiché quand un carburant = EV.
  final TextEditingController elecCtrl;
  final ValueChanged<double> onElecChanged;

  final bool curFromProfile;

  @override
  Widget build(BuildContext context) {
    final showElec =
        curFuel == Fuels.electricite || newFuel == Fuels.electricite;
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
        _SyncSlider(
          ctrl: kmCtrl,
          min: 0,
          max: 50000,
          divisions: 100,
          decimals: 0,
          onChanged: onAnnualKmChanged,
        ),
        if (showElec) ...[
          const SizedBox(height: 12),
          _labeledField(
            context,
            'Prix électricité (€/kWh)',
            TextField(
              controller: elecCtrl,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: _fieldDec(context),
              onChanged: (s) {
                final n = double.tryParse(s.replaceAll(',', '.'));
                if (n != null) onElecChanged(n);
              },
            ),
          ),
        ],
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
          servicingCtrl: curServicingCtrl,
          onServicing: onCurServicingChanged,
          secondaryCtrl: resaleCtrl,
          onSecondary: onResaleChanged,
          secondaryLabel: 'Valeur de revente (€)',
          costCtrl: null,
          onCost: null,
          fromProfile: curFromProfile,
        ),
        const SizedBox(height: 16),
        _CarCard(
          title: 'Voiture cible',
          titleColor: context.readableOn(
            const Color(0xFF10B981),
            context.field,
          ),
          catalog: catalog,
          vehicle: newVehicle,
          onVehicleChanged: onNewVehicleChanged,
          fuel: newFuel,
          consoCtrl: newConsoCtrl,
          onFuel: onNewFuelChanged,
          onConso: onNewConsoChanged,
          servicingCtrl: newServicingCtrl,
          onServicing: onNewServicingChanged,
          secondaryCtrl: feesCtrl,
          onSecondary: onFeesChanged,
          secondaryLabel: 'Malus + carte grise (€)',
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
    required this.servicingCtrl,
    required this.onServicing,
    required this.secondaryCtrl,
    required this.onSecondary,
    required this.secondaryLabel,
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
  final TextEditingController servicingCtrl;
  final ValueChanged<double> onServicing;
  final TextEditingController secondaryCtrl;
  final ValueChanged<double> onSecondary;
  final String secondaryLabel;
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
      final entry = widget.catalog.data[_selMarque]?[_selModele]?[v];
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
    final isEv = widget.fuel == Fuels.electricite;
    final conso =
        double.tryParse(widget.consoCtrl.text.replaceAll(',', '.')) ?? 0;
    final marques = widget.catalog.data.keys.toList()..sort();
    final modeles =
        _selMarque == null
              ? <String>[]
              : (widget.catalog.data[_selMarque]?.keys.toList() ?? [])
          ..sort();
    final versions =
        (_selMarque == null || _selModele == null)
              ? <String>[]
              : (widget.catalog.data[_selMarque]?[_selModele]?.keys.toList() ??
                    [])
          ..sort();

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
              Text(
                widget.title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: widget.titleColor,
                ),
              ),
              if (widget.fromProfile) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF3B82F6).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'profil',
                    style: TextStyle(fontSize: 10, color: Color(0xFF3B82F6)),
                  ),
                ),
              ],
            ],
          ),
          Divider(color: context.border),
          Text(
            'Recherche (base ADEME)',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11, color: context.txtDim),
          ),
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
                    items: _simFuels,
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
                  isEv ? 'Conso (kWh/100)' : 'Conso (L/100)',
                  TextField(
                    controller: widget.consoCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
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
          _SyncSlider(
            ctrl: widget.consoCtrl,
            min: 0,
            max: isEv ? 35 : 20,
            divisions: isEv ? 70 : 80,
            decimals: 1,
            onChanged: widget.onConso,
          ),
          if (!isEv) ...[
            const SizedBox(height: 6),
            Text(
              ecoLabel(conso, widget.catalog.fleetAverage),
              style: TextStyle(fontSize: 12, color: _ecoColor(context, conso)),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _labeledField(
                  context,
                  'Entretien + assurance (€/an)',
                  TextField(
                    controller: widget.servicingCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _fieldDec(context),
                    onChanged: (s) {
                      final n = double.tryParse(s);
                      if (n != null) widget.onServicing(n);
                    },
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _labeledField(
                  context,
                  widget.secondaryLabel,
                  TextField(
                    controller: widget.secondaryCtrl,
                    keyboardType: TextInputType.number,
                    decoration: _fieldDec(context),
                    onChanged: (s) {
                      final n = double.tryParse(s);
                      if (n != null) widget.onSecondary(n);
                    },
                  ),
                ),
              ),
            ],
          ),
          if (widget.costCtrl != null && widget.onCost != null) ...[
            const SizedBox(height: 12),
            _labeledField(
              context,
              "Coût d'achat / reprog / kit (€)",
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

/// Slider qui pilote — et reste synchronisé avec — un [TextEditingController].
class _SyncSlider extends StatefulWidget {
  const _SyncSlider({
    required this.ctrl,
    required this.min,
    required this.max,
    required this.divisions,
    required this.decimals,
    required this.onChanged,
  });

  final TextEditingController ctrl;
  final double min;
  final double max;
  final int divisions;
  final int decimals;
  final ValueChanged<double> onChanged;

  @override
  State<_SyncSlider> createState() => _SyncSliderState();
}

class _SyncSliderState extends State<_SyncSlider> {
  @override
  void initState() {
    super.initState();
    widget.ctrl.addListener(_onText);
  }

  @override
  void dispose() {
    widget.ctrl.removeListener(_onText);
    super.dispose();
  }

  void _onText() => setState(() {});

  double get _value {
    final v = double.tryParse(widget.ctrl.text.replaceAll(',', '.')) ?? 0;
    return v.clamp(widget.min, widget.max);
  }

  @override
  Widget build(BuildContext context) {
    return SliderTheme(
      data: SliderTheme.of(context).copyWith(
        trackHeight: 3,
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 14),
      ),
      child: Slider(
        value: _value,
        min: widget.min,
        max: widget.max,
        divisions: widget.divisions,
        activeColor: const Color(0xFF3B82F6),
        onChanged: (v) {
          HapticFeedback.selectionClick();
          widget.ctrl.text = v.toStringAsFixed(widget.decimals);
          widget.onChanged(v);
        },
      ),
    );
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
        .map(
          (e) => DropdownMenuItem<T>(
            value: e,
            child: Text(
              e.toString(),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: context.txt),
            ),
          ),
        )
        .toList(),
    onChanged: cb == null
        ? null
        : (v) {
            HapticFeedback.selectionClick();
            cb(v);
          },
  );
}
