import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'trip.dart';

abstract interface class TripRepository {
  Future<List<Trip>> getAll();
  Future<Trip> getById(String id);
  Future<Trip> create(Trip draft);
  Future<Trip> update(Trip trip);
  Future<void> delete(String id);
}

class HttpTripRepository implements TripRepository {
  HttpTripRepository(this._api);

  final ApiClient _api;

  @override
  Future<List<Trip>> getAll() async {
    final data = await _api.get('/trips');
    try {
      final list = data as List<dynamic>;
      return list.map((e) => Trip.fromJson(e as Map<String, dynamic>)).toList();
    } on TypeError catch (e) {
      throw BadResponseException('/trips: $e');
    }
  }

  @override
  Future<Trip> getById(String id) async {
    final data = await _api.get('/trips/$id');
    return _parseTrip(data, '/trips/$id');
  }

  @override
  Future<Trip> create(Trip draft) async {
    final data = await _api.post('/trips', body: draft.toJson());
    return _parseTrip(data, 'POST /trips');
  }

  @override
  Future<Trip> update(Trip trip) async {
    final data = await _api.put('/trips/${trip.id}', body: trip.toJson());
    return _parseTrip(data, 'PUT /trips/${trip.id}');
  }

  @override
  Future<void> delete(String id) async {
    await _api.delete('/trips/$id');
  }

  Trip _parseTrip(dynamic data, String resource) {
    try {
      return Trip.fromJson(data as Map<String, dynamic>);
    } on TypeError catch (e) {
      throw BadResponseException('$resource: $e');
    }
  }
}
