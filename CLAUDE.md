# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Commands

```bash
# Run the app (Android/iOS/Chrome/Windows…)
flutter run

# Build Android APK
flutter build apk --release

# Regenerate freezed/json_serializable code (after modifying a @freezed model)
dart run build_runner build --delete-conflicting-outputs

# Watch mode for code generation
dart run build_runner watch --delete-conflicting-outputs

# Analyse (lints)
flutter analyze

# Tests
flutter test
flutter test test/some_test.dart   # single file
```

### Cloudflare Worker (scripts/fuel_proxy/)
```bash
cd scripts/fuel_proxy
npm install
npm run dev       # local dev server via Wrangler
npm run deploy    # deploy to Cloudflare (copies URL → lib/services/fuel_history_api.dart)

# Same sequence as the GitHub Actions workflow update-fuel-history.yml (Mon + Thu)
npm test
node build_history.mjs   # builds + validates dist/<country>.json and assets/data/history.json
node seed_kv.mjs         # pushes dist/ to KV FUEL:<country> (previous value kept in FUEL:<country>:prev)
node check_worker.mjs    # checks the Worker serves the new last week

# One-shots
node backfill_fr_history.mjs     # backfill FR E10/SP98/E85 since 2007
node seed_kv.mjs --allow-shrink  # intentional purge (KV may lose weeks)
node push_asset_to_kv.mjs        # push history.json as-is to KV FUEL:fr
```

Pipeline invariants (`validate_history.mjs`): week label = ISO week of the bulletin's Monday, computed in UTC from the Excel serial number (never `cellDates`: SheetJS shifts dates by local timezone). Every write (asset or KV) is validated first: ≥ 500 weeks, prices in [0.3, 4] €/L, weekly jump ≤ 35 %, strictly increasing labels, last week ≤ 3 weeks old, no regression vs. the published version. A failing run opens (or comments) a GitHub issue.

---

## Architecture

### Navigation
`StationsPage` is the app entry point (set in `main.dart`). It embeds a 4-tab `PageView` + bottom nav:

| Tab | Widget | Role |
|-----|--------|------|
| 0 | `StationsMap` | flutter_map with station markers |
| 1 | `ListView` of `StationCard` | sorted station list |
| 2 | `TripsPage` | trip history & journal |
| 3 | `ProfilePage` | user prefs, vehicle config |

`HomePage` (historique prix + simulateur) is reachable via a button in the top bar — it is **not** part of the bottom nav.

### State management
Riverpod (`flutter_riverpod`). Two main providers:

- **`userProfileProvider`** (`AsyncNotifierProvider<UserProfileNotifier, UserProfile>`) — loads/saves the user profile from `SharedPreferences` via `AppPrefs`. The `themeModeProvider` is derived from it.
- **`stationsControllerProvider`** (`ChangeNotifierProvider<StationsController>`) — listens to `userProfileProvider` to sync fuel/country. `StationsController` is a `ChangeNotifier`; it holds all station fetch state (loading, error, list, bbox debounce, cache).
- **`chargingControllerProvider`** — mirrors `StationsController` for IRVE EV charging stations (only active when `sortFuel == 'Electricite'`).

### Data flows

**Station prices (carte/liste tabs)**
`StationsController.onMapMoved()` is called by `StationsMap` on every pan/zoom. Below zoom 10 the list is cleared. Above zoom 10 a 600 ms debounce triggers `fetchStationsInBbox()` in `fuel_fetcher.dart` (Opendatasoft "prix-carburants flux instantané v2" API). Results are persisted to `StationsCache` (SharedPreferences JSON). OSM data is enriched asynchronously via `enrichStationsWithOsm()`.

**Fuel price history (HomePage)**
`FuelHistoryApi` in `fuel_history_api.dart` fetches weekly price history from the Cloudflare Worker (`kFuelHistoryWorkerUrl`). Cache TTL is 7 days. Hierarchy: fresh cache → network → stale cache → `FuelHistoryApiException`. For non-FR countries, France data is used as fallback. The Worker itself parses the EU Weekly Oil Bulletin Excel file.

**EV charging stations**
`charging_service.dart` queries the IRVE open dataset (ODRE) with a WKT polygon bbox. In-memory cache, TTL 30 min.

### Models
All models under `lib/models/` use **`freezed`**. They implement `fromJson`/`toJson` manually (not via `json_serializable`). After editing a `@freezed` class, run `build_runner build`. The generated `.freezed.dart` files are committed.

### Backend (scripts/fuel_proxy/)
A single Cloudflare Worker (`worker.js`) that:
1. Downloads the EU Oil Bulletin Excel file
2. Parses it with `xlsx`
3. Returns JSON `{ "history": [...] }` per country
4. Caches via Cloudflare Cache API (24h) + KV namespace `PLAQUE_CACHE`

The worker also proxies vehicle plate lookup (requires `PLAQUE_TOKEN` secret set via `wrangler secret put`).

### Theming
`app_theme.dart` defines `buildLightTheme()` / `buildDarkTheme()` and the `AppColors` extension on `BuildContext`. Use `context.bg`, `context.card`, `context.txt`, `context.txtDim`, etc. for theme-aware colors. Brand accent constants (`kBlue`, `kGreen`, `kAmber`, `kRed`, `kPurple`, `kCyan`) are also in `app_theme.dart`.

### Localization
ARB files in `lib/l10n/`, generated via `flutter gen-l10n` (triggered by `flutter run`/`build`). Supported locales: `fr`, `es`. Access via `AppL10n.of(context)`.

### Key constants
- `lib/constants.dart` — re-exports `HistoryData`, `VehicleCatalog`; defines `Fuels`, `countries`, `fuelColors`
- `lib/models/station.dart` — `stationFuelOrder`, `stationFuelColors`
- `lib/services/fuel_fetcher.dart` — Opendatasoft API key/endpoint
- `lib/services/fuel_history_api.dart` — `kFuelHistoryWorkerUrl` (update after `wrangler deploy`)
