import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/trips/trip.dart';
import 'package:travel_planner/features/trips/trip_repository.dart';

void main() {
  const tripJson = {
    'id': '1',
    'countryCode': 'IT',
    'countryName': 'Italy',
    'flagUrl': 'https://flagcdn.com/w320/it.png',
    'departureCity': 'Almaty',
    'tripType': 'cruise',
    'startDate': '2026-07-01T00:00:00.000',
    'endDate': '2026-07-08T00:00:00.000',
    'budget': 2100,
    'status': 'planned',
    'notes': 'Rome and Naples',
  };

  final draft = Trip.fromJson(tripJson);

  HttpTripRepository makeRepo(MockClientHandler handler) {
    final client = ApiClient(MockClient(handler), host: 'example.mockapi.io');
    return HttpTripRepository(client);
  }

  group('HttpTripRepository', () {
    test('getAll returns parsed trips', () async {
      final repo = makeRepo(
        (_) async => http.Response(jsonEncode([tripJson]), 200),
      );
      final trips = await repo.getAll();
      expect(trips, hasLength(1));
      expect(trips.first.countryName, 'Italy');
    });

    test('create posts trip and returns created entity', () async {
      final repo = makeRepo((req) async {
        expect(req.method, 'POST');
        expect(req.url.path, '/trips');
        return http.Response(jsonEncode(tripJson), 201);
      });
      final created = await repo.create(draft);
      expect(created.id, '1');
    });

    test('update puts trip and returns updated entity', () async {
      final repo = makeRepo((req) async {
        expect(req.method, 'PUT');
        expect(req.url.path, '/trips/1');
        return http.Response(jsonEncode(tripJson), 200);
      });
      final updated = await repo.update(draft);
      expect(updated.countryCode, 'IT');
    });

    test('delete sends DELETE request', () async {
      final repo = makeRepo((req) async {
        expect(req.method, 'DELETE');
        expect(req.url.path, '/trips/1');
        return http.Response('', 200);
      });
      await repo.delete('1');
    });

    test(
      'maps 404, 500, and SocketException to ApiException subclasses',
      () async {
        final repo404 = makeRepo((_) async => http.Response('Missing', 404));
        final repo500 = makeRepo((_) async => http.Response('Boom', 500));
        final repoOffline = makeRepo(
          (_) async => throw const SocketException('Offline'),
        );

        expect(() => repo404.getById('99'), throwsA(isA<NotFoundException>()));
        expect(() => repo500.getAll(), throwsA(isA<ServerException>()));
        expect(
          () => repoOffline.getAll(),
          throwsA(isA<NoConnectionException>()),
        );
      },
    );
  });
}
