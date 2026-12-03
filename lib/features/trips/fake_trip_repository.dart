import '../../core/api/api_exception.dart';
import 'trip.dart';
import 'trip_repository.dart';

class FakeTripRepository implements TripRepository {
  FakeTripRepository({
    this.fail = false,
    this.delay = Duration.zero,
    List<Trip>? initialTrips,
  }) : _items = List<Trip>.from(initialTrips ?? _defaultSeed());

  bool fail;
  Duration delay;
  final List<Trip> _items;
  int _nextId = 4;

  static List<Trip> _defaultSeed() {
    final now = DateTime.now();
    return [
      Trip(
        id: '1',
        countryCode: 'IT',
        countryName: 'Italy',
        flagUrl: 'https://flagcdn.com/w320/it.png',
        departureCity: 'Almaty',
        tripType: TripType.cruise,
        startDate: DateTime(now.year, now.month + 2, 10),
        endDate: DateTime(now.year, now.month + 2, 18),
        budget: 2450,
        status: TripStatus.booked,
        notes: 'Mediterranean Cruise from Genoa to Palermo and Naples.',
      ),
      Trip(
        id: '2',
        countryCode: 'TR',
        countryName: 'Turkey',
        flagUrl: 'https://flagcdn.com/w320/tr.png',
        departureCity: 'Astana',
        tripType: TripType.tour,
        startDate: DateTime(now.year, now.month + 1, 5),
        endDate: DateTime(now.year, now.month + 1, 9),
        budget: 980,
        status: TripStatus.planned,
        notes: 'Istanbul Weekend Tour with Bosphorus ferry and Sultanahmet.',
      ),
      Trip(
        id: '3',
        countryCode: 'JP',
        countryName: 'Japan',
        flagUrl: 'https://flagcdn.com/w320/jp.png',
        departureCity: 'Almaty',
        tripType: TripType.solo,
        startDate: DateTime(now.year - 1, 10, 14),
        endDate: DateTime(now.year - 1, 10, 24),
        budget: 3100,
        status: TripStatus.completed,
        rating: 5,
        notes: 'Tokyo Autumn Trip with Hakone and Kyoto day rail pass.',
      ),
    ];
  }

  Future<void> _guard() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (fail) {
      throw const NoConnectionException();
    }
  }

  @override
  Future<List<Trip>> getAll() async {
    await _guard();
    return List<Trip>.unmodifiable(_items);
  }

  @override
  Future<Trip> getById(String id) async {
    await _guard();
    final idx = _items.indexWhere((t) => t.id == id);
    if (idx == -1) throw const NotFoundException();
    return _items[idx];
  }

  @override
  Future<Trip> create(Trip draft) async {
    await _guard();
    final created = draft.copyWith(id: '${_nextId++}');
    _items.insert(0, created);
    return created;
  }

  @override
  Future<Trip> update(Trip trip) async {
    await _guard();
    final idx = _items.indexWhere((t) => t.id == trip.id);
    if (idx == -1) throw const NotFoundException();
    _items[idx] = trip;
    return trip;
  }

  @override
  Future<void> delete(String id) async {
    await _guard();
    final idx = _items.indexWhere((t) => t.id == id);
    if (idx == -1) throw const NotFoundException();
    _items.removeAt(idx);
  }
}
