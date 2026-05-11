import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pleingaz/widgets/profile/profile_header.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData.dark(),
      home: Scaffold(body: child),
    );

void main() {
  late TextEditingController ctrl;

  setUp(() => ctrl = TextEditingController(text: 'Rémi'));
  tearDown(() => ctrl.dispose());

  testWidgets('affiche badge Pro quand isPro', (tester) async {
    await tester.pumpWidget(_wrap(CompactProfileHeader(
      pseudoCtrl: ctrl,
      completion: 0.8,
      country: 'FR',
      onCountryChanged: (_) {},
      isAnonymous: false,
      userEmail: 'remi@test.fr',
      isPro: true,
    )));
    expect(find.text('⭐ Pro'), findsOneWidget);
    expect(find.text('◦ Anonyme'), findsNothing);
  });

  testWidgets('affiche badge Anonyme quand isAnonymous', (tester) async {
    await tester.pumpWidget(_wrap(CompactProfileHeader(
      pseudoCtrl: ctrl,
      completion: 0.2,
      country: 'FR',
      onCountryChanged: (_) {},
      isAnonymous: true,
      userEmail: null,
      isPro: false,
    )));
    expect(find.text('◦ Anonyme'), findsOneWidget);
    expect(find.text('⭐ Pro'), findsNothing);
  });

  testWidgets('affiche email quand connecté', (tester) async {
    await tester.pumpWidget(_wrap(CompactProfileHeader(
      pseudoCtrl: ctrl,
      completion: 1.0,
      country: 'FR',
      onCountryChanged: (_) {},
      isAnonymous: false,
      userEmail: 'remi@test.fr',
      isPro: false,
    )));
    expect(find.text('remi@test.fr'), findsOneWidget);
  });

  testWidgets('avatar affiche initiale du pseudo', (tester) async {
    await tester.pumpWidget(_wrap(CompactProfileHeader(
      pseudoCtrl: ctrl,
      completion: 0.5,
      country: 'FR',
      onCountryChanged: (_) {},
      isAnonymous: false,
      userEmail: null,
      isPro: false,
    )));
    expect(find.text('R'), findsOneWidget);
  });
}
