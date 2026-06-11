import 'package:pleingaz/models/user_profile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  // ────────────────────────────────────────────────────────────
  // UserProfile.defaults()
  // ────────────────────────────────────────────────────────────
  group('UserProfile.defaults()', () {
    test('fuel vaut "Gazole"', () {
      expect(UserProfile.defaults().fuel, 'Gazole');
    });

    test('conso vaut 6.5', () {
      expect(UserProfile.defaults().conso, 6.5);
    });

    test('annualKm vaut 15000', () {
      expect(UserProfile.defaults().annualKm, 15000);
    });

    test('country vaut "FR"', () {
      expect(UserProfile.defaults().country, 'FR');
    });

    test('cacheRadiusKm vaut 5', () {
      expect(UserProfile.defaults().cacheRadiusKm, 5);
    });

    test('themeMode vaut ThemeMode.dark', () {
      expect(UserProfile.defaults().themeMode, ThemeMode.dark);
    });

    test('pseudo est vide', () {
      expect(UserProfile.defaults().pseudo, '');
    });

    test('marque, modele, version sont null', () {
      final p = UserProfile.defaults();
      expect(p.marque, isNull);
      expect(p.modele, isNull);
      expect(p.version, isNull);
    });
  });

  // ────────────────────────────────────────────────────────────
  // UserProfile.copyWith() (freezed)
  // ────────────────────────────────────────────────────────────
  group('UserProfile.copyWith()', () {
    test('copyWith produit un objet distinct (pas la même référence)', () {
      final p = UserProfile.defaults();
      final copy = p.copyWith();
      expect(identical(p, copy), isFalse);
    });

    test('copyWith sans argument conserve toutes les valeurs', () {
      const p = UserProfile(
        pseudo: 'Alice',
        country: 'BE',
        marque: 'Peugeot',
        modele: '208',
        version: '1.2 PureTech',
        activeVehicleId: null,
        fuel: 'SP95',
        conso: 5.8,
        annualKm: 12000,
        cacheRadiusKm: 10,
        themeMode: ThemeMode.light,
      );
      final c = p.copyWith();
      expect(c, p);
    });

    test('modifier via copyWith ne change pas l\'original', () {
      final p = UserProfile.defaults();
      final c = p.copyWith(fuel: 'E85');
      expect(p.fuel, 'Gazole');
      expect(c.fuel, 'E85');
    });

    test('égalité de valeur (freezed)', () {
      final p1 = UserProfile.defaults();
      final p2 = UserProfile.defaults();
      expect(p1, equals(p2));
      expect(p1.hashCode, equals(p2.hashCode));
    });
  });

  // ────────────────────────────────────────────────────────────
  // Persistance : saveToPrefs() + load()
  // ────────────────────────────────────────────────────────────
  group('UserProfile save/load', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('saveToPrefs puis load restaure le profil', () async {
      const p = UserProfile(
        pseudo: 'Bob',
        country: 'DE',
        marque: 'Volkswagen',
        modele: 'Golf',
        version: '2.0 TDI',
        activeVehicleId: null,
        fuel: 'Gazole',
        conso: 4.9,
        annualKm: 20000,
        cacheRadiusKm: 15,
        themeMode: ThemeMode.light,
      );
      await p.saveToPrefs();

      final loaded = await UserProfile.load();
      expect(loaded.pseudo, 'Bob');
      expect(loaded.country, 'DE');
      expect(loaded.marque, 'Volkswagen');
      expect(loaded.modele, 'Golf');
      expect(loaded.fuel, 'Gazole');
      expect(loaded.conso, 4.9);
      expect(loaded.annualKm, 20000);
      expect(loaded.cacheRadiusKm, 15);
      expect(loaded.themeMode, ThemeMode.light);
    });

    test('saveToPrefs puis load restaure ThemeMode.dark', () async {
      final p = UserProfile.defaults().copyWith(themeMode: ThemeMode.dark);
      await p.saveToPrefs();
      final loaded = await UserProfile.load();
      expect(loaded.themeMode, ThemeMode.dark);
    });

    test('saveToPrefs puis load restaure ThemeMode.system', () async {
      final p = UserProfile.defaults().copyWith(themeMode: ThemeMode.system);
      await p.saveToPrefs();
      final loaded = await UserProfile.load();
      expect(loaded.themeMode, ThemeMode.system);
    });

    test('load sans données préalables utilise les défauts', () async {
      final p = await UserProfile.load();
      expect(p.fuel, 'Gazole');
      expect(p.country, 'FR');
      expect(p.themeMode, ThemeMode.dark);
    });

    test('saveToPrefs persiste le pseudo', () async {
      final p = UserProfile.defaults().copyWith(pseudo: 'Updated');
      await p.saveToPrefs();
      final loaded = await UserProfile.load();
      expect(loaded.pseudo, 'Updated');
    });

    test('saveToPrefs persiste le thème', () async {
      final p = UserProfile.defaults().copyWith(themeMode: ThemeMode.light);
      await p.saveToPrefs();
      final loaded = await UserProfile.load();
      expect(loaded.themeMode, ThemeMode.light);
    });

    test('version null est bien supprimée de SharedPreferences', () async {
      final p1 = UserProfile.defaults().copyWith(
        marque: 'Renault',
        modele: 'Clio',
        version: '1.0',
      );
      await p1.saveToPrefs();

      final p2 = UserProfile.defaults().copyWith(
        marque: null,
        modele: null,
        version: null,
      );
      await p2.saveToPrefs();

      final loaded = await UserProfile.load();
      expect(loaded.marque, isNull);
      expect(loaded.modele, isNull);
      expect(loaded.version, isNull);
    });
  });
}
