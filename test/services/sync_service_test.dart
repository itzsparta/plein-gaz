import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pleingaz/models/trip.dart';
import 'package:pleingaz/models/vehicles_store.dart';
import 'package:pleingaz/services/sync_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('SyncService', () {
    test('saveVehicle écrit le document Firestore', () async {
      final fakeDb = FakeFirebaseFirestore();
      final service = SyncService(firestore: fakeDb);
      const vehicle = Vehicle(
        id: 'v1',
        name: 'Ma voiture',
        fuel: 'SP95',
        vehicleType: VehicleType.voiture,
        marque: 'Peugeot',
        modele: '208',
        version: '1.2',
        plaque: 'AB-123-CD',
        conso: 6.5,
      );
      await service.saveVehicle('uid1', vehicle);
      final doc = await fakeDb
          .collection('users')
          .doc('uid1')
          .collection('vehicles')
          .doc('v1')
          .get();
      expect(doc.exists, isTrue);
      expect(doc.data()!['name'], equals('Ma voiture'));
    });

    test('fetchVehicles retourne la liste depuis Firestore', () async {
      final fakeDb = FakeFirebaseFirestore();
      final service = SyncService(firestore: fakeDb);
      const vehicle = Vehicle(
        id: 'v1',
        name: 'Test',
        fuel: 'SP95',
        vehicleType: VehicleType.voiture,
        marque: 'Renault',
        modele: 'Clio',
        version: '1.0',
        plaque: 'XX-000-XX',
        conso: 5.5,
      );
      await service.saveVehicle('uid1', vehicle);
      final vehicles = await service.fetchVehicles('uid1');
      expect(vehicles.length, equals(1));
      expect(vehicles.first.name, equals('Test'));
    });

    test('deleteVehicle ecrit une pierre tombale au lieu d effacer', () async {
      final fakeDb = FakeFirebaseFirestore();
      final service = SyncService(firestore: fakeDb);
      const vehicle = Vehicle(id: 'v1', name: 'Ma voiture', fuel: 'SP95');
      await service.saveVehicle('uid1', vehicle);

      await service.deleteVehicle('uid1', 'v1');

      final doc = await fakeDb
          .collection('users')
          .doc('uid1')
          .collection('vehicles')
          .doc('v1')
          .get();
      expect(doc.exists, isTrue, reason: 'la pierre tombale doit subsister');
      expect(doc.data()!['deleted'], isTrue);
    });

    test('fetchVehicles ignore les pierres tombales', () async {
      final fakeDb = FakeFirebaseFirestore();
      final service = SyncService(firestore: fakeDb);
      await service.saveVehicle(
        'uid1',
        const Vehicle(id: 'v1', name: 'A', fuel: 'SP95'),
      );
      await service.saveVehicle(
        'uid1',
        const Vehicle(id: 'v2', name: 'B', fuel: 'SP95'),
      );

      await service.deleteVehicle('uid1', 'v1');

      final vehicles = await service.fetchVehicles('uid1');
      expect(vehicles.map((v) => v.id), equals(['v2']));
    });

    test('re-enregistrer un vehicule leve sa pierre tombale', () async {
      final fakeDb = FakeFirebaseFirestore();
      final service = SyncService(firestore: fakeDb);
      const vehicle = Vehicle(id: 'v1', name: 'A', fuel: 'SP95');
      await service.saveVehicle('uid1', vehicle);
      await service.deleteVehicle('uid1', 'v1');

      await service.saveVehicle('uid1', vehicle);

      final vehicles = await service.fetchVehicles('uid1');
      expect(vehicles.map((v) => v.id), equals(['v1']));
    });

    test(
      'deleteTrip ecrit une pierre tombale et fetchTrips l ignore',
      () async {
        final fakeDb = FakeFirebaseFirestore();
        final service = SyncService(firestore: fakeDb);
        final trip = Trip(
          id: 't1',
          date: DateTime(2026, 1, 15),
          km: 45,
          litres: 30,
          priceLitre: 1.789,
          fuel: 'SP95',
        );
        await service.saveTrip('uid1', trip);

        await service.deleteTrip('uid1', 't1');

        expect(await service.fetchTrips('uid1'), isEmpty);
        final doc = await fakeDb
            .collection('users')
            .doc('uid1')
            .collection('trips')
            .doc('t1')
            .get();
        expect(doc.data()!['deleted'], isTrue);
      },
    );

    test('pullAll propage une suppression partielle jusqu au local', () async {
      SharedPreferences.setMockInitialValues({});
      final fakeDb = FakeFirebaseFirestore();
      final service = SyncService(firestore: fakeDb);
      const a = Vehicle(id: 'v1', name: 'A', fuel: 'SP95');
      const b = Vehicle(id: 'v2', name: 'B', fuel: 'SP95');
      await VehicleStore.saveAll([a, b]);
      await service.saveVehicle('uid1', a);
      await service.saveVehicle('uid1', b);

      // Autre appareil : suppression de v1.
      await service.deleteVehicle('uid1', 'v1');

      await service.pullAll('uid1');

      final local = await VehicleStore.loadAll();
      expect(
        local.map((v) => v.id),
        equals(['v2']),
        reason: 'le vehicule supprime ne doit pas ressusciter',
      );
    });

    test('pullAll propage une suppression totale jusqu au local', () async {
      SharedPreferences.setMockInitialValues({});
      final fakeDb = FakeFirebaseFirestore();
      final service = SyncService(firestore: fakeDb);
      const a = Vehicle(id: 'v1', name: 'A', fuel: 'SP95');
      await VehicleStore.saveAll([a]);
      await service.saveVehicle('uid1', a);

      // Autre appareil : suppression du dernier vehicule.
      await service.deleteVehicle('uid1', 'v1');

      await service.pullAll('uid1');

      final local = await VehicleStore.loadAll();
      expect(
        local,
        isEmpty,
        reason: 'un cloud vide doit vider le local, pas etre ignore',
      );
    });

    test(
      'mergeOnSignIn ne ressuscite pas un vehicule supprime ailleurs',
      () async {
        SharedPreferences.setMockInitialValues({});
        final fakeDb = FakeFirebaseFirestore();
        final service = SyncService(firestore: fakeDb);
        const vehicle = Vehicle(id: 'v1', name: 'A', fuel: 'SP95');
        await VehicleStore.saveAll([vehicle]);

        // Un autre appareil a deja supprime v1 dans le cloud.
        await service.deleteVehicle('uid1', 'v1');

        await service.mergeOnSignIn('uid1');

        final local = await VehicleStore.loadAll();
        expect(
          local,
          isEmpty,
          reason: 'le vehicule supprime ailleurs ne doit pas ressusciter',
        );
        final doc = await fakeDb
            .collection('users')
            .doc('uid1')
            .collection('vehicles')
            .doc('v1')
            .get();
        expect(doc.data()!['deleted'], isTrue);
      },
    );

    test('syncAll ne ressuscite pas un vehicule supprime ailleurs', () async {
      SharedPreferences.setMockInitialValues({});
      final fakeDb = FakeFirebaseFirestore();
      final service = SyncService(firestore: fakeDb);
      const vehicle = Vehicle(id: 'v1', name: 'A', fuel: 'SP95');
      await VehicleStore.saveAll([vehicle]);

      // Un autre appareil a deja supprime v1 dans le cloud.
      await service.deleteVehicle('uid1', 'v1');

      await service.syncAll('uid1');

      final doc = await fakeDb
          .collection('users')
          .doc('uid1')
          .collection('vehicles')
          .doc('v1')
          .get();
      expect(
        doc.data()!['deleted'],
        isTrue,
        reason: 'syncAll ne doit pas lever la pierre tombale',
      );
    });

    test(
      'pullAll propage une suppression totale de trajets jusqu au local',
      () async {
        SharedPreferences.setMockInitialValues({});
        final fakeDb = FakeFirebaseFirestore();
        final service = SyncService(firestore: fakeDb);
        final trip = Trip(
          id: 't1',
          date: DateTime(2026, 1, 15),
          km: 45,
          litres: 30,
          priceLitre: 1.789,
          fuel: 'SP95',
        );
        await TripStore.saveAll([trip]);
        await service.saveTrip('uid1', trip);

        // Autre appareil : suppression du dernier trajet.
        await service.deleteTrip('uid1', 't1');

        await service.pullAll('uid1');

        final local = await TripStore.loadAll();
        expect(
          local,
          isEmpty,
          reason: 'un cloud vide doit vider le local, pas etre ignore',
        );
      },
    );
  });
}
