// lib/widgets/simulator_section.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../app_theme.dart';
import '../constants.dart';
import '../models/vehicles_store.dart';
import '../providers/user_profile_provider.dart';
import '../providers/vehicles_provider.dart';
import '../services/app_prefs.dart';
import '../services/simulator_logic.dart';
import 'simulation_result_card.dart';
import 'simulator_form.dart';

class SimulatorSectionWidget extends ConsumerStatefulWidget {
  const SimulatorSectionWidget({
    super.key,
    required this.hist,
    required this.veh,
  });

  final HistoryData hist;
  final VehicleCatalog veh;

  @override
  ConsumerState<SimulatorSectionWidget> createState() =>
      _SimulatorSectionWidgetState();
}

class _SimulatorSectionWidgetState
    extends ConsumerState<SimulatorSectionWidget> {
  int? _simRangeWeeks = 260;

  Vehicle? _curVehicle;
  Vehicle? _targetVehicle;

  String _curFuel = Fuels.gazole;
  double _curConso = 6.5;

  String _newFuel = Fuels.e85;
  double _newConso = 8.0;
  double _newCost = 5000;

  double _annualKm = 15000;

  // Coûts avancés (TCO) + EV + tendance.
  double _curServicing = 0;
  double _newServicing = 0;
  double _fees = 0;
  double _resale = 0;
  double _elecPrice = kDefaultElecPrice;
  bool _trend = false;

  final Set<String> _visibleRetro = {'projection', 'historique', 'envelope'};

  late final TextEditingController _curConsoCtrl;
  late final TextEditingController _newConsoCtrl;
  late final TextEditingController _newCostCtrl;
  late final TextEditingController _kmCtrl;
  late final TextEditingController _curServicingCtrl;
  late final TextEditingController _newServicingCtrl;
  late final TextEditingController _feesCtrl;
  late final TextEditingController _resaleCtrl;
  late final TextEditingController _elecCtrl;

  @override
  void initState() {
    super.initState();
    _curConsoCtrl = TextEditingController(text: _curConso.toStringAsFixed(1));
    _newConsoCtrl = TextEditingController(text: _newConso.toStringAsFixed(1));
    _newCostCtrl = TextEditingController(text: _newCost.toStringAsFixed(0));
    _kmCtrl = TextEditingController(text: _annualKm.toStringAsFixed(0));
    _curServicingCtrl =
        TextEditingController(text: _curServicing.toStringAsFixed(0));
    _newServicingCtrl =
        TextEditingController(text: _newServicing.toStringAsFixed(0));
    _feesCtrl = TextEditingController(text: _fees.toStringAsFixed(0));
    _resaleCtrl = TextEditingController(text: _resale.toStringAsFixed(0));
    _elecCtrl = TextEditingController(text: _elecPrice.toStringAsFixed(2));
    _applyProfileToCurrentCar();
    _restoreSaved();
  }

  @override
  void dispose() {
    _curConsoCtrl.dispose();
    _newConsoCtrl.dispose();
    _newCostCtrl.dispose();
    _kmCtrl.dispose();
    _curServicingCtrl.dispose();
    _newServicingCtrl.dispose();
    _feesCtrl.dispose();
    _resaleCtrl.dispose();
    _elecCtrl.dispose();
    super.dispose();
  }

  SimExtras get _extras => (
        curServicingPerYear: _curServicing,
        newServicingPerYear: _newServicing,
        oneShotCosts: _fees,
        resaleValue: _resale,
        elecPrice: _elecPrice,
        trend: _trend,
      );

  // ── Persistence ───────────────────────────────────────────────────────────

  Future<void> _restoreSaved() async {
    final raw = await AppPrefs.instance.readSimulatorRaw();
    if (raw == null || !mounted) return;
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      setState(() {
        _newFuel = (m['newFuel'] as String?) ?? _newFuel;
        _newConso = (m['newConso'] as num?)?.toDouble() ?? _newConso;
        _newCost = (m['newCost'] as num?)?.toDouble() ?? _newCost;
        _curServicing = (m['curServ'] as num?)?.toDouble() ?? _curServicing;
        _newServicing = (m['newServ'] as num?)?.toDouble() ?? _newServicing;
        _fees = (m['fees'] as num?)?.toDouble() ?? _fees;
        _resale = (m['resale'] as num?)?.toDouble() ?? _resale;
        _elecPrice = (m['elec'] as num?)?.toDouble() ?? _elecPrice;
        _trend = (m['trend'] as bool?) ?? _trend;
        if (m.containsKey('range')) _simRangeWeeks = m['range'] as int?;
        _newConsoCtrl.text = _newConso.toStringAsFixed(1);
        _newCostCtrl.text = _newCost.toStringAsFixed(0);
        _curServicingCtrl.text = _curServicing.toStringAsFixed(0);
        _newServicingCtrl.text = _newServicing.toStringAsFixed(0);
        _feesCtrl.text = _fees.toStringAsFixed(0);
        _resaleCtrl.text = _resale.toStringAsFixed(0);
        _elecCtrl.text = _elecPrice.toStringAsFixed(2);
      });
    } catch (_) {}
  }

  void _persist() {
    final m = <String, dynamic>{
      'newFuel': _newFuel,
      'newConso': _newConso,
      'newCost': _newCost,
      'curServ': _curServicing,
      'newServ': _newServicing,
      'fees': _fees,
      'resale': _resale,
      'elec': _elecPrice,
      'trend': _trend,
      'range': _simRangeWeeks,
    };
    AppPrefs.instance.writeSimulatorRaw(jsonEncode(m));
  }

  // ── Vehicle / profile wiring ───────────────────────────────────────────────

  void _applyVehicleToCurrentCar(Vehicle v) {
    setState(() {
      _curVehicle = v;
      _curFuel = v.fuel;
      if (v.conso != null) {
        _curConso = v.conso!;
        _curConsoCtrl.text = _curConso.toStringAsFixed(1);
      }
    });
  }

  void _applyVehicleToTargetCar(Vehicle v) {
    setState(() {
      _targetVehicle = v;
      if (_newFuel == Fuels.e85 &&
          v.fuel != Fuels.e85 &&
          const [Fuels.sp95, Fuels.sp98, Fuels.e10].contains(v.fuel)) {
        _newConso = double.parse(
            ((v.conso ?? 6.0) * kE85OverconsumptionFactor).toStringAsFixed(1));
      } else {
        _newFuel = v.fuel;
        if (v.conso != null) _newConso = v.conso!;
      }
      _newConsoCtrl.text = _newConso.toStringAsFixed(1);
    });
    _persist();
  }

  void _applyProfileToCurrentCar() {
    final profile = ref.read(userProfileProvider).value;
    if (profile == null) return;
    final vehicles = ref.read(vehiclesProvider).value ?? [];

    Vehicle? matchedVehicle;
    if (vehicles.isNotEmpty) {
      if (profile.modele != null) {
        try {
          matchedVehicle =
              vehicles.firstWhere((v) => v.modele == profile.modele);
        } catch (_) {}
      }
      matchedVehicle ??= vehicles.first;
    }

    _curVehicle = matchedVehicle;
    _curFuel = profile.fuel;
    _curConso = profile.conso;
    _annualKm = profile.annualKm;
    _curConsoCtrl.text = _curConso.toStringAsFixed(1);
    _kmCtrl.text = _annualKm.toStringAsFixed(0);
  }

  SimResult? _computeSim() => computeSim(
        hist: widget.hist,
        curFuel: _curFuel,
        newFuel: _newFuel,
        curConso: _curConso,
        newConso: _newConso,
        annualKm: _annualKm,
        newCost: _newCost,
        extras: _extras,
      );

  RetroResult _retroSeries() => computeRetroSeries(
        hist: widget.hist,
        simRangeWeeks: _simRangeWeeks,
        curFuel: _curFuel,
        newFuel: _newFuel,
        curConso: _curConso,
        newConso: _newConso,
        annualKm: _annualKm,
        newCost: _newCost,
        extras: _extras,
      );

  void _share(SimResult sim) {
    final rentable = sim.months >= 0;
    final lines = <String>[
      '⛽ Simulateur Plein Gaz',
      '$_curFuel → $_newFuel · ${_annualKm.toStringAsFixed(0)} km/an',
      rentable
          ? 'Rentabilisé en ${fmtWeeksHuman((sim.months / 12 * 52).round())}'
          : 'Opération non rentable (+${sim.savings.abs().toStringAsFixed(0)} €/an)',
      'Économie : ${sim.savings.toStringAsFixed(0)} €/an '
          '(carburant ${sim.fuelSavings.toStringAsFixed(0)} €)',
      'Investissement net : ${sim.netInvest.toStringAsFixed(0)} €',
      'CO₂ évité : ${fmtCo2(sim.co2Saved)}/an',
    ];
    SharePlus.instance.share(ShareParams(text: lines.join('\n')));
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<dynamic>>(userProfileProvider, (_, next) {
      next.whenData((_) {
        if (mounted) {
          _applyProfileToCurrentCar();
          setState(() {});
        }
      });
    });
    ref.listen<AsyncValue<dynamic>>(vehiclesProvider, (_, next) {
      next.whenData((_) {
        if (mounted) setState(() {});
      });
    });

    final sim = _computeSim();
    final profileUsed =
        ref.watch(userProfileProvider).value?.marque != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Spacer(),
                const Icon(Icons.autorenew, color: kGreen),
                const SizedBox(width: 8),
                const Text(
                  'Simulateur avancé',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: IconButton(
                      tooltip: 'Partager le résultat',
                      icon: Icon(Icons.ios_share, size: 20, color: context.txtDim),
                      onPressed: sim == null ? null : () => _share(sim),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.04),
                    end: Offset.zero,
                  ).animate(anim),
                  child: child,
                ),
              ),
              child: sim == null
                  ? const SizedBox.shrink()
                  : _SimHeroCard(
                      key: ValueKey(
                        '${sim.months < 0}_${sim.months.round()}_${sim.savings.round()}',
                      ),
                      sim: sim,
                      newCost: _newCost,
                      curFuel: _curFuel,
                      newFuel: _newFuel,
                      currentPrices: widget.hist.currentPrices,
                    ),
            ),
            const SizedBox(height: 12),

            Theme(
              data: Theme.of(context)
                  .copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: true,
                tilePadding: EdgeInsets.zero,
                childrenPadding: EdgeInsets.zero,
                shape: const RoundedRectangleBorder(),
                collapsedShape: const RoundedRectangleBorder(),
                leading:
                    Icon(Icons.tune, color: context.txtDim, size: 20),
                title: Text(
                  'Paramètres de simulation',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: context.txt,
                  ),
                ),
                children: [
                  const SizedBox(height: 8),
                  SimulatorForm(
                    catalog: widget.veh,
                    kmCtrl: _kmCtrl,
                    onAnnualKmChanged: (v) {
                      setState(() => _annualKm = v);
                    },
                    curVehicle: _curVehicle,
                    onCurVehicleChanged: _applyVehicleToCurrentCar,
                    curFuel: _curFuel,
                    curConsoCtrl: _curConsoCtrl,
                    onCurFuelChanged: (x) => setState(() => _curFuel = x),
                    onCurConsoChanged: (x) => setState(() => _curConso = x),
                    curServicingCtrl: _curServicingCtrl,
                    onCurServicingChanged: (x) {
                      setState(() => _curServicing = x);
                      _persist();
                    },
                    resaleCtrl: _resaleCtrl,
                    onResaleChanged: (x) {
                      setState(() => _resale = x);
                      _persist();
                    },
                    newVehicle: _targetVehicle,
                    onNewVehicleChanged: _applyVehicleToTargetCar,
                    newFuel: _newFuel,
                    newConsoCtrl: _newConsoCtrl,
                    onNewFuelChanged: (x) {
                      setState(() => _newFuel = x);
                      _persist();
                    },
                    onNewConsoChanged: (x) {
                      setState(() => _newConso = x);
                      _persist();
                    },
                    newCostCtrl: _newCostCtrl,
                    onNewCostChanged: (x) {
                      setState(() => _newCost = x);
                      _persist();
                    },
                    newServicingCtrl: _newServicingCtrl,
                    onNewServicingChanged: (x) {
                      setState(() => _newServicing = x);
                      _persist();
                    },
                    feesCtrl: _feesCtrl,
                    onFeesChanged: (x) {
                      setState(() => _fees = x);
                      _persist();
                    },
                    elecCtrl: _elecCtrl,
                    onElecChanged: (x) {
                      setState(() => _elecPrice = x);
                      _persist();
                    },
                    curFromProfile: profileUsed,
                  ),
                ],
              ),
            ),

            if (sim != null) ...[
              const SizedBox(height: 12),
              SimulationResultCard(
                sim: sim,
                retro: _retroSeries(),
                newCost: _newCost,
                curFuel: _curFuel,
                newFuel: _newFuel,
                currentPrices: widget.hist.currentPrices,
                simRangeWeeks: _simRangeWeeks,
                onSimRangeChanged: (w) {
                  setState(() => _simRangeWeeks = w);
                  _persist();
                },
                visibleRetro: _visibleRetro,
                onRetroToggled: (key) => setState(() {
                  if (_visibleRetro.contains(key)) {
                    _visibleRetro.remove(key);
                  } else {
                    _visibleRetro.add(key);
                  }
                }),
                trend: _trend,
                onTrendChanged: (v) {
                  setState(() => _trend = v);
                  _persist();
                },
                hideHero: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _SimHeroCard extends StatelessWidget {
  const _SimHeroCard({
    super.key,
    required this.sim,
    required this.newCost,
    required this.curFuel,
    required this.newFuel,
    required this.currentPrices,
  });

  final SimResult sim;
  final double newCost;
  final String curFuel;
  final String newFuel;
  final Map<String, double> currentPrices;

  @override
  Widget build(BuildContext context) {
    final isNeg = sim.months < 0;
    final successBg = context.isDark
        ? const Color(0x2210B981)
        : const Color(0xFFD1FAE5);
    final dangerBg = context.isDark
        ? const Color(0x22EF4444)
        : const Color(0xFFFEE2E2);
    final bg = isNeg ? dangerBg : successBg;
    const successAccent = Color(0xFF10B981);
    const dangerAccent = Color(0xFFEF4444);
    final solidBg = context.composite(bg, context.card);
    final accentFg = context.readableOn(
      isNeg ? dangerAccent : successAccent,
      solidBg,
    );
    final hasInvest = sim.netInvest > 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isNeg
              ? const Color(0x55EF4444)
              : const Color(0x5510B981),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(
            isNeg
                ? Icons.trending_down_rounded
                : Icons.trending_up_rounded,
            color: isNeg ? dangerAccent : successAccent,
            size: 32,
          ),
          const SizedBox(height: 6),
          if (isNeg) ...[
            Text(
              'Opération non rentable',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: accentFg,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Surcoût estimé : ${sim.savings.abs().toStringAsFixed(0)} €/an',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.txtMuted, fontSize: 13),
            ),
          ] else ...[
            Text(
              hasInvest ? 'Rentabilisé en' : 'Économies annuelles',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.txtMuted, fontSize: 13),
            ),
            const SizedBox(height: 2),
            Text(
              hasInvest
                  ? '${(sim.months / 12).floor()} ans '
                      '${(sim.months % 12).round()} mois'
                  : '${sim.savings.toStringAsFixed(0)} €/an',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: accentFg,
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (hasInvest) ...[
              const SizedBox(height: 4),
              Text(
                'soit ${sim.savings.toStringAsFixed(0)} €/an d\'économie',
                textAlign: TextAlign.center,
                style: TextStyle(color: context.txtMuted, fontSize: 12),
              ),
            ],
          ],
          const SizedBox(height: 10),
          _priceContextRow(context),
        ],
      ),
    );
  }

  Widget _priceContextRow(BuildContext context) {
    final curP = currentPrices[curFuel];
    final newP = currentPrices[newFuel];
    if (curP == null && newP == null) return const SizedBox.shrink();
    final samefuel = curFuel == newFuel;

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (curP != null) _priceChip(context, curFuel, curP),
        if (!samefuel && newP != null) ...[
          Icon(Icons.arrow_forward, size: 13, color: context.txtFaint),
          _priceChip(context, newFuel, newP),
        ],
      ],
    );
  }

  Widget _priceChip(BuildContext context, String fuel, double price) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: context.field,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: context.border),
      ),
      child: Text(
        '$fuel  ${price.toStringAsFixed(3)} €/L',
        style: TextStyle(fontSize: 11, color: context.txtDim),
      ),
    );
  }
}
