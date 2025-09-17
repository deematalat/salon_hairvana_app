import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'secure_storage_service.dart';
import '../config/api_config.dart';
import '../utils/logger.dart';
import '../utils/enhanced_error_handler.dart';
import '../exceptions/auth_exceptions.dart';
import 'network_service.dart';
import 'auth_handler.dart';

class ApiService {
  final SecureStorageService _storage = SecureStorageService.instance;
  final NetworkService _networkService = NetworkService();
  
  static ApiService? _instance;
  static ApiService get instance => _instance ??= ApiService._();
  
  ApiService._();

  Future<http.Response> get(
    String url, {
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    try {
      // Validate URL
      if (url.isEmpty) {
        throw NetworkException('Invalid URL provided');
      }

      // Check network connectivity first
      final networkStatus = await _networkService.getNetworkStatus();
      if (networkStatus == NetworkStatus.disconnected) {
        throw NetworkException('No internet connection available');
      }

      final uri = Uri.parse(url).replace(queryParameters: queryParameters?.map(
        (key, value) => MapEntry(key, value.toString()),
      ));
      
      final requestHeaders = await _getHeaders(headers);
      
      Logger.info('GET $uri');
      
      final response = await http.get(uri, headers: requestHeaders)
          .timeout(timeout);
      
      Logger.info('Response: ${response.statusCode}');
      
      // Handle authentication errors
      if (response.statusCode == 401) {
        Logger.warning('Authentication failed, attempting token refresh');
        final refreshed = await refreshToken();
        if (refreshed) {
          // Retry the request with new token
          final newHeaders = await _getHeaders(headers);
          final retryResponse = await http.get(uri, headers: newHeaders)
              .timeout(timeout);
          return retryResponse;
        } else {
          throw TokenExpiredException('Session expired, please log in again');
        }
      }
      
      return response;
    } on TimeoutException catch (e) {
      Logger.error('GET request timed out: $e');
      throw NetworkException('Request timed out. Please check your connection.');
    } on SocketException catch (e) {
      Logger.error('Network error in GET request: $e');
      throw NetworkException('Connection failed: ${e.message}');
    } on FormatException catch (e) {
      Logger.error('Format error in GET request: $e');
      throw NetworkException('Invalid response format received');
    } catch (e) {
      Logger.error('GET request failed: $e');
      if (e is AuthException) {
        rethrow;
      }
      throw UnknownAuthException('Request failed: ${e.toString()}');
    }
  }

  Future<http.Response> post(
    String url, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    try {
      // Validate URL
      if (url.isEmpty) {
        throw NetworkException('Invalid URL provided');
      }

      // Check network connectivity first
      final networkStatus = await _networkService.getNetworkStatus();
      if (networkStatus == NetworkStatus.disconnected) {
        throw NetworkException('No internet connection available');
      }

      final uri = Uri.parse(url).replace(queryParameters: queryParameters?.map(
        (key, value) => MapEntry(key, value.toString()),
      ));
      
      final requestHeaders = await _getHeaders(headers);
      
      Logger.info('POST $uri');
      if (body != null) {
        Logger.info('Body: $body');
      }
      
      // Check if we need to send form-encoded data
      final contentType = requestHeaders['Content-Type'] ?? '';
      String? encodedBody;
      
      if (contentType.contains('application/x-www-form-urlencoded') && body != null) {
        // Convert Map to form-encoded string
        final formData = body.entries.map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value.toString())}').join('&');
        encodedBody = formData;
        Logger.info('Form-encoded body: $formData');
      } else if (body != null) {
        // Default to JSON encoding
        try {
          encodedBody = json.encode(body);
        } catch (e) {
          Logger.error('JSON encoding failed: $e');
          throw NetworkException('Invalid request body format');
        }
      }
      
      final response = await http.post(
        uri,
        headers: requestHeaders,
        body: encodedBody,
      ).timeout(timeout);
      
      Logger.info('Response: ${response.statusCode}');
      
      // Handle authentication errors
      if (response.statusCode == 401) {
        Logger.warning('Authentication failed, attempting token refresh');
        final refreshed = await refreshToken();
        if (refreshed) {
          // Retry the request with new token
          final newHeaders = await _getHeaders(headers);
          final retryResponse = await http.post(
            uri,
            headers: newHeaders,
            body: encodedBody,
          ).timeout(timeout);
          return retryResponse;
        } else {
          throw TokenExpiredException('Session expired, please log in again');
        }
      }
      
      return response;
    } on TimeoutException catch (e) {
      Logger.error('POST request timed out: $e');
      throw NetworkException('Request timed out. Please check your connection.');
    } on SocketException catch (e) {
      Logger.error('Network error in POST request: $e');
      throw NetworkException('Connection failed: ${e.message}');
    } on FormatException catch (e) {
      Logger.error('Format error in POST request: $e');
      throw NetworkException('Invalid response format received');
    } catch (e) {
      Logger.error('POST request failed: $e');
      if (e is AuthException) {
        rethrow;
      }
      throw UnknownAuthException('Request failed: ${e.toString()}');
    }
  }

  Future<http.Response> put(
    String url, {
    Map<String, dynamic>? body,
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    try {
      // Check network connectivity first
      final networkStatus = await _networkService.getNetworkStatus();
      if (networkStatus == NetworkStatus.disconnected) {
        throw NetworkException('No internet connection available');
      }

      final uri = Uri.parse(url).replace(queryParameters: queryParameters?.map(
        (key, value) => MapEntry(key, value.toString()),
      ));
      
      final requestHeaders = await _getHeaders(headers);
      
      Logger.info('PUT $uri');
      if (body != null) {
        Logger.info('Body: $body');
      }
      
      // Check if we should send as form-urlencoded or JSON
      final contentType = requestHeaders['Content-Type'] ?? '';
      final isFormUrlencoded = contentType.contains('application/x-www-form-urlencoded');
      
      String? requestBody;
      if (body != null) {
        if (isFormUrlencoded) {
          // Convert Map to form-urlencoded format
          requestBody = body.entries
              .map((entry) => '${Uri.encodeComponent(entry.key)}=${Uri.encodeComponent(entry.value.toString())}')
              .join('&');
        } else {
          requestBody = json.encode(body);
        }
      }
      
      final response = await http.put(
        uri,
        headers: requestHeaders,
        body: requestBody,
      ).timeout(timeout);
      
      Logger.info('Response: ${response.statusCode}');
      
      // Handle authentication errors
      if (response.statusCode == 401) {
        Logger.warning('Authentication failed, attempting token refresh');
        final refreshed = await refreshToken();
        if (refreshed) {
          // Retry the request with new token
          final newHeaders = await _getHeaders(headers);
          final retryResponse = await http.put(
            uri,
            headers: newHeaders,
            body: requestBody,
          ).timeout(timeout);
          return retryResponse;
        } else {
          throw TokenExpiredException('Session expired, please log in again');
        }
      }
      
      return response;
    } on TimeoutException catch (e) {
      Logger.error('PUT request timed out: $e');
      throw NetworkException('Request timed out. Please check your connection.');
    } on SocketException catch (e) {
      Logger.error('Network error in PUT request: $e');
      throw NetworkException('Connection failed: ${e.message}');
    } catch (e) {
      Logger.error('PUT request failed: $e');
      if (e is AuthException) {
        rethrow;
      }
      throw UnknownAuthException('Request failed: ${e.toString()}');
    }
  }

  Future<http.Response> delete(
    String url, {
    Map<String, String>? headers,
    Map<String, dynamic>? queryParameters,
    Duration timeout = const Duration(seconds: 30),
  }) async {
    try {
      // Check network connectivity first
      final networkStatus = await _networkService.getNetworkStatus();
      if (networkStatus == NetworkStatus.disconnected) {
        throw NetworkException('No internet connection available');
      }

      final uri = Uri.parse(url).replace(queryParameters: queryParameters?.map(
        (key, value) => MapEntry(key, value.toString()),
      ));
      
      final requestHeaders = await _getHeaders(headers);
      
      Logger.info('DELETE $uri');
      
      final response = await http.delete(uri, headers: requestHeaders)
          .timeout(timeout);
      
      Logger.info('Response: ${response.statusCode}');
      
      // Handle authentication errors
      if (response.statusCode == 401) {
        Logger.warning('Authentication failed, attempting token refresh');
        final refreshed = await refreshToken();
        if (refreshed) {
          // Retry the request with new token
          final newHeaders = await _getHeaders(headers);
          final retryResponse = await http.delete(uri, headers: newHeaders)
              .timeout(timeout);
          return retryResponse;
        } else {
          throw TokenExpiredException('Session expired, please log in again');
        }
      }
      
      return response;
    } on TimeoutException catch (e) {
      Logger.error('DELETE request timed out: $e');
      throw NetworkException('Request timed out. Please check your connection.');
    } on SocketException catch (e) {
      Logger.error('Network error in DELETE request: $e');
      throw NetworkException('Connection failed: ${e.message}');
    } catch (e) {
      Logger.error('DELETE request failed: $e');
      if (e is AuthException) {
        rethrow;
      }
      throw UnknownAuthException('Request failed: ${e.toString()}');
    }
  }

  Future<http.Response> multipart(
    String url, {
    Map<String, String>? fields,
    Map<String, File>? files,
    Map<String, String>? headers,
    String method = 'POST',
    Duration timeout = const Duration(seconds: 60),
  }) async {
    try {
      // Check network connectivity first
      final networkStatus = await _networkService.getNetworkStatus();
      if (networkStatus == NetworkStatus.disconnected) {
        throw NetworkException('No internet connection available');
      }

      final uri = Uri.parse(url);
      final requestHeaders = await _getHeaders(headers);
      
      Logger.info('MULTIPART $method $uri');
      
      final request = http.MultipartRequest(method, uri);
      
      // Add headers (but don't override Content-Type for multipart)
      requestHeaders.forEach((key, value) {
        if (key.toLowerCase() != 'content-type') {
          request.headers[key] = value;
        }
      });
      
      // Add fields
      if (fields != null) {
        Logger.info('Adding multipart fields: $fields');
        fields.forEach((key, value) {
          request.fields[key] = value;
        });
      }
      
      // Add files
      if (files != null) {
        for (final entry in files.entries) {
          final filePath = entry.value.path;
          final fileName = filePath.split('/').last;
          final fileExtension = fileName.split('.').last.toLowerCase();
          
          // Determine MIME type based on file extension
          String mimeType;
          switch (fileExtension) {
            case 'pdf':
              mimeType = 'application/pdf';
              break;
            case 'jpg':
            case 'jpeg':
              mimeType = 'image/jpeg';
              break;
            case 'png':
              mimeType = 'image/png';
              break;
            default:
              mimeType = 'application/octet-stream';
          }
          
          Logger.info('Adding file: $fileName with MIME type: $mimeType');
          
          final file = await http.MultipartFile.fromPath(
            entry.key,
            filePath,
            filename: fileName,
            contentType: MediaType.parse(mimeType),
          );
          request.files.add(file);
        }
      }
      
      Logger.info('Final multipart request fields: ${request.fields}');
      Logger.info('Final multipart request files count: ${request.files.length}');
      
      final streamedResponse = await request.send().timeout(timeout);
      final response = await http.Response.fromStream(streamedResponse);
      
      Logger.info('Response: ${response.statusCode}');
      
      // Handle authentication errors
      if (response.statusCode == 401) {
        Logger.warning('Authentication failed, attempting token refresh');
        final refreshed = await refreshToken();
        if (refreshed) {
          // Retry the request with new token
          final newHeaders = await _getHeaders(headers);
          final retryRequest = http.MultipartRequest(method, uri);
          
          newHeaders.forEach((key, value) {
            if (key.toLowerCase() != 'content-type') {
              retryRequest.headers[key] = value;
            }
          });
          
          if (fields != null) {
            fields.forEach((key, value) {
              retryRequest.fields[key] = value;
            });
          }
          
          if (files != null) {
            for (final entry in files.entries) {
              final filePath = entry.value.path;
              final fileName = filePath.split('/').last;
              final fileExtension = fileName.split('.').last.toLowerCase();
              
              String mimeType;
              switch (fileExtension) {
                case 'pdf':
                  mimeType = 'application/pdf';
                  break;
                case 'jpg':
                case 'jpeg':
                  mimeType = 'image/jpeg';
                  break;
                case 'png':
                  mimeType = 'image/png';
                  break;
                default:
                  mimeType = 'application/octet-stream';
              }
              
              final file = await http.MultipartFile.fromPath(
                entry.key,
                filePath,
                filename: fileName,
                contentType: MediaType.parse(mimeType),
              );
              retryRequest.files.add(file);
            }
          }
          
          final retryStreamedResponse = await retryRequest.send().timeout(timeout);
          final retryResponse = await http.Response.fromStream(retryStreamedResponse);
          return retryResponse;
        } else {
          throw TokenExpiredException('Session expired, please log in again');
        }
      }
      
      return response;
    } on TimeoutException catch (e) {
      Logger.error('MULTIPART request timed out: $e');
      throw NetworkException('Upload timed out. Please check your connection.');
    } on SocketException catch (e) {
      Logger.error('Network error in MULTIPART request: $e');
      throw NetworkException('Connection failed: ${e.message}');
    } catch (e) {
      Logger.error('MULTIPART request failed: $e');
      if (e is AuthException) {
        rethrow;
      }
      throw UnknownAuthException('Upload failed: ${e.toString()}');
    }
  }

  Future<Map<String, String>> _getHeaders(Map<String, String>? customHeaders) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    
    // Add auth token if available
    final token = await _storage.getToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
      Logger.info('Using token for authentication: ${token.substring(0, 20)}...');
    } else {
      Logger.warning('No token available for authentication');
    }
    
    // Add custom headers
    if (customHeaders != null) {
      headers.addAll(customHeaders);
    }
    
    return headers;
  }

  Future<bool> refreshToken() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        Logger.warning('No refresh token available');
        return false;
      }
      
      final response = await post(
        '${ApiConfig.baseUrl}${ApiConfig.refreshToken}',
        body: {'refresh_token': refreshToken},
        timeout: const Duration(seconds: 15),
      );
      
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final newToken = jsonResponse['accessToken'] ?? jsonResponse['token'];
        final newRefreshToken = jsonResponse['refreshToken'];
        
        if (newToken != null) {
          await _storage.saveToken(newToken);
          if (newRefreshToken != null) {
            await _storage.saveRefreshToken(newRefreshToken);
          }
          Logger.info('Token refreshed successfully');
          return true;
        }
      }
      
      Logger.warning('Token refresh failed with status: ${response.statusCode}');
      // If refresh fails, redirect to login
      await _handleAuthFailure();
      return false;
    } catch (e) {
      Logger.error('Token refresh failed: $e');
      // If refresh fails, redirect to login
      await _handleAuthFailure();
      return false;
    }
  }

  Future<void> _handleAuthFailure() async {
    Logger.warning('Authentication failed, redirecting to login');
    // Clear all tokens
    await _storage.clearAll();
    
    // Navigate to login screen
    if (AuthHandler.navigatorKey.currentState != null) {
      AuthHandler.navigatorKey.currentState!.pushNamedAndRemoveUntil(
        '/login',
        (route) => false,
      );
    }
  }

  void clearTokens() {
    _storage.clearAll();
  }
}

// Provider for dependency injection
final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService.instance;
}); 