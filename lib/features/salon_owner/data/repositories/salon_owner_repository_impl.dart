import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../../../../core/config/api_config.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/exceptions/subscription_limit_exception.dart';
import '../../domain/entities/salon_owner.dart';
import '../../../../core/models/shared_models.dart';

abstract class SalonOwnerRepository {
  Future<SalonOwner> getOwnerSalons();
  Future<Salon> createSalon({
    required String name,
    required String country,
    required String city,
    required String phone,
    required String email,
    required String streetAddress,
    required String zipCode,
    required String stateName,
    String? avatar,
    List<String>? hours,
    String? taxId,
    List<String>? gallery,
    String? businessLicense,
    String? description,
    String? website,
  });
}

class SalonOwnerRepositoryImpl implements SalonOwnerRepository {
  final ApiService _apiService = ApiService.instance;

  @override
  Future<SalonOwner> getOwnerSalons() async {
    try {
      Logger.info('Fetching owner salons...');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      // Use the configured endpoint
      final url = '${ApiConfig.baseUrl}${ApiConfig.getOwnerSalons}';
      Logger.info('Fetching owner salons from: $url');
      
      final response = await _apiService.get(
        url,
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Get owner salons response received: ${response.statusCode}');
      Logger.info('Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        Logger.info('Get owner salons response body: $responseBody');
        
        // Transform the response to match our SalonOwner structure
        // The API response has salons directly in the 'data' array
        final salonsData = responseBody['data'] as List<dynamic>? ?? [];
        
        // Extract owner info from the first salon if available, otherwise use defaults
        final firstSalon = salonsData.isNotEmpty ? salonsData.first : null;
        
        final transformedData = {
          'owner_id': firstSalon?['owner_id'] ?? '',
          'owner_name': firstSalon?['owner_name'] ?? '',
          'owner_email': firstSalon?['owner_email'] ?? '',
          'owner_phone': firstSalon?['owner_phone'] ?? '',
          'owner_role': firstSalon?['owner_role'] ?? 'salon',
          'data': salonsData,
        };
        
        Logger.info('Transformed data: $transformedData');
        Logger.info('Salons data length: ${salonsData.length}');
        
        final salonOwner = SalonOwner.fromJson(transformedData);
        Logger.info('Successfully fetched owner salons: ${salonOwner.salons.length} salons');
        Logger.info('Salon owner details: ${salonOwner.name}, ${salonOwner.email}');
        
        return salonOwner;
      } else {
        Logger.error('Failed to fetch owner salons with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        throw Exception('Failed to fetch owner salons');
      }
    } catch (e) {
      Logger.error('Error fetching owner salons: $e');
      rethrow;
    }
  }

  @override
  Future<Salon> createSalon({
    required String name,
    required String country,
    required String city,
    required String phone,
    required String email,
    required String streetAddress,
    required String zipCode,
    required String stateName,
    String? avatar,
    List<String>? hours,
    String? taxId,
    List<String>? gallery,
    String? businessLicense,
    String? description,
    String? website,
  }) async {
    try {
      Logger.info('Creating new salon: $name');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final fields = <String, String>{
        'name': name,
        'country': country,
        'city': city,
        'phone': phone,
        'email': email,
        'street_address': streetAddress,
        'zip_code': zipCode,
        'state': stateName,
      };

      // Add optional fields if provided
      if (taxId != null && taxId.isNotEmpty) {
        fields['tax_id'] = taxId;
      }
      if (businessLicense != null && businessLicense.isNotEmpty) {
        fields['business_license'] = businessLicense;
      }
      if (description != null && description.isNotEmpty) {
        fields['description'] = description;
      }
      if (website != null && website.isNotEmpty) {
        fields['website'] = website;
      }

      // Add hours as individual array fields if provided
      if (hours != null && hours.isNotEmpty) {
        for (int i = 0; i < hours.length; i++) {
          fields['hours[$i]'] = hours[i];
        }
        Logger.info('Hours fields: ${fields.entries.where((e) => e.key.startsWith('hours')).toList()}');
      }

      final files = <String, File>{};
      if (avatar != null && avatar.isNotEmpty) {
        final avatarFile = File(avatar);
        if (await avatarFile.exists()) {
          final fileSize = await avatarFile.length();
          Logger.info('Avatar file found: ${avatarFile.path} (${fileSize} bytes)');
          
          // Check if file size is reasonable (between 1KB and 10MB)
          if (fileSize < 1024 || fileSize > 10 * 1024 * 1024) {
            Logger.warning('Avatar file size may be invalid: ${fileSize} bytes');
          }
          
          // Validate file by reading first few bytes
          try {
            final bytes = await avatarFile.readAsBytes();
            Logger.info('Avatar file is readable, size: ${bytes.length} bytes');
            
            // Check if it's a valid image by checking file signature
            if (bytes.length >= 2) {
              if ((bytes[0] == 0xFF && bytes[1] == 0xD8) || // JPEG
                  (bytes[0] == 0x89 && bytes[1] == 0x50 && bytes[2] == 0x4E && bytes[3] == 0x47)) { // PNG
                Logger.info('Avatar file appears to be a valid image');
              } else {
                Logger.warning('Avatar file may not be a valid image format');
              }
            }
            
            files['avatar'] = avatarFile;
            Logger.info('Avatar file added to request');
          } catch (e) {
            Logger.error('Error reading avatar file: $e');
            // Don't add the file if we can't read it
          }
        } else {
          Logger.warning('Avatar file does not exist: $avatar');
        }
      } else {
        Logger.warning('No avatar file provided');
      }
      if (gallery != null && gallery.isNotEmpty) {
        for (int i = 0; i < gallery.length; i++) {
          final galleryFile = File(gallery[i]);
          if (await galleryFile.exists()) {
            files['gallery[$i]'] = galleryFile;
            Logger.info('Gallery file added: ${galleryFile.path}');
          } else {
            Logger.warning('Gallery file does not exist: ${gallery[i]}');
          }
        }
      }

      Logger.info('Creating salon with fields: $fields');
      Logger.info('Files count: ${files.length}');
      Logger.info('Files: ${files.keys.toList()}');
      
      // Log all field names to debug
      final allFieldNames = fields.keys.toList();
      Logger.info('All field names being sent: $allFieldNames');
      
      // Log file details
      for (final entry in files.entries) {
        final file = entry.value;
        Logger.info('File: ${entry.key} = ${file.path} (${await file.length()} bytes)');
      }

      final createUrl = '${ApiConfig.baseUrl}${ApiConfig.createSalon}';
      
      final response = await _apiService.multipart(
        createUrl,
        fields: fields,
        files: files.isNotEmpty ? files : null,
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Create salon response received: ${response.statusCode}');
      
      if (response.statusCode == 201) {
        final responseBody = json.decode(response.body);
        Logger.info('Create salon response body: $responseBody');
        
        // The response contains the created salon data in the 'data' field
        final salonData = responseBody['data'];
        if (salonData == null) {
          throw Exception('Invalid response format: missing salon data');
        }
        
        final salon = Salon.fromJson(salonData);
        
        Logger.info('Successfully created salon: ${salon.name}');
        return salon;
      } else if (response.statusCode == 403) {
        // Handle subscription limit exceeded
        final responseBody = json.decode(response.body);
        Logger.error('Salon limit error response: ${response.body}');
        
        // Parse the new API response format
        final errorData = responseBody['error'] ?? responseBody;
        final code = errorData['code'] ?? 'USAGE_LIMIT_REACHED';
        final resourceType = errorData['resourceType'] ?? 'salon';
        final currentUsage = errorData['currentUsage'] ?? 0;
        final limit = errorData['limit'] ?? 0;
        final upgradeRequired = errorData['upgradeRequired'] ?? true;
        
        // Create a user-friendly error message
        String errorMessage;
        if (code == 'USAGE_LIMIT_REACHED' && resourceType == 'salon') {
          errorMessage = 'You have reached the maximum number of salons ($currentUsage/$limit) for your current plan. Please upgrade your subscription to add more salons.';
        } else {
          errorMessage = responseBody['message'] ?? 'Subscription limit exceeded';
        }
        
        Logger.error('Subscription limit exceeded: $errorMessage');
        throw SubscriptionLimitException(
          message: errorMessage,
          limitType: resourceType,
          currentUsage: currentUsage,
          limit: limit,
          planName: 'current plan',
        );
      } else {
        Logger.error('Failed to create salon with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        throw Exception('Failed to create salon');
      }
    } catch (e) {
      Logger.error('Error creating salon: $e');
      rethrow;
    }
  }
} 