import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../models/station.dart';
import '../models/trip.dart';
import '../models/vehicles_store.dart';

/// Full-page form pre-filled from a station sheet "Plein ici" tap.
class PrefilledTripPage extends StatefulWidget {
  final Trip template;
  const PrefilledTripPage({super.key, required this.template});

  @override
  State<PrefilledTripPage> createState() => _PrefilledTripPageState();
}

class _PrefilledTripPageState extends State<PrefilledTripPage> {
  late final TextEditingController _kmCtrl;
  late final TextEditingController _litresCtrl;
  late final TextEditingController _priceCtrl;
  late final TextEditingController _stationCtrl;
  late final TextEditingController _noteCtrl;
  late String _fuel;
  late final TextEditingController _odometerCtrl;
  bool _fullTank = true;
  String? _vehicleId;
  List<Vehicle> _vehicles = [];

  @override
  void initState() {
    super.initState();
    final t = widget.template;
    _fuel = t.fuel;
    _kmCtrl = TextEditingController();
    _litresCtrl = TextEditingController();
    _priceCtrl = TextEditingController(text: t.priceLitre.toStringAsFixed(3));
    _stationCtrl = TextEditingController(text: t.stationName ?? '');
    _noteCtrl = TextEditingController();
    _odometerCtrl = TextEditingController();
    _loadVehicles();
  }

  Future<void> _loadVehicles() async {
    final vs = await VehicleStore.loadAll();
    if (!mounted) return;
    setState(() {
      _vehicles = vs;
      if (vs.length == 1) {
        _vehicleId = vs.first.id;
        _fuel = vs.first.fuel;
      }
    });
  }

  @override
  void dispose() {
    _kmCtrl.dispose();
    _litresCtrl.dispose();
    _priceCtrl.dispose();
    _stationCtrl.dispose();
    _noteCtrl.dispose();
    _odometerCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final km = double.tryParse(_kmCtrl.text.replaceAll(',', '.')) ?? 0;
    final litres = double.tryParse(_litresCtrl.text.replaceAll(',', '.')) ?? 0;
    final price = double.tryParse(_priceCtrl.text.replaceAll(',', '.')) ?? 0;
    if (litres <= 0 || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Remplis au moins les litres et le prix')),
      );
      return;
    }
    final trip = Trip(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      date: DateTime.now(),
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
    );
    await TripStore.add(trip);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Trajet enregistré !')));
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Enregistrer un plein'),
        backgroundColor: context.bg,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_vehicles.isNotEmpty) ...[
            DropdownButtonFormField<String?>(
              initialValue: _vehicleId,
              decoration: const InputDecoration(
                labelText: 'Véhicule',
                prefixIcon: Icon(Icons.directions_car_outlined),
                border: OutlineInputBorder(),
              ),
              isExpanded: true,
              items: [
                const DropdownMenuItem(value: null, child: Text('Non assigné')),
                ..._vehicles.map(
                  (v) => DropdownMenuItem(value: v.id, child: Text(v.name)),
                ),
              ],
              onChanged: (id) => setState(() {
                _vehicleId = id;
                if (id != null) {
                  final v = _vehicles.firstWhere((v) => v.id == id);
                  _fuel = v.fuel;
                }
              }),
            ),
            const SizedBox(height: 12),
          ],
          DropdownButtonFormField<String>(
            key: ValueKey(_fuel),
            initialValue: stationFuelOrder.contains(_fuel) ? _fuel : 'Gazole',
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
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _litresCtrl,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Litres',
                    suffixText: 'L',
                    border: OutlineInputBorder(),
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
                  decoration: const InputDecoration(
                    labelText: 'Prix / L',
                    suffixText: '€',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _kmCtrl,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Kilomètres parcourus',
              suffixText: 'km',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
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
          TextField(
            controller: _stationCtrl,
            decoration: const InputDecoration(
              labelText: 'Station',
              prefixIcon: Icon(Icons.local_gas_station),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteCtrl,
            decoration: const InputDecoration(
              labelText: 'Note (optionnel)',
              prefixIcon: Icon(Icons.note),
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () => setState(() => _fullTank = !_fullTank),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.outline,
                ),
                borderRadius: BorderRadius.circular(4),
                color: _fullTank
                    ? const Color(0xFF3B82F6).withValues(alpha: 0.08)
                    : Colors.transparent,
              ),
              child: Row(
                children: [
                  Icon(
                    _fullTank
                        ? Icons.local_gas_station
                        : Icons.local_gas_station_outlined,
                    size: 18,
                    color: _fullTank
                        ? const Color(0xFF3B82F6)
                        : Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Plein complet',
                      style: TextStyle(
                        color: _fullTank
                            ? const Color(0xFF3B82F6)
                            : Theme.of(context).colorScheme.onSurfaceVariant,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Switch.adaptive(
                    value: _fullTank,
                    onChanged: (v) => setState(() => _fullTank = v),
                    activeThumbColor: const Color(0xFF3B82F6),
                    activeTrackColor: const Color(
                      0xFF3B82F6,
                    ).withValues(alpha: 0.4),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.save),
            label: const Text('Enregistrer'),
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}
