// lib/widgets/vehicles_manager_sheet.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../app_theme.dart';
import '../constants.dart';
import '../models/vehicles_store.dart';
import '../providers/pro_status_provider.dart';
import '../providers/vehicles_provider.dart';
import 'paywall_sheet.dart';
import 'vehicle_form_dialog.dart';

class VehiclesManagerSheet extends ConsumerStatefulWidget {
  const VehiclesManagerSheet({super.key});

  @override
  ConsumerState<VehiclesManagerSheet> createState() =>
      _VehiclesManagerSheetState();
}

class _VehiclesManagerSheetState extends ConsumerState<VehiclesManagerSheet> {
  VehicleCatalog? _catalog;

  @override
  void initState() {
    super.initState();
    VehicleCatalog.load().then((c) {
      if (mounted) setState(() => _catalog = c);
    });
  }

  Future<void> _addOrEdit([Vehicle? existing]) async {
    final result = await showDialog<Vehicle>(
      context: context,
      builder: (_) => VehicleFormDialog(vehicle: existing, catalog: _catalog),
    );
    if (result == null) return;
    if (existing == null) {
      await ref.read(vehiclesProvider.notifier).add(result);
    } else {
      await ref.read(vehiclesProvider.notifier).updateVehicle(result);
    }
  }

  Future<void> _delete(Vehicle v) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Supprimer ce véhicule ?'),
        content: Text(
            'Les trajets associés à "${v.name}" ne seront pas supprimés.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Annuler')),
          TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Supprimer',
                  style: TextStyle(color: kRed))),
        ],
      ),
    );
    if (ok == true) await ref.read(vehiclesProvider.notifier).remove(v.id);
  }

  @override
  Widget build(BuildContext context) {
    final vehicles = ref.watch(vehiclesProvider).valueOrNull ?? [];

    return Padding(
      padding: EdgeInsets.fromLTRB(
          16, 16, 16, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Mes véhicules',
                    style: TextStyle(
                        color: context.txt,
                        fontSize: 17,
                        fontWeight: FontWeight.bold)),
              ),
              FilledButton.icon(
                onPressed: () async {
                  final ctx = context;
                  final isPro = ref.read(proStatusProvider).value ?? false;
                  if (!isPro && vehicles.isNotEmpty) {
                    if (!mounted) return;
                    // ignore: use_build_context_synchronously
                    await PaywallSheet.show(ctx);
                    return;
                  }
                  await _addOrEdit();
                },
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Ajouter'),
                style: FilledButton.styleFrom(
                  backgroundColor: kBlue,
                  foregroundColor: Colors.white,
                  visualDensity: VisualDensity.compact,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (vehicles.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  'Aucun véhicule.\nAjoutes-en un pour suivre chaque voiture séparément.',
                  textAlign: TextAlign.center,
                  style:
                      TextStyle(color: context.txtDim, fontSize: 13),
                ),
              ),
            )
          else
            ...vehicles.map((v) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: kBlue.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.directions_car,
                        size: 18, color: kBlue),
                  ),
                  title: Text(v.name,
                      style: TextStyle(
                          color: context.txt,
                          fontWeight: FontWeight.w600)),
                  subtitle: Text(v.subtitle,
                      style: TextStyle(
                          color: context.txtDim, fontSize: 12)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        color: context.txtMuted,
                        onPressed: () => _addOrEdit(v),
                        tooltip: 'Modifier',
                      ),
                      IconButton(
                        icon:
                            const Icon(Icons.delete_outline, size: 18),
                        color: kRed,
                        onPressed: () => _delete(v),
                        tooltip: 'Supprimer',
                      ),
                    ],
                  ),
                )),
          const SizedBox(height: 4),
        ],
      ),
    );
  }
}
