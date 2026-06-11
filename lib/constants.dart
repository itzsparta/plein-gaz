// Constantes pures du domaine carburant.
// Les modèles (HistoryData, VehicleCatalog) sont ré-exportés pour compat.
export 'models/history_data.dart';
export 'models/vehicle_catalog.dart';

/// String constants for fuel names — use instead of bare string literals.
abstract final class Fuels {
  static const gazole = 'Gazole';
  static const sp95 = 'SP95';
  static const e10 = 'E10';
  static const sp98 = 'SP98';
  static const e85 = 'E85';
  static const electricite = 'Electricite';
}

const fuels = [Fuels.gazole, Fuels.sp95, Fuels.e10, Fuels.sp98, Fuels.e85];

/// Pays dont les données historiques sont disponibles.
const countries = <String, String>{
  'FR': 'France',
  'BE': 'Belgique',
  'LU': 'Luxembourg',
  'DE': 'Allemagne',
  'CH': 'Suisse',
  'IT': 'Italie',
  'ES': 'Espagne',
};

const fuelColors = <String, int>{
  'Gazole': 0xFFF59E0B,
  'SP95': 0xFF3B82F6,
  'E10': 0xFFD946EF,
  'SP98': 0xFFEF4444,
  'E85': 0xFF10B981,
};
