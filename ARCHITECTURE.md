# Index de l'application (Dossier lib/)

## ⚙️ Cœur, Données & Configuration
- `main.dart` : Point d'entrée de l'application.
- `app_theme.dart` : Couleurs, typographies et thème global.
- `user_profile.dart` : Modèle et gestion de l'état du profil utilisateur.
- `data.dart` : Données statiques (catalogues véhicules, historiques bruts).

## 📱 Pages (Vues principales)
- `home_page.dart` : Écran d'accueil (Simulateur et graphiques).
- `stations_page.dart` : Écran de recherche des stations (Carte & Liste).
- `profile_page.dart` : Écran des paramètres et du profil.
- `trips_page.dart` : Écran de gestion des trajets.

## 🧠 Services (Logique Métier, API & Contrôleurs)
- `stations_service.dart` : Requêtes réseau et manipulation des données de stations.
- `stations_controller.dart` : Gestion de l'état pour la page des stations et géolocalisation.
- `simulator_logic.dart` : Moteur mathématique et algorithmes du simulateur.

## 🧩 Widgets (Composants UI isolés)
- `address_search_bar.dart` : Barre de recherche d'adresses.
- `fuel_history_chart.dart` : Composant graphique (fl_chart) pour l'historique des prix.
- `simulation_result_card.dart` : Affichage des résultats (rentable/non rentable, KPI).
- `simulator_form.dart` : Interface des champs de saisie et sélection des véhicules.
- `stations_map.dart` : Composant de la carte interactive (FlutterMap).
- `stations_top_bar.dart` : Barre supérieure de filtres et d'options pour les stations.
- `station_card.dart` : Design individuel d'une station dans la liste.