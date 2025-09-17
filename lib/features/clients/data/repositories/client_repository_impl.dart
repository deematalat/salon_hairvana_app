import 'dart:convert';
import '../../../../core/config/api_config.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/utils/logger.dart';
import '../../domain/entities/client.dart';
import '../../domain/repositories/client_repository.dart';

class ClientRepositoryImpl implements ClientRepository {
  final ApiService _apiService;
  final SecureStorageService _storage = SecureStorageService.instance;

  ClientRepositoryImpl(this._apiService);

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
  Future<List<Client>> getClients() async {
    try {
      Logger.info('Fetching clients for selected salon...');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null || selectedSalonId.isEmpty) {
        Logger.warning('No salon selected, returning empty list');
        throw Exception('No salon selected. Please select a salon first.');
      }
      
      Logger.info('Selected salon ID: $selectedSalonId');
      return await getClientsBySalon(selectedSalonId);
    } catch (e) {
      Logger.error('Error fetching clients: $e');
      rethrow; // Re-throw to let the provider handle the error properly
    }
  }

  @override
  Future<List<Client>> getClientsBySalon(String salonId) async {
    try {
      Logger.info('Fetching clients for salon: $salonId');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await _apiService.get(
        '${ApiConfig.baseUrl}${ApiConfig.getClientsBySalon}/$salonId',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Clients response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        Logger.info('Clients response body: $responseBody');
        
        if (responseBody['success'] == true && responseBody['data'] != null) {
          final List<dynamic> clientsData = responseBody['data'];
          final clients = clientsData.map((clientJson) => Client.fromJson(clientJson)).toList();
          Logger.info('Successfully fetched ${clients.length} clients for salon $salonId');
          return clients;
        } else {
          Logger.warning('No clients found for salon $salonId or invalid response format');
          return [];
        }
      } else {
        Logger.error('Failed to fetch clients with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        throw Exception('Failed to fetch clients: ${response.statusCode}');
      }
    } catch (e) {
      Logger.error('Error fetching clients for salon $salonId: $e');
      rethrow; // Re-throw to let the provider handle the error properly
    }
  }

  @override
  Future<Client> createClient({
    required String name,
    required String email,
    required String phone,
    String? notes,
  }) async {
    try {
      Logger.info('Creating client: $name');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        throw Exception('No salon selected. Please select a salon first.');
      }
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await _apiService.post(
        '${ApiConfig.baseUrl}${ApiConfig.createClient}',
        body: {
          'name': name,
          'email': email,
          'phone': phone,
          'notes': notes ?? '',
          'salon_id': selectedSalonId,
        },
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final responseBody = json.decode(response.body);
        final client = Client.fromJson(responseBody['data']);
        Logger.info('Successfully created client: ${client.name}');
        return client;
      } else {
        Logger.error('Failed to create client with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        throw Exception('Failed to create client');
      }
    } catch (e) {
      Logger.error('Error creating client: $e');
      rethrow;
    }
  }

  @override
  Future<Client> updateClient({
    required String clientId,
    required String name,
    required String email,
    required String phone,
    String? notes,
  }) async {
    try {
      Logger.info('Updating client: $clientId');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await _apiService.put(
        '${ApiConfig.baseUrl}${ApiConfig.updateClient}/$clientId',
        body: {
          'name': name,
          'email': email,
          'phone': phone,
          'notes': notes ?? '',
        },
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        final client = Client.fromJson(responseBody['data']);
        Logger.info('Successfully updated client: ${client.name}');
        return client;
      } else {
        Logger.error('Failed to update client with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        throw Exception('Failed to update client');
      }
    } catch (e) {
      Logger.error('Error updating client: $e');
      rethrow;
    }
  }

  @override
  Future<void> deleteClient(String clientId) async {
    try {
      Logger.info('Deleting client: $clientId');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await _apiService.delete(
        '${ApiConfig.baseUrl}${ApiConfig.deleteClient}/$clientId',
        headers: {'Authorization': 'Bearer $token'},
      );

      if (response.statusCode == 200 || response.statusCode == 204) {
        Logger.info('Successfully deleted client: $clientId');
      } else {
        Logger.error('Failed to delete client with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        throw Exception('Failed to delete client');
      }
    } catch (e) {
      Logger.error('Error deleting client: $e');
      rethrow;
    }
  }
}