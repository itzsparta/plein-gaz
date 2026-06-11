import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/trip.dart';
import '../models/user_profile.dart';
import '../models/vehicles_store.dart';

class SyncService {
  final FirebaseFirestore _db;

  SyncService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _vehicles(String uid) =>
      _db.collection('users').doc(uid).collection('vehicles');

  CollectionReference<Map<String, dynamic>> _trips(String uid) =>
      _db.collection('users').doc(uid).collection('trips');

  DocumentReference<Map<String, dynamic>> _profile(String uid) =>
      _db.collection('users').doc(uid).collection('profile').doc('data');

  Future<void> saveVehicle(String uid, Vehicle vehicle) async {
    await _vehicles(uid).doc(vehicle.id).set(
      {...vehicle.toJson(), 'updatedAt': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );
  }

  Future<void> deleteVehicle(String uid, String vehicleId) =>
      _vehicles(uid).doc(vehicleId).delete();

  Future<void> saveTrip(String uid, Trip trip) async {
    await _trips(uid).doc(trip.id).set(
      {...trip.toJson(), 'updatedAt': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );
  }

  Future<void> deleteTrip(String uid, String tripId) =>
      _trips(uid).doc(tripId).delete();

  Future<void> saveProfile(String uid, UserProfile profile) async {
    await _profile(uid).set(
      {...profile.toJson(), 'updatedAt': FieldValue.serverTimestamp()},
      SetOptions(merge: true),
    );
  }

  Future<List<Vehicle>> fetchVehicles(String uid) async {
    final snap = await _vehicles(uid).get();
    return snap.docs.map((d) => Vehicle.fromJson(d.data())).toList();
  }

  Future<List<Trip>> fetchTrips(String uid) async {
    final snap = await _trips(uid).get();
    return snap.docs.map((d) => Trip.fromJson(d.data())).toList();
  }

  Future<UserProfile?> fetchProfile(String uid) async {
    final snap = await _profile(uid).get();
    if (!snap.exists) return null;
    return UserProfile.fromMap(snap.data()!);
  }

  /// Migration one-shot local → Firestore.
  Future<void> syncAll(String uid) async {
    final vehicles = await VehicleStore.loadAll();
    final trips = await TripStore.loadAll();
    final profile = await UserProfile.load();

    final batch = _db.batch();
    for (final v in vehicles) {
      batch.set(
        _vehicles(uid).doc(v.id),
        {...v.toJson(), 'updatedAt': FieldValue.serverTimestamp()},
      );
    }
    for (final t in trips) {
      batch.set(
        _trips(uid).doc(t.id),
        {...t.toJson(), 'updatedAt': FieldValue.serverTimestamp()},
      );
    }
    batch.set(
      _profile(uid),
      {...profile.toJson(), 'updatedAt': FieldValue.serverTimestamp()},
    );
    await batch.commit();
  }

  /// Fusion bidirectionnelle à la connexion : pousse le local (merge par id)
  /// vers Firestore, puis tire le cloud → local. Les deux côtés convergent.
  Future<void> mergeOnSignIn(String uid) async {
    final localVehicles = await VehicleStore.loadAll();
    final localTrips = await TripStore.loadAll();
    final localProfile = await UserProfile.load();

    for (final v in localVehicles) {
      await saveVehicle(uid, v);
    }
    for (final t in localTrips) {
      await saveTrip(uid, t);
    }
    await saveProfile(uid, localProfile);

    await pullAll(uid);
  }

  /// Pull Firestore → local.
  Future<void> pullAll(String uid) async {
    final vehicles = await fetchVehicles(uid);
    final trips = await fetchTrips(uid);
    final profile = await fetchProfile(uid);

    if (vehicles.isNotEmpty) await VehicleStore.saveAll(vehicles);
    if (trips.isNotEmpty) await TripStore.saveAll(trips);
    if (profile != null) await profile.saveToPrefs();
  }
}
