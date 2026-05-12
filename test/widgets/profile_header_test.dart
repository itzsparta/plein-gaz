import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pleingaz/models/user_profile.dart';
import 'package:pleingaz/widgets/profile/profile_header.dart';

Widget _wrap(Widget child) => MaterialApp(
      theme: ThemeData.dark(),
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  late TextEditingController ctrl;

  setUp(() => ctrl = TextEditingController(text: 'Rémi'));
  tearDown(() => ctrl.dispose());

  testWidgets('ProfileHeroHeader se rend sans erreur', (tester) async {
    await tester.pumpWidget(_wrap(ProfileHeroHeader(
      pseudoCtrl: ctrl,
      profile: UserProfile.defaults(),
      onCountryChanged: (_) {},
      isAnonymous: false,
      userEmail: 'remi@test.fr',
      isPro: false,
      onVehicleTap: () {},
      onUpgradeTap: () {},
      onSignInTap: () {},
    )));
    expect(find.byType(ProfileHeroHeader), findsOneWidget);
  });

  testWidgets('affiche badge Pro quand isPro', (tester) async {
    await tester.pumpWidget(_wrap(ProfileHeroHeader(
      pseudoCtrl: ctrl,
      profile: UserProfile.defaults(),
      onCountryChanged: (_) {},
      isAnonymous: false,
      userEmail: 'remi@test.fr',
      isPro: true,
      onVehicleTap: () {},
      onUpgradeTap: () {},
      onSignInTap: () {},
    )));
    expect(find.textContaining('Pro'), findsWidgets);
    expect(find.text('Anonyme'), findsNothing);
  });

  testWidgets('affiche badge Anonyme quand isAnonymous', (tester) async {
    await tester.pumpWidget(_wrap(ProfileHeroHeader(
      pseudoCtrl: ctrl,
      profile: UserProfile.defaults(),
      onCountryChanged: (_) {},
      isAnonymous: true,
      userEmail: null,
      isPro: false,
      onVehicleTap: () {},
      onUpgradeTap: () {},
      onSignInTap: () {},
    )));
    expect(find.text('Anonyme'), findsOneWidget);
  });

  testWidgets('affiche email quand connecté', (tester) async {
    await tester.pumpWidget(_wrap(ProfileHeroHeader(
      pseudoCtrl: ctrl,
      profile: UserProfile.defaults(),
      onCountryChanged: (_) {},
      isAnonymous: false,
      userEmail: 'remi@test.fr',
      isPro: false,
      onVehicleTap: () {},
      onUpgradeTap: () {},
      onSignInTap: () {},
    )));
    expect(find.text('remi@test.fr'), findsOneWidget);
  });

  testWidgets('_CarStrip affiche message ajouter si marque == null',
      (tester) async {
    await tester.pumpWidget(_wrap(ProfileHeroHeader(
      pseudoCtrl: ctrl,
      profile: UserProfile.defaults(), // marque == null par défaut
      onCountryChanged: (_) {},
      isAnonymous: false,
      userEmail: null,
      isPro: false,
      onVehicleTap: () {},
      onUpgradeTap: () {},
      onSignInTap: () {},
    )));
    expect(find.textContaining('ajouter'), findsWidgets);
  });

  testWidgets('_UpgradeBanner est visible quand !isPro', (tester) async {
    await tester.pumpWidget(_wrap(ProfileHeroHeader(
      pseudoCtrl: ctrl,
      profile: UserProfile.defaults(),
      onCountryChanged: (_) {},
      isAnonymous: false,
      userEmail: null,
      isPro: false,
      onVehicleTap: () {},
      onUpgradeTap: () {},
      onSignInTap: () {},
    )));
    expect(find.text('Plein Gaz Pro'), findsOneWidget);
  });

  testWidgets('_UpgradeBanner est absent quand isPro', (tester) async {
    await tester.pumpWidget(_wrap(ProfileHeroHeader(
      pseudoCtrl: ctrl,
      profile: UserProfile.defaults(),
      onCountryChanged: (_) {},
      isAnonymous: false,
      userEmail: null,
      isPro: true,
      onVehicleTap: () {},
      onUpgradeTap: () {},
      onSignInTap: () {},
    )));
    expect(find.text('Plein Gaz Pro'), findsNothing);
  });

  testWidgets('_AuthBanner est visible quand isAnonymous', (tester) async {
    await tester.pumpWidget(_wrap(ProfileHeroHeader(
      pseudoCtrl: ctrl,
      profile: UserProfile.defaults(),
      onCountryChanged: (_) {},
      isAnonymous: true,
      userEmail: null,
      isPro: false,
      onVehicleTap: () {},
      onUpgradeTap: () {},
      onSignInTap: () {},
    )));
    expect(find.textContaining('connecter'), findsOneWidget);
  });

  testWidgets('_AuthBanner est absent quand non anonyme', (tester) async {
    await tester.pumpWidget(_wrap(ProfileHeroHeader(
      pseudoCtrl: ctrl,
      profile: UserProfile.defaults(),
      onCountryChanged: (_) {},
      isAnonymous: false,
      userEmail: 'remi@test.fr',
      isPro: false,
      onVehicleTap: () {},
      onUpgradeTap: () {},
      onSignInTap: () {},
    )));
    expect(find.textContaining('connecter'), findsNothing);
  });

  testWidgets('avatar affiche initiale du pseudo', (tester) async {
    await tester.pumpWidget(_wrap(ProfileHeroHeader(
      pseudoCtrl: ctrl, // texte = 'Rémi'
      profile: UserProfile.defaults(),
      onCountryChanged: (_) {},
      isAnonymous: false,
      userEmail: null,
      isPro: false,
      onVehicleTap: () {},
      onUpgradeTap: () {},
      onSignInTap: () {},
    )));
    expect(find.text('R'), findsOneWidget);
  });
}
