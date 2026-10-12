# PleinGaz

Application Flutter pour payer son carburant moins cher : prix à la pompe en
temps réel sur une carte, bornes de recharge, historique des prix depuis 2007
et simulateur de coût (dont le passage à l'E85 ou à l'électrique).

<img src="docs/flutter_01.png" alt="Écran profil de PleinGaz" width="280" align="right">

## Fonctionnalités

- **Carte et liste des stations** avec les prix du jour (données
  gouvernementales, flux instantané v2). Chargement par zone visible, avec
  debounce et cache.
- **Bornes de recharge IRVE** (jeu de données ODRE), quand le carburant choisi
  est l'électricité.
- **Historique hebdomadaire des prix** par pays européen, tiré de l'EU Weekly
  Oil Bulletin, depuis 2007 pour la France.
- **Simulateur** : coût annuel selon la consommation et le kilométrage,
  rentabilité d'un changement de carburant (E85 avec surconsommation,
  électrique), CO₂ émis, tendance et volatilité des prix.
- **Trajets** : journal des pleins et trajets, export PDF et CSV, planificateur
  d'itinéraire (OSRM, Nominatim) avec les stations sur la route.
- **Compte et synchronisation** : connexion Google ou Apple, sauvegarde dans
  Firestore.
- **Mode hors ligne** : cache des stations et des tuiles de carte.
- Thème clair ou sombre, interface en français et en espagnol.

<br clear="right">

## Architecture

| Couche | Choix |
|---|---|
| État | Riverpod 3 (`AsyncNotifier` pour le profil, contrôleurs pour les stations et les bornes) |
| Modèles | `freezed`, fichiers générés committés |
| Réseau | `http` avec retry, hiérarchie cache frais → réseau → cache périmé |
| Carte | `flutter_map` (OpenStreetMap) |
| Graphiques | `fl_chart` |
| Backend | Firebase Auth et Firestore, un Cloudflare Worker pour l'historique des prix |
| Monétisation | RevenueCat (version Pro), AdMob |
| Observabilité | Sentry, `logging` |

Le détail des flux de données est dans [`CLAUDE.md`](CLAUDE.md) et
[`ARCHITECTURE.md`](ARCHITECTURE.md).

### Pipeline de l'historique des prix

Le Worker de [`scripts/fuel_proxy/`](scripts/fuel_proxy/) télécharge le
fichier Excel de la Commission européenne, le parse et sert un JSON par pays,
mis en cache dans Cloudflare KV. Une tâche planifiée reconstruit l'historique
deux fois par semaine. Chaque écriture est validée avant d'être publiée :
au moins 500 semaines, numéros de semaine ISO calculés en UTC, refus de toute
mise à jour qui raccourcirait l'historique.

## Lancer le projet

Prérequis : Flutter 3.x, un projet Firebase.

```bash
flutter pub get
flutterfire configure                       # génère lib/firebase_options.dart
cp lib/services/secrets.dart.example lib/services/secrets.dart
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Une clé laissée vide dans `secrets.dart` désactive la fonctionnalité
correspondante (Sentry, publicités, achats) sans casser l'app.

Worker :

```bash
cd scripts/fuel_proxy
npm install
npm test
npm run dev
```

## Tests

```bash
flutter analyze
flutter test
```

19 fichiers de tests Flutter (logique du simulateur, services de stations et
de bornes, planificateur, synchronisation, widgets) et 3 suites Node pour le
parsing et la validation de l'historique.
