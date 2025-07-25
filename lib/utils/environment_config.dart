import 'package:flutter/foundation.dart';

/// Environment configuration for the application
enum Environment {
  development,
  production,
}

/// Configuration class to manage environment-specific settings
class EnvironmentConfig {
  static Environment _environment = Environment.development;
  static const String _devBaseUrl = 'https://backend.staging.autographa.io/survey';
  static const String _prodBaseUrl = 'https://backend.autographa.io/survey';
  
  // API token for secured access - should be stored securely in production
  static String? _apiToken;
  
  /// Initialize the environment configuration
  static void initialize({
    Environment environment = Environment.development,
    String? apiToken,
  }) {
    _environment = environment;
    _apiToken = apiToken;
    
    debugPrint('Environment initialized: ${_environment.name}');
    debugPrint('Base URL: $baseUrl');
  }
  
  /// Get the current environment
  static Environment get environment => _environment;
  
  /// Get the base URL based on the current environment
  static String get baseUrl {
    switch (_environment) {
      case Environment.development:
        return _devBaseUrl;
      case Environment.production:
        return _prodBaseUrl;
    }
  }
  
  /// Check if the current environment is development
  static bool get isDevelopment => _environment == Environment.development;
  
  /// Check if the current environment is production
  static bool get isProduction => _environment == Environment.production;
  
  /// Get the API token
  static String? get apiToken => _apiToken;
  
  /// Set the API token
  static void setApiToken(String token) {
    _apiToken = token;
  }
}
