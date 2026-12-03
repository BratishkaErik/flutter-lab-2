import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:travel_planner/core/api/api_client.dart';
import 'package:travel_planner/core/api/api_exception.dart';
import 'package:travel_planner/features/destinations/destination_repository.dart';

void main() {
  const countryPayload = [
    {
      'cca2': 'TR',
      'name': {'common': 'Turkey', 'official': 'Republic of Türkiye'},
      'region': 'Asia',
      'capital': ['Ankara'],
      'population': 85000000,
      'flags': {'png': 'https://flagcdn.com/w320/tr.png'},
      'maps': {'googleMaps': 'https://goo.gl/maps/dXFFraiUDfcB6Quk6'},
    },
  ];

  HttpDestinationRepository makeRepo(MockClientHandler handler) {
    final client = ApiClient(MockClient(handler), host: 'restcountries.com');
    return HttpDestinationRepository(client);
  }

  group('HttpDestinationRepository', () {
    test('returns parsed destinations on 200', () async {
      final repo = makeRepo(
        (_) async => http.Response(jsonEncode(countryPayload), 200),
      );
      final result = await repo.getAll();
      expect(result.items, hasLength(1));
      expect(result.items.first.name.common, 'Turkey');
      expect(result.fromCache, isFalse);
    });

    test('throws NotFoundException on 404 for getByRegion', () async {
      final repo = makeRepo((_) async => http.Response('Not found', 404));
      expect(
        () => repo.getByRegion('Atlantis'),
        throwsA(isA<NotFoundException>()),
      );
    });

    test('throws ServerException on 500', () async {
      final repo = makeRepo((_) async => http.Response('Server error', 500));
      expect(() => repo.getAll(), throwsA(isA<ServerException>()));
    });

    test('throws NoConnectionException on SocketException', () async {
      final repo = makeRepo(
        (_) async => throw const SocketException('Network unreachable'),
      );
      expect(() => repo.getAll(), throwsA(isA<NoConnectionException>()));
    });

    test('throws BadResponseException on malformed JSON shape', () async {
      final repo = makeRepo(
        (_) async => http.Response(
          jsonEncode([
            {'cca2': 123},
          ]),
          200,
        ),
      );
      expect(() => repo.getAll(), throwsA(isA<BadResponseException>()));
    });
  });
}
