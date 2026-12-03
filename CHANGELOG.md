# Changelog

All notable changes to **Lechu Travel** are documented in this file.

## [1.0.1+2] - 2026-12-03

### Added
- Core layer: `Env`, `ApiClient` with 10s timeout and typed `ApiException` hierarchy, `SecureStore`, `AppTheme` (light/dark), shared state views, and `tool/check_layers.sh`.
- Data layer: `Destination` and `Trip` immutable models, `DestinationsCache` in Documents directory, `HttpDestinationRepository`, `HttpTripRepository`, and deterministic fakes.
- State layer: `AuthModel`, `SettingsModel`, `DestinationsModel` (debounced search + stale-request cancellation), and `TripsModel` (CRUD + destination enrichment).
- UI layer: 7 screens (`LoginScreen`, `DestinationsScreen`, `DestinationDetailScreen`, `TripsScreen`, `TripFormScreen`, `SettingsScreen`, `ProfileScreen`, `AboutScreen`) inside `HomeShell` with adaptive grid/list layout, `PopScope` dirty guard, and camera permission flow.
- Release & QA: 28 unit and widget tests, Android/iOS launcher icons and native splash screens, `kz.eric.lechutravel` application ID, signing config loader, and project documentation.
