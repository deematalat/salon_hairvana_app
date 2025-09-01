import 'dart:convert';
import 'dart:io';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/api_interceptor.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/utils/logger.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/user_repository.dart';
import '../models/user_response.dart';

class UserRepositoryImpl implements UserRepository {
  final ApiService _apiService = ApiService.instance;
  final ApiInterceptor _apiInterceptor = ApiInterceptor();
  final SecureStorageService _storage = SecureStorageService.instance;

  @override
  Future<User> getUserProfile() async {
    try {
      Logger.info('Fetching user profile');
      
      // Try the API call first to get fresh data
      final response = await _apiInterceptor.interceptGet(
        '${ApiConfig.baseUrl}${ApiConfig.userProfile}',
      );

      Logger.info('Get user profile response received successfully');
      Logger.info('Response: $response');
      
      final userResponse = UserResponse.fromJson(response);
      
      if (userResponse.success) {
        Logger.info('User profile fetched successfully: ${userResponse.user.name}');
        Logger.info('User dates - joinDate: ${userResponse.user.joinDate}, createdAt: ${userResponse.user.createdAt}, updatedAt: ${userResponse.user.updatedAt}');
        return userResponse.user;
      } else {
        Logger.error('Failed to fetch user profile');
        throw Exception('Failed to fetch user profile');
      }
    } catch (e) {
      Logger.error('Error fetching user profile: $e');
      // Return stored user data as fallback
      final userData = await _storage.getUserData();
      if (userData != null) {
        final jsonData = json.decode(userData);
        Logger.info('Using stored user data as fallback: $jsonData');
        return User.fromJson(jsonData);
      }
      rethrow;
    }
  }

  @override
  Future<User> updateUserProfile(Map<String, dynamic> userData) async {
    try {
      Logger.info('Updating user profile');
      Logger.info('Update data: $userData');
      
      final response = await _apiInterceptor.interceptPut(
        '${ApiConfig.baseUrl}${ApiConfig.userProfile}',
        body: userData,
        headers: {
          'Content-Type': 'application/json',
        },
      );

      Logger.info('Update user profile response received successfully');
      
      final userResponse = UserResponse.fromJson(response);
      
      if (userResponse.success) {
        Logger.info('User profile updated successfully: ${userResponse.user.name}');
        return userResponse.user;
      } else {
        Logger.error('Failed to update user profile');
        throw Exception('Failed to update user profile');
      }
    } catch (e) {
      Logger.error('Error updating user profile: $e');
      rethrow;
    }
  }

  @override
  Future<User> updateUserAvatar(String avatarPath) async {
    try {
      Logger.info('Updating user avatar');
      Logger.info('Avatar path: $avatarPath');
      
      // Create form data for file upload
      final file = File(avatarPath);
      if (!await file.exists()) {
        throw Exception('Avatar file not found');
      }

      final response = await _apiService.multipart(
        '${ApiConfig.baseUrl}${ApiConfig.avatar}',
        files: {
          'avatar': file,
        },
        headers: {
          'Content-Type': 'multipart/form-data',
        },
      );

      Logger.info('Update user avatar response received: ${response.statusCode}');
      Logger.info('Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        
        if (jsonResponse['success'] == true) {
          // Fetch the updated user profile to get the complete user data
          final updatedUser = await getUserProfile();
          
          Logger.info('User avatar updated successfully');
          return updatedUser;
        } else {
          Logger.error('Failed to update user avatar');
          throw Exception('Failed to update user avatar');
        }
      } else {
        Logger.error('Update user avatar failed with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to update user avatar');
      }
    } catch (e) {
      Logger.error('Error updating user avatar: $e');
      rethrow;
    }
  }

  @override
  Future<bool> updatePassword(String oldPassword, String newPassword) async {
    try {
      Logger.info('Updating user password');
      
      final response = await _apiInterceptor.interceptPost(
        '${ApiConfig.baseUrl}${ApiConfig.forgotPassword}',
        body: {
          'oldPassword': oldPassword,
          'newPassword': newPassword,
        },
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
        },
      );

      Logger.info('Update password response received successfully');
      
      if (response['success'] == true) {
        Logger.info('Password updated successfully');
        return true;
      } else {
        Logger.error('Failed to update password');
        throw Exception(response['message'] ?? 'Failed to update password');
      }
    } catch (e) {
      Logger.error('Error updating password: $e');
      rethrow;
    }
  }
} 