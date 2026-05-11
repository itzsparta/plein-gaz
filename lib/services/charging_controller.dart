// lib/services/charging_controller.dart
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_map/flutter_map.dart';

import '../models/charging_station.dart';
import 'charging_service.dart';

const double _kMinZoom = 10.0;

class ChargingController extends ChangeNotifier {
  bool _loading = false;
  bool _fromCache = false;
  String? _error;
  List<ChargingStation> _stations = [];
  bool _belowThreshold = true;
  double? _loadingProgress;

  int _generation = 0;
  Timer? _debounce;
  LatLngBounds? _lastBbox;

  bool get loading => _loading;
  bool get fromCache => _fromCache;
  String? get error => _error;
  List<ChargingStation> get stations => _stations;
  bool get belowThreshold => _belowThreshold;
  double? get loadingProgress => _loadingProgress;

  void onMapMoved(LatLngBounds bbox, double zoom) {
    if (zoom < _kMinZoom) {
      if (!_belowThreshold || _stations.isNotEmpty) {
        _belowThreshold = true;
        _stations = [];
        _generation++;
        _debounce?.cancel();
        notifyListeners();
      }
      return;
    }
    _belowThreshold = false;
    _lastBbox = bbox;
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 600), () => _fetch(bbox));
  }

  void clear() {
    _stations = [];
    _loading = false;
    _fromCache = false;
    _loadingProgress = null;
    _generation++;
    _debounce?.cancel();
    notifyListeners();
  }

  Future<void> refresh() async {
    final bbox = _lastBbox;
    if (bbox == null) return;
    _debounce?.cancel();
    await _fetch(bbox);
  }

  Future<void> _fetch(LatLngBounds bbox) async {
    final gen = ++_generation;
    _loading = true;
    _fromCache = false;
    _error = null;
    _loadingProgress = 0.05;
    notifyListeners();
    try {
      var wasStale = false;
      final result = await fetchChargingInBbox(
        bbox: bbox,
        userLat: bbox.center.latitude,
        userLon: bbox.center.longitude,
        onProgress: (p) {
          if (_generation != gen) return;
          _loadingProgress = 0.1 + p * 0.9;
          notifyListeners();
        },
        onPartial: (partial) {
          if (_generation != gen) return;
          _stations = partial;
          _fromCache = false;
          notifyListeners();
        },
        onStale: () {
          // onStale signals cache hit — do NOT call notifyListeners() here.
          // Stations are updated after the await completes.
          wasStale = true;
        },
      );
      if (_generation != gen) return;
      _stations = result;
      _fromCache = wasStale;
    } catch (e) {
      if (_generation != gen) return;
      _error = e.toString().replaceFirst('Exception: ', '');
    } finally {
      if (_generation == gen) {
        _loading = false;
        _loadingProgress = null;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }
}
