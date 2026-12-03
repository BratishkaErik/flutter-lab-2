abstract final class Env {
  static const catalogueHost = String.fromEnvironment(
    'CATALOGUE_HOST',
    defaultValue: 'restcountries.com',
  );

  static const tripsHost = String.fromEnvironment(
    'TRIPS_HOST',
    defaultValue: '670000000000000000000000.mockapi.io',
  );

  static const useFakes = bool.fromEnvironment(
    'USE_FAKES',
    defaultValue: false,
  );

  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
}
