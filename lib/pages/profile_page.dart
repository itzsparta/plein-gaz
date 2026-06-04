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

    final profile = ref.read(userProfileProvider).value;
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

  Widget _buildVehicleCard(BuildContext context, List<Vehicle> vehicles) {
    final p = _p!;
    return SectionCard(
      icon: Icons.directions_car_outlined,
      title: 'Mon véhicule',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (vehicles.isEmpty)
            Text(
              'Aucun véhicule ajouté',
              style: TextStyle(fontSize: 13, color: context.txtDim),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                ...vehicles.map((v) {
                  final active =
                      v.modele != null && v.modele == p.modele;
                  return ChoiceChip(
                    label: Text(
                      v.modele ?? v.name,
                      style: TextStyle(
                        fontSize: 12,
                        color: active ? kBlue : context.txt,
                        fontWeight:
                            active ? FontWeight.w700 : FontWeight.normal,
                      ),
                    ),
                    selected: active,
                    selectedColor: kBlue.withValues(alpha: 0.12),
                    side: BorderSide(
                      color: active ? kBlue : context.border,
                      width: active ? 1.5 : 1,
                    ),
                    onSelected: (_) => _applyFromVehicle(v),
                  );
                }),
                ActionChip(
                  avatar: Icon(Icons.add, size: 14, color: context.txtDim),
                  label: Text(
                    'Ajouter',
                    style: TextStyle(fontSize: 12, color: context.txtDim),
                  ),
                  onPressed: _addVehicle,
                  backgroundColor: Colors.transparent,
                  side: BorderSide(color: context.border),
                ),
              ],
            ),
          if (vehicles.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              '${p.fuel} · ${p.conso.toStringAsFixed(1)} L/100',
              style: TextStyle(fontSize: 12, color: context.txtDim),
            ),
          ],
        ],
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
                final vehicles =
                    ref.watch(vehiclesProvider).value ?? [];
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
                            _buildVehicleCard(context, vehicles),
                            0,
                          ),
                          const SizedBox(height: 12),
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
                            1,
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
                            2,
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
                            3,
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
                                        'Actif · Plein Gaz Pro',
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
                                      child: const Text('Restaurer les achats'),
                                    ),
                                  ],
                                ),
                              ),
                              4,
                            ),
                          ],
                          const SizedBox(height: 24),
                          Text(
                            isAnonymous
                                ? 'Données sauvegardées localement'
                                : 'Données synchronisées',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: context.txtDim,
                              fontSize: 12,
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

