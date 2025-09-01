import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/models/shared_models.dart';
import '../../domain/repositories/service_repository.dart';
import '../models/service_response.dart';

class ServiceRepositoryImpl implements ServiceRepository {
  final ApiService _apiService;
  final SecureStorageService _storage = SecureStorageService.instance;

  ServiceRepositoryImpl(this._apiService);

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
  Future<List<Service>> getServices() async {
    try {
      Logger.info('Fetching services...');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        Logger.warning('No salon selected, returning empty list');
        return [];
      }
      
      Logger.info('Fetching services for salon: $selectedSalonId');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await _apiService.get(
        '${ApiConfig.baseUrl}${ApiConfig.getServices}/$selectedSalonId/services',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Services response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        Logger.info('Services response body: $responseBody');
        
        final servicesResponse = ServicesResponse.fromJson(responseBody);
        Logger.info('Successfully fetched ${servicesResponse.data.length} services');
        
        return servicesResponse.data;
      } else {
        Logger.error('Failed to fetch services with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        // Return empty list instead of throwing error for better UX
        return [];
      }
    } catch (e) {
      Logger.error('Error fetching services: $e');
      // Return empty list instead of rethrowing for better UX
      return [];
    }
  }

  @override
  Future<List<Service>> getAllAvailableServices() async {
    try {
      Logger.info('Fetching all available services...');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await _apiService.get(
        '${ApiConfig.baseUrl}${ApiConfig.getAllAvailableServices}',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('All available services response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        Logger.info('All available services response body: $responseBody');
        
        final servicesResponse = ServicesResponse.fromJson(responseBody);
        Logger.info('Successfully fetched ${servicesResponse.data.length} available services');
        
        return servicesResponse.data;
      } else {
        Logger.error('Failed to fetch all available services with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        // Return empty list instead of throwing error for better UX
        return [];
      }
    } catch (e) {
      Logger.error('Error fetching all available services: $e');
      // Return empty list instead of rethrowing for better UX
      return [];
    }
  }

  @override
  Future<Service> getSpecificService(String serviceId) async {
    try {
      Logger.info('Fetching specific service: $serviceId');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await _apiService.get(
        '${ApiConfig.baseUrl}${ApiConfig.getSpecificService}/$serviceId',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Specific service response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        Logger.info('Specific service response body: $responseBody');
        
        final serviceResponse = ServiceResponse.fromJson(responseBody);
        Logger.info('Successfully fetched specific service: ${serviceResponse.service.name}');
        
        return serviceResponse.service;
      } else {
        Logger.error('Failed to fetch specific service with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        // Return empty service or throw based on your preference
        throw Exception('Failed to fetch specific service');
      }
    } catch (e) {
      Logger.error('Error fetching specific service: $e');
      rethrow;
    }
  }

  @override
  Future<Service> createService({
    required String name,
    required String description,
    required String price,
    required int duration,
    String? imagePath,
    bool isPopular = false,
    Map<String, dynamic>? specialOffers,
  }) async {
    try {
      Logger.info('Creating service: $name');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        throw Exception('No salon selected. Please select a salon first.');
      }
      
      Logger.info('Creating service for salon: $selectedSalonId');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final fields = <String, String>{
        'name': name,
        'description': description,
        'price': price,
        'duration': duration.toString(),
        'is_popular': isPopular.toString(),
      };

      if (specialOffers != null) {
        fields['special_offers'] = json.encode(specialOffers);
      }
      
      Logger.info('Service creation fields:');
      fields.forEach((key, value) {
        Logger.info('  $key: $value');
      });

      final createUrl = '${ApiConfig.baseUrl}${ApiConfig.createService}/$selectedSalonId/create';
      Logger.info('Service creation URL: $createUrl');
      
      http.Response response;
      if (imagePath != null && imagePath.isNotEmpty) {
        // Use multipart if a file is present
        final files = <String, File>{};
        final file = File(imagePath);
        if (await file.exists()) {
          files['image'] = file;
        }
        Logger.info('Create data (multipart): $fields');
        Logger.info('Files to upload: ${files.keys.join(', ')}');
        
        // Ensure all fields are properly included
        final multipartFields = Map<String, String>.from(fields);
        Logger.info('Multipart fields being sent: $multipartFields');
        Logger.info('Files being sent: ${files.keys.join(', ')}');
        
        response = await _apiService.multipart(
          createUrl,
          fields: multipartFields,
          files: files.isNotEmpty ? files : null,
          headers: {'Authorization': 'Bearer $token'},
        );
      } else {
        // Use JSON if no file
        Logger.info('Create data (JSON): $fields');
        response = await _apiService.post(
          createUrl,
          body: Map<String, dynamic>.from(fields),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        );
      }

      Logger.info('Create service response received: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseBody = json.decode(response.body);
        Logger.info('Create service response body: $responseBody');
        
        final serviceResponse = ServiceResponse.fromJson(responseBody);
        Logger.info('Successfully created service: ${serviceResponse.service.name}');
        Logger.info('Service image URL: ${serviceResponse.service.imageUrl}');
        
        return serviceResponse.service;
      } else {
        Logger.error('Failed to create service with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        
        // Try to parse error response for better error message
        try {
          final errorBody = json.decode(response.body);
          if (errorBody is Map<String, dynamic> && errorBody['errors'] != null) {
            final errors = errorBody['errors'] as List;
            final errorMessages = errors.map((e) => e['msg'] ?? 'Unknown error').join(', ');
            throw Exception('Service creation failed: $errorMessages');
          } else if (errorBody is Map<String, dynamic> && errorBody['message'] != null) {
            throw Exception(errorBody['message']);
          }
        } catch (e) {
          // If parsing fails, use generic message
        }
        
        throw Exception('Failed to create service');
      }
    } catch (e) {
      Logger.error('Error creating service: $e');
      rethrow;
    }
  }

  @override
  Future<Service> updateService({
    required String serviceId,
    required String name,
    required String description,
    required String price,
    required int duration,
    String? imagePath,
    bool isPopular = false,
    Map<String, dynamic>? specialOffers,
  }) async {
    try {
      Logger.info('Updating service: $serviceId');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        throw Exception('No salon selected. Please select a salon first.');
      }
      
      Logger.info('Updating service for salon: $selectedSalonId');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final fields = <String, String>{
        'name': name,
        'description': description,
        'price': price,
        'duration': duration.toString(),
        'is_popular': isPopular.toString(),
      };

      if (specialOffers != null) {
        fields['special_offers'] = json.encode(specialOffers);
      }

      final updateUrl = '${ApiConfig.baseUrl}${ApiConfig.updateService}/$selectedSalonId/service/$serviceId';

      http.Response response;
      if (imagePath != null && imagePath.isNotEmpty) {
        // Use multipart if a file is present
        final files = <String, File>{};
        final file = File(imagePath);
        if (await file.exists()) {
          files['image'] = file;
        }
        Logger.info('Update data (multipart): $fields');
        response = await _apiService.multipart(
          updateUrl,
          method: 'PUT',
          fields: fields,
          files: files.isNotEmpty ? files : null,
          headers: {'Authorization': 'Bearer $token'},
        );
      } else {
        // Use form-urlencoded if no file
        Logger.info('Update data (form-urlencoded): $fields');
        
        response = await _apiService.put(
          updateUrl,
          body: fields,
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/x-www-form-urlencoded',
            'Accept': 'application/json',
          },
        );
      }

      Logger.info('Update service response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        Logger.info('Update service response body: $responseBody');
        
        final serviceResponse = ServiceResponse.fromJson(responseBody);
        Logger.info('Successfully updated service: ${serviceResponse.service.name}');
        
        return serviceResponse.service;
      } else {
        Logger.error('Failed to update service with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        
        // Try to parse error response for better error message
        try {
          final errorBody = json.decode(response.body);
          if (errorBody is Map<String, dynamic> && errorBody['message'] != null) {
            throw Exception(errorBody['message']);
          }
        } catch (e) {
          // If parsing fails, use generic message
        }
        
        throw Exception('Failed to update service');
      }
    } catch (e) {
      Logger.error('Error updating service: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteService(String serviceId) async {
    try {
      Logger.info('Deleting service: $serviceId');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        throw Exception('No salon selected. Please select a salon first.');
      }
      
      Logger.info('Deleting service for salon: $selectedSalonId');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final deleteUrl = '${ApiConfig.baseUrl}${ApiConfig.deleteService}/$selectedSalonId/service/$serviceId/remove';
      final response = await _apiService.delete(
        deleteUrl,
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Delete service response received: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        final responseBody = json.decode(response.body);
        Logger.info('Delete service response body: $responseBody');
        
        final deleteResponse = DeleteServiceResponse.fromJson(responseBody);
        Logger.info('Successfully deleted service: ${deleteResponse.message}');
      } else {
        Logger.error('Failed to delete service with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        
        // Try to parse error response for better error message
        try {
          final errorBody = json.decode(response.body);
          if (errorBody is Map<String, dynamic> && errorBody['message'] != null) {
            throw Exception(errorBody['message']);
          }
        } catch (e) {
          // If parsing fails, use generic message
        }
        
        throw Exception('Failed to delete service');
      }
    } catch (e) {
      Logger.error('Error deleting service: $e');
      rethrow;
    }
  }

  @override
  Future<Service> addExistingServiceToSalon(String serviceId) async {
    try {
      Logger.info('Adding existing service to salon: $serviceId');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        throw Exception('No salon selected. Please select a salon first.');
      }
      
      Logger.info('Adding existing service to salon: $selectedSalonId');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await _apiService.post(
        '${ApiConfig.baseUrl}${ApiConfig.addExistingServiceToSalon}',
        body: {'service_id': serviceId},
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      Logger.info('Add existing service response received: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseBody = json.decode(response.body);
        Logger.info('Add existing service response body: $responseBody');
        
        final serviceResponse = ServiceResponse.fromJson(responseBody);
        Logger.info('Successfully added existing service to salon: ${serviceResponse.service.name}');
        
        return serviceResponse.service;
      } else {
        Logger.error('Failed to add existing service with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        throw Exception('Failed to add existing service to salon');
      }
    } catch (e) {
      Logger.error('Error adding existing service to salon: $e');
      rethrow;
    }
  }
} 