import '../../../../core/models/auth_models.dart';

abstract class AuthRepository {
  Future<LoginResponse> login(String email, String password);
  Future<RegisterResponse> register(String name, String email, String password, String confirmPassword, String salonName, String phone);
  Future<bool> verifySalon(List<String> documents);
  Future<void> logout();
  Future<bool> isAuthenticated();
  Future<bool> forgotPassword(String email);
  Future<bool> resetPassword({
    required String token,
    required String password,
    required String passwordConfirmation,
  });
  Future<bool> refreshToken();
  Future<User?> getCurrentUser();
} 