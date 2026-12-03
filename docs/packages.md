# Packages

## Runtime Dependencies
| Package | Purpose |
| --- | --- |
| `http` | REST Countries v3.1 and MockAPI HTTP requests + `MockClient` for repository tests |
| `provider` | Dependency injection and reactive state (`ChangeNotifierProvider`, `context.select`) |
| `shared_preferences` | Non-sensitive preferences (`darkMode`, `defaultRegion`, `debugTripsHost`) via `SharedPreferencesAsync` |
| `flutter_secure_storage` | Encrypted persistence for the authentication session token |
| `path_provider` | Locates the app Documents directory for `destinations.json` cache and `avatar.jpg` |
| `image_picker` | Gallery and camera image capture on `ProfileScreen` |
| `permission_handler` | Runtime camera permission request and `openAppSettings()` redirect |
| `url_launcher` | Opens Google Maps links externally from `DestinationDetailScreen` |
| `package_info_plus` | Reads app version and build number for `AboutScreen` |

## Dev Dependencies
| Package | Purpose |
| --- | --- |
| `flutter_lints` | Base static analysis ruleset |
| `flutter_launcher_icons` | Generates Android adaptive and iOS launcher icons from `assets/icon/` |
| `flutter_native_splash` | Generates Android (including Android 12) and iOS splash screens from `assets/splash/` |
