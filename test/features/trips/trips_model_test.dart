import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trips_model.dart';

import '../../fakes/fake_destination_repository.dart';
import '../../fakes/fake_trip_repository.dart';

void main() {
  group('TripsModel', () {
    test('loads trips and computes summary getters', () async {
      final model = TripsModel(FakeTripRepository());
      addTearDown(model.dispose);

      await model.load();
      expect(model.loading, isFalse);
      expect(model.error, isNull);
      expect(model.items, hasLength(3));
      expect(model.plannedCount, 1);
      expect(model.totalBudget, greaterThan(0));
    });

    test('sets error on NoConnection failure', () async {
      final model = TripsModel(FakeTripRepository(fail: true));
      addTearDown(model.dispose);

      await model.load();
      expect(model.error, isNotNull);
      expect(model.items, isEmpty);
    });

    test('filters by status and supports create, update, delete', () async {
      final model = TripsModel(FakeTripRepository());
      addTearDown(model.dispose);

      await model.load();
      model.setStatusFilter(TripStatus.booked);
      expect(model.filteredItems, hasLength(1));
      expect(model.filteredItems.first.countryCode, 'IT');

      model.setStatusFilter(null);
      final draft = Trip(
        id: '',
        countryCode: 'ES',
        countryName: 'Spain',
        flagUrl: '',
        departureCity: 'Almaty',
        tripType: TripType.tour,
        startDate: DateTime(2026, 9, 1),
        endDate: DateTime(2026, 9, 7),
        budget: 1800,
        status: TripStatus.planned,
      );

      final created = await model.createTrip(draft);
      expect(created, isNotNull);
      expect(model.items, hasLength(4));

      final updated = await model.updateTrip(
        created!.copyWith(status: TripStatus.booked, budget: 2000),
      );
      expect(updated?.budget, 2000);

      final deleted = await model.deleteTrip(created.id);
      expect(deleted, isTrue);
      expect(model.items, hasLength(3));
    });

    test(
      'counts trips per country and enriches missing flag from destinations',
      () async {
        final model = TripsModel(FakeTripRepository());
        addTearDown(model.dispose);

        await model.load();
        expect(model.tripCountForCountry('IT'), 1);
        expect(model.tripCountForCountry('ES'), 0);

        final raw = Trip(
          id: '99',
          countryCode: 'ES',
          countryName: '',
          flagUrl: '',
          departureCity: 'Almaty',
          tripType: TripType.solo,
          startDate: DateTime(2026, 8, 1),
          endDate: DateTime(2026, 8, 5),
          budget: 1200,
          status: TripStatus.planned,
        );

        final enriched = model.enrichWithDestination(
          raw,
          FakeDestinationRepository.seed,
        );
        expect(enriched.countryName, 'Spain');
        expect(enriched.flagUrl, 'https://flagcdn.com/w320/es.png');
      },
    );
  });
}
