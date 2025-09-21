import 'package:flutter/foundation.dart';
import 'dart:io';
import 'api_service.dart';
import 'firebase_messaging_service.dart';
import '../config/api_config.dart';
import '../utils/logger.dart';
import 'secure_storage_service.dart';

class DeviceService {
  static final DeviceService _instance = DeviceService._internal();
  factory DeviceService() => _instance;
  DeviceService._internal();

  final ApiService _apiService = ApiService.instance;
  final FirebaseMessagingService _firebaseMessaging = FirebaseMessagingService();
  final SecureStorageService _storage = SecureStorageService.instance;

  /// Register device token with the backend
  Future<bool> registerDeviceToken() async {
    try {
      Logger.info('Starting device token registration...');
      
      // Get the FCM token
      final deviceToken = await _firebaseMessaging.getDeviceToken();
      if (deviceToken == null) {
        Logger.warning('Failed to get device token, skipping registration');
        return false;
      }

      // Get the auth token
      final authToken = await _storage.getToken();
      if (authToken == null) {
        Logger.warning('No auth token found, skipping device registration');
        return false;
      }

      // Determine device type
      final deviceType = Platform.isIOS ? 'ios' : 'android';

      Logger.info('Registering device token: ${deviceToken.substring(0, 20)}...');
      Logger.info('Device type: $deviceType');

      // Make the API call to register the device
      final response = await _apiService.post(
        '${ApiConfig.baseUrl}${ApiConfig.devices}',
        body: {
          'device_token': deviceToken,
          'device_type': deviceType,
        },
        headers: {
          'Authorization': 'Bearer $authToken',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
      );

      Logger.info('Device registration response: ${response.statusCode}');
      Logger.info('Response body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        Logger.info('✅ Device token registered successfully');
        return true;
      } else {
        Logger.warning('❌ Device registration failed with status: ${response.statusCode}');
        Logger.warning('Response body: ${response.body}');
        return false;
      }
    } catch (e) {
      Logger.error('❌ Error registering device token: $e');
      return false;
    }
  }

  /// Get the current device token (for debugging/logging)
  Future<String?> getCurrentDeviceToken() async {
    try {
      return await _firebaseMessaging.getDeviceToken();
    } catch (e) {
      Logger.error('Error getting device token: $e');
      return null;
    }
  }

  /// Check if device is registered (optional - for future use)
  Future<bool> isDeviceRegistered() async {
    try {
      final authToken = await _storage.getToken();
      if (authToken == null) return false;

      // This would require a GET endpoint to check device status
      // For now, we'll assume it's registered if we have a token
      return true;
    } catch (e) {
      Logger.error('Error checking device registration: $e');
      return false;
    }
  }
}
