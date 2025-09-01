import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/get_user_profile.dart';
import '../../domain/usecases/update_user_profile.dart';
import '../../domain/usecases/update_user_avatar.dart';
import '../../domain/usecases/update_password.dart';
import '../../data/repositories/user_repository_impl.dart';

// Repository provider
final userRepositoryProvider = Provider<UserRepositoryImpl>((ref) {
  return UserRepositoryImpl();
});

// Use case providers
final getUserProfileProvider = Provider<GetUserProfile>((ref) {
  final repository = ref.watch(userRepositoryProvider);
  return GetUserProfile(repository);
});

final updateUserProfileProvider = Provider<UpdateUserProfile>((ref) {
  final repository = ref.watch(userRepositoryProvider);
  return UpdateUserProfile(repository);
});

final updateUserAvatarProvider = Provider<UpdateUserAvatar>((ref) {
  final repository = ref.watch(userRepositoryProvider);
  return UpdateUserAvatar(repository);
});

final updatePasswordProvider = Provider<UpdatePassword>((ref) {
  final repository = ref.watch(userRepositoryProvider);
  return UpdatePassword(repository);
});

// User state
class UserState {
  final bool isLoading;
  final User? user;
  final String? error;

  UserState({
    this.isLoading = false,
    this.user,
    this.error,
  });

  UserState copyWith({
    bool? isLoading,
    User? user,
    String? error,
  }) {
    return UserState(
      isLoading: isLoading ?? this.isLoading,
      user: user ?? this.user,
      error: error,
    );
  }
}

// User notifier
class UserNotifier extends StateNotifier<UserState> {
  final GetUserProfile _getUserProfile;
  final UpdateUserProfile _updateUserProfile;
  final UpdateUserAvatar _updateUserAvatar;
  final UpdatePassword _updatePassword;

  UserNotifier(this._getUserProfile, this._updateUserProfile, this._updateUserAvatar, this._updatePassword) : super(UserState());

  Future<void> loadUserProfile() async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final user = await _getUserProfile();
      
      state = state.copyWith(
        isLoading: false,
        user: user,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
    }
  }

  Future<bool> updateUserProfile(Map<String, dynamic> userData) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final updatedUser = await _updateUserProfile(userData);
      
      state = state.copyWith(
        isLoading: false,
        user: updatedUser,
      );
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> updateUserAvatar(String avatarPath) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final updatedUser = await _updateUserAvatar(avatarPath);
      
      state = state.copyWith(
        isLoading: false,
        user: updatedUser,
      );
      
      return true;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  Future<bool> updatePassword(String oldPassword, String newPassword) async {
    try {
      state = state.copyWith(isLoading: true, error: null);
      
      final success = await _updatePassword(oldPassword, newPassword);
      
      state = state.copyWith(
        isLoading: false,
      );
      
      return success;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: e.toString(),
      );
      return false;
    }
  }

  void clearError() {
    state = state.copyWith(error: null);
  }
}

// User provider
final userProvider = StateNotifierProvider<UserNotifier, UserState>((ref) {
  final getUserProfile = ref.watch(getUserProfileProvider);
  final updateUserProfile = ref.watch(updateUserProfileProvider);
  final updateUserAvatar = ref.watch(updateUserAvatarProvider);
  final updatePassword = ref.watch(updatePasswordProvider);
  return UserNotifier(getUserProfile, updateUserProfile, updateUserAvatar, updatePassword);
});

// Convenience providers
final userDataProvider = Provider<User?>((ref) {
  return ref.watch(userProvider).user;
});

final userLoadingProvider = Provider<bool>((ref) {
  return ref.watch(userProvider).isLoading;
});

final userErrorProvider = Provider<String?>((ref) {
  return ref.watch(userProvider).error;
}); 