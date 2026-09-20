// lib/pages/stations_page.dart
import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_theme.dart';
import '../l10n/app_localizations.dart';
import '../models/station.dart';
import '../providers/auth_provider.dart';
import '../providers/pro_status_provider.dart';
import '../providers/stations_provider.dart';
import '../services/geocoding_service.dart';
import '../services/stations_controller.dart';
import '../models/charging_station.dart';
import '../providers/charging_provider.dart';
import '../services/charging_controller.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/charging_sheet.dart';
import '../widgets/charging_filter_bar.dart';
import '../widgets/charging_station_card.dart';
import '../widgets/fuel_chips_bar.dart';
import '../widgets/station_card.dart';
import '../widgets/station_sheet.dart';
import '../widgets/stations_empty_states.dart';
import '../widgets/stations_map.dart';
import '../widgets/stations_top_bar.dart';
import 'home_page.dart';
import 'profile_page.dart';
import 'trip_planner_page.dart';
import 'trips_page.dart';
import '../widgets/paywall_sheet.dart';
import '../services/interstitial_ad_service.dart';

/// Filtre côté client. OR intra-groupe, AND inter-groupes.
/// [puissanceFilters] : valeurs possibles 'Rapide', 'Normal', 'Lent'.
/// [priseFilters]     : valeurs possibles 'EF', 'T2', 'CCS', 'CHAdeMO'.
/// Set vide = aucun filtre = tout affiché.
@visibleForTesting
List<ChargingStation> applyChargingFilters(
  List<ChargingStation> all, {
  required Set<String> puissanceFilters,
  required Set<String> priseFilters,
}) {
  var list = all;
  if (puissanceFilters.isNotEmpty) {
    list = list.where((s) {
      if (puissanceFilters.contains('Rapide') && s.puissanceMax >= 50) {
        return true;
      }
      if (puissanceFilters.contains('Normal') &&
          s.puissanceMax >= 11 &&
          s.puissanceMax < 50) {
        return true;
      }
      if (puissanceFilters.contains('Lent') && s.puissanceMax < 11) {
        return true;
      }
      return false;
    }).toList();
  }
  if (priseFilters.isNotEmpty) {
    list = list
        .where((s) => s.priseTypes.any((p) => priseFilters.contains(p)))
        .toList();
  }
  return list;
}

class StationsPage extends ConsumerStatefulWidget {
  const StationsPage({super.key});

  @override
  ConsumerState<StationsPage> createState() => _StationsPageState();
}

class _StationsPageState extends ConsumerState<StationsPage>
    with SingleTickerProviderStateMixin {
  final _mapController = MapController();
  final _pageController = PageController();
  final _searchCtrl = TextEditingController();
  final _searchFocus = FocusNode();
  late final AnimationController _fuelAnim = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 400),
  );

  int _navIndex = 0;
  bool _mapDark = false;
  double _mapRotation = 0;
  String? _selectedStationId;
  String? _selectedChargingStationId;
  bool _isSwitchingFuel = false;
  bool _searching = false;
  String? _searchError;
  LatLngBounds? _lastBbox;
  double _lastZoom = 12.0;
  Set<String> _priseFilters = {};
  Set<String> _puissanceFilters = {};

  @override
  void initState() {
    super.initState();
    final ctrl = ref.read(stationsControllerProvider);
    ctrl.loadCache().then((_) => _moveToCurrent());
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ctrl.geolocateAndFetch();
      if (!mounted) return;
      _moveToCurrent();
      final isPro = ref.read(proStatusProvider).value ?? false;
      unawaited(InterstitialAdService().showIfEligible(isPro: isPro));
    });
  }

  @override
  void dispose() {
    _fuelAnim.dispose();
    _pageController.dispose();
    _searchCtrl.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  void _onFuelChanged(String fuel) {
    ref.read(stationsControllerProvider).sortFuel = fuel;
    if (fuel == 'Electricite') {
      final bbox = _lastBbox;
      if (bbox != null && _lastZoom >= 10.0) {
        ref.read(chargingControllerProvider).onMapMoved(bbox, _lastZoom);
      }
    } else {
      ref.read(chargingControllerProvider).clear();
    }
    setState(() {
      _isSwitchingFuel = true;
      if (fuel != 'Electricite') {
        _priseFilters = {};
        _puissanceFilters = {};
      }
    });
    _fuelAnim
      ..reset()
      ..forward().whenCompleteOrCancel(() {
        if (mounted) setState(() => _isSwitchingFuel = false);
      });
  }

  void _moveToCurrent() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final ctrl = ref.read(stationsControllerProvider);
      if (ctrl.userPos == null) return;
      try {
        _mapController.move(ctrl.userPos!, 12);
      } catch (_) {}
    });
  }

  void _navigateTo(int index) {
    setState(() => _navIndex = index);
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _openTripPlanner() async {
    final isPro = ref.read(proStatusProvider).value ?? false;
    if (!isPro) {
      await PaywallSheet.show(context);
      return;
    }
    if (!mounted) return;
    // ignore: use_build_context_synchronously
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const TripPlannerPage()));
  }

  Future<void> _openItinerary(Station s) async {
    final q = s.adresse.isNotEmpty
        ? '${s.adresse}, ${s.cp} ${s.ville}'
        : '${s.lat},${s.lon}';
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${Uri.encodeQueryComponent(q)}',
    );
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir la navigation.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir la navigation.')),
        );
      }
    }
  }

  Future<void> _openChargingItinerary(ChargingStation cs) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${cs.lat},${cs.lon}',
    );
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir la navigation.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Impossible d\'ouvrir la navigation.')),
        );
      }
    }
  }

  Future<void> _onSearchSubmit(String query) async {
    if (query.trim().length < 3) return;
    setState(() {
      _searching = true;
      _searchError = null;
    });
    try {
      final results = await geocodeAddress(query);
      if (!mounted) return;
      if (results.isEmpty) {
        setState(() => _searchError = 'Aucun résultat trouvé en France.');
        return;
      }
      final addr = results.first;
      ref.read(stationsControllerProvider).setSearchLabel(addr.label);
      _searchCtrl.text = addr.label;
      _mapController.move(LatLng(addr.lat, addr.lon), 12);
    } catch (e) {
      if (mounted) {
        setState(() => _searchError = 'Erreur de recherche.');
      }
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  void _clearSearch() {
    _searchCtrl.clear();
    setState(() => _searchError = null);
    ref.read(stationsControllerProvider).setSearchLabel(null);
  }

  void _onMapMoved((LatLngBounds, double) event) {
    _lastBbox = event.$1;
    _lastZoom = event.$2;
    ref.read(stationsControllerProvider).onMapMoved(event.$1, event.$2);
    if (ref.read(stationsControllerProvider).sortFuel == 'Electricite') {
      ref.read(chargingControllerProvider).onMapMoved(event.$1, event.$2);
    }
  }

  // ── Build ──────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final ctrl = ref.watch(stationsControllerProvider);
    final chargingCtrl = ref.watch(chargingControllerProvider);

    // Synchronisation multi-appareils (gratuite) : dès qu'on se connecte
    // (passage à un compte non-anonyme), on fusionne local ↔ Firestore.
    ref.listen(authStateProvider, (prev, next) {
      next.whenData((user) {
        final wasSignedIn = prev?.value != null && !prev!.value!.isAnonymous;
        final isSignedIn = user != null && !user.isAnonymous;
        if (isSignedIn && !wasSignedIn) {
          ref.read(syncServiceProvider).mergeOnSignIn(user.uid).ignore();
        }
      });
    });
    final cheapest = ctrl.cheapest;
    final topSafe = MediaQuery.of(context).padding.top;
    final overlayContentHeight = ctrl.sortFuel == 'Electricite' ? 144.0 : 108.0;
    final topPad = topSafe + overlayContentHeight;
    final botPad = 64.0 + MediaQuery.of(context).padding.bottom;
    final showOverlay = _navIndex <= 1;

    return Scaffold(
      extendBody: true,
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _buildCartePage(ctrl, chargingCtrl, cheapest, topPad, botPad),
              _buildListePage(ctrl, chargingCtrl, cheapest, topPad, botPad),
              const TripsPage(),
              ProfilePage(onSaved: () => _navigateTo(0)),
            ],
          ),
          if (showOverlay) ...[
            if (ctrl.error != null ||
                (ctrl.fromCache && ctrl.stations.isNotEmpty) ||
                (ctrl.sortFuel == 'Electricite' && chargingCtrl.error != null))
              Positioned(
                top: topPad,
                left: 0,
                right: 0,
                child: Column(
                  children: [
                    if (ctrl.error != null &&
                        !(ctrl.fromCache && ctrl.stations.isNotEmpty))
                      _errorBanner(ctrl),
                    if (ctrl.fromCache && ctrl.stations.isNotEmpty)
                      _cacheBanner(ctrl),
                    if (ctrl.sortFuel == 'Electricite' &&
                        chargingCtrl.error != null)
                      _chargingErrorBanner(chargingCtrl.error!),
                  ],
                ),
              ),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _buildTopOverlay(ctrl, chargingCtrl, cheapest),
            ),
          ],
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildTopOverlay(
    StationsController ctrl,
    ChargingController chargingCtrl,
    Map<String, double> cheapest,
  ) {
    final topSafe = MediaQuery.of(context).padding.top;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ClipRect(
          child: BackdropFilter(
            filter: ui.ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              color: context.bg.withValues(alpha: 0.92),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(height: topSafe),
                  StationsTopBar(
                    searchCtrl: _searchCtrl,
                    searchFocus: _searchFocus,
                    searchLabel: ctrl.searchLabel,
                    searchError: _searchError,
                    geolocating: ctrl.geolocating,
                    searching: _searching,
                    onSubmit: _onSearchSubmit,
                    onClearSearch: _clearSearch,
                    onGeolocate: () {
                      _clearSearch();
                      ref
                          .read(stationsControllerProvider)
                          .geolocateAndFetch()
                          .then((_) => _moveToCurrent());
                    },
                    onSimuTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const HomePage()),
                    ),
                    onTripPlannerTap: _openTripPlanner,
                  ),
                  FuelChipsBar(
                    sortFuel: ctrl.sortFuel,
                    cheapest: cheapest,
                    onFuelChanged: _onFuelChanged,
                  ),
                  if (ctrl.sortFuel == 'Electricite')
                    ChargingFilterBar(
                      priseFilters: _priseFilters,
                      puissanceFilters: _puissanceFilters,
                      onPriseChanged: (v) => setState(() => _priseFilters = v),
                      onPuissanceChanged: (v) =>
                          setState(() => _puissanceFilters = v),
                      onReset: () => setState(() {
                        _priseFilters = {};
                        _puissanceFilters = {};
                      }),
                    ),
                  AnimatedBuilder(
                    animation: _fuelAnim,
                    builder: (context, _) {
                      final isElec = ctrl.sortFuel == 'Electricite';
                      final bool active =
                          ctrl.loading ||
                          chargingCtrl.loading ||
                          _isSwitchingFuel;
                      final double? value = isElec && chargingCtrl.loading
                          ? chargingCtrl.loadingProgress
                          : ctrl.loading
                          ? ctrl.loadingProgress
                          : _isSwitchingFuel
                          ? _fuelAnim.value
                          : null;
                      return AnimatedOpacity(
                        opacity: active ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 200),
                        child: LinearProgressIndicator(
                          minHeight: 2,
                          value: value,
                          backgroundColor: Colors.transparent,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        IgnorePointer(
          child: Container(
            height: 12,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  context.bg.withValues(alpha: 0.92),
                  context.bg.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNav() {
    final l10n = AppL10n.of(context);
    return AppBottomNav(
      selectedIndex: _navIndex,
      onDestinationSelected: _navigateTo,
      items: [
        AppBottomNavItem(
          icon: Icons.map_outlined,
          selectedIcon: Icons.map_rounded,
          label: l10n.tabMap,
        ),
        AppBottomNavItem(
          icon: Icons.view_list_outlined,
          selectedIcon: Icons.view_list_rounded,
          label: l10n.tabList,
        ),
        AppBottomNavItem(
          icon: Icons.route_outlined,
          selectedIcon: Icons.route_rounded,
          label: l10n.tabTrips,
        ),
        AppBottomNavItem(
          icon: Icons.person_outline_rounded,
          selectedIcon: Icons.person_rounded,
          label: l10n.tabProfile,
        ),
      ],
    );
  }

  Widget _buildCartePage(
    StationsController ctrl,
    ChargingController chargingCtrl,
    Map<String, double> cheapest,
    double topPad,
    double botPad,
  ) {
    if (ctrl.loading && ctrl.stations.isEmpty && !ctrl.belowThreshold) {
      return StationsLoadingState(topPad: topPad);
    }
    if (!ctrl.loading && ctrl.stations.isEmpty && ctrl.userPos == null) {
      return StationsEmptyState(
        topPad: topPad,
        onGeolocate: () {
          _searchCtrl.clear();
          ref
              .read(stationsControllerProvider)
              .geolocateAndFetch()
              .then((_) => _moveToCurrent());
        },
      );
    }
    final showCharging = ctrl.sortFuel == 'Electricite';
    final filteredCharging = showCharging
        ? applyChargingFilters(
            chargingCtrl.stations,
            puissanceFilters: _puissanceFilters,
            priseFilters: _priseFilters,
          )
        : const <ChargingStation>[];
    return StationsMap(
      key: const ValueKey('map'),
      mapController: _mapController,
      userPos: ctrl.userPos,
      mapDark: _mapDark,
      mapRotation: _mapRotation,
      sortFuel: ctrl.sortFuel,
      stations: ctrl.stations,
      cheapest: cheapest,
      selectedStationId: _selectedStationId,
      selectedChargingStationId: _selectedChargingStationId,
      loading: ctrl.loading && ctrl.stations.isNotEmpty,
      belowThreshold: ctrl.belowThreshold,
      bottomPadding: botPad,
      topPadding: topPad,
      onRotationChanged: (r) => setState(() => _mapRotation = r),
      onMapMoved: _onMapMoved,
      onStationTap: _showStationSheet,
      onDarkToggled: () => setState(() => _mapDark = !_mapDark),
      onRefresh: ctrl.loading || chargingCtrl.loading
          ? null
          : ctrl.sortFuel == 'Electricite'
          ? () => chargingCtrl.refresh()
          : () => ctrl.refresh(),
      onBadgeTap: () => _navigateTo(1),
      chargingStations: filteredCharging,
      onChargingTap: _showChargingSheet,
    );
  }

  Widget _buildListePage(
    StationsController ctrl,
    ChargingController chargingCtrl,
    Map<String, double> cheapest,
    double topPad,
    double botPad,
  ) {
    if (ctrl.sortFuel == 'Electricite') {
      final filtered = applyChargingFilters(
        chargingCtrl.stations,
        puissanceFilters: _puissanceFilters,
        priseFilters: _priseFilters,
      );
      return _chargingListView(chargingCtrl, filtered, topPad, botPad);
    }
    if (ctrl.belowThreshold) {
      return Padding(
        padding: EdgeInsets.only(top: topPad + 24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.zoom_in_rounded, size: 40, color: context.txtFaint),
              const SizedBox(height: 8),
              Text(
                'Zoomez pour voir les stations',
                style: TextStyle(color: context.txtDim, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }
    if (ctrl.loading && ctrl.stations.isEmpty) {
      return StationsLoadingState(topPad: topPad);
    }
    if (!ctrl.loading && ctrl.stations.isEmpty && ctrl.userPos == null) {
      return StationsEmptyState(
        topPad: topPad,
        onGeolocate: () {
          _searchCtrl.clear();
          ref
              .read(stationsControllerProvider)
              .geolocateAndFetch()
              .then((_) => _moveToCurrent());
        },
      );
    }
    return _listView(ctrl, cheapest, topPad, botPad);
  }

  Widget _chargingListView(
    ChargingController chargingCtrl,
    List<ChargingStation> filtered,
    double topPad,
    double botPad,
  ) {
    if (chargingCtrl.loading) {
      return StationsLoadingState(topPad: topPad);
    }
    if (chargingCtrl.error != null) {
      return Padding(
        padding: EdgeInsets.only(top: topPad + 24),
        child: Center(
          child: Text(
            'Erreur : ${chargingCtrl.error}',
            style: TextStyle(color: context.txtDim, fontSize: 13),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    if (chargingCtrl.belowThreshold) {
      return Padding(
        padding: EdgeInsets.only(top: topPad + 24),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.zoom_in_rounded, size: 40, color: context.txtFaint),
              const SizedBox(height: 8),
              Text(
                'Zoomez pour voir les bornes',
                style: TextStyle(color: context.txtDim, fontSize: 14),
              ),
            ],
          ),
        ),
      );
    }
    if (filtered.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: topPad + 24),
        child: Center(
          child: Text(
            'Aucune borne trouvée dans cette zone.',
            style: TextStyle(color: context.txtDim, fontSize: 14),
          ),
        ),
      );
    }
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(12, topPad + 8, 12, botPad + 8),
      itemCount: filtered.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final cs = filtered[i];
        return ChargingStationCard(
          station: cs,
          rank: i + 1,
          onTap: () => _showChargingSheet(cs),
          onItinerary: () => _openChargingItinerary(cs),
        );
      },
    );
  }

  Widget _listView(
    StationsController ctrl,
    Map<String, double> cheapest,
    double topPad,
    double botPad,
  ) {
    final list = ctrl.sortedStations;
    if (list.isEmpty) {
      return Padding(
        padding: EdgeInsets.only(top: topPad),
        child: Center(
          child: Text(
            'Aucune station trouvée.',
            style: TextStyle(color: context.txtDim),
          ),
        ),
      );
    }
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(12, topPad + 8, 12, botPad + 8),
      itemCount: list.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (_, i) => StationCard(
        station: list[i],
        cheapest: cheapest,
        rank: i + 1,
        sortFuel: ctrl.sortFuel,
        onTap: () => _showStationSheet(list[i]),
        onItinerary: () => _openItinerary(list[i]),
      ),
    );
  }

  Widget _errorBanner(StationsController ctrl) {
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 8, 8, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: kRed.withValues(alpha: 0.93),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.warning_amber, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              ctrl.error!,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
          TextButton(
            onPressed: ctrl.refresh,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const Text('Réessayer'),
          ),
        ],
      ),
    );
  }

  Widget _cacheBanner(StationsController ctrl) {
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 6, 8, 0),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
      decoration: BoxDecoration(
        color: kAmber.withValues(alpha: 0.93),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.cloud_off, color: Colors.white, size: 14),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Hors-ligne · ${ctrl.formatCacheDate(ctrl.cacheSavedAt)}',
              style: const TextStyle(color: Colors.white, fontSize: 11),
            ),
          ),
          TextButton(
            onPressed: ctrl.loading ? null : ctrl.refresh,
            style: TextButton.styleFrom(
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: const Text('Actualiser'),
          ),
        ],
      ),
    );
  }

  Widget _chargingErrorBanner(String error) {
    return Container(
      margin: const EdgeInsets.fromLTRB(8, 6, 8, 0),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: kRed.withValues(alpha: 0.93),
        borderRadius: BorderRadius.circular(10),
        boxShadow: const [
          BoxShadow(
            color: Color(0x44000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          const Icon(Icons.electric_bolt, color: Colors.white, size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Bornes IRVE : $error',
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _showChargingSheet(ChargingStation cs) {
    setState(() => _selectedChargingStationId = cs.id);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => ChargingSheet(station: cs),
    ).whenComplete(() {
      if (mounted) setState(() => _selectedChargingStationId = null);
    });
  }

  void _showStationSheet(Station s) {
    setState(() => _selectedStationId = s.id);
    final ctrl = ref.read(stationsControllerProvider);
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: context.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => StationSheet(
        station: s,
        initialFuel: ctrl.sortFuel,
        onItinerary: () => _openItinerary(s),
      ),
    ).whenComplete(() {
      if (mounted) setState(() => _selectedStationId = null);
    });
  }
}
