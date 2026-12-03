import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:travel_planner/features/destinations/destinations_model.dart';
import 'package:travel_planner/features/destinations/destinations_screen.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

import '../../fakes/fake_destination_repository.dart';
import '../../fakes/fake_trip_repository.dart';

void main() {
  Widget wrap(DestinationsModel destinationsModel, TripsModel tripsModel) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: destinationsModel),
        ChangeNotifierProvider.value(value: tripsModel),
      ],
      child: const MaterialApp(home: DestinationsScreen()),
    );
  }

  group('DestinationsScreen', () {
    testWidgets('shows error view when offline and spinner on Retry', (
      tester,
    ) async {
      final repo = FakeDestinationRepository(fail: true);
      final destModel = DestinationsModel(repo);
      final tripsModel = TripsModel(FakeTripRepository());
      addTearDown(destModel.dispose);
      addTearDown(tripsModel.dispose);

      await tester.pumpWidget(wrap(destModel, tripsModel));
      await tester.pumpAndSettle();

      expect(find.text('Retry'), findsOneWidget);
      expect(find.textContaining('No internet connection'), findsOneWidget);

      repo.fail = false;
      repo.delay = const Duration(milliseconds: 120);
      await tester.tap(find.text('Retry'));
      await tester.pump();

      expect(find.byType(CircularProgressIndicator), findsOneWidget);

      await tester.pumpAndSettle();
      expect(find.text('Turkey'), findsOneWidget);
    });

    testWidgets('renders destination cards when data loads', (tester) async {
      final destModel = DestinationsModel(FakeDestinationRepository());
      final tripsModel = TripsModel(FakeTripRepository());
      addTearDown(destModel.dispose);
      addTearDown(tripsModel.dispose);

      await tester.pumpWidget(wrap(destModel, tripsModel));
      await tester.pumpAndSettle();

      expect(find.text('Turkey'), findsOneWidget);
      expect(find.text('Japan'), findsOneWidget);
      expect(find.text('Italy'), findsOneWidget);
    });
  });
}
