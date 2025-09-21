import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'secure_storage_service.dart';
import 'api_service.dart';
import '../utils/logger.dart';
import '../config/api_config.dart';
import 'dart:convert';
import '../../features/auth/presentation/screens/sign_in_screen.dart';

class AuthHandler {
  static final AuthHandler _instance = AuthHandler._internal();
  factory AuthHandler() => _instance;
  AuthHandler._internal();

  final SecureStorageService _storage = SecureStorageService.instance;
  final ApiService _apiService = ApiService.instance;

  // Global navigation key for handling auth redirects
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

  /// Check if user is authenticated and handle token refresh if needed
  Future<bool> isAuthenticated() async {
    try {
      final token = await _storage.getToken();
      if (token == null || token.isEmpty) {
        Logger.info('No access token found');
        return false;
      }

      // Try to validate token with server
      try {
        final response = await _apiService.get(
          '${ApiConfig.baseUrl}${ApiConfig.me}',
          headers: {'Authorization': 'Bearer $token'},
        );

        if (response.statusCode == 200) {
          Logger.info('Token is valid');
          return true;
        } else if (response.statusCode == 401) {
          Logger.warning('Token expired, attempting refresh');
          return await _handleTokenRefresh();
        } else {
          Logger.warning('Unexpected status code: ${response.statusCode}');
          return false;
        }
      } catch (e) {
        Logger.warning('Network error during token validation: $e');
        // Don't clear tokens on network timeouts - keep them for retry
        // Only clear tokens if it's an authentication error
        if (e.toString().toLowerCase().contains('unauthorized') || 
            e.toString().toLowerCase().contains('401')) {
          await _storage.clearAll();
          await _redirectToLogin();
          return false;
        }
        
        // For network timeouts or other errors, assume token is still valid
        // This allows the app to continue working when connectivity is restored
        Logger.info('Assuming token is still valid due to network error');
        return true;
      }
    } catch (e) {
      Logger.error('Authentication check error: $e');
      return false;
    }
  }

  /// Handle token refresh and redirect to login if needed
  Future<bool> _handleTokenRefresh() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        Logger.warning('No refresh token available');
        await _redirectToLogin();
        return false;
      }

      Logger.info('Attempting token refresh');
      final response = await _apiService.post(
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
      // Clear all tokens and redirect to login
      await _storage.clearAll();
      await _redirectToLogin();
      return false;
    } catch (e) {
      Logger.error('Token refresh failed: $e');
      // Only clear tokens if it's an authentication error, not network errors
      if (e.toString().toLowerCase().contains('unauthorized') || 
          e.toString().toLowerCase().contains('401')) {
        await _storage.clearAll();
        await _redirectToLogin();
        return false;
      }
      
      // For network errors, don't clear tokens - just return false
      Logger.warning('Token refresh failed due to network error, keeping existing tokens');
      return false;
    }
  }

  /// Redirect user to login screen
  Future<void> _redirectToLogin() async {
    Logger.info('Redirecting to login screen');
    
    // Clear all stored tokens
    await _storage.clearAll();
    
    // Navigate to login screen using MaterialPageRoute
    if (navigatorKey.currentState != null) {
      navigatorKey.currentState!.pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const SignInScreen()),
        (route) => false,
      );
    }
  }

  /// Force logout and redirect to login
  Future<void> logout() async {
    Logger.info('User logging out');
    
    try {
      // Call logout API if token is still valid
      final token = await _storage.getToken();
      if (token != null && token.isNotEmpty) {
        try {
          // Use the specific logout endpoint as requested
          await _apiService.post(
            '${ApiConfig.baseUrl}/salon/owner-auth/logout',
            headers: {'Authorization': 'Bearer $token'},
          );
          Logger.info('Successfully logged out from server');
        } catch (e) {
          Logger.warning('Logout API call failed: $e');
        }
      }
    } catch (e) {
      Logger.warning('Error during logout: $e');
    } finally {
      // Clear all stored data
      await _storage.clearAll();
      
      // Navigate to login screen
      if (navigatorKey.currentState != null) {
        navigatorKey.currentState!.pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const SignInScreen()),
          (route) => false,
        );
      }
    }
  }

  /// Check if tokens are expired and handle accordingly
  Future<bool> checkAndHandleTokenExpiration() async {
    final isAuth = await isAuthenticated();
    if (!isAuth) {
      await _redirectToLogin();
    }
    return isAuth;
  }
}

// Provider for dependency injection
final authHandlerProvider = Provider<AuthHandler>((ref) {
  return AuthHandler();
}); 