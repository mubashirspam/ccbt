import 'dart:developer';

import 'package:dio/dio.dart';
import 'api_response.dart';
import 'environment_config.dart';

class ApiHelper {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: EnvironmentConfig.baseUrl,
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  static String get baseUrl => _dio.options.baseUrl;

  /// Initialize interceptors for handling requests, responses, and errors
  static void initializeInterceptors() {
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        log('Request: ${options.method} ${options.baseUrl}${options.path}',
            name: 'API');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        log('Response: ${response.statusCode}', name: 'API');
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        log('Error: ${e.message}', name: 'API');
        return handler.next(e);
      },
    ));
  }

  static Future<ApiResponse<T>> get<T>(
    String endpoint,
  ) async {
    final url = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    log('GET ${baseUrl + url}', name: 'API');
    try {
      final response = await _dio.get(url);

      return ApiResponse.success(response.data);
    } on DioException catch (e) {
      log('An unexpected error occurred: $e', name: 'Error');
      return ApiResponse.error(_handleDioError(e));
    } catch (e) {
      return ApiResponse.error('An unexpected error occurred: $e');
    }
  }

  static Future<ApiResponse<T>> post<T>(String endpoint,
      [dynamic data ,Map<String, dynamic>? queryParameters]) async {
    final url = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    log('POST ${baseUrl + url}, data: $data', name: 'API');
    try {
      final response = data == null
          ? await _dio.post(url, queryParameters: queryParameters)
          : await _dio.post(url, data: data);

      return ApiResponse.success(response.data);
    } on DioException catch (e) {
      log('An unexpected error occurred: $e', name: 'Error');
      return ApiResponse.error(_handleDioError(e));
    } catch (e) {
      return ApiResponse.error('An unexpected error occurred: $e');
    }
  }

  static Future<ApiResponse<T>> put<T>(String endpoint, dynamic data) async {
    final url = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    log('PUT ${baseUrl + url}', name: 'API');
    try {
      final response = await _dio.put(url, data: data);

      return ApiResponse.success(response.data);
    } on DioException catch (e) {
      return ApiResponse.error(_handleDioError(e));
    } catch (e) {
      return ApiResponse.error('An unexpected error occurred: $e');
    }
  }

  static Future<ApiResponse<T>> delete<T>(String endpoint) async {
    final url = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    log('DELETE ${baseUrl + url}', name: 'API');
    try {
      final response = await _dio.delete(url);

      return ApiResponse.success(response.data);
    } on DioException catch (e) {
      return ApiResponse.error(_handleDioError(e));
    } catch (e) {
      return ApiResponse.error('An unexpected error occurred: $e');
    }
  }

  static String _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please check your internet connection.';
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final message = e.response?.data['message'] ?? 'Server error occurred';
        return 'Error $statusCode: $message';
      case DioExceptionType.cancel:
        return 'Request was cancelled';
      case DioExceptionType.connectionError:
        return 'No internet connection';
      default:
        return 'Network error occurred';
    }
  }
}
