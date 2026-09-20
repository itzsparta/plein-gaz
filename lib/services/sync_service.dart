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
    await _vehicles(uid).doc(vehicle.id).set({
      ...vehicle.toJson(),
      'deleted': false,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// Suppression logique. Un effacement dur ne se propage pas : l'appareil
  /// distant, qui possède encore l'objet en local, le repousserait au prochain
  /// `mergeOnSignIn`. La pierre tombale, elle, survit au pull.
  Future<void> deleteVehicle(String uid, String vehicleId) =>
      _vehicles(uid).doc(vehicleId).set({
        'id': vehicleId,
        'deleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  Future<void> saveTrip(String uid, Trip trip) async {
    await _trips(uid).doc(trip.id).set({
      ...trip.toJson(),
      'deleted': false,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteTrip(String uid, String tripId) =>
      _trips(uid).doc(tripId).set({
        'id': tripId,
        'deleted': true,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

  Future<void> saveProfile(String uid, UserProfile profile) async {
    await _profile(uid).set({
      ...profile.toJson(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<List<Vehicle>> fetchVehicles(String uid) async {
    final snap = await _vehicles(uid).get();
    return snap.docs
        .where((d) => d.data()['deleted'] != true)
        .map((d) => Vehicle.fromJson(d.data()))
        .toList();
  }

  Future<List<Trip>> fetchTrips(String uid) async {
    final snap = await _trips(uid).get();
    return snap.docs
        .where((d) => d.data()['deleted'] != true)
        .map((d) => Trip.fromJson(d.data()))
        .toList();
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
      batch.set(_vehicles(uid).doc(v.id), {
        ...v.toJson(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    for (final t in trips) {
      batch.set(_trips(uid).doc(t.id), {
        ...t.toJson(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    }
    batch.set(_profile(uid), {
      ...profile.toJson(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await batch.commit();
  }

  /// Fusion bidirectionnelle à la connexion : pousse le local (merge par id)
  /// vers Firestore, puis tire le cloud → local. Les deux côtés convergent.
  Future<void> mergeOnSignIn(String uid) async {
    final localVehicles = await VehicleStore.loadAll();
    final localTrips = await TripStore.loadAll();
    final localProfile = await UserProfile.load();

    // Un lot par tranche de 500 écritures : limite dure de Firestore.
    // Pas de 'deleted': false ici : un push en masse ne doit jamais lever une
    // pierre tombale posée par un autre appareil. Seul un enregistrement
    // explicite (saveVehicle/saveTrip) — un utilisateur qui recree l'objet —
    // a le droit de le faire.
    final writes = <void Function(WriteBatch)>[
      for (final v in localVehicles)
        (b) => b.set(_vehicles(uid).doc(v.id), {
          ...v.toJson(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true)),
      for (final t in localTrips)
        (b) => b.set(_trips(uid).doc(t.id), {
          ...t.toJson(),
          'updatedAt': FieldValue.serverTimestamp(),
        }, SetOptions(merge: true)),
      (b) => b.set(_profile(uid), {
        ...localProfile.toJson(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)),
    ];

    for (var i = 0; i < writes.length; i += 500) {
      final batch = _db.batch();
      for (final write in writes.skip(i).take(500)) {
        write(batch);
      }
      await batch.commit();
    }

    await pullAll(uid);
  }

  /// Pull Firestore → local. Le cloud fait autorité : les listes distantes
  /// remplacent les listes locales, pierres tombales comprises. Sans cela une
  /// suppression effectuée sur un autre appareil serait annulée ici.
  ///
  /// N'est appelé qu'après [mergeOnSignIn], donc jamais sur un cloud vide.
  Future<void> pullAll(String uid) async {
    final vehicles = await fetchVehicles(uid);
    final trips = await fetchTrips(uid);
    final profile = await fetchProfile(uid);

    await VehicleStore.saveAll(vehicles);
    await TripStore.saveAll(trips);
    if (profile != null) await profile.saveToPrefs();
  }
}
