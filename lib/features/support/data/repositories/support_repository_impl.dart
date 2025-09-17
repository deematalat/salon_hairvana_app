import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/config/api_config.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/utils/logger.dart';
import '../../domain/entities/support_statistics.dart';
import '../../domain/entities/support_ticket.dart';
import '../../domain/entities/support_category.dart';
import '../../domain/repositories/support_repository.dart';

class SupportRepositoryImpl implements SupportRepository {
  final SecureStorageService _secureStorage = SecureStorageService.instance;

  @override
  Future<SupportStatistics> getSupportStatistics() async {
    try {
      Logger.info('Fetching support statistics');
      
      final token = await _secureStorage.getToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.supportStats}'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
      );

      Logger.info('Support statistics response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        Logger.info('Support statistics raw response: ${response.body}');
        
        if (data['success'] == true && data['data'] != null) {
          final supportStats = SupportStatistics.fromJson(data['data']);
          Logger.info('Successfully fetched support statistics: ${supportStats.total} total tickets');
          return supportStats;
        } else {
          throw Exception('Invalid response format from server');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please log in again.');
      } else if (response.statusCode == 403) {
        throw Exception('Access denied. You do not have permission to view support statistics.');
      } else if (response.statusCode == 404) {
        throw Exception('Support statistics endpoint not found.');
      } else {
        final errorData = json.decode(response.body);
        final errorMessage = errorData['message'] ?? 'Failed to fetch support statistics';
        throw Exception(errorMessage);
      }
    } catch (e) {
      Logger.error('Error fetching support statistics: $e');
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Failed to fetch support statistics: $e');
    }
  }

  @override
  Future<SupportTicket> createSupportTicket(CreateSupportTicketRequest request) async {
    try {
      Logger.info('Creating support ticket: ${request.subject}');
      Logger.info('Request details - Category: ${request.category}, Priority: ${request.priority}, Subject: ${request.subject}, Description: ${request.description}');
      
      final token = await _secureStorage.getToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final formData = request.toFormData();
      final formBody = formData.entries
          .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
          .join('&');
      
      Logger.info('Form data being sent: $formBody');
      
      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.supportTickets}'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: formBody,
      );

      Logger.info('Create support ticket response: ${response.statusCode}');
      Logger.info('Create support ticket response body: ${response.body}');

      // Check if response contains valid data regardless of status code
      final data = json.decode(response.body);
      
      if (data['success'] == true && data['data'] != null) {
        final supportTicket = SupportTicket.fromJson(data['data']);
        Logger.info('Successfully created support ticket: ${supportTicket.ticketNumber}');
        return supportTicket;
      }

      // Handle specific error status codes
      if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please log in again.');
      } else if (response.statusCode == 403) {
        throw Exception('Access denied. You do not have permission to create support tickets.');
      } else if (response.statusCode == 400) {
        final errorMessage = data['message'] ?? 'Invalid request data';
        throw Exception(errorMessage);
      } else if (response.statusCode == 422) {
        // Handle validation errors
        if (data['errors'] != null && data['errors'] is List) {
          final errors = data['errors'] as List;
          final errorMessages = errors.map((error) {
            if (error is Map<String, dynamic>) {
              return error.values.first.toString();
            }
            return error.toString();
          }).join(', ');
          throw Exception('Validation failed: $errorMessages');
        }
        final errorMessage = data['message'] ?? 'Validation failed';
        throw Exception(errorMessage);
      } else {
        final errorMessage = data['message'] ?? 'Failed to create support ticket';
        throw Exception(errorMessage);
      }
    } catch (e) {
      Logger.error('Error creating support ticket: $e');
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Failed to create support ticket: $e');
    }
  }

  @override
  Future<PaginatedSupportTickets> getSupportTickets({
    int page = 1,
    int limit = 10,
    String? status,
    String? category,
    String? priority,
  }) async {
    try {
      Logger.info('Fetching support tickets - page: $page, limit: $limit');
      
      final token = await _secureStorage.getToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Build query parameters
      final queryParams = <String, String>{
        'page': page.toString(),
        'limit': limit.toString(),
      };
      
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }
      if (category != null && category.isNotEmpty) {
        queryParams['category'] = category;
      }
      if (priority != null && priority.isNotEmpty) {
        queryParams['priority'] = priority;
      }

      final uri = Uri.parse('${ApiConfig.baseUrl}${ApiConfig.supportTickets}')
          .replace(queryParameters: queryParams);

      final response = await http.get(
        uri,
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
      );

      Logger.info('Get support tickets response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true) {
          final paginatedTickets = PaginatedSupportTickets.fromJson(data);
          Logger.info('Successfully fetched ${paginatedTickets.tickets.length} support tickets');
          return paginatedTickets;
        } else {
          throw Exception('Invalid response format from server');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please log in again.');
      } else if (response.statusCode == 403) {
        throw Exception('Access denied. You do not have permission to view support tickets.');
      } else {
        final errorData = json.decode(response.body);
        final errorMessage = errorData['message'] ?? 'Failed to fetch support tickets';
        throw Exception(errorMessage);
      }
    } catch (e) {
      Logger.error('Error fetching support tickets: $e');
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Failed to fetch support tickets: $e');
    }
  }

  @override
  Future<SupportTicket> getSupportTicketById(String ticketId) async {
    try {
      Logger.info('Fetching support ticket by ID: $ticketId');
      
      final token = await _secureStorage.getToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.supportTicketById}/$ticketId'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
      );

      Logger.info('Get support ticket by ID response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true && data['data'] != null) {
          final supportTicket = SupportTicket.fromJson(data['data']);
          Logger.info('Successfully fetched support ticket: ${supportTicket.ticketNumber}');
          return supportTicket;
        } else {
          throw Exception('Invalid response format from server');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please log in again.');
      } else if (response.statusCode == 403) {
        throw Exception('Access denied. You do not have permission to view this support ticket.');
      } else if (response.statusCode == 404) {
        throw Exception('Support ticket not found.');
      } else {
        final errorData = json.decode(response.body);
        final errorMessage = errorData['message'] ?? 'Failed to fetch support ticket';
        throw Exception(errorMessage);
      }
    } catch (e) {
      Logger.error('Error fetching support ticket by ID: $e');
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Failed to fetch support ticket: $e');
    }
  }

  @override
  Future<SupportTicket> addMessageToSupportTicket(
    String ticketId,
    AddSupportTicketMessageRequest request,
  ) async {
    try {
      Logger.info('Adding message to support ticket: $ticketId');
      
      final token = await _secureStorage.getToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      // Convert request to form-urlencoded data
      final formData = request.toFormData();
      final formBody = formData.entries
          .map((e) => '${Uri.encodeComponent(e.key)}=${Uri.encodeComponent(e.value)}')
          .join('&');

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.supportTicketMessages}/$ticketId/messages'),
        headers: {
          'Content-Type': 'application/x-www-form-urlencoded',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: formBody,
      );

      Logger.info('Add message to support ticket response: ${response.statusCode}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        
        if (data['success'] == true && data['data'] != null) {
          final supportTicket = SupportTicket.fromJson(data['data']);
          Logger.info('Successfully added message to support ticket: ${supportTicket.ticketNumber}');
          return supportTicket;
        } else {
          throw Exception('Invalid response format from server');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please log in again.');
      } else if (response.statusCode == 403) {
        throw Exception('Access denied. You do not have permission to add messages to this support ticket.');
      } else if (response.statusCode == 404) {
        throw Exception('Support ticket not found.');
      } else if (response.statusCode == 400) {
        final errorData = json.decode(response.body);
        final errorMessage = errorData['message'] ?? 'Invalid request data';
        throw Exception(errorMessage);
      } else {
        final errorData = json.decode(response.body);
        final errorMessage = errorData['message'] ?? 'Failed to add message to support ticket';
        throw Exception(errorMessage);
      }
    } catch (e) {
      Logger.error('Error adding message to support ticket: $e');
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Failed to add message to support ticket: $e');
    }
  }

  @override
  Future<List<SupportCategory>> getSupportCategories() async {
    try {
      Logger.info('Fetching support categories');
      
      final token = await _secureStorage.getToken();
      if (token == null) {
        throw Exception('Authentication token not found');
      }

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.supportCategories}'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
      );

      Logger.info('Support categories response: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        if (data['success'] == true && data['data'] != null) {
          final categories = (data['data'] as List<dynamic>)
              .map((item) => SupportCategory.fromJson(item))
              .toList();
          Logger.info('Successfully fetched ${categories.length} support categories');
          return categories;
        } else {
          throw Exception('Invalid response format from server');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please log in again.');
      } else if (response.statusCode == 403) {
        throw Exception('Access denied. You do not have permission to view support categories.');
      } else {
        final errorData = json.decode(response.body);
        final errorMessage = errorData['message'] ?? 'Failed to fetch support categories';
        throw Exception(errorMessage);
      }
    } catch (e) {
      Logger.error('Error fetching support categories: $e');
      if (e is Exception) {
        rethrow;
      }
      throw Exception('Failed to fetch support categories: $e');
    }
  }
}
