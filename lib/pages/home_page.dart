// lib/pages/home_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../constants.dart';
import '../providers/user_profile_provider.dart';
import '../services/fuel_history_api.dart';
import '../widgets/error_banner.dart';
import '../widgets/history_section.dart';
import '../widgets/simulator_section.dart';
import 'profile_page.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});
  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  HistoryData? _hist;
  VehicleCatalog? _veh;
  String _loadedCountry = 'FR';
  String? _loadError;
  bool _isRefreshing = false;
  _DataNote? _dataNote;
  ProviderSubscription<AsyncValue<dynamic>>? _profileSub;

  @override
  void initState() {
    super.initState();
    _profileSub = ref.listenManual<AsyncValue<dynamic>>(
      userProfileProvider,
      (_, next) {
        next.whenData((_) {
          final newCountry =
              ref.read(userProfileProvider).valueOrNull?.country ?? 'FR';
          if (newCountry != _loadedCountry) _load();
        });
      },
    );
    _load();
  }

  @override
  void dispose() {
    _profileSub?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    final profile = ref.watch(userProfileProvider).valueOrNull;
    final pseudo = profile?.pseudo.trim() ?? '';

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(pseudo.isEmpty ? 'PleinGaz' : 'Simulateur de $pseudo'),
          actions: [
            if (_hist != null)
              _isRefreshing
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : IconButton(
                      tooltip: 'Rafraîchir les données',
                      icon: const Icon(Icons.refresh),
                      onPressed: () => _load(forceRefresh: true),
                    ),
            IconButton(
              tooltip: 'Mon profil',
              icon: const Icon(Icons.person_outline),
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(builder: (_) => const ProfilePage()),
              ),
            ),
          ],
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.timeline), text: 'Historique'),
              Tab(icon: Icon(Icons.autorenew), text: 'Simulateur'),
            ],
          ),
        ),
        body: _buildBody(),
      ),
    );
  }

  Future<void> _load({bool forceRefresh = false}) async {
    if (!mounted) return;
    final country =
        ref.read(userProfileProvider).valueOrNull?.country ?? 'FR';
    setState(() {
      _loadError = null;
      _dataNote = null;
      if (!forceRefresh) _hist = null;
      _isRefreshing = forceRefresh;
    });

    try {
      final h = await _loadHistory(country, forceRefresh: forceRefresh);
      final v = await VehicleCatalog.load();
      if (!mounted) return;
      setState(() {
        _hist = h;
        _veh = v;
        _loadedCountry = country;
        _loadError = null;
        _isRefreshing = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadError = e.toString();
          _isRefreshing = false;
        });
      }
    }
  }

  Future<HistoryData> _loadHistory(
    String country, {
    required bool forceRefresh,
  }) async {
    try {
      final result = forceRefresh
          ? await FuelHistoryApi.refresh(country)
          : await FuelHistoryApi.fetch(country);

      if (result.isStale && result.cacheDate != null) {
        final d = result.cacheDate!;
        setState(() => _dataNote = _DataNote(
              icon: Icons.cloud_off_outlined,
              message:
                  'Réseau indisponible — données du ${_fmtDate(d)} (cache local).',
            ));
      }
      return result.data;
    } on FuelHistoryApiException catch (e) {
      if (country == 'FR') {
        return HistoryData.load();
      }
      final frData = await HistoryData.load();
      final country2 =
          ref.read(userProfileProvider).valueOrNull?.country ?? 'FR';
      setState(() => _dataNote = _DataNote(
            icon: Icons.info_outline,
            message:
                'Données indisponibles pour ${countries[country2] ?? country2}'
                ' ($e). Affichage France.',
          ));
      return frData;
    }
  }

  Widget _buildBody() {
    if (_loadError != null) {
      return ErrorBanner(message: _loadError!, onRetry: _load);
    }
    if (_hist == null || _veh == null) {
      return const Center(child: CircularProgressIndicator());
    }
    return Column(
      children: [
        if (_dataNote != null) _DataNoteBanner(note: _dataNote!),
        Expanded(
          child: TabBarView(
            children: [
              ListView(
                padding: const EdgeInsets.all(16),
                children: [HistorySectionWidget(hist: _hist!)],
              ),
              ListView(
                padding: const EdgeInsets.all(16),
                children: [SimulatorSectionWidget(hist: _hist!, veh: _veh!)],
              ),
            ],
          ),
        ),
      ],
    );
  }

  static String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';
}

// ─────────────────────────────────────────────────────────────────────────────

class _DataNote {
  final IconData icon;
  final String message;
  const _DataNote({required this.icon, required this.message});
}

class _DataNoteBanner extends StatelessWidget {
  const _DataNoteBanner({required this.note});
  final _DataNote note;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      color: cs.tertiaryContainer,
      child: Row(
        children: [
          Icon(note.icon, size: 15, color: cs.onTertiaryContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              note.message,
              style: TextStyle(fontSize: 12, color: cs.onTertiaryContainer),
            ),
          ),
        ],
      ),
    );
  }
}
