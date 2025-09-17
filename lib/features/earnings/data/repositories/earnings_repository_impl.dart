import 'dart:convert';
import '../../../../core/config/api_config.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/utils/logger.dart';
import '../../domain/entities/earning.dart';
import '../../domain/entities/monthly_revenue.dart';
import '../../domain/entities/transaction_history.dart';
import '../../domain/entities/earnings_summary.dart';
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
  Future<EarningsSummaryResponse> getEarningsSummary() async {
    try {
      Logger.info('Fetching earnings summary...');
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await _apiService.get(
        '${ApiConfig.baseUrl}${ApiConfig.getEarningsSummary}',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Earnings summary response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        Logger.info('Earnings summary response body: $responseBody');
        
        if (responseBody['success'] == true && responseBody['data'] != null) {
          final earningsData = EarningsSummaryResponse.fromJson(responseBody['data']);
          Logger.info('Successfully fetched earnings summary');
          return earningsData;
        } else {
          Logger.warning('Invalid earnings summary response format');
          throw Exception('Invalid response format');
        }
      } else {
        Logger.error('Failed to fetch earnings summary with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        throw Exception('Failed to fetch earnings summary');
      }
    } catch (e) {
      Logger.error('Error fetching earnings summary: $e');
      rethrow;
    }
  }

  @override
  Future<MonthlyRevenue> getMonthlyRevenue({String? salonId, int? year, int? month}) async {
    try {
      Logger.info('Fetching monthly revenue...');
      
      // Use provided salonId or get the currently selected salon ID
      final targetSalonId = salonId ?? await _getSelectedSalonId();
      if (targetSalonId == null) {
        Logger.warning('No salon ID provided and no salon selected, returning empty data');
        return _createMockMonthlyRevenue('');
      }
      
      // Use current year/month if not provided
      final now = DateTime.now();
      final targetYear = year ?? now.year;
      final targetMonth = month ?? now.month;
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await _apiService.get(
        '${ApiConfig.baseUrl}${ApiConfig.getMonthlyRevenue}/$targetSalonId/monthly-revenue?year=$targetYear&month=$targetMonth',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Monthly revenue response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        Logger.info('Monthly revenue response body: $responseBody');
        
        if (responseBody['success'] == true && responseBody['data'] != null) {
          final monthlyRevenue = MonthlyRevenue.fromJson(responseBody['data']);
          Logger.info('Successfully fetched monthly revenue for salon $targetSalonId');
          return monthlyRevenue;
        } else {
          Logger.warning('Invalid monthly revenue response format');
          return _createMockMonthlyRevenue(targetSalonId);
        }
      } else {
        Logger.error('Failed to fetch monthly revenue with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        return _createMockMonthlyRevenue(targetSalonId);
      }
    } catch (e) {
      Logger.error('Error fetching monthly revenue: $e');
      // Return mock data as fallback
      final fallbackSalonId = salonId ?? await _getSelectedSalonId() ?? '';
      return _createMockMonthlyRevenue(fallbackSalonId);
    }
  }

  @override
  Future<TransactionHistory> getTransactionHistory({String? salonId, int page = 1, int limit = 20}) async {
    try {
      Logger.info('Fetching transaction history...');
      
      // Use provided salonId or get the currently selected salon ID
      final targetSalonId = salonId ?? await _getSelectedSalonId();
      if (targetSalonId == null) {
        Logger.warning('No salon ID provided and no salon selected, returning empty data');
        return _createMockTransactionHistory('');
      }
      
      final token = await SecureStorageService.instance.getToken();
      if (token == null) {
        throw Exception('No authentication token found');
      }

      final response = await _apiService.get(
        '${ApiConfig.baseUrl}${ApiConfig.getTransactionHistory}/$targetSalonId/transaction-history?page=$page&limit=$limit',
        headers: {'Authorization': 'Bearer $token'},
      );

      Logger.info('Transaction history response received: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        final responseBody = json.decode(response.body);
        Logger.info('Transaction history response body: $responseBody');
        
        if (responseBody['success'] == true && responseBody['data'] != null) {
          final transactionHistory = TransactionHistory.fromJson(responseBody['data']);
          Logger.info('Successfully fetched transaction history for salon $targetSalonId');
          return transactionHistory;
        } else {
          Logger.warning('Invalid transaction history response format');
          return _createMockTransactionHistory(targetSalonId);
        }
      } else {
        Logger.error('Failed to fetch transaction history with status: ${response.statusCode}');
        Logger.error('Response body: ${response.body}');
        return _createMockTransactionHistory(targetSalonId);
      }
    } catch (e) {
      Logger.error('Error fetching transaction history: $e');
      // Return mock data as fallback
      final fallbackSalonId = salonId ?? await _getSelectedSalonId() ?? '';
      return _createMockTransactionHistory(fallbackSalonId);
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
      Logger.info('Earnings endpoint is disabled due to potential 404 errors. Returning mock data.');
      
      // Get the currently selected salon ID
      final selectedSalonId = await _getSelectedSalonId();
      if (selectedSalonId == null) {
        Logger.warning('No salon selected, returning empty data');
        return _createMockTransactionHistory('');
      }
      
      return _createMockTransactionHistory(selectedSalonId);
    } catch (e) {
      Logger.error('Error fetching paid transactions in range: $e');
      return _createMockTransactionHistory('');
    }
  }
}