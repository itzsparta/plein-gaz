import 'package:flutter/material.dart';

import '../../app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/vehicles_store.dart';

extension VehicleTypeUI on VehicleType {
  IconData get icon => switch (this) {
        VehicleType.voiture => Icons.directions_car,
        VehicleType.moto => Icons.two_wheeler,
        VehicleType.utilitaire => Icons.local_shipping,
        VehicleType.autre => Icons.commute,
      };

  Color get color => switch (this) {
        VehicleType.voiture => kBlue,
        VehicleType.moto => kPurple,
        VehicleType.utilitaire => kCyan,
        VehicleType.autre => kAmber,
      };

  String get namePlaceholder => switch (this) {
        VehicleType.voiture => 'Ma Clio',
        VehicleType.moto => 'Ma Honda CB500',
        VehicleType.utilitaire => 'Mon Trafic',
        VehicleType.autre => 'Mon véhicule',
      };

  String localizedLabel(AppL10n l10n) => switch (this) {
        VehicleType.voiture => l10n.typeVoiture,
        VehicleType.moto => l10n.typeMoto,
        VehicleType.utilitaire => l10n.typeUtilitaire,
        VehicleType.autre => l10n.typeAutre,
      };

  String localizedNamePlaceholder(AppL10n l10n) => switch (this) {
        VehicleType.voiture => l10n.vehiclePlaceholderVoiture,
        VehicleType.moto => l10n.vehiclePlaceholderMoto,
        VehicleType.utilitaire => l10n.vehiclePlaceholderUtilitaire,
        VehicleType.autre => l10n.vehiclePlaceholderAutre,
      };
}

String stripModelPrefix(String version, String? modele) {
  if (modele == null || modele.isEmpty) return version;
  final prefix = modele.trim();
  if (version.toLowerCase().startsWith('${prefix.toLowerCase()} ')) {
    return version.substring(prefix.length + 1).trim();
  }
  return version;
}

extension ColorDarken on Color {
  Color darken([double amount = 0.1]) {
    assert(amount >= 0 && amount <= 1);
    final hsl = HSLColor.fromColor(this);
    final hslDark =
        hsl.withLightness((hsl.lightness - amount).clamp(0.0, 1.0));
    return hslDark.toColor();
  }
}
