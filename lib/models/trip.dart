import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../services/app_prefs.dart';
import '../services/sync_service.dart';

part 'trip.freezed.dart';

/// Pousse une mutation trajet vers Firestore si l'utilisateur est connecté
/// (non-anonyme). Fire-and-forget : n'échoue jamais le flux local.
void _syncTrip(void Function(SyncService s, String uid) op) {
  final user = FirebaseAuth.instance.currentUser;
  if (user == null || user.isAnonymous) return;
  try {
    op(SyncService(), user.uid);
  } catch (_) {}
}

@freezed
abstract class Trip with _$Trip {
  const Trip._();

  const factory Trip({
    required String id,
    required DateTime date,
    required double km,
    required double litres,
    required double priceLitre,
    required String fuel,
    String? vehicleId,
    String? stationName,
    String? note,
    double? odometer,
    @Default(true) bool fullTank,
  }) = _Trip;

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id']?.toString() ?? '0',
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      km: (json['km'] as num?)?.toDouble() ?? 0,
      litres: (json['litres'] as num?)?.toDouble() ?? 0,
      priceLitre: (json['priceLitre'] as num?)?.toDouble() ?? 0,
      fuel: json['fuel']?.toString() ?? '',
      vehicleId: json['vehicleId']?.toString(),
      stationName: json['stationName']?.toString(),
      note: json['note']?.toString(),
      odometer: (json['odometer'] as num?)?.toDouble(),
      fullTank: json['fullTank'] as bool? ?? true,
    );
  }

  double get cost => litres * priceLitre;
  double get consoL100 => km > 0 ? litres / km * 100 : 0;

  Map<String, dynamic> toJson() => {
        'id': id,
        'date': date.toIso8601String(),
        'km': km,
        'litres': litres,
        'priceLitre': priceLitre,
        'fuel': fuel,
        if (vehicleId != null) 'vehicleId': vehicleId,
        'stationName': stationName,
        'note': note,
        if (odometer != null) 'odometer': odometer,
        'fullTank': fullTank,
      };
}

class TripStore {
  static Future<List<Trip>> loadAll() async {
    try {
      final raw = await AppPrefs.instance.readTripsRaw();
      if (raw == null || raw.isEmpty) return [];
      final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
      return list.map(Trip.fromJson).toList()
        ..sort((a, b) => b.date.compareTo(a.date));
    } catch (_) {
      return [];
    }
  }

  static Future<void> saveAll(List<Trip> trips) => AppPrefs.instance
      .writeTripsRaw(jsonEncode(trips.map((t) => t.toJson()).toList()));

  static Future<void> add(Trip trip) async {
    final trips = await loadAll();
    trips.insert(0, trip);
    await saveAll(trips);
    _syncTrip((s, uid) => s.saveTrip(uid, trip).ignore());
  }

  static Future<void> update(Trip updated) async {
    final trips = await loadAll();
    final i = trips.indexWhere((t) => t.id == updated.id);
    if (i >= 0) trips[i] = updated;
    await saveAll(trips);
    _syncTrip((s, uid) => s.saveTrip(uid, updated).ignore());
  }

  static Future<void> remove(String id) async {
    final trips = await loadAll();
    trips.removeWhere((t) => t.id == id);
    await saveAll(trips);
    _syncTrip((s, uid) => s.deleteTrip(uid, id).ignore());
  }
}
