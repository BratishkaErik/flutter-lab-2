import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/destinations/destinations_model.dart';

import '../../fakes/fake_destination_repository.dart';

void main() {
  group('DestinationsModel', () {
    test('loads all destinations from repository', () async {
      final repo = FakeDestinationRepository();
      final model = DestinationsModel(repo);
      addTearDown(model.dispose);

      await model.load();
      expect(model.loading, isFalse);
      expect(model.error, isNull);
      expect(model.items, hasLength(8));
    });

    test(
      'sets error message when repository fails with NoConnection',
      () async {
        final repo = FakeDestinationRepository(fail: true);
        final model = DestinationsModel(repo);
        addTearDown(model.dispose);

        await model.load();
        expect(model.loading, isFalse);
        expect(model.error, isNotNull);
        expect(model.items, isEmpty);
      },
    );

    test('filters destinations by region', () async {
      final repo = FakeDestinationRepository();
      final model = DestinationsModel(repo);
      addTearDown(model.dispose);

      await model.selectRegion('Europe');
      expect(model.selectedRegion, 'Europe');
      expect(model.items, isNotEmpty);
      expect(model.items.every((d) => d.region == 'Europe'), isTrue);
    });

    test('searches destinations by name', () async {
      final repo = FakeDestinationRepository();
      final model = DestinationsModel(repo);
      addTearDown(model.dispose);

      await model.searchNow('Japan');
      expect(model.items, hasLength(1));
      expect(model.items.first.code, 'JP');
    });
  });
}
