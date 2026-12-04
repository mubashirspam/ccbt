import 'package:flutter/foundation.dart';

/// Environment configuration for the application
enum Environment {
  staging,
  production,
}

/// Configuration class to manage environment-specific settings.
///
/// Values come from compile-time defines, so pass them when running/building:
///   flutter run --dart-define-from-file=.env.staging
///   flutter build web --dart-define-from-file=.env.production
///
/// Keys:
///   APP_ENV       staging | production   (defaults to staging)
///   API_BASE_URL  overrides the default base URL for the selected environment
class EnvironmentConfig {
  static const String _stagingBaseUrl =
      'https://backend.staging.autographa.io/survey';
  static const String _prodBaseUrl = 'https://backend.autographa.io/survey';

  static const String _appEnvDefine =
      String.fromEnvironment('APP_ENV', defaultValue: 'staging');
  static const String _baseUrlDefine = String.fromEnvironment('API_BASE_URL');

  static Environment _environment = environmentFromDefines;

  // API token for secured access - should be stored securely in production
  static String? _apiToken;

  /// Environment selected by the APP_ENV define.
  static Environment get environmentFromDefines =>
      _appEnvDefine.toLowerCase() == 'production'
          ? Environment.production
          : Environment.staging;

  /// Initialize the environment configuration
  static void initialize({
    Environment? environment,
    String? apiToken,
  }) {
    _environment = environment ?? environmentFromDefines;
    _apiToken = apiToken;

    debugPrint('Environment initialized: ${_environment.name}');
    debugPrint('Base URL: $baseUrl');
  }

  /// Get the current environment
  static Environment get environment => _environment;

  /// Get the base URL based on the current environment
  static String get baseUrl {
    if (_baseUrlDefine.isNotEmpty) return _baseUrlDefine;
    switch (_environment) {
      case Environment.staging:
        return _stagingBaseUrl;
      case Environment.production:
        return _prodBaseUrl;
    }
  }

  /// Check if the current environment is staging
  static bool get isStaging => _environment == Environment.staging;

  /// Check if the current environment is production
  static bool get isProduction => _environment == Environment.production;

  /// Get the API token
  static String? get apiToken => _apiToken;

  /// Set the API token
  static void setApiToken(String token) {
    _apiToken = token;
  }
}
