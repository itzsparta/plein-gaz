// lib/services/stations_controller.dart
import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/user_profile.dart';
import 'stations_service.dart';

const double _kMinZoom = 10.0;

class StationsController extends ChangeNotifier {
  // ── Observable state ──────────────────────────────────────────────────────
  bool _loading = false;
  bool _geolocating = false;
  String? _error;
  List<Station> _stations = [];
  LatLng? _userPos;
  late String _sortFuel;
  String? _searchLabel;
  DateTime? _cacheSavedAt;
  bool _fromCache = false;
  double? _loadingProgress;
  bool _belowThreshold = true;
  List<Station> _sortedCache = const [];
  List<Station>? _sortedSource;
  String? _sortedFuelKey;

  // ── Bbox fetch state ──────────────────────────────────────────────────────
  int _bboxGeneration = 0;
  Timer? _debounceTimer;
  LatLngBounds? _lastBbox;

  double _cacheRadiusKm;

  StationsController(UserProfile profile)
    : _cacheRadiusKm = profile.cacheRadiusKm {
    _sortFuel = _validFuel(profile.fuel);
  }

  static String _validFuel(String f) =>
      stationFuelOrder.contains(f) ? f : stationFuelOrder.first;

  bool get loading => _loading;
  bool get geolocating => _geolocating;
  String? get error => _error;
  List<Station> get stations => _stations;
  LatLng? get userPos => _userPos;
  String get sortFuel => _sortFuel;
  String? get searchLabel => _searchLabel;
  DateTime? get cacheSavedAt => _cacheSavedAt;
  bool get fromCache => _fromCache;
  double? get loadingProgress => _loadingProgress;
  bool get belowThreshold => _belowThreshold;

  // ── Derived state ─────────────────────────────────────────────────────────

  Map<String, double> get cheapest {
    final out = <String, double>{};
    for (final f in stationFuelOrder) {
      double min = double.infinity;
      for (final s in _stations) {
        final p = s.prices[f];
        if (p != null && p < min) min = p;
      }
      if (min.isFinite) out[f] = min;
    }
    return out;
  }

  List<Station> get sortedStations {
    if (identical(_stations, _sortedSource) && _sortFuel == _sortedFuelKey) {
      return _sortedCache;
    }
    final list = [..._stations];
    list.sort((a, b) {
      final pa = a.prices[_sortFuel] ?? double.infinity;
      final pb = b.prices[_sortFuel] ?? double.infinity;
      if (pa != pb) return pa.compareTo(pb);
      return a.distanceKm.compareTo(b.distanceKm);
    });
    _sortedCache = list;
    _sortedSource = _stations;
    _sortedFuelKey = _sortFuel;
    return _sortedCache;
  }

  String formatCacheDate(DateTime? d) {
    if (d == null) return 'date inconnue';
    final local = d.toLocal();
    String two(int n) => n.toString().padLeft(2, '0');
    final now = DateTime.now();
    final isToday =
        local.year == now.year &&
        local.month == now.month &&
        local.day == now.day;
    final y = DateTime(now.year, now.month, now.day - 1);
    final isYesterday =
        local.year == y.year && local.month == y.month && local.day == y.day;
    final hm = '${two(local.hour)}:${two(local.minute)}';
    if (isToday) return "aujourd'hui à $hm";
    if (isYesterday) return 'hier à $hm';
    return '${two(local.day)}/${two(local.month)} à $hm';
  }

  // ── Setters ───────────────────────────────────────────────────────────────

  set sortFuel(String v) {
    if (v == _sortFuel) return;
    _sortFuel = v;
    notifyListeners();
  }

  void setSearchLabel(String? label) {
    _searchLabel = label;
    notifyListeners();
  }

  // ── Profile sync ──────────────────────────────────────────────────────────

  void updateProfile(UserProfile p) {
    final next = _validFuel(p.fuel);
    if (next != _sortFuel) _sortFuel = next;
    _cacheRadiusKm = p.cacheRadiusKm;
    notifyListeners();
  }

  // ── Cache ─────────────────────────────────────────────────────────────────

  Future<void> loadCache() async {
    final cached = await StationsCache.load();
    if (cached == null) return;
    if (_stations.isNotEmpty) return;
    _stations = cached.stations
        .where((s) => s.distanceKm <= _cacheRadiusKm)
        .toList();
    _userPos = LatLng(cached.lat, cached.lon);
    _cacheSavedAt = cached.savedAt;
    _fromCache = true;
    notifyListeners();
  }

  // ── Map events ────────────────────────────────────────────────────────────

  /// Called by the map widget on every pan/zoom event.
  void onMapMoved(LatLngBounds bbox, double zoom) {
    if (zoom < _kMinZoom) {
      if (!_belowThreshold || _stations.isNotEmpty) {
        _belowThreshold = true;
        _stations = [];
        _bboxGeneration++;
        _debounceTimer?.cancel();
        notifyListeners();
      }
      return;
    }
    _belowThreshold = false;
    _lastBbox = bbox;
    _debounceTimer?.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 350), () {
      _doBboxFetch(bbox);
    });
  }

  Future<void> _doBboxFetch(LatLngBounds bbox) async {
    final gen = ++_bboxGeneration;
    _loading = true;
    _error = null;
    _loadingProgress = 0.05;
    notifyListeners();
    try {
      final center = bbox.center;
      final res = await fetchStationsInBbox(
        bbox: bbox,
        userLat: center.latitude,
        userLon: center.longitude,
        onProgress: (p) {
          if (_bboxGeneration == gen) {
            _loadingProgress = 0.15 + p * 0.85;
            notifyListeners();
          }
        },
        onPartial: (partial) {
          if (_bboxGeneration == gen) {
            _stations = partial;
            _fromCache = false;
            notifyListeners();
          }
        },
      );
      if (_bboxGeneration != gen) return;
      _stations = res;
      _fromCache = false;
      _cacheSavedAt = DateTime.now();
      notifyListeners();
      final radiusKm = _bboxRadiusKm(bbox);
      unawaited(
        StationsCache.save(
          lat: center.latitude,
          lon: center.longitude,
          radiusKm: radiusKm,
          stations: res,
        ),
      );
      unawaited(_enrichInBackground(center, radiusKm, res, gen));
    } catch (e) {
      if (_bboxGeneration != gen) return;
      _error = _friendlyError(e);
      if (_stations.isEmpty) await loadCache();
      notifyListeners();
    } finally {
      if (_bboxGeneration == gen) {
        _loading = false;
        _loadingProgress = null;
        notifyListeners();
      }
    }
  }

  Future<void> _enrichInBackground(
    LatLng center,
    double radiusKm,
    List<Station> baseline,
    int gen,
  ) async {
    try {
      final enriched = await enrichStationsWithOsm(
        baseline,
        center.latitude,
        center.longitude,
        radiusKm,
      );
      if (_bboxGeneration != gen) return;
      // Generation check above already guards concurrent fetches; identical()
      // is a secondary safety net in case _stations was replaced mid-enrichment.
      if (!identical(_stations, baseline)) return;
      _stations = enriched;
      notifyListeners();
      unawaited(
        StationsCache.save(
          lat: center.latitude,
          lon: center.longitude,
          radiusKm: radiusKm,
          stations: enriched,
        ),
      );
    } catch (_) {
      // best-effort
    }
  }

  static String _friendlyError(Object e) {
    final msg = e.toString();
    if (msg.contains('SocketException') ||
        msg.contains('Failed host lookup') ||
        msg.contains('NetworkException') ||
        msg.contains('Connection refused')) {
      return 'Pas de connexion internet.';
    }
    return msg.replaceFirst('Exception: ', '');
  }

  static double _bboxRadiusKm(LatLngBounds bbox) {
    final c = bbox.center;
    final dlat = (bbox.north - c.latitude) * 111.0;
    final dlon =
        (bbox.east - c.longitude) *
        111.0 *
        math.cos(c.latitude * math.pi / 180);
    return math.sqrt(dlat * dlat + dlon * dlon);
  }

  // ── Geolocation ───────────────────────────────────────────────────────────

  /// Geolocates and sets [userPos]. Does NOT fetch stations directly —
  /// the caller must move the map, which triggers [onMapMoved].
  Future<void> geolocateAndFetch() async {
    _geolocating = true;
    _error = null;
    notifyListeners();
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('Service de localisation désactivé.');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception('Permission de localisation refusée.');
      }
      final last = await Geolocator.getLastKnownPosition();
      if (last != null && _userPos == null) {
        _userPos = LatLng(last.latitude, last.longitude);
        notifyListeners();
      }
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 10),
        ),
      );
      _userPos = LatLng(pos.latitude, pos.longitude);
      notifyListeners();
    } catch (e) {
      _error = _friendlyError(e);
      notifyListeners();
      await loadCache();
      if (_stations.isNotEmpty) {
        _fromCache = true;
        notifyListeners();
      }
    } finally {
      _geolocating = false;
      notifyListeners();
    }
  }

  /// Refreshes by re-fetching the last known bbox.
  Future<void> refresh() async {
    final bbox = _lastBbox;
    if (bbox == null) return;
    await _doBboxFetch(bbox);
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }
}
