import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/models/auth_models.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/services/firebase_messaging_service.dart';
import '../../../../core/services/device_service.dart';
import '../../data/repositories/auth_repository_impl.dart';
import '../../domain/repositories/auth_repository.dart';

// Repository provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return AuthRepositoryImpl(apiService);
});

// Auth state
class AuthState {
  final bool isLoading;
  final bool isAuthenticated;
  final User? user;
  final String? token;
  final String? error;

  AuthState({
    this.isLoading = false,
    this.isAuthenticated = false,
    this.user,
    this.token,
    this.error,
  });

  AuthState copyWith({
    bool? isLoading,
    bool? isAuthenticated,
    User? user,
    String? token,
    String? error,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      user: user ?? this.user,
      token: token ?? this.token,
      error: error,
    );
  }
}

// Auth notifier
class AuthNotifier extends StateNotifier<AuthState> {
  final AuthRepository _authRepository;
  final FirebaseMessagingService _firebaseMessaging = FirebaseMessagingService();
  final DeviceService _deviceService = DeviceService();

  AuthNotifier(this._authRepository) : super(AuthState()) {
    // Check for stored authentication on initialization
    _initializeAuth();
  }

  Future<void> _initializeAuth() async {
    try {
      // Check if user is authenticated from stored tokens
      final isAuthenticated = await _authRepository.isAuthenticated();
      
      if (isAuthenticated) {
        // Get stored user data
        final user = await _authRepository.getCurrentUser();
        
        state = state.copyWith(
          isAuthenticated: true,
          user: user,
        );
      }
    } catch (e) {
      // If there's an error checking auth, assume not authenticated
      state = state.copyWith(isAuthenticated: false);
    }
  }

  Future<void> _checkAuthStatus() async {
    try {
      final isAuthenticated = await _authRepository.isAuthenticated();
      state = state.copyWith(isAuthenticated: isAuthenticated);
    } catch (e) {
      // If auth check fails, assume not authenticated but don't block the app
      state = state.copyWith(isAuthenticated: false);
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final response = await _authRepository.login(email, password);
      
      if (response.success) {
        // Register device token after successful login
        await _registerDeviceToken();
        
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          user: response.user,
          token: response.token,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: 'Login failed',
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      
      // Check if it's a pending approval error
      if (e.toString().contains('pending approval') ||
          e.toString().contains('Account is pending approval')) {
        // Set a special flag for pending approval
        state = state.copyWith(
          isLoading: false,
          error: 'Account is pending approval. Please upload required documents to complete verification.',
        );
        return false;
      }
      
      return false;
    }
  }

  Future<bool> register(String name, String email, String password, String confirmPassword, String salonName, String phone) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final response = await _authRepository.register(name, email, password, confirmPassword, salonName, phone);
      
      if (response.success) {
        // Register device token after successful registration
        await _registerDeviceToken();
        
        state = state.copyWith(
          isLoading: false,
          isAuthenticated: true,
          user: response.user,
          token: response.token,
        );
        // Mark this user as new for first-launch promo
        try {
          if (response.user != null) {
            await SecureStorageService.saveNewUserFlagForUser(response.user!.id, true);
          }
        } catch (_) {}
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: response.message,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> verifySalon(List<String> documents) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final success = await _authRepository.verifySalon(documents);
      
      state = state.copyWith(isLoading: false);
      return success;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<void> logout() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      await _authRepository.logout();
      
      // Always clear the state regardless of API response
      state = AuthState();
    } catch (e) {
      // Even if logout fails, clear the state
      // Don't set error for logout as we want to clear the session anyway
      state = AuthState();
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }

  Future<bool> checkAndRestoreAuth() async {
    try {
      // Check if user is authenticated from stored tokens
      final isAuthenticated = await _authRepository.isAuthenticated();
      
      if (isAuthenticated) {
        // Get stored user data
        final user = await _authRepository.getCurrentUser();
        
        state = state.copyWith(
          isAuthenticated: true,
          user: user,
        );
        return true;
      } else {
        // Clear any stored invalid data
        state = AuthState();
        return false;
      }
    } catch (e) {
      // If there's an error checking auth, clear state and return false
      state = AuthState();
      return false;
    }
  }

  Future<bool> refreshTokenIfNeeded() async {
    try {
      // Try to refresh the token
      final success = await _authRepository.refreshToken();
      if (success) {
        // Get updated user data after token refresh
        final user = await _authRepository.getCurrentUser();
        
        // Re-register device token after successful token refresh
        await _registerDeviceToken();
        
        state = state.copyWith(
          isAuthenticated: true,
          user: user,
        );
        return true;
      } else {
        // Token refresh failed, clear state
        state = AuthState();
        return false;
      }
    } catch (e) {
      // Token refresh failed, clear state
      state = AuthState();
      return false;
    }
  }

  Future<void> handleTokenExpiration() async {
    // Clear all stored data and set state to not authenticated
    await _authRepository.logout();
    state = AuthState();
  }

  Future<bool> forgotPassword(String email) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final success = await _authRepository.forgotPassword(email);
      
      state = state.copyWith(isLoading: false);
      return success;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  /// Register device token with the backend for push notifications
  Future<void> _registerDeviceToken() async {
    try {
      final success = await _deviceService.registerDeviceToken();
      if (success) {
        print('✅ Device token registered successfully with backend');
      } else {
        print('❌ Failed to register device token with backend');
      }
    } catch (e) {
      print('❌ Error registering device token: $e');
    }
  }
}

// Auth provider
final authProvider = StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthNotifier(repository);
});

// Convenience providers
final isAuthenticatedProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isAuthenticated;
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(authProvider).user;
});

final authLoadingProvider = Provider<bool>((ref) {
  return ref.watch(authProvider).isLoading;
});

final authErrorProvider = Provider<String?>((ref) {
  return ref.watch(authProvider).error;
}); 