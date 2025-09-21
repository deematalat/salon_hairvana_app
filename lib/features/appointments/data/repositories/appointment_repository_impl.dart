import 'dart:convert';
import '../../domain/entities/appointment.dart';
import '../../domain/repositories/appointment_repository.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/api_interceptor.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/services/cache_service.dart';
import '../../../../core/config/api_config.dart';
import '../../../../core/utils/logger.dart';

class AppointmentRepositoryImpl implements AppointmentRepository {
  final ApiService _apiService = ApiService.instance;
  final ApiInterceptor _apiInterceptor = ApiInterceptor();
  final SecureStorageService _storage = SecureStorageService.instance;
  final CacheService _cacheService = CacheService();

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
  Future<List<Appointment>> getUpcomingAppointments() async {
    try {
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        Logger.warning('No salon selected, returning empty upcoming appointments');
        return [];
      }
      
      final cacheKey = CacheKeys.withSalonId('${CacheKeys.appointments}_upcoming', selectedSalonId);
      
      // Check cache first
      final cachedData = await _cacheService.getCachedData<List<dynamic>>(cacheKey);
      if (cachedData != null) {
        Logger.info('Returning cached upcoming appointments');
        return cachedData.map((json) => Appointment.fromJson(json)).toList();
      }
      
      Logger.info('Fetching upcoming appointments from API');
      
      final token = await _storage.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      // Use the correct API endpoint structure with salon ID
      final response = await _apiService.get(
        '${ApiConfig.baseUrl}${ApiConfig.appointments}/$selectedSalonId/upcoming',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Upcoming appointments response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        
        if (responseBody['success'] == true && responseBody['data'] != null) {
          final upcomingAppointments = (responseBody['data']['appointments'] as List<dynamic>? ?? [])
              .map((appointment) => Appointment.fromJson(appointment))
              .toList();
          
          // Cache the raw appointment data
          await _cacheService.cacheData(
            cacheKey,
            responseBody['data']['appointments'],
            duration: CacheDurations.appointments,
            persistToDisk: true,
          );
              
          Logger.info('Successfully fetched and cached ${upcomingAppointments.length} upcoming appointments');
          return upcomingAppointments;
        } else {
          Logger.error('Invalid response format for upcoming appointments');
          return [];
        }
      } else if (response.statusCode == 404) {
        Logger.warning('Upcoming appointments endpoint not found (404). Backend endpoint not implemented yet.');
        return [];
      } else {
        Logger.error('Failed to fetch upcoming appointments with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        return [];
      }
    } catch (e) {
      Logger.error('Error fetching upcoming appointments: $e');
      // Return empty list instead of rethrowing to avoid breaking the UI
      return [];
    }
  }

  @override
  Future<List<Appointment>> getPastAppointments() async {
    try {
      Logger.info('Fetching past appointments from dedicated endpoint');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        Logger.warning('No salon selected, returning empty past appointments');
        return [];
      }
      
      final token = await _storage.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      // Use the correct API endpoint structure with salon ID
      final response = await _apiService.get(
        '${ApiConfig.baseUrl}${ApiConfig.appointments}/$selectedSalonId/past',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Past appointments response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        
        if (responseBody['success'] == true && responseBody['data'] != null) {
          final pastAppointments = (responseBody['data']['appointments'] as List<dynamic>? ?? [])
              .map((appointment) => Appointment.fromJson(appointment))
              .toList();
              
          Logger.info('Successfully fetched ${pastAppointments.length} past appointments');
          return pastAppointments;
        } else {
          Logger.error('Invalid response format for past appointments');
          return [];
        }
      } else if (response.statusCode == 404) {
        Logger.warning('Past appointments endpoint not found (404). Backend endpoint not implemented yet.');
        return [];
      } else {
        Logger.error('Failed to fetch past appointments with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        return [];
      }
    } catch (e) {
      Logger.error('Error fetching past appointments: $e');
      // Return empty list instead of rethrowing to avoid breaking the UI
      return [];
    }
  }

  @override
  Future<List<Appointment>> getAppointmentRequests() async {
    try {
      Logger.info('Fetching appointment requests from dedicated endpoint');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        Logger.warning('No salon selected, returning empty appointment requests');
        return [];
      }
      
      final token = await _storage.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      // Use the correct API endpoint structure with salon ID
      final response = await _apiService.get(
        '${ApiConfig.baseUrl}${ApiConfig.appointments}/$selectedSalonId/requests',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Appointment requests response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        
        if (responseBody['success'] == true && responseBody['data'] != null) {
          final appointmentsData = responseBody['data']['appointments'] as List<dynamic>? ?? [];
          
          final requestAppointments = <Appointment>[];
          
          for (int i = 0; i < appointmentsData.length; i++) {
            final appointmentData = appointmentsData[i];
            
            try {
              final parsedAppointment = Appointment.fromJson(appointmentData);
              requestAppointments.add(parsedAppointment);
            } catch (e) {
              // Continue with other appointments instead of failing completely
              continue;
            }
          }
              
          Logger.info('Successfully fetched ${requestAppointments.length} appointment requests');
          return requestAppointments;
        } else {
          Logger.error('Invalid response format for appointment requests');
          return [];
        }
      } else if (response.statusCode == 404) {
        Logger.warning('Appointment requests endpoint not found (404). Backend endpoint not implemented yet.');
        return [];
      } else {
        Logger.error('Failed to fetch appointment requests with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        return [];
      }
    } catch (e) {
      Logger.error('Error fetching appointment requests: $e');
      return [];
    }
  }
} 