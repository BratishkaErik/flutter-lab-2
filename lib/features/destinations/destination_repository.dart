import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'destination.dart';
import 'destinations_cache.dart';

typedef DestinationsResult = ({
  List<Destination> items,
  bool fromCache,
  DateTime? cachedAt,
});

abstract interface class DestinationRepository {
  Future<DestinationsResult> getAll();
  Future<DestinationsResult> searchByName(String query);
  Future<DestinationsResult> getByRegion(String region);
}

class HttpDestinationRepository implements DestinationRepository {
  HttpDestinationRepository(this._api, {this.cache});

  final ApiClient _api;
  final DestinationsCache? cache;

  static const _fields =
      'cca2,name,region,subregion,capital,population,flags,maps,currencies,latlng';

  @override
  Future<DestinationsResult> getAll() async {
    try {
      final data = await _api.get('/v3.1/all', query: {'fields': _fields});
      final items = _parseList(data, '/v3.1/all');
      await cache?.write(items);
      return (items: items, fromCache: false, cachedAt: null);
    } on NoConnectionException {
      final cached = await cache?.read();
      if (cached != null) {
        return (
          items: cached.items,
          fromCache: true,
          cachedAt: cached.cachedAt,
        );
      }
      rethrow;
    }
  }

  @override
  Future<DestinationsResult> searchByName(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return getAll();
    final encoded = Uri.encodeComponent(trimmed);
    try {
      final data = await _api.get(
        '/v3.1/name/$encoded',
        query: {'fields': _fields},
      );
      final items = _parseList(data, '/v3.1/name/$encoded');
      return (items: items, fromCache: false, cachedAt: null);
    } on NotFoundException {
      return (items: const <Destination>[], fromCache: false, cachedAt: null);
    }
  }

  @override
  Future<DestinationsResult> getByRegion(String region) async {
    final encoded = Uri.encodeComponent(region.trim());
    final data = await _api.get(
      '/v3.1/region/$encoded',
      query: {'fields': _fields},
    );
    final items = _parseList(data, '/v3.1/region/$encoded');
    return (items: items, fromCache: false, cachedAt: null);
  }

  List<Destination> _parseList(dynamic data, String resource) {
    try {
      final list = data as List<dynamic>;
      final items =
          list
              .map((e) => Destination.fromJson(e as Map<String, dynamic>))
              .toList()
            ..sort((a, b) => a.name.common.compareTo(b.name.common));
      return items;
    } on TypeError catch (e) {
      throw BadResponseException('$resource: $e');
    }
  }
}
