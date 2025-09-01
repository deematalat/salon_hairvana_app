
import 'dart:convert';
import '../utils/logger.dart';
import 'api_service.dart';
import 'network_service.dart';

// Custom exception class for API errors
class ApiException implements Exception {
  final int statusCode;
  final String message;
  final Map<String, dynamic>? data;

  ApiException({
    required this.statusCode,
    required this.message,
    this.data,
  });

  @override
  String toString() {
    return 'ApiException: $statusCode - $message';
  }
}

class ApiInterceptor {
  final ApiService _apiService = ApiService.instance;
  final NetworkService _networkService = NetworkService();
  
  // Retry configuration
  static const int maxRetries = 3;
  static const Duration retryDelay = Duration(seconds: 2);

  // Intercept GET requests
  Future<Map<String, dynamic>> interceptGet(
    String endpoint, {
    Map<String, dynamic>? queryParameters,
    Map<String, String>? headers,
    int retryCount = 0,
  }) async {
    try {
      // Check network connectivity
      if (!await _networkService.checkInternetConnection()) {
        throw ApiException(
          statusCode: 0,
          message: 'No internet connection',
        );
      }

      final response = await _apiService.get(
        endpoint,
        headers: headers,
        queryParameters: queryParameters,
      );
      
      return _handleResponse(response);
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        // Authentication failed, throw authentication error
        throw ApiException(
          statusCode: 401,
          message: 'Authentication failed. Please login again.',
        );
      }
      
      // Handle other errors
      if (retryCount < maxRetries && _shouldRetry(e.statusCode)) {
        Logger.warning('Retrying request after error: ${e.message}');
        await Future.delayed(retryDelay * (retryCount + 1));
        return await interceptGet(
          endpoint,
          queryParameters: queryParameters,
          headers: headers,
          retryCount: retryCount + 1,
        );
      }
      
      rethrow;
    } catch (e) {
      if (retryCount < maxRetries) {
        Logger.warning('Retrying request after unexpected error: $e');
        await Future.delayed(retryDelay * (retryCount + 1));
        return await interceptGet(
          endpoint,
          queryParameters: queryParameters,
          headers: headers,
          retryCount: retryCount + 1,
        );
      }
      rethrow;
    }
  }

  // Intercept POST requests
  Future<Map<String, dynamic>> interceptPost(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
    int retryCount = 0,
  }) async {
    try {
      // Check network connectivity
      if (!await _networkService.checkInternetConnection()) {
        throw ApiException(
          statusCode: 0,
          message: 'No internet connection',
        );
      }

      final response = await _apiService.post(
        endpoint,
        body: body,
        headers: headers,
        queryParameters: queryParameters,
      );
      
      return _handleResponse(response);
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        // Authentication failed, throw authentication error
        throw ApiException(
          statusCode: 401,
          message: 'Authentication failed. Please login again.',
        );
      }
      
      // Handle other errors
      if (retryCount < maxRetries && _shouldRetry(e.statusCode)) {
        Logger.warning('Retrying request after error: ${e.message}');
        await Future.delayed(retryDelay * (retryCount + 1));
        return await interceptPost(
          endpoint,
          body: body,
          headers: headers,
          queryParameters: queryParameters,
          retryCount: retryCount + 1,
        );
      }
      
      rethrow;
    } catch (e) {
      if (retryCount < maxRetries) {
        Logger.warning('Retrying request after unexpected error: $e');
        await Future.delayed(retryDelay * (retryCount + 1));
        return await interceptPost(
          endpoint,
          body: body,
          headers: headers,
          queryParameters: queryParameters,
          retryCount: retryCount + 1,
        );
      }
      rethrow;
    }
  }

  // Intercept PUT requests
  Future<Map<String, dynamic>> interceptPut(
    String endpoint, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
    int retryCount = 0,
  }) async {
    try {
      // Check network connectivity
      if (!await _networkService.checkInternetConnection()) {
        throw ApiException(
          statusCode: 0,
          message: 'No internet connection',
        );
      }

      final response = await _apiService.put(
        endpoint,
        body: body,
        headers: headers,
        queryParameters: queryParameters,
      );
      
      return _handleResponse(response);
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        // Authentication failed, throw authentication error
        throw ApiException(
          statusCode: 401,
          message: 'Authentication failed. Please login again.',
        );
      }
      
      // Handle other errors
      if (retryCount < maxRetries && _shouldRetry(e.statusCode)) {
        Logger.warning('Retrying request after error: ${e.message}');
        await Future.delayed(retryDelay * (retryCount + 1));
        return await interceptPut(
          endpoint,
          body: body,
          headers: headers,
          queryParameters: queryParameters,
          retryCount: retryCount + 1,
        );
      }
      
      rethrow;
    } catch (e) {
      if (retryCount < maxRetries) {
        Logger.warning('Retrying request after unexpected error: $e');
        await Future.delayed(retryDelay * (retryCount + 1));
        return await interceptPut(
          endpoint,
          body: body,
          headers: headers,
          queryParameters: queryParameters,
          retryCount: retryCount + 1,
        );
      }
      rethrow;
    }
  }

  // Intercept DELETE requests
  Future<Map<String, dynamic>> interceptDelete(
    String endpoint, {
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
    int retryCount = 0,
  }) async {
    try {
      // Check network connectivity
      if (!await _networkService.checkInternetConnection()) {
        throw ApiException(
          statusCode: 0,
          message: 'No internet connection',
        );
      }

      final response = await _apiService.delete(
        endpoint,
        headers: headers,
        queryParameters: queryParameters,
      );
      
      return _handleResponse(response);
    } on ApiException catch (e) {
      if (e.statusCode == 401) {
        // Authentication failed, throw authentication error
        throw ApiException(
          statusCode: 401,
          message: 'Authentication failed. Please login again.',
        );
      }
      
      // Handle other errors
      if (retryCount < maxRetries && _shouldRetry(e.statusCode)) {
        Logger.warning('Retrying request after error: ${e.message}');
        await Future.delayed(retryDelay * (retryCount + 1));
        return await interceptDelete(
          endpoint,
          headers: headers,
          queryParameters: queryParameters,
          retryCount: retryCount + 1,
        );
      }
      
      rethrow;
    } catch (e) {
      if (retryCount < maxRetries) {
        Logger.warning('Retrying request after unexpected error: $e');
        await Future.delayed(retryDelay * (retryCount + 1));
        return await interceptDelete(
          endpoint,
          headers: headers,
          queryParameters: queryParameters,
          retryCount: retryCount + 1,
        );
      }
      rethrow;
    }
  }

  // Helper method to handle response
  Map<String, dynamic> _handleResponse(dynamic response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) {
        return {'success': true};
      }
      return json.decode(response.body);
    } else {
      throw ApiException(
        statusCode: response.statusCode,
        message: _getErrorMessage(response),
        data: response.body.isNotEmpty ? json.decode(response.body) : null,
      );
    }
  }

  // Helper method to get error message
  String _getErrorMessage(dynamic response) {
    try {
      final errorData = json.decode(response.body);
      return errorData['message'] ?? errorData['error'] ?? 'Unknown error occurred';
    } catch (e) {
      return 'HTTP ${response.statusCode}: ${response.reasonPhrase}';
    }
  }

  // Helper method to determine if request should be retried
  bool _shouldRetry(int statusCode) {
    // Retry on server errors (5xx) and some client errors (429, 502, 503, 504)
    return statusCode >= 500 || statusCode == 429 || statusCode == 502 || statusCode == 503 || statusCode == 504;
  }
} 