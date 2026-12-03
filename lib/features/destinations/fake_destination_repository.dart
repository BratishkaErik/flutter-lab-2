import '../../core/api/api_exception.dart';
import 'destination.dart';
import 'destination_repository.dart';

class FakeDestinationRepository implements DestinationRepository {
  FakeDestinationRepository({
    this.fail = false,
    this.delay = Duration.zero,
    this.fromCache = false,
    this.cachedAt,
  });

  bool fail;
  Duration delay;
  bool fromCache;
  DateTime? cachedAt;

  static const List<Destination> seed = [
    Destination(
      code: 'TR',
      name: DestinationName(common: 'Turkey', official: 'Republic of Türkiye'),
      region: 'Asia',
      subregion: 'Western Asia',
      capital: 'Ankara',
      currency: 'TRY (₺)',
      population: 85372377,
      flags: DestinationFlags(
        png: 'https://flagcdn.com/w320/tr.png',
        alt: 'Flag of Turkey',
      ),
      maps: DestinationMaps(
        googleMaps: 'https://goo.gl/maps/dXFFraiUDfcB6Quk6',
      ),
      lat: 39.0,
      lng: 35.0,
    ),
    Destination(
      code: 'JP',
      name: DestinationName(common: 'Japan', official: 'Japan'),
      region: 'Asia',
      subregion: 'Eastern Asia',
      capital: 'Tokyo',
      currency: 'JPY (¥)',
      population: 124516650,
      flags: DestinationFlags(
        png: 'https://flagcdn.com/w320/jp.png',
        alt: 'Flag of Japan',
      ),
      maps: DestinationMaps(
        googleMaps: 'https://goo.gl/maps/NGTLSCSrA8bMrvnX9',
      ),
      lat: 36.0,
      lng: 138.0,
    ),
    Destination(
      code: 'IT',
      name: DestinationName(common: 'Italy', official: 'Italian Republic'),
      region: 'Europe',
      subregion: 'Southern Europe',
      capital: 'Rome',
      currency: 'EUR (€)',
      population: 58989749,
      flags: DestinationFlags(
        png: 'https://flagcdn.com/w320/it.png',
        alt: 'Flag of Italy',
      ),
      maps: DestinationMaps(
        googleMaps: 'https://goo.gl/maps/8M1K27TDj7StTRTq8',
      ),
      lat: 42.8333,
      lng: 12.8333,
    ),
    Destination(
      code: 'AE',
      name: DestinationName(
        common: 'United Arab Emirates',
        official: 'United Arab Emirates',
      ),
      region: 'Asia',
      subregion: 'Western Asia',
      capital: 'Abu Dhabi',
      currency: 'AED (د.إ)',
      population: 9890400,
      flags: DestinationFlags(
        png: 'https://flagcdn.com/w320/ae.png',
        alt: 'Flag of the United Arab Emirates',
      ),
      maps: DestinationMaps(
        googleMaps: 'https://goo.gl/maps/AZZTDA6GzVAnKMVd8',
      ),
      lat: 24.0,
      lng: 54.0,
    ),
    Destination(
      code: 'GE',
      name: DestinationName(common: 'Georgia', official: 'Georgia'),
      region: 'Asia',
      subregion: 'Western Asia',
      capital: 'Tbilisi',
      currency: 'GEL (₾)',
      population: 3714000,
      flags: DestinationFlags(
        png: 'https://flagcdn.com/w320/ge.png',
        alt: 'Flag of Georgia',
      ),
      maps: DestinationMaps(
        googleMaps: 'https://goo.gl/maps/bvCaGBePR1ZEDK5cA',
      ),
      lat: 42.0,
      lng: 43.5,
    ),
    Destination(
      code: 'ES',
      name: DestinationName(common: 'Spain', official: 'Kingdom of Spain'),
      region: 'Europe',
      subregion: 'Southern Europe',
      capital: 'Madrid',
      currency: 'EUR (€)',
      population: 48373336,
      flags: DestinationFlags(
        png: 'https://flagcdn.com/w320/es.png',
        alt: 'Flag of Spain',
      ),
      maps: DestinationMaps(
        googleMaps: 'https://goo.gl/maps/138JaXW8EZzRVitY9',
      ),
      lat: 40.0,
      lng: -4.0,
    ),
    Destination(
      code: 'TH',
      name: DestinationName(
        common: 'Thailand',
        official: 'Kingdom of Thailand',
      ),
      region: 'Asia',
      subregion: 'South-Eastern Asia',
      capital: 'Bangkok',
      currency: 'THB (฿)',
      population: 71801279,
      flags: DestinationFlags(
        png: 'https://flagcdn.com/w320/th.png',
        alt: 'Flag of Thailand',
      ),
      maps: DestinationMaps(
        googleMaps: 'https://goo.gl/maps/qeU6uqsfW4nCCwzw9',
      ),
      lat: 15.0,
      lng: 100.0,
    ),
    Destination(
      code: 'KZ',
      name: DestinationName(
        common: 'Kazakhstan',
        official: 'Republic of Kazakhstan',
      ),
      region: 'Asia',
      subregion: 'Central Asia',
      capital: 'Astana',
      currency: 'KZT (₸)',
      population: 20033842,
      flags: DestinationFlags(
        png: 'https://flagcdn.com/w320/kz.png',
        alt: 'Flag of Kazakhstan',
      ),
      maps: DestinationMaps(
        googleMaps: 'https://goo.gl/maps/8VohJGu7Shuz2WwP7',
      ),
      lat: 48.0,
      lng: 68.0,
    ),
  ];

  Future<void> _guard() async {
    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }
    if (fail) {
      throw const NoConnectionException();
    }
  }

  @override
  Future<DestinationsResult> getAll() async {
    await _guard();
    return (
      items: List<Destination>.unmodifiable(seed),
      fromCache: fromCache,
      cachedAt: cachedAt,
    );
  }

  @override
  Future<DestinationsResult> searchByName(String query) async {
    await _guard();
    final q = query.trim().toLowerCase();
    final matches = q.isEmpty
        ? seed
        : seed
              .where(
                (d) =>
                    d.name.common.toLowerCase().contains(q) ||
                    (d.capital?.toLowerCase().contains(q) ?? false),
              )
              .toList();
    return (
      items: List<Destination>.unmodifiable(matches),
      fromCache: fromCache,
      cachedAt: cachedAt,
    );
  }

  @override
  Future<DestinationsResult> getByRegion(String region) async {
    await _guard();
    final r = region.trim().toLowerCase();
    final matches = seed.where((d) => d.region.toLowerCase() == r).toList();
    return (
      items: List<Destination>.unmodifiable(matches),
      fromCache: fromCache,
      cachedAt: cachedAt,
    );
  }
}
