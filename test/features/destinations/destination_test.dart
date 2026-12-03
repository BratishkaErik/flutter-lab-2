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
  };

  group('Destination', () {
    test('parses nested JSON and round-trips through toJson', () {
      final parsed = Destination.fromJson(sampleJson);
      expect(parsed.code, 'JP');
      expect(parsed.name.common, 'Japan');
      expect(parsed.capital, 'Tokyo');
      expect(parsed.currency, 'JPY (¥)');
      expect(parsed.formattedPopulation, '125M');

      final roundTripped = Destination.fromJson(parsed.toJson());
      expect(roundTripped.code, parsed.code);
      expect(roundTripped.name.official, parsed.name.official);
      expect(roundTripped.capital, parsed.capital);
      expect(roundTripped.currency, parsed.currency);
      expect(roundTripped.population, parsed.population);
      expect(roundTripped.flags.png, parsed.flags.png);
      expect(roundTripped.maps.googleMaps, parsed.maps.googleMaps);
    });

    test('throws TypeError when field has wrong type', () {
      final broken = Map<String, dynamic>.from(sampleJson)
        ..['population'] = 'not-a-number';
      expect(() => Destination.fromJson(broken), throwsA(isA<TypeError>()));
    });
  });
}
