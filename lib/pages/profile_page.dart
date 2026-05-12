// lib/pages/profile_page.dart
import 'dart:async';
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

class _ProfilePageState extends ConsumerState<ProfilePage>
    with SingleTickerProviderStateMixin {
  VehicleCatalog? _veh;
  UserProfile? _p;

  TextEditingController? _pseudoCtrl;
  TextEditingController? _consoCtrl;
  TextEditingController? _kmCtrl;

  late AnimationController _fadeCtrl;
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    _fadeCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );

    final profile = ref.read(userProfileProvider).valueOrNull;
    if (profile != null) _initFromProfile(profile);

    VehicleCatalog.load().then((v) {
      if (!mounted) return;
      setState(() => _veh = v);
    });

    _fadeCtrl.forward();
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
    _debounceTimer?.cancel();
    _fadeCtrl.dispose();
    _pseudoCtrl?.removeListener(_onFieldChanged);
    _consoCtrl?.removeListener(_onFieldChanged);
    _kmCtrl?.removeListener(_onFieldChanged);
    _pseudoCtrl?.dispose();
    _consoCtrl?.dispose();
    _kmCtrl?.dispose();
    super.dispose();
  }

  void _onFieldChanged() {
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      final p = _p;
      if (p == null) return;
      final updated = p.copyWith(
        pseudo: _pseudoCtrl?.text.trim() ?? '',
        conso: double.tryParse(_consoCtrl?.text.replaceAll(',', '.') ?? '') ?? p.conso,
        annualKm: double.tryParse(_kmCtrl?.text ?? '') ?? p.annualKm,
      );
      if (updated == _p) return;
      setState(() => _p = updated);
      ref.read(userProfileProvider.notifier).save(updated);
    });
  }

  void _saveProfile() {
    final p = _p;
    if (p == null) return;
    ref.read(userProfileProvider.notifier).save(p);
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
    final v = double.tryParse(_consoCtrl?.text.replaceAll(',', '.') ?? '') ??
        p.conso;
    setState(
      () =>
          _consoCtrl?.text = (v + delta).clamp(2.0, 30.0).toStringAsFixed(1),
    );
    _onFieldChanged();
  }

  void _adjustKm(double delta) {
    final p = _p;
    if (p == null) return;
    final v = double.tryParse(_kmCtrl?.text ?? '') ?? p.annualKm;
    setState(
      () => _kmCtrl?.text =
          (v + delta).clamp(1000.0, 200000.0).toStringAsFixed(0),
    );
    _onFieldChanged();
  }

  Widget _animated(Widget child, int index) {
    final start = (index * 0.12).clamp(0.0, 0.8);
    final end = (start + 0.4).clamp(0.0, 1.0);
    final anim = CurvedAnimation(
      parent: _fadeCtrl,
      curve: Interval(start, end, curve: Curves.easeOut),
    );
    return FadeTransition(
      opacity: anim,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.04),
          end: Offset.zero,
        ).animate(anim),
        child: child,
      ),
    );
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

  void _showVehicleSheet() {
    final vehicles = ref.read(vehiclesProvider).valueOrNull ?? [];
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _VehicleSheet(
        vehicles: vehicles,
        selectedModele: _p?.modele,
        onSelect: (v) {
          Navigator.pop(context);
          _applyFromVehicle(v);
        },
        onAdd: () {
          Navigator.pop(context);
          _addVehicle();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_p == null) {
      final profileAsync = ref.watch(userProfileProvider);
      return profileAsync.when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (e, _) =>
            Scaffold(body: Center(child: Text('Erreur : $e'))),
        data: (profile) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _p == null) {
              setState(() => _initFromProfile(profile));
            }
          });
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        },
      );
    }

    final p = _p!;

    return Scaffold(
      appBar: AppBar(title: const Text('Mon profil')),
      body: _veh == null
          ? const Center(child: CircularProgressIndicator())
          : Consumer(
              builder: (context, ref, _) {
                final isPro =
                    ref.watch(proStatusProvider).value ?? false;
                final user = ref.watch(authStateProvider).value;
                final isAnonymous =
                    user == null || user.isAnonymous;
                final userEmail = isAnonymous
                    ? null
                    : (user.email ?? user.displayName);
                return Column(
                  children: [
                    ProfileHeroHeader(
                      pseudoCtrl: _pseudoCtrl!,
                      profile: p,
                      onCountryChanged: (x) {
                        if (x != null) {
                          setState(() => _p = p.copyWith(country: x));
                          _saveProfile();
                        }
                      },
                      isAnonymous: isAnonymous,
                      userEmail: userEmail,
                      isPro: isPro,
                      onVehicleTap: _showVehicleSheet,
                      onUpgradeTap: () => PaywallSheet.show(context),
                      onSignInTap: () => SignInSheet.show(context),
                    ),
                    Expanded(
                      child: ListView(
                        padding: EdgeInsets.fromLTRB(
                          16, 16, 16,
                          MediaQuery.of(context).viewPadding.bottom + 74 + 32,
                        ),
                        children: [
                          _animated(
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
                            0,
                          ),
                          const SizedBox(height: 12),
                          _animated(
                            OfflineCard(
                              cacheRadiusKm: p.cacheRadiusKm,
                              onChanged: (v) {
                                if (v != null) {
                                  setState(
                                    () => _p =
                                        p.copyWith(cacheRadiusKm: v),
                                  );
                                  _saveProfile();
                                }
                              },
                            ),
                            1,
                          ),
                          const SizedBox(height: 12),
                          _animated(
                            AppearanceCard(
                              themeMode: p.themeMode,
                              onChanged: (s) {
                                setState(
                                  () => _p =
                                      p.copyWith(themeMode: s.first),
                                );
                                _saveProfile();
                              },
                            ),
                            2,
                          ),
                          if (isPro) ...[
                            const SizedBox(height: 12),
                            _animated(
                              SectionCard(
                                icon: Icons.star_rounded,
                                title: 'Abonnement Pro',
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Plein Gaz Pro actif',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: context.txt,
                                        ),
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () async {
                                        await ref
                                            .read(purchaseServiceProvider)
                                            .restorePurchases();
                                        if (context.mounted) {
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content:
                                                  Text('Achats restaurés'),
                                            ),
                                          );
                                        }
                                      },
                                      child: const Text('Restaurer'),
                                    ),
                                  ],
                                ),
                              ),
                              3,
                            ),
                          ],
                          const SizedBox(height: 24),
                          Text(
                            'Les données sont sauvegardées automatiquement sur cet appareil.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: context.txtDim,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }
}

// ─── Bottom sheet véhicules ───────────────────────────────────────────────────

class _VehicleSheet extends StatelessWidget {
  const _VehicleSheet({
    required this.vehicles,
    required this.selectedModele,
    required this.onSelect,
    required this.onAdd,
  });

  final List<Vehicle> vehicles;
  final String? selectedModele;
  final void Function(Vehicle) onSelect;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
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
            const SizedBox(height: 12),
            Text(
              'Mes véhicules',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: context.txt,
              ),
            ),
            const SizedBox(height: 8),
            if (vehicles.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(
                  'Aucun véhicule sauvegardé.',
                  style: TextStyle(color: context.txtDim, fontSize: 13),
                ),
              )
            else
              Flexible(
                child: ListView(
                  shrinkWrap: true,
                  children: vehicles.map((v) {
                    final isActive =
                        v.modele == selectedModele && selectedModele != null;
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: Icon(
                        isActive
                            ? Icons.check_circle
                            : Icons.directions_car_outlined,
                        color: isActive ? kBlue : context.txtDim,
                        size: 22,
                      ),
                      title: Text(
                        v.name,
                        style: TextStyle(
                          fontSize: 13,
                          color: context.txt,
                          fontWeight: isActive
                              ? FontWeight.w700
                              : FontWeight.normal,
                        ),
                      ),
                      subtitle: Text(
                        v.subtitle,
                        style: TextStyle(
                          fontSize: 11,
                          color: context.txtDim,
                        ),
                      ),
                      onTap: () => onSelect(v),
                    );
                  }).toList(),
                ),
              ),
            const SizedBox(height: 8),
            FilledButton.icon(
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Ajouter un véhicule'),
              onPressed: onAdd,
              style: FilledButton.styleFrom(
                backgroundColor: kBlue.withValues(alpha: 0.12),
                foregroundColor: kBlue,
                minimumSize: const Size(double.infinity, 44),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
