import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../constants.dart';
import '../models/vehicles_store.dart';
import '../services/stations_service.dart';
import '../services/vehicle_lookup_service.dart';
import 'vehicle_form/catalog_section.dart';
import 'vehicle_form/info_section.dart';
import 'vehicle_form/plaque_section.dart';
import 'vehicle_form/type_selector.dart';
import 'vehicle_form/vehicle_type_ui.dart';

/// Unified dialog to add or edit a vehicle.
class VehicleFormDialog extends StatefulWidget {
  final Vehicle? vehicle;
  final VehicleCatalog? catalog;

  const VehicleFormDialog({super.key, this.vehicle, this.catalog});

  @override
  State<VehicleFormDialog> createState() => _VehicleFormDialogState();
}

class _VehicleFormDialogState extends State<VehicleFormDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _marqueCtrl;
  late final TextEditingController _modeleCtrl;
  late final TextEditingController _versionCtrl;
  late final TextEditingController _plaqueCtrl;
  late final TextEditingController _consoCtrl;

  late String _fuel;
  late VehicleType _vehicleType;
  bool _isSearching = false;

  String? _selectedMarque;
  String? _selectedModele;
  String? _selectedVersion;
  int? _co2;
  int? _puissance;
  String? _vinBatch;

  @override
  void initState() {
    super.initState();
    final v = widget.vehicle;
    _nameCtrl = TextEditingController(text: v?.name ?? '');
    _plaqueCtrl = TextEditingController(text: v?.plaque ?? '');
    _fuel = v?.fuel ?? stationFuelOrder.first;
    _vehicleType = v?.vehicleType ?? VehicleType.voiture;
    _consoCtrl =
        TextEditingController(text: v?.conso?.toStringAsFixed(1) ?? '');

    _marqueCtrl = TextEditingController();
    _modeleCtrl = TextEditingController();
    _versionCtrl = TextEditingController();

    _selectedMarque = v?.marque;
    _selectedModele = v?.modele;
    _selectedVersion = v?.version;
    _syncManualControllers();
  }

  void _syncManualControllers() {
    _marqueCtrl.text = _selectedMarque ?? '';
    _modeleCtrl.text = _selectedModele ?? '';
    _versionCtrl.text =
        stripModelPrefix(_selectedVersion ?? '', _selectedModele);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _marqueCtrl.dispose();
    _modeleCtrl.dispose();
    _versionCtrl.dispose();
    _plaqueCtrl.dispose();
    _consoCtrl.dispose();
    super.dispose();
  }

  bool get _isVoiture => _vehicleType == VehicleType.voiture;

  Future<void> _lookupPlaque() async {
    final p = _plaqueCtrl.text.trim();
    if (p.isEmpty) return;
    setState(() => _isSearching = true);
    try {
      final res = await VehicleLookupService.lookup(p);
      if (res != null) {
        setState(() {
          _selectedMarque = res.marque;
          _selectedModele = res.modele;
          _selectedVersion = res.version;
          _syncManualControllers();
          _fuel = stationFuelOrder.contains(res.fuel) ? res.fuel : _fuel;
          _co2 = res.co2;
          _puissance = res.puissance;
          _vinBatch = res.vin;
          if (res.conso != null) {
            _consoCtrl.text = res.conso!.toStringAsFixed(1);
          }
          if (_nameCtrl.text.isEmpty) {
            _nameCtrl.text = '${res.marque} ${res.modele}';
          }
        });
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Plaque non trouvée')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSearching = false);
    }
  }

  void _applyVehicleSpec() {
    final spec = widget.catalog
        ?.data[_selectedMarque]?[_selectedModele]?[_selectedVersion];
    if (spec != null) {
      _fuel = stationFuelOrder.contains(spec.fuel) ? spec.fuel : _fuel;
      _consoCtrl.text = spec.conso.toStringAsFixed(1);
    }
  }

  void _submit() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le nom est obligatoire')),
      );
      return;
    }
    final plaque = _plaqueCtrl.text.trim().toUpperCase();
    final conso = double.tryParse(_consoCtrl.text.replaceAll(',', '.'));
    Navigator.pop(
      context,
      Vehicle(
        id: widget.vehicle?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        fuel: _fuel,
        vehicleType: _vehicleType,
        marque: _isVoiture ? _selectedMarque : null,
        modele: _isVoiture ? _selectedModele : null,
        version: _isVoiture ? _selectedVersion : null,
        plaque: plaque.isEmpty ? null : plaque,
        conso: conso,
      ),
    );
  }

  void _onTypeChanged(VehicleType t) {
    setState(() {
      _vehicleType = t;
      if (t != VehicleType.voiture) {
        _selectedMarque = null;
        _selectedModele = null;
        _selectedVersion = null;
        _plaqueCtrl.clear();
        _co2 = null;
        _puissance = null;
        _vinBatch = null;
        _syncManualControllers();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final cat = widget.catalog;
    final marques = cat == null ? <String>[] : (cat.data.keys.toList()..sort());
    final modeles = (cat == null || _selectedMarque == null)
        ? <String>[]
        : (cat.data[_selectedMarque]?.keys.toList()?..sort()) ?? <String>[];
    final versions =
        (cat == null || _selectedMarque == null || _selectedModele == null)
            ? <String>[]
            : (cat.data[_selectedMarque]?[_selectedModele]?.keys.toList()
                  ?..sort()) ??
                <String>[];

    final typeColor = _vehicleType.color;

    return Dialog(
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      clipBehavior: Clip.antiAlias,
      insetPadding:
          const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Header(vehicleType: _vehicleType, isEdit: widget.vehicle != null),
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.65,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  VehicleTypeSelector(
                    selected: _vehicleType,
                    onChanged: _onTypeChanged,
                  ),
                  const SizedBox(height: 16),
                  if (_isVoiture && widget.vehicle == null) ...[
                    VehiclePlaqueSection(
                      controller: _plaqueCtrl,
                      isSearching: _isSearching,
                      onLookup: _lookupPlaque,
                      selectedMarque: _selectedMarque,
                      selectedModele: _selectedModele,
                      co2: _co2,
                      puissance: _puissance,
                      vinBatch: _vinBatch,
                    ),
                    const SizedBox(height: 14),
                  ],
                  if (_isVoiture && cat != null) ...[
                    VehicleCatalogSection(
                      marqueCtrl: _marqueCtrl,
                      modeleCtrl: _modeleCtrl,
                      versionCtrl: _versionCtrl,
                      marques: marques,
                      modeles: modeles,
                      versions: versions,
                      selectedMarque: _selectedMarque,
                      selectedModele: _selectedModele,
                      onMarqueSelected: (val) => setState(() {
                        _selectedMarque = val;
                        _selectedModele = null;
                        _selectedVersion = null;
                        _syncManualControllers();
                      }),
                      onModeleSelected: (val) => setState(() {
                        _selectedModele = val;
                        _selectedVersion = null;
                        _syncManualControllers();
                      }),
                      onVersionSelected: (val) => setState(() {
                        _selectedVersion = val;
                        _syncManualControllers();
                        _applyVehicleSpec();
                      }),
                    ),
                    const SizedBox(height: 14),
                  ],
                  VehicleInfoSection(
                    nameCtrl: _nameCtrl,
                    consoCtrl: _consoCtrl,
                    vehicleType: _vehicleType,
                    typeColor: typeColor,
                    fuel: _fuel,
                    onFuelChanged: (v) => setState(() => _fuel = v),
                  ),
                ],
              ),
            ),
          ),
          _Actions(
            typeColor: typeColor,
            disabled: _isSearching,
            onSubmit: _submit,
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VehicleType vehicleType;
  final bool isEdit;

  const _Header({required this.vehicleType, required this.isEdit});

  @override
  Widget build(BuildContext context) {
    final typeColor = vehicleType.color;
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      decoration: BoxDecoration(
        color: typeColor.withAlpha(20),
        border: Border(bottom: BorderSide(color: typeColor.withAlpha(40))),
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: typeColor,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: typeColor.withAlpha(80),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(vehicleType.icon, color: Colors.white, size: 26),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isEdit ? 'Modifier le véhicule' : 'Nouveau véhicule',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    vehicleType.label,
                    key: ValueKey(vehicleType),
                    style: TextStyle(
                      fontSize: 12,
                      color: typeColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  final Color typeColor;
  final bool disabled;
  final VoidCallback onSubmit;

  const _Actions({
    required this.typeColor,
    required this.disabled,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: context.border)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: disabled ? null : onSubmit,
            icon: const Icon(Icons.check, size: 18),
            label: const Text('Enregistrer'),
            style: FilledButton.styleFrom(
              backgroundColor: typeColor,
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 12,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
