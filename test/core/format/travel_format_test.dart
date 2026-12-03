import 'package:flutter_test/flutter_test.dart';
import 'package:travel_planner/core/format/travel_format.dart';

void main() {
  group('travel_format', () {
    test('formatShortDate formats readable date', () {
      expect(formatShortDate(DateTime(2027, 2, 10)), 'Feb 10, 2027');
    });

    test('formatDateRange handles same month, same year, and cross-year', () {
      expect(
        formatDateRange(DateTime(2027, 2, 10), DateTime(2027, 2, 18)),
        'Feb 10 – 18, 2027',
      );
      expect(
        formatDateRange(DateTime(2027, 2, 26), DateTime(2027, 3, 4)),
        'Feb 26 – Mar 4, 2027',
      );
      expect(
        formatDateRange(DateTime(2026, 12, 28), DateTime(2027, 1, 4)),
        'Dec 28, 2026 – Jan 4, 2027',
      );
    });

    test('formatCurrency formats USD with commas', () {
      expect(formatCurrency(2450), '\$2,450');
      expect(formatCurrency(950), '\$950');
      expect(formatCurrency(12345.6), '\$12,346');
    });

    test('formatCountdown handles past, today, tomorrow, and future', () {
      expect(formatCountdown(-2), isNull);
      expect(formatCountdown(0), 'Today');
      expect(formatCountdown(1), 'Tomorrow');
      expect(formatCountdown(68), 'in 68d');
    });

    test(
      'airportCodeForCity maps known cities and falls back to 3 letters',
      () {
        expect(airportCodeForCity('Almaty'), 'ALA');
        expect(airportCodeForCity('Astana'), 'NQZ');
        expect(airportCodeForCity('Shymkent'), 'CIT');
        expect(airportCodeForCity('Aktau'), 'SCO');
        expect(airportCodeForCity('Bishkek'), 'BIS');
      },
    );

    test(
      'haversineKm and formatFlightEstimate compute realistic flight data',
      () {
        final km = haversineKm(43.2389, 76.8897, 36.0, 138.0);
        expect(km, inInclusiveRange(5000, 5600));
        expect(formatFlightEstimate(5320), '~7h 9m · 5,320 km');
      },
    );
  });
}
