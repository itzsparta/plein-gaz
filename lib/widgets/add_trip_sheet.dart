import 'package:flutter/material.dart';

import '../app_theme.dart';
import '../constants.dart';
import '../models/vehicles_store.dart';
import '../services/stations_service.dart';

/// Bottom sheet for adding or editing a fuel-trip entry.
///
/// Pass [initialTrip] to open in edit mode.
/// Returns the [Trip] via [Navigator.pop] on confirm, or null on cancel.
class AddTripSheet extends StatefulWidget {
  final Trip? initialTrip;
  final List<Vehicle> vehicles;
  final String defaultFuel;
  final String? defaultVehicleId;
  final VoidCallback? onDelete;

  const AddTripSheet({
    super.key,
    this.initialTrip,
    this.vehicles = const [],
    this.defaultFuel = Fuels.gazole,
    this.defaultVehicleId,
    this.onDelete,
  });

  @override
  State<AddTripSheet> createState() => _AddTripSheetState();
}

class _AddTripSheetState extends State<AddTripSheet> {
  late final TextEditingController _kmCtrl;
  late final TextEditingController _litresCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _stationCtrl;
  late final TextEditingController _noteCtrl;
  late final TextEditingController _odometerCtrl;
  late bool _fullTank;
  late String _fuel;
  String? _vehicleId;
  late DateTime _date;

  bool get _isEdit => widget.initialTrip != null;
  bool get _isElectric => _fuel == Fuels.electricite;

  @override
  void initState() {
    super.initState();
    final t = widget.initialTrip;
    _date = t?.date ?? DateTime.now();
    if (t != null) {
      // Edit mode — pre-fill from existing trip
      _fuel = t.fuel;
      _vehicleId = t.vehicleId;
      _kmCtrl = TextEditingController(
        text: t.km > 0 ? t.km.toStringAsFixed(0) : '',
      );
      _litresCtrl = TextEditingController(text: t.litres.toStringAsFixed(2));
      _priceCtrl = TextEditingController(text: t.priceLitre.toStringAsFixed(3));
      _stationCtrl = TextEditingController(text: t.stationName ?? '');
      _noteCtrl = TextEditingController(text: t.note ?? '');
      _odometerCtrl = TextEditingController(
        text: t.odometer != null ? t.odometer!.toStringAsFixed(0) : '',
      );
      _fullTank = t.fullTank;
    } else {
      // New trip — pick defaults from profile / single vehicle
      _fuel = stationFuelOrder.contains(widget.defaultFuel)
          ? widget.defaultFuel
          : Fuels.gazole;
      // Pré-sélection : véhicule actif du profil, sinon unique véhicule.
      final defaultId = widget.defaultVehicleId;
      final matches = widget.vehicles.where((v) => v.id == defaultId).toList();
      final Vehicle? preselect = matches.isNotEmpty
          ? matches.first
          : (widget.vehicles.length == 1 ? widget.vehicles.first : null);
      if (preselect != null) {
        _vehicleId = preselect.id;
        _fuel = preselect.fuel;
      }
      _kmCtrl = TextEditingController();
      _litresCtrl = TextEditingController();
      _priceCtrl = TextEditingController();
      _stationCtrl = TextEditingController();
      _noteCtrl = TextEditingController();
      _odometerCtrl = TextEditingController();
      _fullTank = true;
    }
    _litresCtrl.addListener(_rebuildForCost);
    _priceCtrl.addListener(_rebuildForCost);
  }

  void _rebuildForCost() => setState(() {});

  @override
  void dispose() {
    _litresCtrl.removeListener(_rebuildForCost);
    _priceCtrl.removeListener(_rebuildForCost);
    _kmCtrl.dispose();
    _litresCtrl.dispose();
    _priceCtrl.dispose();
    _stationCtrl.dispose();
    _noteCtrl.dispose();
    _odometerCtrl.dispose();
    super.dispose();
  }

  double get _liveCost {
    final l = double.tryParse(_litresCtrl.text.replaceAll(',', '.')) ?? 0;
    final p = double.tryParse(_priceCtrl.text.replaceAll(',', '.')) ?? 0;
    return l * p;
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: now.add(const Duration(days: 1)),
    );
    if (picked == null || !mounted) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date),
    );
    if (!mounted) return;
    setState(() {
      _date = DateTime(
        picked.year,
        picked.month,
        picked.day,
        time?.hour ?? _date.hour,
        time?.minute ?? _date.minute,
      );
    });
  }

  String _dateLabel() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dDay = DateTime(_date.year, _date.month, _date.day);
    final diff = today.difference(dDay).inDays;
    String two(int n) => n.toString().padLeft(2, '0');
    final timeStr = '${two(_date.hour)}:${two(_date.minute)}';
    if (diff == 0) return "Aujourd'hui à $timeStr";
    if (diff == 1) return 'Hier à $timeStr';
    return '${two(_date.day)}/${two(_date.month)}/${_date.year} à $timeStr';
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer ce plein ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Supprimer',
              style: TextStyle(color: Color(0xFFEF4444)),
            ),
          ),
        ],
      ),
    );
    if (ok == true && mounted) {
      Navigator.pop(context);
      widget.onDelete!();
    }
  }

  void _submit() {
    final km = double.tryParse(_kmCtrl.text.replaceAll(',', '.')) ?? 0;
    final litres = double.tryParse(_litresCtrl.text.replaceAll(',', '.')) ?? 0;
    final price = double.tryParse(_priceCtrl.text.replaceAll(',', '.')) ?? 0;

    if (litres <= 0 || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isElectric
                ? 'Remplis au moins les kWh et le prix par kWh'
                : 'Remplis au moins les litres et le prix par litre',
          ),
        ),
      );
      return;
    }

    final orig = widget.initialTrip;
    Navigator.pop(
      context,
      Trip(
        id: orig?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
        date: _date,
        km: km,
        litres: litres,
        priceLitre: price,
        fuel: _fuel,
        vehicleId: _vehicleId,
        stationName: _stationCtrl.text.trim().isEmpty
            ? null
            : _stationCtrl.text.trim(),
        note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
        odometer: double.tryParse(
          _odometerCtrl.text.replaceAll(',', '.').replaceAll(' ', ''),
        ),
        fullTank: _fullTank,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cost = _liveCost;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        16,
        16,
        16,
        MediaQuery.of(context).viewInsets.bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header ──────────────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: Text(
                    _isElectric
                        ? (_isEdit ? 'Modifier la charge' : 'Nouvelle charge')
                        : (_isEdit ? 'Modifier le plein' : 'Nouveau plein'),
                    style: TextStyle(
                      color: context.txt,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                // Live total cost badge
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: cost > 0
                      ? Container(
                          key: const ValueKey('badge'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: kBlue.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '= ${cost.toStringAsFixed(2)} €',
                            style: const TextStyle(
                              color: kBlue,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        )
                      : const SizedBox.shrink(key: ValueKey('empty')),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // ── Vehicle picker ───────────────────────────────────────────
            if (widget.vehicles.isNotEmpty) ...[
              DropdownButtonFormField<String?>(
                initialValue: _vehicleId,
                decoration: const InputDecoration(
                  labelText: 'Véhicule',
                  prefixIcon: Icon(Icons.directions_car_outlined),
                  border: OutlineInputBorder(),
                ),
                isExpanded: true,
                items: [
                  const DropdownMenuItem(
                    value: null,
                    child: Text('Non assigné'),
                  ),
                  ...widget.vehicles.map(
                    (v) => DropdownMenuItem(value: v.id, child: Text(v.name)),
                  ),
                ],
                onChanged: (id) => setState(() {
                  _vehicleId = id;
                  if (id != null) {
                    final v = widget.vehicles.firstWhere((v) => v.id == id);
                    _fuel = v.fuel;
                  }
                }),
              ),
              const SizedBox(height: 12),
            ],

            // ── Fuel dropdown ────────────────────────────────────────────
            DropdownButtonFormField<String>(
              initialValue: stationFuelOrder.contains(_fuel)
                  ? _fuel
                  : stationFuelOrder.first,
              decoration: const InputDecoration(
                labelText: 'Carburant',
                border: OutlineInputBorder(),
              ),
              isExpanded: true,
              items: stationFuelOrder
                  .map((f) => DropdownMenuItem(value: f, child: Text(f)))
                  .toList(),
              onChanged: (v) {
                if (v != null) setState(() => _fuel = v);
              },
            ),
            const SizedBox(height: 12),

            // ── Litres + price ───────────────────────────────────────────
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _litresCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: _isElectric ? 'kWh' : 'Litres',
                      suffixText: _isElectric ? 'kWh' : 'L',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    controller: _priceCtrl,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: _isElectric ? 'Prix / kWh' : 'Prix / L',
                      suffixText: '€',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // ── Kilometres ───────────────────────────────────────────────
            TextField(
              controller: _kmCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Kilomètres parcourus (optionnel)',
                suffixText: 'km',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // ── Odomètre ─────────────────────────────────────────────────
            TextField(
              controller: _odometerCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Kilométrage compteur (optionnel)',
                suffixText: 'km',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // ── Plein complet ─────────────────────────────────────────────
            GestureDetector(
              onTap: () => setState(() => _fullTank = !_fullTank),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: context.border),
                  borderRadius: BorderRadius.circular(4),
                  color: _fullTank
                      ? kBlue.withValues(alpha: 0.08)
                      : Colors.transparent,
                ),
                child: Row(
                  children: [
                    Icon(
                      _isElectric
                          ? (_fullTank
                                ? Icons.ev_station
                                : Icons.ev_station_outlined)
                          : (_fullTank
                                ? Icons.local_gas_station
                                : Icons.local_gas_station_outlined),
                      size: 18,
                      color: _fullTank ? kBlue : context.txtMuted,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _isElectric ? 'Charge complète' : 'Plein complet',
                        style: TextStyle(
                          color: _fullTank ? kBlue : context.txtMuted,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Switch.adaptive(
                      value: _fullTank,
                      onChanged: (v) => setState(() => _fullTank = v),
                      activeThumbColor: kBlue,
                      activeTrackColor: kBlue.withValues(alpha: 0.4),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),

            // ── Station name ─────────────────────────────────────────────
            TextField(
              controller: _stationCtrl,
              decoration: const InputDecoration(
                labelText: 'Station (optionnel)',
                prefixIcon: Icon(Icons.local_gas_station),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // ── Note ─────────────────────────────────────────────────────
            TextField(
              controller: _noteCtrl,
              decoration: const InputDecoration(
                labelText: 'Note (optionnel)',
                prefixIcon: Icon(Icons.note_outlined),
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            // ── Date / heure ─────────────────────────────────────────────
            InkWell(
              onTap: _pickDate,
              borderRadius: BorderRadius.circular(4),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: context.border),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 18,
                      color: context.txtMuted,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _dateLabel(),
                        style: TextStyle(color: context.txt, fontSize: 14),
                      ),
                    ),
                    Icon(
                      Icons.edit_outlined,
                      size: 14,
                      color: context.txtFaint,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // ── Submit button ─────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _submit,
                icon: Icon(_isEdit ? Icons.check : Icons.add),
                label: Text(_isEdit ? 'Enregistrer' : 'Ajouter'),
                style: FilledButton.styleFrom(
                  backgroundColor: kBlue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
            if (_isEdit && widget.onDelete != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _confirmDelete,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: Color(0xFFEF4444),
                  ),
                  label: const Text(
                    'Supprimer ce plein',
                    style: TextStyle(color: Color(0xFFEF4444)),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFEF4444)),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
