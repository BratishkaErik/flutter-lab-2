import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/features/trips/trip.dart';

void main() {
  const sampleJson = <String, dynamic>{
    'id': '42',
    'countryCode': 'IT',
    'countryName': 'Italy',
    'flagUrl': 'https://flagcdn.com/w320/it.png',
    'departureCity': 'Almaty',
    'tripType': 'cruise',
    'startDate': '2026-06-10T00:00:00.000',
    'endDate': '2026-06-17T00:00:00.000',
    'budget': 2450,
    'status': 'booked',
    'rating': 5,
    'notes': 'Mediterranean cruise',
  };

  group('Trip', () {
    test('parses valid JSON, computes durationDays, and round-trips', () {
      final trip = Trip.fromJson(sampleJson);
      expect(trip.id, '42');
      expect(trip.countryCode, 'IT');
      expect(trip.tripType, TripType.cruise);
      expect(trip.status, TripStatus.booked);
      expect(trip.budget, 2450.0);
      expect(trip.durationDays, 8);
      expect(trip.rating, 5);

      final roundTripped = Trip.fromJson(trip.toJson());
      expect(roundTripped.id, trip.id);
      expect(roundTripped.startDate, trip.startDate);
      expect(roundTripped.endDate, trip.endDate);
      expect(roundTripped.budget, trip.budget);
    });

    test('builds readable share text with and without rating', () {
      final rated = Trip.fromJson(sampleJson);
      expect(rated.toShareText(), contains('ALA → IT'));
      expect(rated.toShareText(), contains('Italy'));
      expect(rated.toShareText(), contains('★ 5/5'));

      final unrated = Trip.fromJson(
        Map<String, dynamic>.from(sampleJson)..remove('rating'),
      );
      expect(unrated.toShareText(), isNot(contains('★')));
    });

    test('throws TypeError when budget has wrong type', () {
      final broken = Map<String, dynamic>.from(sampleJson)
        ..['budget'] = 'expensive';
      expect(() => Trip.fromJson(broken), throwsA(isA<TypeError>()));
    });
  });
}
