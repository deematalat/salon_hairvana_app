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
      Logger.info('Fetching clients from transaction history...');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        Logger.warning('No salon selected, returning empty clients list');
        return [];
      }
      
      Logger.info('Fetching clients for salon: $selectedSalonId');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      // Use the transaction history API to get all transactions
      final response = await _apiService.get(
        '${ApiConfig.baseUrl}/$selectedSalonId/transaction-history?page=1&limit=100',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Transaction history response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        Logger.info('Transaction history response body: $responseBody');
        
        if (responseBody['success'] == true && responseBody['data'] != null) {
          final transactions = responseBody['data']['transactions'] as List<dynamic>;
          
          // Extract unique clients from transactions
          final Map<String, Client> uniqueClients = {};
          
          for (final transaction in transactions) {
            final appointment = transaction['appointment'];
            final user = appointment['user'];
            
            final clientId = user['id'];
            final clientName = user['name'];
            final clientEmail = user['email'];
            final clientPhone = user['phone'];
            final clientAvatar = user['avatar'];
            
            // Create client initials from name
            final initials = _getInitials(clientName);
            
            // Get last visit date from transaction
            final paymentDate = DateTime.tryParse(transaction['payment_date'] ?? '');
            final lastVisit = paymentDate != null ? _formatLastVisit(paymentDate) : 'Unknown';
            
            // Only add if not already in the map (unique clients)
            if (!uniqueClients.containsKey(clientId)) {
              uniqueClients[clientId] = Client(
                id: clientId,
                initials: initials,
                name: clientName,
                email: clientEmail,
                phone: clientPhone,
                avatar: clientAvatar,
                lastVisit: lastVisit,
                totalVisits: 1, // Will be updated in the next step
              );
            } else {
              // Update visit count for existing client
              final existingClient = uniqueClients[clientId]!;
              uniqueClients[clientId] = Client(
                id: existingClient.id,
                initials: existingClient.initials,
                name: existingClient.name,
                email: existingClient.email,
                phone: existingClient.phone,
                avatar: existingClient.avatar,
                lastVisit: lastVisit, // Update to most recent visit
                totalVisits: existingClient.totalVisits + 1,
              );
            }
          }
          
          final clientsList = uniqueClients.values.toList();
          Logger.info('Successfully extracted ${clientsList.length} unique clients');
          return clientsList;
        } else {
          Logger.error('Invalid response format for transaction history');
          return [];
        }
      } else if (response.statusCode == 404) {
        Logger.warning('Transaction history endpoint not found (404). Backend endpoint not implemented yet.');
        Logger.info('Returning mock data for clients');
        return _getMockClients();
      } else {
        Logger.error('Failed to fetch transaction history with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        return _getMockClients();
      }
    } catch (e) {
      Logger.error('Error fetching clients: $e');
      return _getMockClients();
    }
  }

  // Helper method to get initials from name
  String _getInitials(String name) {
    final nameParts = name.trim().split(' ');
    if (nameParts.isEmpty) return '?';
    if (nameParts.length == 1) return nameParts[0][0].toUpperCase();
    return '${nameParts[0][0]}${nameParts[1][0]}'.toUpperCase();
  }

  // Helper method to format last visit
  String _formatLastVisit(DateTime visitDate) {
    final now = DateTime.now();
    final difference = now.difference(visitDate);
    
    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else if (difference.inDays < 30) {
      final weeks = (difference.inDays / 7).floor();
      return '${weeks} week${weeks == 1 ? '' : 's'} ago';
    } else if (difference.inDays < 365) {
      final months = (difference.inDays / 30).floor();
      return '${months} month${months == 1 ? '' : 's'} ago';
    } else {
      final years = (difference.inDays / 365).floor();
      return '${years} year${years == 1 ? '' : 's'} ago';
    }
  }

  // Mock data for when API is not available
  List<Client> _getMockClients() {
    return [
      const Client(
        id: '1',
        initials: 'AS',
        name: 'Alice Smith',
        email: 'alice@example.com',
        phone: '+1234567890',
        avatar: null,
        lastVisit: '2 weeks ago',
        totalVisits: 3,
      ),
      const Client(
        id: '2',
        initials: 'BJ',
        name: 'Bob Johnson',
        email: 'bob@example.com',
        phone: '+1234567891',
        avatar: null,
        lastVisit: '1 month ago',
        totalVisits: 2,
      ),
      const Client(
        id: '3',
        initials: 'CD',
        name: 'Carol Davis',
        email: 'carol@example.com',
        phone: '+1234567892',
        avatar: null,
        lastVisit: '3 days ago',
        totalVisits: 5,
      ),
    ];
  }
} 