import '../entities/user.dart';

abstract class UserRepository {
  Future<User> getUserProfile();
  Future<User> updateUserProfile(Map<String, dynamic> userData);
  Future<User> updateUserAvatar(String avatarPath);
  Future<bool> updatePassword(String oldPassword, String newPassword);
} 