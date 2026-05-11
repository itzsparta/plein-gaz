import 'package:pleingaz/models/vehicles_store.dart';
import 'package:pleingaz/widgets/vehicle_form/info_section.dart';
import 'package:pleingaz/widgets/vehicle_form/plaque_section.dart';
import 'package:pleingaz/widgets/vehicle_form/type_selector.dart';
import 'package:pleingaz/widgets/vehicle_form/vehicle_type_ui.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _wrap(Widget child) => MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  group('stripModelPrefix', () {
    test('retire le préfixe modèle insensible à la casse', () {
      expect(stripModelPrefix('Clio IV 1.5 dCi', 'Clio'), 'IV 1.5 dCi');
      expect(stripModelPrefix('CLIO IV 1.5', 'clio'), 'IV 1.5');
    });

    test('préfixe absent ou modèle vide → chaîne inchangée', () {
      expect(stripModelPrefix('Golf VII', 'Clio'), 'Golf VII');
      expect(stripModelPrefix('Clio IV', null), 'Clio IV');
      expect(stripModelPrefix('Clio IV', ''), 'Clio IV');
    });
  });

  group('VehicleTypeUI', () {
    test('icône et couleur définies pour chaque type', () {
      for (final t in VehicleType.values) {
        expect(t.icon, isA<IconData>());
        expect(t.color, isA<Color>());
        expect(t.namePlaceholder, isNotEmpty);
      }
    });
  });

  group('VehicleTypeSelector', () {
    testWidgets('sélection déclenche onChanged avec le bon type',
        (tester) async {
      VehicleType? picked;
      await tester.pumpWidget(_wrap(
        VehicleTypeSelector(
          selected: VehicleType.voiture,
          onChanged: (v) => picked = v,
        ),
      ));
      await tester.tap(find.byIcon(Icons.two_wheeler));
      expect(picked, VehicleType.moto);
    });

    testWidgets('affiche toutes les options', (tester) async {
      await tester.pumpWidget(_wrap(
        VehicleTypeSelector(
          selected: VehicleType.voiture,
          onChanged: (_) {},
        ),
      ));
      for (final t in VehicleType.values) {
        expect(find.byIcon(t.icon), findsOneWidget);
      }
    });
  });

  group('VehicleInfoSection', () {
    testWidgets('champ nom contrôlé + sélection carburant', (tester) async {
      final nameCtrl = TextEditingController();
      final consoCtrl = TextEditingController();
      String? pickedFuel;
      await tester.pumpWidget(_wrap(VehicleInfoSection(
        nameCtrl: nameCtrl,
        consoCtrl: consoCtrl,
        vehicleType: VehicleType.voiture,
        typeColor: Colors.blue,
        fuel: 'SP95',
        onFuelChanged: (v) => pickedFuel = v,
      )));
      await tester.enterText(find.byType(TextField).first, 'Ma Clio');
      expect(nameCtrl.text, 'Ma Clio');
      expect(pickedFuel, isNull);
    });
  });

  group('VehiclePlaqueSection', () {
    testWidgets('appuyer sur le bouton recherche déclenche onLookup',
        (tester) async {
      var lookups = 0;
      await tester.pumpWidget(_wrap(VehiclePlaqueSection(
        controller: TextEditingController(text: 'AB123CD'),
        isSearching: false,
        onLookup: () => lookups++,
        selectedMarque: null,
        selectedModele: null,
        co2: null,
        puissance: null,
        vinBatch: null,
      )));
      await tester.tap(find.byIcon(Icons.search).last);
      await tester.pump();
      expect(lookups, 1);
    });

    testWidgets('affiche le spinner quand isSearching=true', (tester) async {
      await tester.pumpWidget(_wrap(VehiclePlaqueSection(
        controller: TextEditingController(),
        isSearching: true,
        onLookup: () {},
        selectedMarque: null,
        selectedModele: null,
        co2: null,
        puissance: null,
        vinBatch: null,
      )));
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('affiche chips CO2 + puissance quand marque/modèle connus',
        (tester) async {
      await tester.pumpWidget(_wrap(VehiclePlaqueSection(
        controller: TextEditingController(),
        isSearching: false,
        onLookup: () {},
        selectedMarque: 'Renault',
        selectedModele: 'Clio',
        co2: 99,
        puissance: 90,
        vinBatch: null,
      )));
      expect(find.text('99 g/km'), findsOneWidget);
      expect(find.text('90 ch'), findsOneWidget);
    });
  });
}
