import 'dart:convert';
import 'dart:io';
import 'package:salon_hairvana_app/core/utils/logger.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../domain/entities/staff_member.dart';
import '../../domain/entities/staff_statistics.dart';
import '../../domain/repositories/staff_repository.dart';


class StaffRepositoryImpl implements StaffRepository {
  final ApiService _apiService = ApiService.instance;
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
  Future<List<StaffMember>> getStaffMembers({String? salonId}) async {
    try {
      Logger.info('Fetching staff members${salonId != null ? ' for salon: $salonId' : ' for all salons'}');
      final token = await _storage.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      String url;
      if (salonId != null) {
        // Fetch staff for specific salon
        url = '${ApiConfig.baseUrl}${ApiConfig.getStaffBySalon}/$salonId';
        Logger.info('🔍 Filtering by salon_id: $salonId');
      } else {
        // Fetch all staff across all salons
        url = '${ApiConfig.baseUrl}${ApiConfig.getAllStaff}';
        Logger.info('🔍 Fetching all staff (no salon filter)');
      }

      Logger.info('🌐 Making API request to: $url');
      final response = await _apiService.get(url, headers: {'Authorization': 'Bearer $token'});
      Logger.info('📡 Staff members response: ${response.statusCode}');
      Logger.info('📄 Response body: ${response.body}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        final data = responseBody['data'];
        if (data == null) {
          throw Exception('Invalid response format: missing data');
        }
        
        final staffList = data['staff'] as List;
        Logger.info('📊 Raw staff list length: ${staffList.length}');
        
        final staffMembers = staffList.map((json) => StaffMember.fromJson(json)).toList();
        
        // Log each staff member's salon info for debugging
        for (final staff in staffMembers) {
          Logger.info('👤 Staff: ${staff.name} | Salon ID: ${staff.salonId} | Salon Name: ${staff.salon?.name ?? 'N/A'}');
        }
        
        Logger.info('✅ Successfully fetched ${staffMembers.length} staff members');
        return staffMembers;
      } else {
        Logger.error('❌ Failed to fetch staff members with status: ${response.statusCode}');
        Logger.error('❌ Response body: ${response.body}');
        throw Exception('Failed to fetch staff members');
      }
    } catch (e) {
      Logger.error('💥 Error fetching staff members: $e');
      rethrow;
    }
  }

  @override
  Future<StaffMember> createStaffMember({
    required String salonId,
    required String name,
    required String email,
    required String phone,
    required int experienceYears,
    String? bio,
    required List<String> specializations,
    required double commissionRate,
    double? hourlyRate,
    String? avatar,
  }) async {
    try {
      Logger.info('Creating new staff member: $name');
      final token = await _storage.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final fields = <String, String>{
        'salon_id': salonId,
        'name': name,
        'email': email,
        'phone': phone,
        'experience_years': experienceYears.toString(),
        'commission_rate': commissionRate.toString(),
      };

      if (hourlyRate != null) {
        fields['hourly_rate'] = hourlyRate.toString();
      }

      if (bio != null && bio.isNotEmpty) {
        fields['bio'] = bio;
      }

      // Add specializations as array
      for (int i = 0; i < specializations.length; i++) {
        fields['specializations[]'] = specializations[i];
      }

      final files = <String, File>{};
      if (avatar != null) {
        final avatarFile = File(avatar);
        if (await avatarFile.exists()) {
          files['avatar'] = avatarFile;
        }
      }

      Logger.info('Creating staff member with fields: $fields');
      Logger.info('Phone number being sent: ${fields['phone']}');
      Logger.info('Files count: ${files.length}');

      final url = '${ApiConfig.baseUrl}${ApiConfig.createStaff}';
      final response = await _apiService.multipart(
        url,
        fields: fields,
        files: files,
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Create staff member response received: ${response.statusCode}');
      
      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        final data = responseBody['data'];
        if (data == null) {
          throw Exception('Invalid response format: missing data');
        }
        
        final staffMember = StaffMember.fromJson(data);
        Logger.info('Successfully created staff member: ${staffMember.id}');
        Logger.info('Staff avatar URL: ${staffMember.avatar}');
        return staffMember;
      } else {
        Logger.error('Failed to create staff member with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        throw Exception('Failed to create staff member');
      }
    } catch (e) {
      Logger.error('Error creating staff member: $e');
      rethrow;
    }
  }

  @override
  Future<StaffMember> updateStaffMember({
    required String staffId,
    required String salonId,
    required String name,
    required String email,
    required String phone,
    required int experienceYears,
    String? bio,
    required List<String> specializations,
    required double commissionRate,
    double? hourlyRate,
    String? avatar,
  }) async {
    try {
      Logger.info('Updating staff member: $staffId');
      
      final token = await _storage.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final fields = <String, String>{
        'salon_id': salonId,
        'name': name,
        'email': email,
        'phone': phone,
        'experience_years': experienceYears.toString(),
        'commission_rate': commissionRate.toString(),
      };

      if (hourlyRate != null) {
        fields['hourly_rate'] = hourlyRate.toString();
      }

      if (bio != null && bio.isNotEmpty) {
        fields['bio'] = bio;
      }

      // Add specializations as array
      for (int i = 0; i < specializations.length; i++) {
        fields['specializations[]'] = specializations[i];
      }

      final files = <String, File>{};
      if (avatar != null) {
        final avatarFile = File(avatar);
        if (await avatarFile.exists()) {
          files['avatar'] = avatarFile;
        }
      }

                      final url = '${ApiConfig.baseUrl}${ApiConfig.updateStaff}/$staffId';
      final response = await _apiService.multipart(
        url,
        fields: fields,
        files: files,
        headers: {'Authorization': 'Bearer $token'},
        method: 'PUT',
      );

      Logger.info('Update staff member response received: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseBody = json.decode(response.body);
        final data = responseBody['data'];
        if (data == null) {
          throw Exception('Invalid response format: missing data');
        }
        
        final staffMember = StaffMember.fromJson(data);
        Logger.info('Successfully updated staff member: ${staffMember.id}');
        Logger.info('Staff avatar URL after update: ${staffMember.avatar}');
        return staffMember;
      } else {
        Logger.error('Failed to update staff member with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        throw Exception('Failed to update staff member');
      }
    } catch (e) {
      Logger.error('Error updating staff member: $e');
      rethrow;
    }
  }

    @override
  Future<void> deleteStaffMember(String staffId) async {
    try {
      Logger.info('Deleting staff member: $staffId');
      
      final token = await _storage.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final url = '${ApiConfig.baseUrl}${ApiConfig.deleteStaff}/$staffId';
      final response = await _apiService.delete(url, headers: {'Authorization': 'Bearer $token'});
      
      Logger.info('Delete staff member response received: ${response.statusCode}');
      
      if (response.statusCode == 200 || response.statusCode == 204) {
        Logger.info('Successfully deleted staff member: $staffId');
      } else {
        Logger.error('Failed to delete staff member with status: ${response.statusCode}');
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
        
        throw Exception('Failed to delete staff member');
      }
    } catch (e) {
      Logger.error('Error deleting staff member: $e');
      rethrow;
    }
  }

  @override
  Future<StaffStatistics> getStaffStatistics({String? salonId}) async {
    try {
      Logger.info('Fetching staff statistics${salonId != null ? ' for salon: $salonId' : ' for all salons'}');
      final token = await _storage.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      String url;
      if (salonId != null) {
        // Fetch statistics for specific salon
        url = '${ApiConfig.baseUrl}${ApiConfig.getStaffStats}?salon_id=$salonId';
      } else {
        // Fetch statistics for all salons
        url = '${ApiConfig.baseUrl}${ApiConfig.getStaffStats}';
      }

      final response = await _apiService.get(url, headers: {'Authorization': 'Bearer $token'});
      Logger.info('Staff stats response: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        final data = responseBody['data'];
        if (data == null) {
          throw Exception('Invalid response format: missing data');
        }
        
        final statistics = StaffStatistics.fromJson(data);
        Logger.info('Successfully fetched staff statistics: ${statistics.total} total staff');
        return statistics;
      } else {
        Logger.error('Failed to fetch staff statistics with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        throw Exception('Failed to fetch staff statistics');
      }
    } catch (e) {
      Logger.error('Error fetching staff statistics: $e');
      rethrow;
    }
  }
} 