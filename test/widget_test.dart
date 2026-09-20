import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pleingaz/l10n/app_localizations.dart';
import 'package:pleingaz/main.dart';
import 'package:pleingaz/providers/app_bootstrap_provider.dart';
import 'package:pleingaz/widgets/vehicle_form_dialog.dart';

void main() {
  testWidgets('App boots', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          // Neutralise les initialisations réseau : le test vérifie seulement
          // que l'arbre se construit.
          appBootstrapProvider.overrideWith((ref) async {}),
        ],
        child: const CarbuSimulApp(),
      ),
    );
    expect(find.byType(CarbuSimulApp), findsOneWidget);
  });

  test('unsupported locales fall back to French', () {
    expect(resolveAppLocale(const Locale('en')), const Locale('fr'));
  });

  testWidgets('Vehicle form uses the active locale', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        locale: Locale('es'),
        localizationsDelegates: AppL10n.localizationsDelegates,
        supportedLocales: AppL10n.supportedLocales,
        home: VehicleFormDialog(),
      ),
    );

    expect(find.text('Nuevo vehículo'), findsOneWidget);
    expect(find.text('Nouveau véhicule'), findsNothing);
  });
}
