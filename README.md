# Lechu Travel

Flutter travel planner combining live country exploration (REST Countries v3.1) with personal trip planning and budgeting (MockAPI).

## Architecture (5 Lines)
1. **Core (`lib/core/`)**: `Env`, `ApiClient` (10s timeout + sealed `ApiException`), `SecureStore`, `AppTheme`, shared state views.
2. **Data (`*_repository.dart`, `destinations_cache.dart`)**: Immutable `Destination` and `Trip` models, HTTP repositories, Documents JSON cache, and deterministic fakes.
3. **State (`*_model.dart`)**: `AuthModel`, `SettingsModel`, `DestinationsModel` (debounced search + stale-request guard), and `TripsModel` (CRUD + destination join).
4. **UI (`*_screen.dart`, `home_shell.dart`)**: 7 screens with adaptive 2-column grid at `>= 600px`, `PopScope` dirty-form guard, runtime camera permission, and `context.select` badge.
5. **Boundaries**: Enforced by `./tool/check_layers.sh` (zero `package:http` in UI/models, zero `material.dart` in models/repositories/core API).

## Run Commands

Run offline with deterministic fake data (8 countries, 3 seeded trips):
```bash
flutter run --dart-define=USE_FAKES=true
```

Run against live APIs using an environment file:
```bash
flutter run --dart-define-from-file=env/local.json
```

Run against production configuration:
```bash
flutter run --release --dart-define-from-file=env/prod.json
```

## Verification

All checks run offline and pass cleanly (**28 automated tests**):

```text
$ dart format .
Formatted 44 files (0 changed)

$ ./tool/check_layers.sh
Layer check passed.

$ flutter analyze
Analyzing travel_planner...
No issues found!

$ flutter test
+28: All tests passed!
```

## Release Readiness Checklist (14/14)
- [x] Feature-first layered architecture verified by `./tool/check_layers.sh`
- [x] Centralized `ApiClient` with 10s timeout, auth header, and 6-type `ApiException`
- [x] Immutable models (`Destination`, `Trip`) with safe `fromJson` (no `!`, `num` casts)
- [x] Offline Documents cache with `cachedAt` timestamp and `OfflineBanner`
- [x] Debounced search (350ms) with stale-response cancellation
- [x] Full Trip CRUD + cross-field date validation + `PopScope` unsaved-changes dialog
- [x] `SharedPreferencesAsync` + `FlutterSecureStorage` loaded before `runApp`
- [x] Runtime camera permission with `permanentlyDenied` settings redirect
- [x] External map launch via `url_launcher` with failure feedback
- [x] Adaptive list-to-grid layout at `>= 600px` and light/dark themes
- [x] `context.select` scoped rebuilds for trip badge, theme, and auth gate
- [x] 28 offline unit and widget tests passing
- [x] Launcher icons, Android 12 / iOS splash screens, `kz.eric.lechutravel` ID, signing loader
- [x] Zero committed secrets (`*.jks`, `key.properties`, `env/*.local.json` ignored)

## Docs
- [PROPOSAL.md](PROPOSAL.md)
- [TEAM.md](TEAM.md)
- [CHANGELOG.md](CHANGELOG.md)
- [docs/decisions.md](docs/decisions.md)
- [docs/packages.md](docs/packages.md)
