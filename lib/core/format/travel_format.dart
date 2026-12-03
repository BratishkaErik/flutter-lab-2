import 'dart:math' as math;

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

const _cityAirportCodes = {
  'almaty': 'ALA',
  'astana': 'NQZ',
  'shymkent': 'CIT',
  'aktau': 'SCO',
};

String formatShortDate(DateTime d) =>
    '${_months[d.month - 1]} ${d.day}, ${d.year}';

String formatDateRange(DateTime start, DateTime end) {
  final startMonth = _months[start.month - 1];
  final endMonth = _months[end.month - 1];
  if (start.year == end.year && start.month == end.month) {
    if (start.day == end.day) return formatShortDate(start);
    return '$startMonth ${start.day} – ${end.day}, ${start.year}';
  }
  if (start.year == end.year) {
    return '$startMonth ${start.day} – $endMonth ${end.day}, ${start.year}';
  }
  return '${formatShortDate(start)} – ${formatShortDate(end)}';
}

String formatWithCommas(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) {
      buf.write(',');
    }
    buf.write(digits[i]);
  }
  return negative ? '-$buf' : buf.toString();
}

String formatCurrency(double amount) => '\$${formatWithCommas(amount.round())}';

String? formatCountdown(int daysUntil) {
  if (daysUntil < 0) return null;
  if (daysUntil == 0) return 'Today';
  if (daysUntil == 1) return 'Tomorrow';
  return 'in ${daysUntil}d';
}

String formatNights(int durationDays) {
  if (durationDays <= 1) return '1 day';
  final nights = durationDays - 1;
  return nights == 1 ? '1 night' : '$nights nights';
}

String airportCodeForCity(String city) {
  final trimmed = city.trim();
  final known = _cityAirportCodes[trimmed.toLowerCase()];
  if (known != null) return known;
  final letters = trimmed.replaceAll(RegExp(r'[^A-Za-z]'), '').toUpperCase();
  if (letters.isEmpty) return '---';
  return letters.length >= 3 ? letters.substring(0, 3) : letters;
}

double haversineKm(double lat1, double lng1, double lat2, double lng2) {
  const earthRadiusKm = 6371.0;
  final dLat = _toRad(lat2 - lat1);
  final dLng = _toRad(lng2 - lng1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(_toRad(lat1)) *
          math.cos(_toRad(lat2)) *
          math.sin(dLng / 2) *
          math.sin(dLng / 2);
  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadiusKm * c;
}

String formatFlightEstimate(double km) {
  final totalMinutes = ((km / 800.0) * 60 + 30).round();
  final hours = totalMinutes ~/ 60;
  final minutes = totalMinutes % 60;
  final duration = hours > 0 ? '${hours}h ${minutes}m' : '${minutes}m';
  return '~$duration · ${formatWithCommas(km.round())} km';
}

double _toRad(double deg) => deg * math.pi / 180.0;
