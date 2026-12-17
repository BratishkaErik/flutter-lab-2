import '../../core/format/travel_format.dart';

enum TripStatus {
  planned('Planned'),
  booked('Booked'),
  completed('Completed');

  const TripStatus(this.label);
  final String label;

  static TripStatus fromName(String raw) {
    return TripStatus.values.firstWhere(
      (s) => s.name == raw,
      orElse: () => TripStatus.planned,
    );
  }
}

enum TripType {
  tour('Tour'),
  cruise('Cruise'),
  solo('Solo'),
  business('Business');

  const TripType(this.label);
  final String label;

  static TripType fromName(String raw) {
    return TripType.values.firstWhere(
      (t) => t.name == raw,
      orElse: () => TripType.tour,
    );
  }
}

class Trip {
  const Trip({
    required this.id,
    required this.countryCode,
    required this.countryName,
    required this.flagUrl,
    required this.departureCity,
    required this.tripType,
    required this.startDate,
    required this.endDate,
    required this.budget,
    required this.status,
    this.rating,
    this.notes = '',
  });

  final String id;
  final String countryCode;
  final String countryName;
  final String flagUrl;
  final String departureCity;
  final TripType tripType;
  final DateTime startDate;
  final DateTime endDate;
  final double budget;
  final TripStatus status;
  final int? rating;
  final String notes;

  int get durationDays {
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = DateTime(endDate.year, endDate.month, endDate.day);
    final diff = end.difference(start).inDays + 1;
    return diff < 1 ? 1 : diff;
  }

  int get daysUntilStart {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    return start.difference(today).inDays;
  }

  bool get isUpcoming => daysUntilStart >= 0 && status != TripStatus.completed;

  String toShareText() {
    final route =
        '${airportCodeForCity(departureCity)} → ${countryCode.toUpperCase()}';
    final dates = formatDateRange(startDate, endDate);
    final cost = formatCurrency(budget);
    final score = rating == null ? '' : ' · ★ $rating/5';
    return 'Lechu Travel · $route · $countryName (${tripType.label}) · $dates · $cost$score';
  }

  Trip copyWith({
    String? id,
    String? countryCode,
    String? countryName,
    String? flagUrl,
    String? departureCity,
    TripType? tripType,
    DateTime? startDate,
    DateTime? endDate,
    double? budget,
    TripStatus? status,
    int? rating,
    String? notes,
  }) {
    return Trip(
      id: id ?? this.id,
      countryCode: countryCode ?? this.countryCode,
      countryName: countryName ?? this.countryName,
      flagUrl: flagUrl ?? this.flagUrl,
      departureCity: departureCity ?? this.departureCity,
      tripType: tripType ?? this.tripType,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      budget: budget ?? this.budget,
      status: status ?? this.status,
      rating: rating ?? this.rating,
      notes: notes ?? this.notes,
    );
  }

  factory Trip.fromJson(Map<String, dynamic> json) {
    final rawRating = json['rating'];
    return Trip(
      id: '${json['id'] as Object}',
      countryCode: json['countryCode'] as String,
      countryName: json['countryName'] as String,
      flagUrl: (json['flagUrl'] as String?) ?? '',
      departureCity: (json['departureCity'] as String?) ?? 'Almaty',
      tripType: TripType.fromName((json['tripType'] as String?) ?? 'tour'),
      startDate: DateTime.parse(json['startDate'] as String),
      endDate: DateTime.parse(json['endDate'] as String),
      budget: (json['budget'] as num).toDouble(),
      status: TripStatus.fromName((json['status'] as String?) ?? 'planned'),
      rating: rawRating == null ? null : (rawRating as num).toInt(),
      notes: (json['notes'] as String?) ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    if (id.isNotEmpty) 'id': id,
    'countryCode': countryCode,
    'countryName': countryName,
    'flagUrl': flagUrl,
    'departureCity': departureCity,
    'tripType': tripType.name,
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'budget': budget,
    'status': status.name,
    if (rating != null) 'rating': rating,
    'notes': notes,
  };
}
