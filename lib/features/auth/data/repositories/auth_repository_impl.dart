import 'dart:convert';
import 'dart:io'; // Added for File
import '../../../../core/models/auth_models.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/utils/error_handler.dart';
import '../../../../core/exceptions/auth_exceptions.dart';
import '../../domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final ApiService _apiService;
  final SecureStorageService _storage = SecureStorageService.instance;

  AuthRepositoryImpl(this._apiService);

  @override
  Future<LoginResponse> login(String email, String password) async {
    try {
      Logger.info('Attempting login for email: $email');
      
      final response = await _apiService.post(
        '${ApiConfig.baseUrl}${ApiConfig.login}',
        body: {
          'email': email,
          'password': password,
        },
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
      );

      Logger.info('Login response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final loginResponse = LoginResponse.fromJson(jsonResponse);
        
        if (loginResponse.success) {
          // Store tokens and user data
          await _storage.saveToken(loginResponse.token);
          Logger.info('Stored access token: ${loginResponse.token.substring(0, 20)}...');
          
          if (loginResponse.refreshToken != null) {
            await _storage.saveRefreshToken(loginResponse.refreshToken!);
            Logger.info('Stored refresh token: ${loginResponse.refreshToken!.substring(0, 20)}...');
          }
          await _storage.saveUserData(json.encode(loginResponse.user.toJson()));
          
          Logger.info('Login successful for user: ${loginResponse.user.name}');
          return loginResponse;
        } else {
          // Even on success:false some backends include tokens; persist if present
          final token = jsonResponse['accessToken'] ?? jsonResponse['token'];
          final refresh = jsonResponse['refreshToken'];
          final userJson = jsonResponse['user'];
          if (token is String && token.isNotEmpty) {
            await _storage.saveToken(token);
            Logger.info('Stored access token from error body: ${token.substring(0, 20)}...');
          }
          if (refresh is String && refresh.isNotEmpty) {
            await _storage.saveRefreshToken(refresh);
          }
          if (userJson is Map<String, dynamic>) {
            try {
              final user = User.fromJson(userJson);
              await _storage.saveUserData(json.encode(user.toJson()));
            } catch (_) {}
          }

          // Throw a parsed error (e.g., pending approval)
          throw ErrorHandler.parseAuthError(jsonResponse, response.statusCode);
        }
      } else {
        Logger.error('Login failed with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        
        try {
          final errorBody = json.decode(response.body);
          Logger.info('Parsed error body: $errorBody');

          // Persist tokens if backend returns them even on non-200 (e.g., pending approval)
          if (errorBody is Map<String, dynamic>) {
            final token = errorBody['accessToken'] ?? errorBody['token'];
            final refresh = errorBody['refreshToken'];
            final userJson = errorBody['user'];
            if (token is String && token.isNotEmpty) {
              await _storage.saveToken(token);
              Logger.info('Stored access token from non-200 response: ${token.substring(0, 20)}...');
            }
            if (refresh is String && refresh.isNotEmpty) {
              await _storage.saveRefreshToken(refresh);
            }
            if (userJson is Map<String, dynamic>) {
              try {
                final user = User.fromJson(userJson);
                await _storage.saveUserData(json.encode(user.toJson()));
              } catch (_) {}
            }
            throw ErrorHandler.parseAuthError(errorBody, response.statusCode);
          } else {
            throw ErrorHandler.parseAuthError(response.body, response.statusCode);
          }
        } catch (e) {
          Logger.error('Error parsing response: $e');
          // If JSON parsing fails, use the raw response body
          throw ErrorHandler.parseAuthError(response.body, response.statusCode);
        }
      }
    } catch (e) {
      Logger.error('Login error: $e');
      
      // If it's already an AuthException, rethrow it
      if (e is AuthException) {
        rethrow;
      }
      
      // Otherwise, parse the error
      throw ErrorHandler.parseAuthError(e, null);
    }
  }

  @override
  Future<RegisterResponse> register(String name, String email, String password, String confirmPassword, String salonName, String phone) async {
    try {
      Logger.info('Attempting registration for email: $email');
      
      final response = await _apiService.post(
        '${ApiConfig.baseUrl}${ApiConfig.register}',
        body: {
          'owner_name': name,
          'email': email,
          'password': password,
          'password_confirmation': confirmPassword,
          'salon_name': salonName,
          'phone': phone,
        },
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
      );

      Logger.info('Registration response received: ${response.statusCode}');
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final registerResponse = RegisterResponse.fromJson(jsonResponse);
        
        if (registerResponse.success) {
          // Store tokens and user data if provided
          if (registerResponse.token != null) {
            await _storage.saveToken(registerResponse.token!);
          }
          if (registerResponse.user != null) {
            await _storage.saveUserData(json.encode(registerResponse.user!.toJson()));
          }
          
          Logger.info('Registration successful for user: ${registerResponse.user?.name}');
          return registerResponse;
        } else {
          Logger.error('Registration failed: ${registerResponse.message}');
          throw ErrorHandler.parseAuthError(registerResponse.message, response.statusCode);
        }
      } else {
        Logger.error('Registration failed with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        
        try {
          final errorBody = json.decode(response.body);
          throw ErrorHandler.parseAuthError(errorBody, response.statusCode);
        } catch (e) {
          // If JSON parsing fails, use the raw response body
          throw ErrorHandler.parseAuthError(response.body, response.statusCode);
        }
      }
    } catch (e) {
      Logger.error('Registration error: $e');
      
      // If it's already an AuthException, rethrow it
      if (e is AuthException) {
        rethrow;
      }
      
      // Otherwise, parse the error
      throw ErrorHandler.parseAuthError(e, null);
    }
  }

  @override
  Future<bool> verifySalon(List<String> documents) async {
    try {
      Logger.info('Attempting salon verification with ${documents.length} documents');
      
      // Validate that we have both required documents
      if (documents.length < 2) {
        throw MissingFieldsException(['commercial_registration', 'certificate']);
      }
      
      // Convert string paths to File objects with proper field names
      final files = <String, File>{};
      files['commercial_registration'] = File(documents[0]); // First document is commercial registration
      files['certificate'] = File(documents[1]); // Second document is certificate
      
      final response = await _apiService.multipart(
        '${ApiConfig.baseUrl}${ApiConfig.verify}',
        files: files,
        headers: {
          'Authorization': 'Bearer ${await _storage.getToken()}',
        },
      );

      Logger.info('Verification response received: ${response.statusCode}');
      Logger.info('Response body: ${response.body}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonResponse = json.decode(response.body);
        final verifyResponse = VerifySalonResponse.fromJson(jsonResponse);
        
        if (verifyResponse.success) {
          Logger.info('Salon verification successful. Document ID: ${verifyResponse.document?.id}');
          Logger.info('Commercial Registration URL: ${verifyResponse.document?.commercialRegistrationUrl}');
          Logger.info('Certificate URL: ${verifyResponse.document?.certificateUrl}');
          return true;
        } else {
          Logger.error('Salon verification failed');
          throw DocumentUploadException();
        }
      } else {
        Logger.error('Verification failed with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        
        try {
          final errorBody = json.decode(response.body);
          throw ErrorHandler.parseAuthError(errorBody, response.statusCode);
        } catch (e) {
          // If JSON parsing fails, use the raw response body
          throw ErrorHandler.parseAuthError(response.body, response.statusCode);
        }
      }
    } catch (e) {
      Logger.error('Verification error: $e');
      
      // If it's already an AuthException, rethrow it
      if (e is AuthException) {
        rethrow;
      }
      
      // Otherwise, parse the error
      throw ErrorHandler.parseAuthError(e, null);
    }
  }

  @override
  Future<void> logout() async {
    try {
      Logger.info('Attempting logout');
      
      final token = await _storage.getToken();
      if (token != null) {
        final response = await _apiService.post(
          '${ApiConfig.baseUrl}${ApiConfig.logout}',
          headers: {
            'Authorization': 'Bearer $token',
          },
        );

        Logger.info('Logout response received: ${response.statusCode}');
        Logger.info('Response body: ${response.body}');
        
        if (response.statusCode == 200) {
          final jsonResponse = json.decode(response.body);
          final logoutResponse = LogoutResponse.fromJson(jsonResponse);
          
          if (logoutResponse.success) {
            Logger.info('Logout successful: ${logoutResponse.message}');
          } else {
            Logger.warning('Logout API returned success: false - ${logoutResponse.message}');
          }
        } else {
          Logger.error('Logout failed with status: ${response.statusCode}');
          Logger.error('Response body: ${response.body}');
        }
      } else {
        Logger.info('No token found, skipping API logout call');
      }
      
      // Always clear stored tokens regardless of API response
      await _storage.clearAll();
      Logger.info('Local tokens cleared');
    } catch (e) {
      Logger.error('Logout error: $e');
      // Even if logout fails, clear local tokens
      await _storage.clearAll();
      Logger.info('Local tokens cleared after error');
    }
  }

  @override
  Future<bool> isAuthenticated() async {
    try {
      final token = await _storage.getToken();
      if (token == null || token.isEmpty) {
        Logger.info('No token found, user not authenticated');
        return false;
      }
      
      // Check if we have user data stored locally
      final userData = await _storage.getUserData();
      if (userData != null) {
        Logger.info('Found stored user data, checking token validity with server');
        
        // Try to validate token with server, but don't fail on network errors
        try {
          final response = await _apiService.get(
            '${ApiConfig.baseUrl}${ApiConfig.me}',
            headers: {
              'Authorization': 'Bearer $token',
            },
          );
          
          if (response.statusCode == 200) {
            Logger.info('Token is valid, user is authenticated');
            return true;
          } else if (response.statusCode == 401) {
            Logger.warning('Token is invalid or expired, clearing stored tokens');
            // Clear invalid tokens
            await _storage.clearAll();
            return false;
          } else {
            Logger.warning('Unexpected status code: ${response.statusCode}, clearing tokens for security');
            // For unexpected status codes, clear tokens and return false for security
            await _storage.clearAll();
            return false;
          }
        } catch (e) {
          Logger.warning('Network error during token validation: $e');
          // On network errors, clear tokens and return false to force re-authentication
          await _storage.clearAll();
          return false;
        }
      }
      
      Logger.info('No stored user data, user not authenticated');
      return false;
    } catch (e) {
      Logger.error('Authentication check error: $e');
      // Don't clear tokens on network errors, just return false
      return false;
    }
  }

  // Additional methods to satisfy the interface
  @override
  Future<bool> forgotPassword(String email) async {
    try {
      Logger.info('Attempting forgot password for email: $email');
      
      final response = await _apiService.post(
        '${ApiConfig.baseUrl}${ApiConfig.forgotPassword}',
        body: {
          'email': email,
        },
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
      );

      Logger.info('Forgot password response received: ${response.statusCode}');
      Logger.info('Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        
        if (jsonResponse['success'] == true) {
          Logger.info('Forgot password successful: ${jsonResponse['message']}');
          return true;
        } else {
          Logger.error('Forgot password failed: ${jsonResponse['message']}');
          throw ErrorHandler.parseAuthError(jsonResponse['message'], response.statusCode);
        }
      } else {
        Logger.error('Forgot password failed with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        
        try {
          final errorBody = json.decode(response.body);
          throw ErrorHandler.parseAuthError(errorBody, response.statusCode);
        } catch (e) {
          // If JSON parsing fails, use the raw response body
          throw ErrorHandler.parseAuthError(response.body, response.statusCode);
        }
      }
    } catch (e) {
      Logger.error('Forgot password error: $e');
      
      // If it's already an AuthException, rethrow it
      if (e is AuthException) {
        rethrow;
      }
      
      // Otherwise, parse the error
      throw ErrorHandler.parseAuthError(e, null);
    }
  }

  @override
  Future<bool> resetPassword({
    required String token,
    required String password,
    required String passwordConfirmation,
  }) async {
    // TODO: Implement reset password
    throw UnimplementedError('Reset password not implemented');
  }

  @override
  Future<bool> refreshToken() async {
    final refreshToken = await _storage.getRefreshToken();
    if (refreshToken == null) {
      return false;
    }
    final response = await _apiService.post(
      '${ApiConfig.baseUrl}${ApiConfig.refreshToken}',
      body: {'refresh_token': refreshToken},
    );
    if (response.statusCode == 200) {
      final jsonResponse = json.decode(response.body);
      final loginResponse = LoginResponse.fromJson(jsonResponse);
      if (loginResponse.success) {
        await _storage.saveToken(loginResponse.token);
        if (loginResponse.refreshToken != null) {
          await _storage.saveRefreshToken(loginResponse.refreshToken!);
        }
        await _storage.saveUserData(json.encode(loginResponse.user.toJson()));
        return true;
      }
    }
    return false;
  }

  @override
  Future<User?> getCurrentUser() async {
    try {
      final userData = await _storage.getUserData();
      if (userData != null) {
        final jsonData = json.decode(userData);
        return User.fromJson(jsonData);
      }
      return null;
    } catch (e) {
      Logger.error('Get current user error: $e');
      return null;
    }
  }
} 