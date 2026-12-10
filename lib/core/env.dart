class Env {
  Env._();

  static const bool useFakes = false;

  static const String name = 'development';

  static const String catalogueHost = 'api.restcountries.com';

  static const String catalogueApiToken = String.fromEnvironment(
    'CATALOGUE_API_TOKEN',
    defaultValue: 'rc_live_demo',
  );
  static const String collectionHost = '6b0e9b4f9c7de9cee4069300.mockapi.io';

  static const String collectionPath = '/api/v1/trips';
}
