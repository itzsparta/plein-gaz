// lib/models/user_profile.dart
import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../constants.dart';
import '../services/app_prefs.dart';
import '../services/sync_service.dart';

part 'user_profile.freezed.dart';

@freezed
abstract class UserProfile with _$UserProfile {
  const UserProfile._();

  const factory UserProfile({
    required String pseudo,
    required String country,
    required String? marque,
    required String? modele,
    required String? version,
    required String? activeVehicleId,
    required String fuel,
    required double conso,
    required double annualKm,
    required double cacheRadiusKm,
    required ThemeMode themeMode,
  }) = _UserProfile;

  factory UserProfile.defaults() => const UserProfile(
        pseudo: '',
        country: 'FR',
        marque: null,
        modele: null,
        version: null,
        activeVehicleId: null,
        fuel: Fuels.gazole,
        conso: 6.5,
        annualKm: 15000,
        cacheRadiusKm: 5,
        themeMode: ThemeMode.dark,
      );

  factory UserProfile.fromMap(Map<String, dynamic> json) {
    return UserProfile(
      pseudo: (json['pseudo'] as String?) ?? '',
      country: (json['country'] as String?) ?? 'FR',
      marque: json['marque'] as String?,
      modele: json['modele'] as String?,
      version: json['version'] as String?,
      activeVehicleId: json['activeVehicleId'] as String?,
      fuel: (json['fuel'] as String?) ?? Fuels.gazole,
      conso: (json['conso'] as num?)?.toDouble() ?? 6.5,
      annualKm: (json['annualKm'] as num?)?.toDouble() ?? 15000,
      cacheRadiusKm: (json['cacheRadiusKm'] as num?)?.toDouble() ?? 5,
      themeMode: _themeFromString(json['theme'] as String?),
    );
  }

  Map<String, dynamic> toJson() => {
        'pseudo': pseudo,
        'country': country,
        'marque': marque,
        'modele': modele,
        'version': version,
        'activeVehicleId': activeVehicleId,
        'fuel': fuel,
        'conso': conso,
        'annualKm': annualKm,
        'cacheRadiusKm': cacheRadiusKm,
        'theme': _themeToString(themeMode),
      };

  /// Loads the profile from SharedPreferences (via [AppPrefs]).
  static Future<UserProfile> load() async {
    try {
      final raw = await AppPrefs.instance.readProfileRaw();
      if (raw != null) {
        return UserProfile.fromMap(jsonDecode(raw) as Map<String, dynamic>);
      }
      return _fromLegacy(await AppPrefs.instance.readLegacyProfile());
    } catch (_) {
      return UserProfile.defaults();
    }
  }

  /// Persists the profile as a single JSON entry — write is atomic.
  /// Pousse aussi vers Firestore si l'utilisateur est connecté (non-anonyme).
  Future<void> saveToPrefs() async {
    await AppPrefs.instance.writeProfileRaw(jsonEncode(toJson()));
    // Accès Firebase défensif : ne pas faire échouer la sauvegarde locale si
    // Firebase n'est pas initialisé (ex. environnement de test).
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null && !user.isAnonymous) {
        SyncService().saveProfile(user.uid, this).ignore();
      }
    } catch (_) {}
  }

  static UserProfile _fromLegacy(LegacyProfileRead l) => UserProfile(
        pseudo: l.pseudo ?? '',
        country: l.country ?? 'FR',
        marque: l.marque,
        modele: l.modele,
        version: l.version,
        activeVehicleId: null,
        fuel: l.fuel ?? Fuels.gazole,
        conso: l.conso ?? 6.5,
        annualKm: l.annualKm ?? 15000,
        cacheRadiusKm: l.cacheRadiusKm ?? 5,
        themeMode: _themeFromString(l.theme),
      );
}

ThemeMode _themeFromString(String? s) {
  switch (s) {
    case 'light':
      return ThemeMode.light;
    case 'system':
      return ThemeMode.system;
    case 'dark':
    default:
      return ThemeMode.dark;
  }
}

String _themeToString(ThemeMode m) {
  switch (m) {
    case ThemeMode.light:
      return 'light';
    case ThemeMode.system:
      return 'system';
    case ThemeMode.dark:
      return 'dark';
  }
}
