// lib/services/app_prefs.dart
import 'package:shared_preferences/shared_preferences.dart';

/// Wrapper typé autour de [SharedPreferences].
/// Centralise **tous** les noms de clés de persistance de l'app dans une seule
/// classe [_Keys]. Chaque domaine (profil, véhicules, trajets, caches) a ses
/// getters/setters dédiés qui renvoient / écrivent des `String` JSON bruts —
/// la (dé)sérialisation reste la responsabilité du modèle appelant.
/// Convention de versioning : chaque clé est suffixée `_v<N>` pour autoriser
/// des migrations schema sans collision (cf. `profile_v2` qui a succédé à
/// `profile.*`).
/// Accès : `AppPrefs.instance`.
class AppPrefs {
  AppPrefs._();

  /// Singleton global. Thread-safe car [SharedPreferences.getInstance] l'est.
  static final AppPrefs instance = AppPrefs._();

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  // ── Profile (v2) ──────────────────────────────────────────────────────────

  Future<String?> readProfileRaw() async =>
      (await _prefs).getString(_Keys.profileV2);

  Future<void> writeProfileRaw(String json) async =>
      (await _prefs).setString(_Keys.profileV2, json);

  /// Lecture des anciennes clés `profile.*` — utilisé uniquement en fallback
  /// lors de la migration depuis la V1.
  Future<LegacyProfileRead> readLegacyProfile() async {
    final p = await _prefs;
    return LegacyProfileRead(
      pseudo: p.getString('profile.pseudo'),
      country: p.getString('profile.country'),
      marque: p.getString('profile.marque'),
      modele: p.getString('profile.modele'),
      version: p.getString('profile.version'),
      fuel: p.getString('profile.fuel'),
      conso: p.getDouble('profile.conso'),
      annualKm: p.getDouble('profile.annualKm'),
      cacheRadiusKm: p.getDouble('profile.cacheRadiusKm'),
      theme: p.getString('profile.theme'),
    );
  }

  // ── Vehicles (v1) ─────────────────────────────────────────────────────────

  Future<String?> readVehiclesRaw() async =>
      (await _prefs).getString(_Keys.vehiclesV1);

  Future<void> writeVehiclesRaw(String json) async =>
      (await _prefs).setString(_Keys.vehiclesV1, json);

  // ── Trips (v1) ────────────────────────────────────────────────────────────

  Future<String?> readTripsRaw() async =>
      (await _prefs).getString(_Keys.tripsV1);

  Future<void> writeTripsRaw(String json) async =>
      (await _prefs).setString(_Keys.tripsV1, json);

  // ── Stations cache (v1) ───────────────────────────────────────────────────

  Future<String?> readStationsCacheRaw() async =>
      (await _prefs).getString(_Keys.stationsCacheV1);

  Future<void> writeStationsCacheRaw(String json) async =>
      (await _prefs).setString(_Keys.stationsCacheV1, json);

  Future<void> clearStationsCache() async =>
      (await _prefs).remove(_Keys.stationsCacheV1);

  // ── Price history (v1) ────────────────────────────────────────────────────

  Future<String?> readPriceHistoryRaw() async =>
      (await _prefs).getString(_Keys.priceHistoryV1);

  Future<void> writePriceHistoryRaw(String json) async =>
      (await _prefs).setString(_Keys.priceHistoryV1, json);

  Future<void> clearPriceHistory() async =>
      (await _prefs).remove(_Keys.priceHistoryV1);

  // ── Fuel history API cache (v1, par pays) ─────────────────────────────────
  // Le timestamp est géré ici ; la logique d'expiration est laissée
  // à l'appelant via [readFuelHistoryTs]. Pas de logique ici.

  Future<String?> readFuelHistoryData(String country) async =>
      (await _prefs).getString(_Keys.fhaData(country));

  Future<int?> readFuelHistoryTs(String country) async =>
      (await _prefs).getInt(_Keys.fhaTs(country));

  Future<void> writeFuelHistory(String country, String data) async {
    final p = await _prefs;
    await p.setString(_Keys.fhaData(country), data);
    await p.setInt(
      _Keys.fhaTs(country),
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  Future<void> clearFuelHistory(String country) async {
    final p = await _prefs;
    await p.remove(_Keys.fhaData(country));
    await p.remove(_Keys.fhaTs(country));
  }

  // ── OSM brand cache (v1) ──────────────────────────────────────────────────

  Future<String?> readOsmBrandsRaw() async =>
      (await _prefs).getString(_Keys.osmBrandsV1);

  Future<void> writeOsmBrandsRaw(String json) async =>
      (await _prefs).setString(_Keys.osmBrandsV1, json);

  // ── Simulator params (v1) ─────────────────────────────────────────────────

  Future<String?> readSimulatorRaw() async =>
      (await _prefs).getString(_Keys.simulatorV1);

  Future<void> writeSimulatorRaw(String json) async =>
      (await _prefs).setString(_Keys.simulatorV1, json);
}

/// Valeurs des anciennes clés `profile.*` (lecture seule — pour migration)
class LegacyProfileRead {
  final String? pseudo;
  final String? country;
  final String? marque;
  final String? modele;
  final String? version;
  final String? fuel;
  final double? conso;
  final double? annualKm;
  final double? cacheRadiusKm;
  final String? theme;

  const LegacyProfileRead({
    this.pseudo,
    this.country,
    this.marque,
    this.modele,
    this.version,
    this.fuel,
    this.conso,
    this.annualKm,
    this.cacheRadiusKm,
    this.theme,
  });
}

class _Keys {
  static const profileV2 = 'profile_v2';
  static const vehiclesV1 = 'vehicles_v1';
  static const tripsV1 = 'trips_v1';
  static const stationsCacheV1 = 'stations_cache_v1';
  static const priceHistoryV1 = 'station_price_history_v1';
  static const osmBrandsV1 = 'osm_brands_v1';
  static const simulatorV1 = 'simulator_v1';

  static String fhaData(String country) =>
      'fha_v1_data_${country.toLowerCase()}';

  static String fhaTs(String country) =>
      'fha_v1_ts_${country.toLowerCase()}';
}
