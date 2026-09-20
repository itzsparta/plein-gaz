import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppL10n
/// returned by `AppL10n.of(context)`.
///
/// Applications need to include `AppL10n.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppL10n.localizationsDelegates,
///   supportedLocales: AppL10n.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppL10n.supportedLocales
/// property.
abstract class AppL10n {
  AppL10n(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppL10n of(BuildContext context) {
    return Localizations.of<AppL10n>(context, AppL10n)!;
  }

  static const LocalizationsDelegate<AppL10n> delegate = _AppL10nDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('es'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'PleinGaz'**
  String get appTitle;

  /// No description provided for @save.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancel;

  /// No description provided for @delete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get delete;

  /// No description provided for @edit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get edit;

  /// No description provided for @add.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter'**
  String get add;

  /// No description provided for @retry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get retry;

  /// No description provided for @search.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher'**
  String get search;

  /// No description provided for @close.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get close;

  /// No description provided for @loading.
  ///
  /// In fr, this message translates to:
  /// **'Chargement…'**
  String get loading;

  /// No description provided for @offlineBanner.
  ///
  /// In fr, this message translates to:
  /// **'Mode hors-ligne — données en cache'**
  String get offlineBanner;

  /// No description provided for @errorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Réseau inaccessible'**
  String get errorNetwork;

  /// No description provided for @errorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Une erreur est survenue'**
  String get errorGeneric;

  /// No description provided for @tabStations.
  ///
  /// In fr, this message translates to:
  /// **'Stations'**
  String get tabStations;

  /// No description provided for @tabMap.
  ///
  /// In fr, this message translates to:
  /// **'Carte'**
  String get tabMap;

  /// No description provided for @tabList.
  ///
  /// In fr, this message translates to:
  /// **'Liste'**
  String get tabList;

  /// No description provided for @tabTrips.
  ///
  /// In fr, this message translates to:
  /// **'Trajets'**
  String get tabTrips;

  /// No description provided for @tabSimulator.
  ///
  /// In fr, this message translates to:
  /// **'Simulateur'**
  String get tabSimulator;

  /// No description provided for @tabProfile.
  ///
  /// In fr, this message translates to:
  /// **'Profil'**
  String get tabProfile;

  /// No description provided for @vehicleAdd.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau véhicule'**
  String get vehicleAdd;

  /// No description provided for @vehicleEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le véhicule'**
  String get vehicleEdit;

  /// No description provided for @vehicleNameRequired.
  ///
  /// In fr, this message translates to:
  /// **'Le nom est obligatoire'**
  String get vehicleNameRequired;

  /// No description provided for @vehicleName.
  ///
  /// In fr, this message translates to:
  /// **'Nom du véhicule'**
  String get vehicleName;

  /// No description provided for @vehicleFuel.
  ///
  /// In fr, this message translates to:
  /// **'Carburant'**
  String get vehicleFuel;

  /// No description provided for @vehicleConsumption.
  ///
  /// In fr, this message translates to:
  /// **'Conso'**
  String get vehicleConsumption;

  /// No description provided for @vehicleConsumptionUnit.
  ///
  /// In fr, this message translates to:
  /// **'L/100'**
  String get vehicleConsumptionUnit;

  /// No description provided for @vehiclePlaqueNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Plaque non trouvée'**
  String get vehiclePlaqueNotFound;

  /// No description provided for @vehiclePlaceholderVoiture.
  ///
  /// In fr, this message translates to:
  /// **'Ma Clio'**
  String get vehiclePlaceholderVoiture;

  /// No description provided for @vehiclePlaceholderMoto.
  ///
  /// In fr, this message translates to:
  /// **'Ma Honda CB500'**
  String get vehiclePlaceholderMoto;

  /// No description provided for @vehiclePlaceholderUtilitaire.
  ///
  /// In fr, this message translates to:
  /// **'Mon Trafic'**
  String get vehiclePlaceholderUtilitaire;

  /// No description provided for @vehiclePlaceholderAutre.
  ///
  /// In fr, this message translates to:
  /// **'Mon véhicule'**
  String get vehiclePlaceholderAutre;

  /// No description provided for @catalogAdeme.
  ///
  /// In fr, this message translates to:
  /// **'Catalogue ADEME'**
  String get catalogAdeme;

  /// No description provided for @searchByPlate.
  ///
  /// In fr, this message translates to:
  /// **'Recherche par plaque'**
  String get searchByPlate;

  /// No description provided for @brand.
  ///
  /// In fr, this message translates to:
  /// **'Marque'**
  String get brand;

  /// No description provided for @model.
  ///
  /// In fr, this message translates to:
  /// **'Modèle'**
  String get model;

  /// No description provided for @motorisation.
  ///
  /// In fr, this message translates to:
  /// **'Motorisation'**
  String get motorisation;

  /// No description provided for @tripCost.
  ///
  /// In fr, this message translates to:
  /// **'Coût'**
  String get tripCost;

  /// No description provided for @tripDistance.
  ///
  /// In fr, this message translates to:
  /// **'Distance'**
  String get tripDistance;

  /// No description provided for @tripLiters.
  ///
  /// In fr, this message translates to:
  /// **'Litres'**
  String get tripLiters;

  /// No description provided for @tripPriceLiter.
  ///
  /// In fr, this message translates to:
  /// **'Prix au litre'**
  String get tripPriceLiter;

  /// No description provided for @tripStation.
  ///
  /// In fr, this message translates to:
  /// **'Station'**
  String get tripStation;

  /// No description provided for @tripNote.
  ///
  /// In fr, this message translates to:
  /// **'Note'**
  String get tripNote;

  /// No description provided for @tripAdd.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau trajet'**
  String get tripAdd;

  /// No description provided for @typeVoiture.
  ///
  /// In fr, this message translates to:
  /// **'Voiture'**
  String get typeVoiture;

  /// No description provided for @typeMoto.
  ///
  /// In fr, this message translates to:
  /// **'Moto'**
  String get typeMoto;

  /// No description provided for @typeUtilitaire.
  ///
  /// In fr, this message translates to:
  /// **'Utilitaire'**
  String get typeUtilitaire;

  /// No description provided for @typeAutre.
  ///
  /// In fr, this message translates to:
  /// **'Autre'**
  String get typeAutre;
}

class _AppL10nDelegate extends LocalizationsDelegate<AppL10n> {
  const _AppL10nDelegate();

  @override
  Future<AppL10n> load(Locale locale) {
    return SynchronousFuture<AppL10n>(lookupAppL10n(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['es', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppL10nDelegate old) => false;
}

AppL10n lookupAppL10n(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'es':
      return AppL10nEs();
    case 'fr':
      return AppL10nFr();
  }

  throw FlutterError(
    'AppL10n.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
