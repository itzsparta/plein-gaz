// lib/widgets/simulator_section.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../app_theme.dart';
import '../constants.dart';
import '../models/vehicles_store.dart';
import '../providers/user_profile_provider.dart';
import '../providers/vehicles_provider.dart';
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

  final Set<String> _visibleRetro = {'projection', 'historique', 'envelope'};

  late final TextEditingController _curConsoCtrl;
  late final TextEditingController _newConsoCtrl;
  late final TextEditingController _newCostCtrl;
  late final TextEditingController _kmCtrl;

  @override
  void initState() {
    super.initState();
    _curConsoCtrl =
        TextEditingController(text: _curConso.toStringAsFixed(1));
    _newConsoCtrl =
        TextEditingController(text: _newConso.toStringAsFixed(1));
    _newCostCtrl =
        TextEditingController(text: _newCost.toStringAsFixed(0));
    _kmCtrl =
        TextEditingController(text: _annualKm.toStringAsFixed(0));
    _applyProfileToCurrentCar();
  }

  @override
  void dispose() {
    _curConsoCtrl.dispose();
    _newConsoCtrl.dispose();
    _newCostCtrl.dispose();
    _kmCtrl.dispose();
    super.dispose();
  }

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
        _newConso = double.parse(((v.conso ?? 6.0) * 1.25).toStringAsFixed(1));
      } else {
        _newFuel = v.fuel;
        if (v.conso != null) _newConso = v.conso!;
      }
      _newConsoCtrl.text = _newConso.toStringAsFixed(1);
    });
  }

  void _applyProfileToCurrentCar() {
    final profile = ref.read(userProfileProvider).valueOrNull;
    if (profile == null) return;
    final vehicles = ref.read(vehiclesProvider).valueOrNull ?? [];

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
      );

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
        ref.watch(userProfileProvider).valueOrNull?.marque != null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.autorenew, color: kGreen),
                SizedBox(width: 8),
                Text(
                  'Simulateur avancé',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 16),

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
                    onAnnualKmChanged: (v) =>
                        setState(() => _annualKm = v),
                    curVehicle: _curVehicle,
                    onCurVehicleChanged: _applyVehicleToCurrentCar,
                    curFuel: _curFuel,
                    curConsoCtrl: _curConsoCtrl,
                    onCurFuelChanged: (x) =>
                        setState(() => _curFuel = x),
                    onCurConsoChanged: (x) =>
                        setState(() => _curConso = x),
                    newVehicle: _targetVehicle,
                    onNewVehicleChanged: _applyVehicleToTargetCar,
                    newFuel: _newFuel,
                    newConsoCtrl: _newConsoCtrl,
                    onNewFuelChanged: (x) =>
                        setState(() => _newFuel = x),
                    onNewConsoChanged: (x) =>
                        setState(() => _newConso = x),
                    newCostCtrl: _newCostCtrl,
                    onNewCostChanged: (x) =>
                        setState(() => _newCost = x),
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
                onSimRangeChanged: (w) =>
                    setState(() => _simRangeWeeks = w),
                visibleRetro: _visibleRetro,
                onRetroToggled: (key) => setState(() {
                  if (_visibleRetro.contains(key)) {
                    _visibleRetro.remove(key);
                  } else {
                    _visibleRetro.add(key);
                  }
                }),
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
              newCost > 0 ? 'Rentabilisé en' : 'Économies annuelles',
              textAlign: TextAlign.center,
              style: TextStyle(color: context.txtMuted, fontSize: 13),
            ),
            const SizedBox(height: 2),
            Text(
              newCost > 0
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
            if (newCost > 0) ...[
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
