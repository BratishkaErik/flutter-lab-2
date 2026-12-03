import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/destinations/destination_repository.dart';
import 'features/destinations/destinations_cache.dart';
import 'features/destinations/destinations_model.dart';
import 'features/destinations/fake_destination_repository.dart';
import 'features/home/home_shell.dart';
import 'features/settings/settings_model.dart';
import 'features/trips/fake_trip_repository.dart';
import 'features/trips/trip_repository.dart';
import 'features/trips/trips_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = SharedPreferencesAsync();
  final store = const SecureStore();

  final results = await Future.wait<Object?>([
    prefs.getBool(SettingsModel.keyDarkMode),
    prefs.getString(SettingsModel.keyDefaultRegion),
    prefs.getString(SettingsModel.keyDebugTripsHost),
    store.readToken(),
  ]);

  final darkMode = (results[0] as bool?) ?? false;
  final defaultRegion = results[1] as String?;
  final debugTripsHost = results[2] as String?;
  final initialToken = results[3] as String?;

  final authModel = AuthModel(store, initialToken: initialToken);
  final settingsModel = SettingsModel(
    prefs,
    dark: darkMode,
    defaultRegion: defaultRegion,
    debugTripsHost: debugTripsHost,
  );

  final DestinationRepository destinationRepo;
  final TripRepository tripRepo;

  if (Env.useFakes) {
    destinationRepo = FakeDestinationRepository();
    tripRepo = FakeTripRepository();
  } else {
    final catalogueClient = ApiClient.create(host: Env.catalogueHost);
    final tripsClient = ApiClient.create(
      store: store,
      host: debugTripsHost ?? Env.tripsHost,
    );
    destinationRepo = HttpDestinationRepository(
      catalogueClient,
      cache: DestinationsCache(),
    );
    tripRepo = HttpTripRepository(tripsClient);
  }

  final destinationsModel = DestinationsModel(
    destinationRepo,
    initialRegion: defaultRegion,
    onUnauthorized: () => unawaited(authModel.handleUnauthorized()),
  );
  final tripsModel = TripsModel(
    tripRepo,
    onUnauthorized: () => unawaited(authModel.handleUnauthorized()),
  );

  runApp(
    LechuTravelApp(
      authModel: authModel,
      settingsModel: settingsModel,
      destinationsModel: destinationsModel,
      tripsModel: tripsModel,
    ),
  );
}

class LechuTravelApp extends StatelessWidget {
  const LechuTravelApp({
    super.key,
    required this.authModel,
    required this.settingsModel,
    required this.destinationsModel,
    required this.tripsModel,
  });

  final AuthModel authModel;
  final SettingsModel settingsModel;
  final DestinationsModel destinationsModel;
  final TripsModel tripsModel;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: authModel),
        ChangeNotifierProvider.value(value: settingsModel),
        ChangeNotifierProvider.value(value: destinationsModel),
        ChangeNotifierProvider.value(value: tripsModel),
      ],
      child: const _LechuMaterialApp(),
    );
  }
}

class _LechuMaterialApp extends StatelessWidget {
  const _LechuMaterialApp();

  @override
  Widget build(BuildContext context) {
    final dark = context.select<SettingsModel, bool>((m) => m.dark);
    final signedIn = context.select<AuthModel, bool>((m) => m.signedIn);

    return MaterialApp(
      title: 'Lechu Travel',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: signedIn ? const HomeShell() : const LoginScreen(),
    );
  }
}
