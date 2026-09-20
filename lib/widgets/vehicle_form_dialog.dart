import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../l10n/app_localizations.dart';
import '../models/vehicles_store.dart';
import '../services/stations_service.dart';
import 'vehicle_form/info_section.dart';
import 'vehicle_form/type_selector.dart';
import 'vehicle_form/vehicle_type_ui.dart';

/// Unified dialog to add or edit a vehicle.
/// Saisie 100% manuelle (lookup plaque + catalogue ADEME retirés).
class VehicleFormDialog extends StatefulWidget {
  final Vehicle? vehicle;

  const VehicleFormDialog({super.key, this.vehicle});

  @override
  State<VehicleFormDialog> createState() => _VehicleFormDialogState();
}

class _VehicleFormDialogState extends State<VehicleFormDialog> {
  late final TextEditingController _nameCtrl;
  late final TextEditingController _marqueCtrl;
  late final TextEditingController _modeleCtrl;
  late final TextEditingController _consoCtrl;

  late String _fuel;
  late VehicleType _vehicleType;

  @override
  void initState() {
    super.initState();
    final v = widget.vehicle;
    _nameCtrl = TextEditingController(text: v?.name ?? '');
    _marqueCtrl = TextEditingController(text: v?.marque ?? '');
    _modeleCtrl = TextEditingController(text: v?.modele ?? '');
    _consoCtrl =
        TextEditingController(text: v?.conso?.toStringAsFixed(1) ?? '');
    _fuel = v?.fuel ?? stationFuelOrder.first;
    _vehicleType = v?.vehicleType ?? VehicleType.voiture;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _marqueCtrl.dispose();
    _modeleCtrl.dispose();
    _consoCtrl.dispose();
    super.dispose();
  }

  bool get _isVoiture => _vehicleType == VehicleType.voiture;

  void _submit() {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppL10n.of(context).vehicleNameRequired)),
      );
      return;
    }
    final conso = double.tryParse(_consoCtrl.text.replaceAll(',', '.'));
    final marque = _marqueCtrl.text.trim();
    final modele = _modeleCtrl.text.trim();
    Navigator.pop(
      context,
      Vehicle(
        id: widget.vehicle?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        fuel: _fuel,
        vehicleType: _vehicleType,
        marque: _isVoiture && marque.isNotEmpty ? marque : null,
        modele: _isVoiture && modele.isNotEmpty ? modele : null,
        version: null,
        plaque: null,
        conso: conso,
      ),
    );
  }

  void _onTypeChanged(VehicleType t) {
    setState(() {
      _vehicleType = t;
      if (t != VehicleType.voiture) {
        _marqueCtrl.clear();
        _modeleCtrl.clear();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final typeColor = _vehicleType.color;
    final l10n = AppL10n.of(context);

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
          _Header(
            vehicleType: _vehicleType,
            isEdit: widget.vehicle != null,
            l10n: l10n,
          ),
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
                  VehicleInfoSection(
                    nameCtrl: _nameCtrl,
                    consoCtrl: _consoCtrl,
                    vehicleType: _vehicleType,
                    typeColor: typeColor,
                    fuel: _fuel,
                    onFuelChanged: (v) => setState(() => _fuel = v),
                    marqueCtrl: _isVoiture ? _marqueCtrl : null,
                    modeleCtrl: _isVoiture ? _modeleCtrl : null,
                  ),
                ],
              ),
            ),
          ),
          _Actions(
            typeColor: typeColor,
            onSubmit: _submit,
            l10n: l10n,
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VehicleType vehicleType;
  final bool isEdit;
  final AppL10n l10n;

  const _Header({
    required this.vehicleType,
    required this.isEdit,
    required this.l10n,
  });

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
                  isEdit ? l10n.vehicleEdit : l10n.vehicleAdd,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: Text(
                    vehicleType.localizedLabel(l10n),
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
  final VoidCallback onSubmit;
  final AppL10n l10n;

  const _Actions({
    required this.typeColor,
    required this.onSubmit,
    required this.l10n,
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
            child: Text(l10n.cancel),
          ),
          const SizedBox(width: 8),
          FilledButton.icon(
            onPressed: onSubmit,
            icon: const Icon(Icons.check, size: 18),
            label: Text(l10n.save),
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
