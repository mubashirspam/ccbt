import 'package:flutter/foundation.dart';
import 'api_helper.dart';
import 'environment_config.dart';

/// Handles app initialization tasks
class AppInitializer {
  /// Initialize the application with environment configurations
  static Future<void> initialize({
    bool isProduction = false,
    String? apiToken,
  }) async {
    // Set the environment
    final environment = isProduction 
        ? Environment.production 
        : Environment.development;
    
    // Initialize environment configuration
    EnvironmentConfig.initialize(
      environment: environment,
      apiToken: apiToken,
    );
    
    // Initialize API interceptors
    ApiHelper.initializeInterceptors();
    
    debugPrint('App initialized in ${environment.name} mode');
    debugPrint('Base URL: ${EnvironmentConfig.baseUrl}');
  }
}
