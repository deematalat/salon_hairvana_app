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
      Logger.info('Fetching services from salon data...');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        Logger.warning('No salon selected, returning empty list');
        return [];
      }
      
      Logger.info('Fetching salon data for salon: $selectedSalonId');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      // Fetch salon data which includes services
      final response = await _apiService.get(
        '${ApiConfig.baseUrl}${ApiConfig.getOwnerSalons}',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Salon data response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        Logger.info('Salon data response body: $responseBody');
        
        if (responseBody['success'] == true && responseBody['data'] != null) {
          final List<dynamic> salonsData = responseBody['data'];
          
          // Find the selected salon
          final selectedSalon = salonsData.firstWhere(
            (salon) => salon['id'] == selectedSalonId,
            orElse: () => null,
          );
          
          if (selectedSalon != null && selectedSalon['services'] != null) {
            final List<dynamic> servicesData = selectedSalon['services'];
            final services = servicesData.map((serviceJson) => Service.fromJson(serviceJson)).toList();
            Logger.info('Successfully fetched ${services.length} services from salon data');
            return services;
          } else {
            Logger.warning('Selected salon not found or has no services');
            return [];
          }
        } else {
          Logger.error('Invalid response format');
          return [];
        }
      } else {
        Logger.error('Failed to fetch salon data with status: ${response.statusCode}');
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
      Logger.info('All available services endpoint is disabled due to 404 errors. Returning empty list.');
      // All available services endpoint is disabled due to 404 errors
      return [];
    } catch (e) {
      Logger.error('Error fetching all available services: $e');
      // Return empty list instead of rethrowing for better UX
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
      Logger.info('Create service endpoint is disabled due to 404 errors. Throwing exception.');
      // Create service endpoint is disabled due to 404 errors
      throw Exception('Services endpoint is currently disabled due to API issues');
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