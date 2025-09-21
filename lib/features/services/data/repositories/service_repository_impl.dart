import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../../core/config/api_config.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/models/shared_models.dart';
import '../../../../core/exceptions/subscription_limit_exception.dart';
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
      Logger.info('Fetching services for salon...');
      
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

      // Use the dedicated salon services endpoint
      final response = await _apiService.get(
        '${ApiConfig.baseUrl}${ApiConfig.getServices}/$selectedSalonId/services',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Salon services response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        Logger.info('Salon services response body: $responseBody');
        
        if (responseBody['success'] == true && responseBody['data'] != null) {
          final List<dynamic> servicesData = responseBody['data'];
          final services = servicesData.map((serviceJson) => Service.fromJson(serviceJson)).toList();
          Logger.info('Successfully fetched ${services.length} services for salon');
          return services;
        } else {
          Logger.error('Invalid response format: ${responseBody['message'] ?? 'Unknown error'}');
          return [];
        }
      } else {
        Logger.error('Failed to fetch salon services with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        return [];
      }
    } catch (e) {
      Logger.error('Error fetching services: $e');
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
        
        if (responseBody['success'] == true && responseBody['data'] != null) {
          final List<dynamic> servicesData = responseBody['data'];
          final services = servicesData.map((serviceJson) => Service.fromJson(serviceJson)).toList();
          Logger.info('Successfully fetched ${services.length} available services');
          return services;
        } else {
          Logger.error('Invalid response format: ${responseBody['message'] ?? 'Unknown error'}');
          return [];
        }
      } else {
        Logger.error('Failed to fetch all available services with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        return [];
      }
    } catch (e) {
      Logger.error('Error fetching all available services: $e');
      return [];
    }
  }

  @override
  Future<Service> getSpecificService(String serviceId) async {
    try {
      Logger.info('Specific service endpoint is disabled due to 404 errors. Throwing exception.');
      // Specific service endpoint is disabled due to 404 errors
      throw Exception('Services endpoint is currently disabled due to API issues');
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
      Logger.info('Creating new service...');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        throw Exception('No salon selected');
      }
      
      Logger.info('Creating service for salon: $selectedSalonId');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      // Prepare request body
      final requestBody = {
        'name': name,
        'description': description,
        'price': price,
        'duration': duration,
        'is_popular': isPopular,
        if (specialOffers != null) 'special_offers': specialOffers,
        if (imagePath != null) 'image_path': imagePath,
      };

      // Use the correct create service endpoint
      final response = await _apiService.post(
        '${ApiConfig.baseUrl}${ApiConfig.createService}/$selectedSalonId/service/create',
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: requestBody,
      );

      Logger.info('Create service response received: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseBody = json.decode(response.body);
        Logger.info('Create service response body: $responseBody');
        
        if (responseBody['success'] == true && responseBody['data'] != null) {
          final service = Service.fromJson(responseBody['data']);
          Logger.info('Successfully created service: ${service.name}');
          return service;
        } else {
          Logger.error('Invalid response format: ${responseBody['message'] ?? 'Unknown error'}');
          throw Exception(responseBody['message'] ?? 'Failed to create service');
        }
      } else {
        Logger.error('Failed to create service with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        throw Exception('Failed to create service: ${response.statusCode}');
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
      Logger.info('Update service endpoint is disabled due to 404 errors. Throwing exception.');
      // Update service endpoint is disabled due to 404 errors
      throw Exception('Services endpoint is currently disabled due to API issues');
    } catch (e) {
      Logger.error('Error updating service: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteService(String serviceId) async {
    try {
      Logger.info('Delete service endpoint is disabled due to 404 errors. Throwing exception.');
      // Delete service endpoint is disabled due to 404 errors
      throw Exception('Services endpoint is currently disabled due to API issues');
    } catch (e) {
      Logger.error('Error deleting service: $e');
      rethrow;
    }
  }

  @override
  Future<Service> addExistingServiceToSalon(String serviceId) async {
    try {
      Logger.info('Add existing service endpoint is disabled due to 404 errors. Throwing exception.');
      // Add existing service endpoint is disabled due to 404 errors
      throw Exception('Services endpoint is currently disabled due to API issues');
    } catch (e) {
      Logger.error('Error adding existing service to salon: $e');
      rethrow;
    }
  }
}