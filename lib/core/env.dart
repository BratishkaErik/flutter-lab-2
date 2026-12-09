abstract final class Env {
  static const catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'restcountries.com',
  );

  static const tripsHost = String.fromEnvironment(
    'TRIPS_HOST',
    defaultValue: '6b19459a024dcaf4a4c209de.mockapi.io',
  );

  static const useFakes = bool.fromEnvironment(
    'USE_FAKES',
    defaultValue: false,
  );

  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
