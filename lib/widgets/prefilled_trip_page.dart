import 'package:flutter/material.dart';
import '../app_theme.dart';
import '../models/station.dart';
import '../models/trip.dart';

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
  }

  @override
  void dispose() {
    _kmCtrl.dispose();
    _litresCtrl.dispose();
    _priceCtrl.dispose();
    _stationCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final km = double.tryParse(_kmCtrl.text.replaceAll(',', '.')) ?? 0;
    final litres = double.tryParse(_litresCtrl.text.replaceAll(',', '.')) ?? 0;
    final price = double.tryParse(_priceCtrl.text.replaceAll(',', '.')) ?? 0;
    if (litres <= 0 || price <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Remplis au moins les litres et le prix')),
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
      stationName: _stationCtrl.text.trim().isEmpty
          ? null
          : _stationCtrl.text.trim(),
      note: _noteCtrl.text.trim().isEmpty ? null : _noteCtrl.text.trim(),
    );
    await TripStore.add(trip);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Trajet enregistré !')),
    );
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
          DropdownButtonFormField<String>(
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
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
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
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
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
