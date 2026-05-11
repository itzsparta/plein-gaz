// lib/pages/profile_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_theme.dart';
import '../constants.dart';
import '../models/user_profile.dart';
import '../models/vehicles_store.dart';
import '../providers/auth_provider.dart';
import '../providers/pro_status_provider.dart';
import '../providers/user_profile_provider.dart';
import '../providers/vehicles_provider.dart';
import '../widgets/paywall_sheet.dart';
import '../widgets/sign_in_sheet.dart';
import '../widgets/profile/appearance_card.dart';
import '../widgets/profile/fuel_card.dart';
import '../widgets/profile/offline_card.dart';
import '../widgets/profile/profile_header.dart';
import '../widgets/profile/section_card.dart';
import '../widgets/vehicle_form_dialog.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key, this.onSaved});
  final VoidCallback? onSaved;
  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  VehicleCatalog? _veh;
  UserProfile? _p;

  TextEditingController? _pseudoCtrl;
  TextEditingController? _consoCtrl;
  TextEditingController? _kmCtrl;

  @override
  void initState() {
    super.initState();
    final profile = ref.read(userProfileProvider).valueOrNull;
    if (profile != null) _initFromProfile(profile);

    VehicleCatalog.load().then((v) {
      if (!mounted) return;
      setState(() => _veh = v);
    });
  }

  void _initFromProfile(UserProfile profile) {
    _p = profile;
    _pseudoCtrl?.dispose();
    _consoCtrl?.dispose();
    _kmCtrl?.dispose();
    _pseudoCtrl = TextEditingController(text: _p!.pseudo)
      ..addListener(_onFieldChanged);
    _consoCtrl = TextEditingController(text: _p!.conso.toStringAsFixed(1))
      ..addListener(_onFieldChanged);
    _kmCtrl = TextEditingController(text: _p!.annualKm.toStringAsFixed(0))
      ..addListener(_onFieldChanged);
  }

  @override
  void dispose() {
    _pseudoCtrl?.removeListener(_onFieldChanged);
    _consoCtrl?.removeListener(_onFieldChanged);
    _kmCtrl?.removeListener(_onFieldChanged);
    _pseudoCtrl?.dispose();
    _consoCtrl?.dispose();
    _kmCtrl?.dispose();
    super.dispose();
  }

  void _onFieldChanged() {
    final p = _p;
    if (p == null) return;
    _p = p.copyWith(
      pseudo: _pseudoCtrl?.text.trim() ?? '',
      conso: double.tryParse(_consoCtrl?.text.replaceAll(',', '.') ?? '') ??
          p.conso,
      annualKm: double.tryParse(_kmCtrl?.text ?? '') ?? p.annualKm,
    );
    _saveProfile();
    setState(() {});
  }

  void _saveProfile() {
    final p = _p;
    if (p == null) return;
    ref.read(userProfileProvider.notifier).save(p);
  }

  double get _completion {
    final p = _p;
    if (p == null) return 0;
    int filled = 0;
    if (_pseudoCtrl?.text.trim().isNotEmpty ?? false) filled++;
    if (p.marque != null) filled++;
    if (p.modele != null) filled++;
    if (p.version != null) filled++;
    filled++; // fuel always set
    if ((double.tryParse(_consoCtrl?.text.replaceAll(',', '.') ?? '') ?? 0) >
        0) {
      filled++;
    }
    if ((double.tryParse(_kmCtrl?.text ?? '') ?? 0) > 0) filled++;
    filled++; // country always set
    return filled / 8;
  }

  void _applyFromVehicle(Vehicle v) {
    final p = _p;
    if (p == null) return;
    setState(() {
      _p = p.copyWith(
        fuel: v.fuel,
        conso: v.conso ?? p.conso,
        marque: v.marque,
        modele: v.modele,
        version: v.version,
      );
      if (v.conso != null) {
        _consoCtrl?.text = v.conso!.toStringAsFixed(1);
      }
    });
    _saveProfile();
  }

  void _adjustConso(double delta) {
    final p = _p;
    if (p == null) return;
    final v = double.tryParse(
            _consoCtrl?.text.replaceAll(',', '.') ?? '') ??
        p.conso;
    setState(
        () => _consoCtrl?.text = (v + delta).clamp(2.0, 30.0).toStringAsFixed(1));
    _onFieldChanged();
  }

  void _adjustKm(double delta) {
    final p = _p;
    if (p == null) return;
    final v = double.tryParse(_kmCtrl?.text ?? '') ?? p.annualKm;
    setState(() =>
        _kmCtrl?.text = (v + delta).clamp(1000.0, 200000.0).toStringAsFixed(0));
    _onFieldChanged();
  }

  Future<void> _addVehicle() async {
    final result = await showDialog<Vehicle>(
      context: context,
      builder: (_) => VehicleFormDialog(catalog: _veh),
    );
    if (result != null) {
      await ref.read(vehiclesProvider.notifier).add(result);
      _applyFromVehicle(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Initialize profile from provider if not yet initialized
    if (_p == null) {
      final profileAsync = ref.watch(userProfileProvider);
      return profileAsync.when(
        loading: () => const Scaffold(
            body: Center(child: CircularProgressIndicator())),
        error: (e, _) =>
            Scaffold(body: Center(child: Text('Erreur : $e'))),
        data: (profile) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _p == null) {
              setState(() => _initFromProfile(profile));
            }
          });
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        },
      );
    }

    final p = _p!;
    final vehicles = ref.watch(vehiclesProvider).valueOrNull ?? [];

    return Scaffold(
      bottomNavigationBar: SizedBox(
        height: MediaQuery.of(context).viewPadding.bottom + 74,
      ),
      appBar: AppBar(title: const Text('Mon profil')),
      body: _veh == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              children: [
                Consumer(builder: (context, ref, _) {
                  final isPro = ref.watch(proStatusProvider).value ?? false;
                  final user = ref.watch(authStateProvider).value;
                  final isAnonymous = user == null || user.isAnonymous;
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Card(
                        margin: const EdgeInsets.only(bottom: 4),
                        child: ListTile(
                          leading: Icon(
                            isPro ? Icons.star_rounded : Icons.star_border_rounded,
                            color: Colors.amber,
                          ),
                          title: Text(isPro ? 'Plein Gaz Pro — Actif' : 'Passer à Pro'),
                          subtitle: Text(isPro
                              ? 'Cloud sync · Multi-véhicules · Export · Trip Planner'
                              : '1,99 €/mois · 14,99 €/an'),
                          trailing: isPro
                              ? TextButton(
                                  onPressed: () async {
                                    await ref.read(purchaseServiceProvider).restorePurchases();
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Achats restaurés')),
                                      );
                                    }
                                  },
                                  child: const Text('Restaurer'),
                                )
                              : FilledButton(
                                  onPressed: () => PaywallSheet.show(context),
                                  child: const Text('Upgrade'),
                                ),
                        ),
                      ),
                      Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          leading: Icon(
                            isAnonymous ? Icons.person_outline : Icons.person,
                            color: isAnonymous ? null : Colors.green,
                          ),
                          title: Text(isAnonymous
                              ? 'Compte anonyme'
                              : (user.displayName ?? user.email ?? 'Connecté')),
                          subtitle: Text(isAnonymous
                              ? 'Connecte-toi pour sauvegarder sur plusieurs appareils'
                              : 'Compte lié — données sécurisées'),
                          trailing: TextButton(
                            onPressed: () => SignInSheet.show(context),
                            child: Text(isAnonymous ? 'Se connecter' : 'Gérer'),
                          ),
                        ),
                      ),
                      CompactProfileHeader(
                        pseudoCtrl: _pseudoCtrl!,
                        completion: _completion,
                        country: p.country,
                        onCountryChanged: (x) {
                          if (x != null) {
                            setState(() => _p = p.copyWith(country: x));
                            _saveProfile();
                          }
                        },
                        isAnonymous: isAnonymous,
                        userEmail: user?.email,
                        isPro: isPro,
                      ),
                    ],
                  );
                }),
                const SizedBox(height: 20),

                SectionCard(
                  icon: Icons.directions_car_outlined,
                  title: 'Mon véhicule principal',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Sélectionnez le véhicule utilisé pour vos trajets et le simulateur par défaut.',
                        style: TextStyle(fontSize: 12, color: context.txtDim),
                      ),
                      const SizedBox(height: 12),
                      if (vehicles.isNotEmpty)
                        _MyVehiclesPicker(
                          vehicles: vehicles,
                          selectedModele: p.modele,
                          onSelect: _applyFromVehicle,
                        ),
                      const SizedBox(height: 12),
                      FilledButton.icon(
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Ajouter un véhicule'),
                        onPressed: _addVehicle,
                        style: FilledButton.styleFrom(
                          backgroundColor: kBlue.withValues(alpha: 0.1),
                          foregroundColor: kBlue,
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                FuelCard(
                  selectedFuel: p.fuel,
                  consoCtrl: _consoCtrl!,
                  kmCtrl: _kmCtrl!,
                  onFuelChanged: (f) {
                    setState(() => _p = p.copyWith(fuel: f));
                    _saveProfile();
                  },
                  onConsoDecrement: () => _adjustConso(-0.1),
                  onConsoIncrement: () => _adjustConso(0.1),
                  onKmDecrement: () => _adjustKm(-1000),
                  onKmIncrement: () => _adjustKm(1000),
                ),
                const SizedBox(height: 12),

                OfflineCard(
                  cacheRadiusKm: p.cacheRadiusKm,
                  onChanged: (v) {
                    if (v != null) {
                      setState(() => _p = p.copyWith(cacheRadiusKm: v));
                      _saveProfile();
                    }
                  },
                ),
                const SizedBox(height: 12),

                AppearanceCard(
                  themeMode: p.themeMode,
                  onChanged: (s) {
                    setState(() => _p = p.copyWith(themeMode: s.first));
                    _saveProfile();
                  },
                ),
                const SizedBox(height: 24),
                Text(
                  'Les données sont sauvegardées automatiquement sur cet appareil.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.txtDim, fontSize: 11),
                ),
              ],
            ),
    );
  }
}

// ─── Sélecteur rapide depuis les véhicules sauvegardés ───────────────────────

class _MyVehiclesPicker extends StatelessWidget {
  const _MyVehiclesPicker({
    required this.vehicles,
    required this.selectedModele,
    required this.onSelect,
  });

  final List<Vehicle> vehicles;
  final String? selectedModele;
  final void Function(Vehicle) onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: vehicles.map((v) {
          final isSelected =
              v.modele == selectedModele && selectedModele != null;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ActionChip(
              avatar: Icon(
                  isSelected ? Icons.check_circle : Icons.directions_car,
                  size: 16,
                  color: isSelected ? Colors.white : null),
              label: Text(v.name,
                  style: TextStyle(color: isSelected ? Colors.white : null)),
              backgroundColor: isSelected ? kBlue : null,
              onPressed: () => onSelect(v),
              tooltip: v.subtitle,
            ),
          );
        }).toList(),
      ),
    );
  }
}
