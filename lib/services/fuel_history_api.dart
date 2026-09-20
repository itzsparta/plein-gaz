import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants.dart';
import 'app_prefs.dart';
import 'http_retry.dart';

/// URL de base du Cloudflare Worker (voir scripts/fuel_proxy/).
/// Remplacer par l'URL obtenue après `wrangler deploy`.
const kFuelHistoryWorkerUrl = 'https://fuel-history.example.workers.dev';

/// Durée de vie du cache local — l'EU Oil Bulletin est hebdomadaire.
const _kCacheTtl = Duration(days: 7);

// ─────────────────────────────────────────────────────────────────────────────

enum FuelHistorySource {
  /// Données fraîches du réseau (< 7 jours).
  network,

  /// Données lues depuis le cache local (< 7 jours).
  cache,

  /// Cache périmé utilisé en fallback réseau indisponible.
  staleCache,
}

class FuelHistoryResult {
  final HistoryData data;
  final FuelHistorySource source;

  /// Date de la dernière mise en cache (null si source == network avant cache).
  final DateTime? cacheDate;

  const FuelHistoryResult(this.data, this.source, {this.cacheDate});

  bool get isStale => source == FuelHistorySource.staleCache;
}

// ─────────────────────────────────────────────────────────────────────────────

/// Charge et met en cache l'historique hebdomadaire des prix carburant.
///
/// Hiérarchie :
///   1. Cache local frais (< 7 j) → retour immédiat.
///   2. Appel réseau → mise en cache → retour.
///   3. Cache périmé (si réseau indisponible) → [FuelHistorySource.staleCache].
///   4. Lève [FuelHistoryApiException] si toutes les sources échouent.
class FuelHistoryApi {
  FuelHistoryApi._();

  /// Retourne les données pour [country] (code ISO-2, ex. 'BE').
  static Future<FuelHistoryResult> fetch(String country) async {
    final cached = await _loadCache(country, acceptStale: false);
    if (cached != null) {
      return FuelHistoryResult(
        cached,
        FuelHistorySource.cache,
        cacheDate: await _cacheDate(country),
      );
    }

    try {
      final data = await _fetchNetwork(country);
      return FuelHistoryResult(
        data,
        FuelHistorySource.network,
        cacheDate: await _cacheDate(country),
      );
    } on FuelHistoryApiException {
      final stale = await _loadCache(country, acceptStale: true);
      if (stale != null) {
        return FuelHistoryResult(
          stale,
          FuelHistorySource.staleCache,
          cacheDate: await _cacheDate(country),
        );
      }
      rethrow;
    }
  }

  /// Force un appel réseau même si le cache est frais.
  static Future<FuelHistoryResult> refresh(String country) async {
    final data = await _fetchNetwork(country);
    return FuelHistoryResult(
      data,
      FuelHistorySource.network,
      cacheDate: await _cacheDate(country),
    );
  }

  /// Supprime le cache d'un pays (ex. pour forcer un refresh manuel).
  static Future<void> clearCache(String country) =>
      AppPrefs.instance.clearFuelHistory(country);

  // ── Réseau ─────────────────────────────────────────────────────────────────

  static Future<HistoryData> _fetchNetwork(String country) async {
    final uri = Uri.parse(
      '$kFuelHistoryWorkerUrl?country=${Uri.encodeComponent(country.toLowerCase())}',
    );

    late final http.Response response;
    try {
      response = await httpGetRetry(
        uri,
        headers: const {'Accept': 'application/json'},
        timeout: const Duration(seconds: 20),
      );
    } on Exception catch (e) {
      throw FuelHistoryApiException('Réseau inaccessible : $e');
    }

    if (response.statusCode != 200) {
      throw FuelHistoryApiException(
        'Erreur serveur ${response.statusCode} pour $country.',
      );
    }

    late final Map<String, dynamic> json;
    try {
      json = jsonDecode(response.body) as Map<String, dynamic>;
    } catch (_) {
      throw const FuelHistoryApiException(
        'Réponse serveur invalide (JSON malformé).',
      );
    }

    final data = HistoryData.fromJson(json);
    await _saveCache(country, response.body);
    return data;
  }

  // ── Cache (via AppPrefs) ────────────────────────────────────────────────────

  static Future<HistoryData?> _loadCache(
    String country, {
    required bool acceptStale,
  }) async {
    final raw = await AppPrefs.instance.readFuelHistoryData(country);
    final ts = await AppPrefs.instance.readFuelHistoryTs(country);
    if (raw == null || ts == null) return null;
    if (!acceptStale) {
      final age = DateTime.now().millisecondsSinceEpoch - ts;
      if (age > _kCacheTtl.inMilliseconds) return null;
    }
    try {
      return HistoryData.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  static Future<void> _saveCache(String country, String raw) =>
      AppPrefs.instance.writeFuelHistory(country, raw);

  static Future<DateTime?> _cacheDate(String country) async {
    final ts = await AppPrefs.instance.readFuelHistoryTs(country);
    return ts == null ? null : DateTime.fromMillisecondsSinceEpoch(ts);
  }
}

// ─────────────────────────────────────────────────────────────────────────────

class FuelHistoryApiException implements Exception {
  final String message;
  const FuelHistoryApiException(this.message);
  @override
  String toString() => message;
}
