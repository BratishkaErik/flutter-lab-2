import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/features/destinations/destinations_model.dart';
import 'package:travel_planner/features/trips/trips_model.dart';
import 'package:travel_planner/features/trips/trips_screen.dart';

import '../../fakes/fake_destination_repository.dart';
import '../../fakes/fake_trip_repository.dart';

void main() {
  Widget wrap(TripsModel tripsModel, DestinationsModel destinationsModel) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: destinationsModel),
        ChangeNotifierProvider.value(value: tripsModel),
      ],
      child: const MaterialApp(home: TripsScreen()),
    );
  }

  group('TripsScreen', () {
    testWidgets('shows error state and recovers on Retry', (tester) async {
      final repo = FakeTripRepository(fail: true);
      final tripsModel = TripsModel(repo);
      final destModel = DestinationsModel(FakeDestinationRepository());
      addTearDown(tripsModel.dispose);
      addTearDown(destModel.dispose);

      await tester.pumpWidget(wrap(tripsModel, destModel));
      await tester.pumpAndSettle();

      expect(find.text('Retry'), findsOneWidget);

      repo.fail = false;
      repo.delay = const Duration(milliseconds: 120);
      await tester.tap(find.text('Retry'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('Italy'), findsOneWidget);
    });

    testWidgets('renders seeded trips list', (tester) async {
      final tripsModel = TripsModel(FakeTripRepository());
      final destModel = DestinationsModel(FakeDestinationRepository());
      addTearDown(tripsModel.dispose);
      addTearDown(destModel.dispose);

      await tester.pumpWidget(wrap(tripsModel, destModel));
      await tester.pumpAndSettle();

      expect(find.text('Italy'), findsOneWidget);
      expect(find.text('Turkey'), findsOneWidget);
      expect(find.text('Japan'), findsOneWidget);
    });
  });
}
