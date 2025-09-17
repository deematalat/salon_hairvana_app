import 'dart:convert';
import 'dart:io';
import '../../domain/entities/hairstyle.dart';
import '../../domain/repositories/hairstyle_repository.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/api_interceptor.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/exceptions/subscription_limit_exception.dart';
import '../models/hairstyle_response.dart';

class HairstyleRepositoryImpl implements HairstyleRepository {
  final ApiService _apiService = ApiService.instance;
  final ApiInterceptor _apiInterceptor = ApiInterceptor();
  final SecureStorageService _storage = SecureStorageService.instance;

  // Helper method to get the currently selected salon ID
  Future<String?> _getSelectedSalonId() async {
    try {
      return await _storage.getLastSelectedSalonId();
    } catch (e) {
      Logger.error('Error getting selected salon ID: $e');
      return null;
    }
  }

  @override
  Future<List<Hairstyle>> getHairStyles() async {
    try {
      Logger.info('Fetching hairstyles');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        Logger.warning('No salon selected, returning empty list');
        return [];
      }
      
      Logger.info('Fetching hairstyles for salon: $selectedSalonId');
      
      final token = await _storage.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await _apiService.get(
        '${ApiConfig.baseUrl}${ApiConfig.getHairStyles}/$selectedSalonId/hairstyles',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Hairstyles response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        Logger.info('Hairstyles response body: $responseBody');
        
        // Check if response is valid
        if (responseBody == null) {
          Logger.error('Null response body received');
          return [];
        }
        
                if (responseBody['success'] == true) {
          // Handle both single hairstyle and list responses
          if (responseBody['hairstyle'] != null) {
            // Single hairstyle response
            final hairstyleResponse = HairstyleResponse.fromJson(responseBody);
            if (hairstyleResponse.success) {
              Logger.info('Hairstyle fetched successfully: ${hairstyleResponse.hairstyle.name}');
              // Filter by salon_id if it matches the selected salon
              if (hairstyleResponse.hairstyle.salonId == selectedSalonId) {
                return [hairstyleResponse.hairstyle];
              } else {
                return [];
              }
            } else {
              Logger.error('Failed to fetch hairstyle');
              return [];
            }
          } else if (responseBody['hairstyles'] != null) {
            // List of hairstyles response
            final hairstylesResponse = HairstylesListResponse.fromJson(responseBody);
            if (hairstylesResponse.success) {
              Logger.info('Hairstyles fetched successfully: ${hairstylesResponse.hairstyles.length} hairstyles');
              // Filter hairstyles by the selected salon ID
              final filteredHairstyles = hairstylesResponse.hairstyles
                  .where((hairstyle) => hairstyle.salonId == selectedSalonId)
                  .toList();
              Logger.info('Filtered hairstyles for salon $selectedSalonId: ${filteredHairstyles.length} hairstyles');
              return filteredHairstyles;
            } else {
              Logger.error('Failed to fetch hairstyles');
              return [];
            }
          } else {
            Logger.error('Unexpected response format');
            Logger.info('Response keys: ${responseBody.keys.toList()}');
            // Return empty list instead of throwing error for better UX
            return [];
          }
        } else {
          Logger.error('Failed to fetch hairstyles');
          Logger.info('Response: $responseBody');
                    // Return empty list instead of throwing error for better UX
          return [];
        }
      } else {
        Logger.error('Failed to fetch hairstyles with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        // Return empty list instead of throwing error for better UX
        return [];
      }
    } catch (e) {
      Logger.error('Error fetching hairstyles: $e');
      // Return empty list instead of rethrowing for better UX
      return [];
    }
  }

  @override
  Future<Hairstyle> createHairstyle(Map<String, dynamic> hairstyleData) async {
    try {
      Logger.info('Creating hairstyle: ${hairstyleData['name']}');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        throw Exception('No salon selected. Please select a salon first.');
      }
      
      // Prepare form data fields
      final fields = <String, String>{};
      
      // Add text fields
      if (hairstyleData['name'] != null) {
        fields['name'] = hairstyleData['name'];
      }
      if (hairstyleData['gender'] != null) {
        fields['gender'] = hairstyleData['gender'];
      }
      if (hairstyleData['length'] != null) {
        fields['length'] = hairstyleData['length'];
      }
      if (hairstyleData['color'] != null) {
        fields['color'] = hairstyleData['color'];
      }
      if (hairstyleData['description'] != null) {
        fields['description'] = hairstyleData['description'];
      }
      
      // Always use the currently selected salon ID
      fields['salon_id'] = selectedSalonId;
      Logger.info('Using selected salon ID: $selectedSalonId');
      
      // Add tags as array fields - FIXED: Use indexed keys
      if (hairstyleData['tags'] != null && hairstyleData['tags'] is List) {
        final tags = hairstyleData['tags'] as List;
        for (int i = 0; i < tags.length; i++) {
          fields['tags[$i]'] = tags[i].toString();
        }
        Logger.info('Tags fields: ${fields.entries.where((e) => e.key.startsWith('tags')).toList()}');
      }
      
      // Prepare files
      final files = <String, File>{};
      if (hairstyleData['image'] != null && hairstyleData['image'] is File) {
        files['image'] = hairstyleData['image'] as File;
      }
      
             Logger.info('Creating hairstyle with fields: $fields');
       Logger.info('Creating hairstyle with files: ${files.keys.toList()}');
       Logger.info('Using endpoint: ${ApiConfig.baseUrl}${ApiConfig.createHairstyle}');
      
             final response = await _apiService.multipart(
         '${ApiConfig.baseUrl}${ApiConfig.createHairstyle}',
         fields: fields,
         files: files.isNotEmpty ? files : null,
         headers: {
           'Authorization': 'Bearer ${await _storage.getToken()}',
         },
       );

      Logger.info('Create hairstyle response received: ${response.statusCode}');
      Logger.info('Response body: ${response.body}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final jsonResponse = json.decode(response.body);
        final hairstyleResponse = HairstyleResponse.fromJson(jsonResponse);
        
        if (hairstyleResponse.success) {
          Logger.info('Hairstyle created successfully: ${hairstyleResponse.hairstyle.name}');
          return hairstyleResponse.hairstyle;
        } else {
          Logger.error('Failed to create hairstyle');
          throw Exception('Failed to create hairstyle');
        }
      } else if (response.statusCode == 403) {
        // Handle subscription limit exceeded
        final responseBody = json.decode(response.body);
        Logger.error('Hairstyle limit error response: ${response.body}');
        
        // Parse the new API response format
        final errorData = responseBody['error'] ?? responseBody;
        final code = errorData['code'] ?? 'USAGE_LIMIT_REACHED';
        final resourceType = errorData['resourceType'] ?? 'hairstyles';
        final currentUsage = errorData['currentUsage'] ?? 0;
        final limit = errorData['limit'] ?? 0;
        final upgradeRequired = errorData['upgradeRequired'] ?? true;
        
        // Create a user-friendly error message
        String errorMessage;
        if (code == 'USAGE_LIMIT_REACHED' && resourceType == 'hairstyles') {
          errorMessage = 'You have reached the maximum number of hairstyles ($currentUsage/$limit) for your current plan. Please upgrade your subscription to add more hairstyles.';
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
        Logger.error('Create hairstyle failed with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to create hairstyle');
      }
    } catch (e) {
      Logger.error('Error creating hairstyle: $e');
      rethrow;
    }
  }

  @override
  Future<Hairstyle> updateHairstyle(String id, Map<String, dynamic> hairstyleData) async {
    try {
      Logger.info('Updating hairstyle: $id');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        throw Exception('No salon selected. Please select a salon first.');
      }
      
      // Prepare form data fields
      final fields = <String, String>{};
      
      // Add text fields
      if (hairstyleData['name'] != null) {
        fields['name'] = hairstyleData['name'];
      }
      if (hairstyleData['gender'] != null) {
        fields['gender'] = hairstyleData['gender'];
      }
      if (hairstyleData['length'] != null) {
        fields['length'] = hairstyleData['length'];
      }
      if (hairstyleData['color'] != null) {
        fields['color'] = hairstyleData['color'];
      }
      if (hairstyleData['description'] != null) {
        fields['description'] = hairstyleData['description'];
      }
      
      // Always use the currently selected salon ID
      fields['salon_id'] = selectedSalonId;
      Logger.info('Using selected salon ID for update: $selectedSalonId');
      
      // Add tags as array fields - FIXED: Use indexed keys
      if (hairstyleData['tags'] != null) {
        if (hairstyleData['tags'] is List) {
          final tags = hairstyleData['tags'] as List;
          for (int i = 0; i < tags.length; i++) {
            fields['tags[$i]'] = tags[i].toString();
          }
        } else if (hairstyleData['tags'] is String) {
          // Handle case where tags might be passed as JSON string
          try {
            final tags = List<String>.from(json.decode(hairstyleData['tags']));
            for (int i = 0; i < tags.length; i++) {
              fields['tags[$i]'] = tags[i];
            }
          } catch (e) {
            // If it's not JSON, treat as single tag
            fields['tags[0]'] = hairstyleData['tags'];
          }
        }
        Logger.info('Update tags fields: ${fields.entries.where((e) => e.key.startsWith('tags')).toList()}');
      }
      
      // Prepare files
      final files = <String, File>{};
      if (hairstyleData['image'] != null && hairstyleData['image'] is File) {
        files['image'] = hairstyleData['image'] as File;
      }
      
             // Use the correct PUT endpoint structure
       final response = await _apiService.multipart(
         '${ApiConfig.baseUrl}${ApiConfig.updateHairstyle}/$selectedSalonId/hairstyle/$id',
         fields: fields,
         files: files.isNotEmpty ? files : null,
         headers: {
           'Authorization': 'Bearer ${await _storage.getToken()}',
         },
         method: 'PUT',
       );

      Logger.info('Update hairstyle response received: ${response.statusCode}');
      Logger.info('Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final hairstyleResponse = HairstyleResponse.fromJson(jsonResponse);
        
        if (hairstyleResponse.success) {
          Logger.info('Hairstyle updated successfully: ${hairstyleResponse.hairstyle.name}');
          return hairstyleResponse.hairstyle;
        } else {
          Logger.error('Failed to update hairstyle');
          throw Exception('Failed to update hairstyle');
        }
      } else {
        Logger.error('Update hairstyle failed with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to update hairstyle');
      }
    } catch (e) {
      Logger.error('Error updating hairstyle: $e');
      rethrow;
    }
  }

    @override
  Future<void> deleteHairstyle(String id) async {
    try {
      Logger.info('Deleting hairstyle: $id');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        throw Exception('No salon selected. Please select a salon first.');
      }
      
             // Use the correct DELETE endpoint structure
       final response = await _apiService.delete(
         '${ApiConfig.baseUrl}${ApiConfig.deleteHairstyle}/$selectedSalonId/hairstyle/$id',
         headers: {
           'Authorization': 'Bearer ${await _storage.getToken()}',
         },
       );

      Logger.info('Delete hairstyle response received: ${response.statusCode}');
      Logger.info('Response body: ${response.body}');
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        Logger.info('Hairstyle deleted successfully: $id');
        return;
      } else {
        Logger.error('Delete hairstyle failed with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to delete hairstyle');
      }
    } catch (e) {
      Logger.error('Error deleting hairstyle: $e');
      rethrow;
    }
  }
} 