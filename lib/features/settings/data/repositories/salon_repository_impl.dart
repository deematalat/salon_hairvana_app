import 'dart:convert';
import 'dart:io';
import '../../domain/entities/salon_info.dart';
import '../../domain/repositories/salon_repository.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/utils/logger.dart';
import '../../../../core/models/auth_models.dart';

class SalonRepositoryImpl implements SalonRepository {
  final ApiService _apiService = ApiService.instance;
  final SecureStorageService _storage = SecureStorageService.instance;

  @override
  Future<SalonInfo> getSalonInfo() async {
    try {
      Logger.info('Fetching salon information');
      
      final response = await _apiService.get(
        '${ApiConfig.baseUrl}${ApiConfig.mySalon}',
        headers: {
          'Authorization': 'Bearer ${await _storage.getToken()}',
        },
      );

      Logger.info('Salon info response received: ${response.statusCode}');
      Logger.info('Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final salonResponse = SalonResponse.fromJson(jsonResponse);
        
        if (salonResponse.success) {
          Logger.info('Salon info fetched successfully: ${salonResponse.salon.name}');
          return salonResponse.salon;
        } else {
          Logger.error('Failed to fetch salon info');
          throw Exception('Failed to fetch salon information');
        }
      } else {
        Logger.error('Salon info request failed with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to fetch salon information');
      }
    } catch (e) {
      Logger.error('Error fetching salon info: $e');
      rethrow;
    }
  }

  @override
  Future<void> saveSalonInfo(SalonInfo salonInfo) async {
    try {
      Logger.info('Saving salon information: ${salonInfo.name}');
      
      // Prepare form data fields
      final fields = <String, String>{};
      
      // Add text fields
      if (salonInfo.address != null && salonInfo.address!.isNotEmpty) {
        fields['address'] = salonInfo.address!;
      }
      if (salonInfo.location != null && salonInfo.location!.isNotEmpty) {
        fields['location'] = salonInfo.location!;
      }
      if (salonInfo.description != null && salonInfo.description!.isNotEmpty) {
        fields['description'] = salonInfo.description!;
      }
      if (salonInfo.website != null && salonInfo.website!.isNotEmpty) {
        fields['website'] = salonInfo.website!;
      }
      if (salonInfo.businessLicense != null && salonInfo.businessLicense!.isNotEmpty) {
        fields['business_license'] = salonInfo.businessLicense!;
      }
      if (salonInfo.taxId != null && salonInfo.taxId!.isNotEmpty) {
        fields['tax_id'] = salonInfo.taxId!;
      }
      
      // Add hours as array fields
      for (int i = 0; i < salonInfo.hours.length; i++) {
        fields['hours[]'] = salonInfo.hours[i];
      }
      
      // Prepare files (if any images are provided)
      final files = <String, File>{};
      // Note: For now, we're not handling file uploads in this implementation
      // If needed, this can be extended to handle image uploads
      
      final response = await _apiService.multipart(
        '${ApiConfig.baseUrl}${ApiConfig.mySalon}',
        fields: fields,
        files: files.isNotEmpty ? files : null,
        headers: {
          'Authorization': 'Bearer ${await _storage.getToken()}',
        },
        method: 'PUT',
      );

      Logger.info('Save salon info response received: ${response.statusCode}');
      Logger.info('Response body: ${response.body}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        Logger.info('Salon information saved successfully');
      } else {
        Logger.error('Save salon info failed with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        final errorBody = json.decode(response.body);
        throw Exception(errorBody['message'] ?? 'Failed to save salon information');
      }
    } catch (e) {
      Logger.error('Error saving salon info: $e');
      rethrow;
    }
  }
} 