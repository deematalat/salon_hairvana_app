import 'dart:convert';
import '../../domain/entities/salon_address.dart';
import '../../domain/repositories/address_repository.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/utils/logger.dart';

class AddressRepositoryImpl implements AddressRepository {
  final ApiService _apiService = ApiService.instance;
  final SecureStorageService _storage = SecureStorageService.instance;

  @override
  Future<SalonAddress> getSalonAddress(String salonId) async {
    try {
      Logger.info('Fetching salon address for salon: $salonId');
      final token = await _storage.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final url = '${ApiConfig.baseUrl}${ApiConfig.getSalonAddress}/$salonId';
      Logger.info('🌐 Making API request to: $url');
      
      final response = await _apiService.get(url, headers: {'Authorization': 'Bearer $token'});
      Logger.info('📡 Address response: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        final data = responseBody['data'];
        if (data == null) {
          throw Exception('Invalid response format: missing data');
        }
        
        final address = SalonAddress.fromJson(data);
        Logger.info('✅ Successfully fetched salon address: ${address.fullAddress}');
        return address;
      } else if (response.statusCode == 404) {
        // Treat missing address as empty state, not an error
        Logger.info('ℹ️ No address found for this salon (404). Returning empty address.');
        return SalonAddress.empty();
      } else {
        Logger.error('❌ Failed to fetch salon address with status: ${response.statusCode}');
        Logger.error('❌ Response body: ${response.body}');
        throw Exception('Failed to fetch salon address');
      }
    } catch (e) {
      Logger.error('💥 Error fetching salon address: $e');
      rethrow;
    }
  }

  @override
  Future<SalonAddress> createSalonAddress({
    required String salonId,
    required String streetAddress,
    required String city,
    required String state,
    required String zipCode,
    required String country,
  }) async {
    try {
      Logger.info('Creating salon address for salon: $salonId');
      final token = await _storage.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final url = '${ApiConfig.baseUrl}${ApiConfig.createSalonAddress}/$salonId';
      final body = {
        'street_address': streetAddress,
        'city': city,
        'state': state,
        'zip_code': zipCode,
        'country': country,
      };

      Logger.info('🌐 Making API request to: $url');
      Logger.info('📄 Request body: $body');
      
             final response = await _apiService.post(
         url,
         body: body,
         headers: {
           'Authorization': 'Bearer $token',
           'Content-Type': 'application/json',
         },
       );
      
      Logger.info('📡 Create address response: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseBody = json.decode(response.body);
        final data = responseBody['data'];
        if (data == null) {
          throw Exception('Invalid response format: missing data');
        }
        
        final address = SalonAddress.fromJson(data['address']);
        Logger.info('✅ Successfully created salon address: ${address.fullAddress}');
        return address;
      } else {
        Logger.error('❌ Failed to create salon address with status: ${response.statusCode}');
        Logger.error('❌ Response body: ${response.body}');
        throw Exception('Failed to create salon address');
      }
    } catch (e) {
      Logger.error('💥 Error creating salon address: $e');
      rethrow;
    }
  }

  @override
  Future<SalonAddress> updateSalonAddress({
    required String salonId,
    required String streetAddress,
    required String city,
    required String state,
    required String zipCode,
    required String country,
  }) async {
    try {
      Logger.info('Updating salon address for salon: $salonId');
      final token = await _storage.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final url = '${ApiConfig.baseUrl}${ApiConfig.updateSalonAddress}/$salonId';
      final body = {
        'street_address': streetAddress,
        'city': city,
        'state': state,
        'zip_code': zipCode,
        'country': country,
      };

      Logger.info('🌐 Making API request to: $url');
      Logger.info('📄 Request body: $body');
      
             final response = await _apiService.put(
         url,
         body: body,
         headers: {
           'Authorization': 'Bearer $token',
           'Content-Type': 'application/json',
         },
       );
      
      Logger.info('📡 Update address response: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        final data = responseBody['data'];
        if (data == null) {
          throw Exception('Invalid response format: missing data');
        }
        
        final address = SalonAddress.fromJson(data);
        Logger.info('✅ Successfully updated salon address: ${address.fullAddress}');
        return address;
      } else {
        Logger.error('❌ Failed to update salon address with status: ${response.statusCode}');
        Logger.error('❌ Response body: ${response.body}');
        throw Exception('Failed to update salon address');
      }
    } catch (e) {
      Logger.error('💥 Error updating salon address: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteSalonAddress(String salonId) async {
    try {
      Logger.info('Deleting salon address for salon: $salonId');
      final token = await _storage.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final url = '${ApiConfig.baseUrl}${ApiConfig.deleteSalonAddress}/$salonId';
      Logger.info('🌐 Making API request to: $url');
      
      final response = await _apiService.delete(url, headers: {'Authorization': 'Bearer $token'});
      
      Logger.info('📡 Delete address response: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        Logger.info('✅ Successfully deleted salon address');
      } else {
        Logger.error('❌ Failed to delete salon address with status: ${response.statusCode}');
        Logger.error('❌ Response body: ${response.body}');
        throw Exception('Failed to delete salon address');
      }
    } catch (e) {
      Logger.error('💥 Error deleting salon address: $e');
      rethrow;
    }
  }
} 