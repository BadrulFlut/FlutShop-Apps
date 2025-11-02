class EnvConfig {
  static const String _baseUrlDev = 'http://10.175.61.73:32112';
  static const String _baseUrlProd = 'http://10.175.61.73:32112';

  static const String _appNameDev = 'Base Project Dev';
  static const String _appNameProd = 'Base Project';

  static const bool _isDev = true;

  static String get baseUrl => _isDev ? _baseUrlDev : _baseUrlProd;
  static String get appName => _isDev ? _appNameDev : _appNameProd;
  static bool get isDev => _isDev;
  static bool get isProd => !_isDev;

  static String get loginEndpoint => '$baseUrl/auth/login';
  static String get registerEndpoint => '$baseUrl/auth/register';
  static String get profileEndpoint => '$baseUrl/auth/me';
  static String get adminEndpoint => '$baseUrl/admin';

  static String get productsEndpoint => '$baseUrl/products';
  static String productEndpoint(String id) => '$baseUrl/products/$id';
  static String get uploadImageEndpoint =>
      '$baseUrl/uploads/image?sub_directory=products';

  static String get usersEndpoint => '$baseUrl/users';
  static String userEndpoint(String id) => '$baseUrl/users/$id';

  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;
}
