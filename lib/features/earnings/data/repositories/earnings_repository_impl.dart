import 'dart:convert';
import '../../../../core/config/api_config.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/utils/logger.dart';
import '../../domain/entities/earning.dart';
import '../../domain/entities/monthly_revenue.dart';
import '../../domain/entities/transaction_history.dart';
import '../../domain/repositories/earnings_repository.dart';

class EarningsRepositoryImpl implements EarningsRepository {
  final ApiService _apiService;
  final SecureStorageService _storage = SecureStorageService.instance;

  EarningsRepositoryImpl(this._apiService);

  // Helper method to get the currently selected salon ID
  Future<String?> _getSelectedSalonId() async {
    try {
      return await _storage.getLastSelectedSalonId();
    } catch (e) {
      Logger.error('Error getting selected salon ID: $e');
      return null;
    }
  }

  // Helper method to create mock monthly revenue data
  MonthlyRevenue _createMockMonthlyRevenue(String salonId) {
    final now = DateTime.now();
    return MonthlyRevenue(
      salonId: salonId,
      year: now.year,
      month: now.month,
      totalRevenue: 0.0,
      totalTransactions: 0,
      averageTransactionValue: 0.0,
      revenueBreakdown: [],
    );
  }

  // Helper method to create mock transaction history data
  TransactionHistory _createMockTransactionHistory(String salonId) {
    return TransactionHistory(
      salonId: salonId,
      transactions: [],
      pagination: const Pagination(page: 1, limit: 20, total: 0, totalPages: 0),
      summary: const TransactionSummary(totalAmount: 0.0, totalTransactions: 0, averageAmount: 0.0),
    );
  }

  @override
  Future<MonthlyRevenue> getMonthlyRevenue({int? year, int? month}) async {
    try {
      Logger.info('Fetching monthly revenue...');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        Logger.warning('No salon selected, returning empty monthly revenue');
        return _createMockMonthlyRevenue('');
      }
      
      // Use current year and month if not provided
      final currentYear = year ?? DateTime.now().year;
      final currentMonth = month ?? DateTime.now().month;
      
      Logger.info('Fetching monthly revenue for salon: $selectedSalonId, year: $currentYear, month: $currentMonth');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      // Build query parameters
      final queryParams = 'year=$currentYear&month=${currentMonth.toString().padLeft(2, '0')}';
      
      // Use the correct API endpoint structure with year and month parameters
      final response = await _apiService.get(
        '${ApiConfig.baseUrl}/$selectedSalonId/monthly-revenue?$queryParams',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Monthly revenue response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        Logger.info('Monthly revenue response body: $responseBody');
        
        if (responseBody['success'] == true && responseBody['data'] != null) {
          final monthlyRevenue = MonthlyRevenue.fromJson(responseBody['data']);
          Logger.info('Successfully fetched monthly revenue: ${monthlyRevenue.totalRevenue}');
          return monthlyRevenue;
        } else {
          Logger.error('Invalid response format for monthly revenue');
          return _createMockMonthlyRevenue(selectedSalonId);
        }
      } else if (response.statusCode == 404) {
        Logger.warning('Monthly revenue endpoint not found (404). Backend endpoint not implemented yet.');
        Logger.info('Returning mock data for monthly revenue');
        return _createMockMonthlyRevenue(selectedSalonId);
      } else {
        Logger.error('Failed to fetch monthly revenue with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        return _createMockMonthlyRevenue(selectedSalonId);
      }
    } catch (e) {
      Logger.error('Error fetching monthly revenue: $e');
      final selectedSalonId = await _getSelectedSalonId();
      return _createMockMonthlyRevenue(selectedSalonId ?? '');
    }
  }

  @override
  Future<TransactionHistory> getTransactionHistory({int page = 1, int limit = 20}) async {
    try {
      Logger.info('Fetching transaction history...');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        Logger.warning('No salon selected, returning empty transaction history');
        return _createMockTransactionHistory('');
      }
      
      Logger.info('Fetching transaction history for salon: $selectedSalonId, page: $page, limit: $limit');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      // Use the correct API endpoint structure
      final response = await _apiService.get(
        '${ApiConfig.baseUrl}/$selectedSalonId/transaction-history?page=$page&limit=$limit',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Transaction history response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        Logger.info('Transaction history response body: $responseBody');
        
        if (responseBody['success'] == true && responseBody['data'] != null) {
          final transactionHistory = TransactionHistory.fromJson(responseBody['data']);
          Logger.info('Successfully fetched transaction history: ${transactionHistory.transactions.length} transactions');
          return transactionHistory;
        } else {
          Logger.error('Invalid response format for transaction history');
          return _createMockTransactionHistory(selectedSalonId);
        }
      } else if (response.statusCode == 404) {
        Logger.warning('Transaction history endpoint not found (404). Backend endpoint not implemented yet.');
        Logger.info('Returning mock data for transaction history');
        return _createMockTransactionHistory(selectedSalonId);
      } else {
        Logger.error('Failed to fetch transaction history with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        return _createMockTransactionHistory(selectedSalonId);
      }
    } catch (e) {
      Logger.error('Error fetching transaction history: $e');
      final selectedSalonId = await _getSelectedSalonId();
      return _createMockTransactionHistory(selectedSalonId ?? '');
    }
  }

  @override
  Future<TransactionHistory> getPaidTransactionsInRange({
    required DateTime startDate,
    required DateTime endDate,
    int page = 1,
    int limit = 20,
  }) async {
    try {
      Logger.info('Fetching paid transactions in date range...');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        Logger.warning('No salon selected, returning empty paid transactions');
        return _createMockTransactionHistory('');
      }
      
      // Format dates for API using correct parameter names
      final fromDateStr = startDate.toIso8601String().split('T')[0]; // YYYY-MM-DD
      final toDateStr = endDate.toIso8601String().split('T')[0]; // YYYY-MM-DD
      
      Logger.info('Fetching paid transactions for salon: $selectedSalonId, from: $fromDateStr to: $toDateStr, page: $page, limit: $limit');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      // Use the correct API endpoint structure with correct parameter names
      final response = await _apiService.get(
        '${ApiConfig.baseUrl}/$selectedSalonId/transaction-history?status=paid&from=$fromDateStr&to=$toDateStr&page=$page&limit=$limit',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Paid transactions response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        Logger.info('Paid transactions response body: $responseBody');
        
        if (responseBody['success'] == true && responseBody['data'] != null) {
          final transactionHistory = TransactionHistory.fromJson(responseBody['data']);
          Logger.info('Successfully fetched paid transactions: ${transactionHistory.transactions.length} transactions');
          return transactionHistory;
        } else {
          Logger.error('Invalid response format for paid transactions');
          return _createMockTransactionHistory(selectedSalonId);
        }
      } else if (response.statusCode == 404) {
        Logger.warning('Paid transactions endpoint not found (404). Backend endpoint not implemented yet.');
        Logger.info('Returning mock data for paid transactions');
        return _createMockTransactionHistory(selectedSalonId);
      } else {
        Logger.error('Failed to fetch paid transactions with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        return _createMockTransactionHistory(selectedSalonId);
      }
    } catch (e) {
      Logger.error('Error fetching paid transactions: $e');
      final selectedSalonId = await _getSelectedSalonId();
      return _createMockTransactionHistory(selectedSalonId ?? '');
    }
  }
} 