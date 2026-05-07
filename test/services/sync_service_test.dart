import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pleingaz/models/vehicles_store.dart';
import 'package:pleingaz/services/sync_service.dart';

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
  });
}
