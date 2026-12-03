import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/storage/secure_store.dart';
import 'package:travel_planner/features/auth/auth_model.dart';
import 'package:travel_planner/features/auth/login_screen.dart';
import 'package:travel_planner/features/destinations/destinations_model.dart';
import 'package:travel_planner/features/home/home_shell.dart';
import 'package:travel_planner/features/settings/settings_model.dart';
import 'package:travel_planner/features/trips/trips_model.dart';
import 'package:travel_planner/main.dart';

import '../../fakes/fake_destination_repository.dart';
import '../../fakes/fake_trip_repository.dart';

class _MemorySecureStore extends SecureStore {
  String? _token;

  @override
  Future<void> saveToken(String token) async => _token = token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> clear() async => _token = null;
}

void main() {
  group('Auth gate', () {
    testWidgets('shows LoginScreen when signed out', (tester) async {
      final auth = AuthModel(_MemorySecureStore());
      final settings = SettingsModel(null, dark: false);
      final dests = DestinationsModel(FakeDestinationRepository());
      final trips = TripsModel(FakeTripRepository());
      addTearDown(auth.dispose);
      addTearDown(settings.dispose);
      addTearDown(dests.dispose);
      addTearDown(trips.dispose);

      await tester.pumpWidget(
        LechuTravelApp(
          authModel: auth,
          settingsModel: settings,
          destinationsModel: dests,
          tripsModel: trips,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(LoginScreen), findsOneWidget);
      expect(find.byType(HomeShell), findsNothing);
    });

    testWidgets('shows HomeShell when signed in', (tester) async {
      final auth = AuthModel(
        _MemorySecureStore(),
        initialToken: 'lechu_session_token',
      );
      final settings = SettingsModel(null, dark: false);
      final dests = DestinationsModel(FakeDestinationRepository());
      final trips = TripsModel(FakeTripRepository());
      addTearDown(auth.dispose);
      addTearDown(settings.dispose);
      addTearDown(dests.dispose);
      addTearDown(trips.dispose);

      await tester.pumpWidget(
        LechuTravelApp(
          authModel: auth,
          settingsModel: settings,
          destinationsModel: dests,
          tripsModel: trips,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(HomeShell), findsOneWidget);
      expect(find.byType(LoginScreen), findsNothing);
    });
  });
}
