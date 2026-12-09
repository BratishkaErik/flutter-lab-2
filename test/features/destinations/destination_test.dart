import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/destinations/destination.dart';

void main() {
  const sampleJson = <String, dynamic>{
    'cca2': 'JP',
    'name': {'common': 'Japan', 'official': 'Japan'},
    'region': 'Asia',
    'subregion': 'Eastern Asia',
    'capital': ['Tokyo'],
    'currencies': {
      'JPY': {'name': 'Japanese yen', 'symbol': '¥'},
    },
    'population': 124516650,
    'flags': {'png': 'https://flagcdn.com/w320/jp.png', 'alt': 'Flag of Japan'},
    'maps': {'googleMaps': 'https://goo.gl/maps/NGTLSCSrA8bMrvnX9'},
    'latlng': [36.0, 138.0],
  };

  group('Destination', () {
    test('parses nested JSON with latlng and round-trips through toJson', () {
      final parsed = Destination.fromJson(sampleJson);
      expect(parsed.code, 'JP');
      expect(parsed.name.common, 'Japan');
      expect(parsed.capital, 'Tokyo');
      expect(parsed.currency, 'JPY (¥)');
      expect(parsed.formattedPopulation, '125M');
      expect(parsed.lat, 36.0);
      expect(parsed.lng, 138.0);
      expect(parsed.distanceFromAlmatyKm, greaterThan(5000));
      expect(parsed.flightEstimate, contains('km'));
      expect(parsed.flightEstimate, startsWith('~'));

      final roundTripped = Destination.fromJson(parsed.toJson());
      expect(roundTripped.code, parsed.code);
      expect(roundTripped.name.official, parsed.name.official);
      expect(roundTripped.capital, parsed.capital);
      expect(roundTripped.currency, parsed.currency);
      expect(roundTripped.population, parsed.population);
      expect(roundTripped.flags.png, parsed.flags.png);
      expect(roundTripped.maps.googleMaps, parsed.maps.googleMaps);
      expect(roundTripped.lat, parsed.lat);
      expect(roundTripped.lng, parsed.lng);
      expect(roundTripped.flightEstimate, parsed.flightEstimate);
    });

    test('handles missing latlng gracefully without throwing', () {
      final withoutCoords = Map<String, dynamic>.from(sampleJson)
        ..remove('latlng');
      final parsed = Destination.fromJson(withoutCoords);
      expect(parsed.lat, isNull);
      expect(parsed.lng, isNull);
      expect(parsed.distanceFromAlmatyKm, isNull);
      expect(parsed.flightEstimate, isNull);
    });

    test('parses countries.dev payload shape with fallback maps URL', () {
      final parsed = Destination.fromJson(<String, dynamic>{
        'alpha2Code': 'JP',
        'name': 'Japan',
        'nativeName': '日本',
        'region': 'Asia',
        'subregion': 'Eastern Asia',
        'capital': 'Tokyo',
        'currencies': [
          {'code': 'JPY', 'name': 'Japanese yen', 'symbol': '¥'},
        ],
        'population': 125836021,
        'flags': {'png': 'https://flagcdn.com/w320/jp.png'},
        'latlng': [36, 138],
      });
      expect(parsed.code, 'JP');
      expect(parsed.name.common, 'Japan');
      expect(parsed.name.official, '日本');
      expect(parsed.capital, 'Tokyo');
      expect(parsed.currency, 'JPY (¥)');
      expect(parsed.maps.googleMaps, contains('Japan'));
    });

    test('throws TypeError when field has wrong type', () {
      final broken = Map<String, dynamic>.from(sampleJson)
        ..['population'] = 'not-a-number';
      expect(() => Destination.fromJson(broken), throwsA(isA<TypeError>()));
    });
  });
}
