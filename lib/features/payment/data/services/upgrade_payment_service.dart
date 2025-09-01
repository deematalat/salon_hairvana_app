import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../../core/config/api_config.dart';
import '../../../../core/services/secure_storage_service.dart';

class UpgradePaymentService {
  static final UpgradePaymentService _instance = UpgradePaymentService._internal();
  factory UpgradePaymentService() => _instance;
  UpgradePaymentService._internal();

  final SecureStorageService _secureStorage = SecureStorageService.instance;

  /// Confirm the payment and update subscription status
  Future<Map<String, dynamic>> confirmUpgradePayment({
    required String paymentId,
    required String paymentIntentId,
  }) async {
    try {
      final token = await _secureStorage.getToken();
      if (token == null) throw Exception('Authentication token not found');

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.confirmUpgrade}'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'paymentId': paymentId,
          'paymentIntentId': paymentIntentId,
          'status': 'succeeded',
          'type': 'upgrade',
        }),
      );

      print('🔍 DEBUG: Confirm Upgrade Request URL: ${ApiConfig.baseUrl}${ApiConfig.confirmUpgrade}');
      print('🔍 DEBUG: Payment ID: $paymentId');
      print('🔍 DEBUG: Payment Intent ID: $paymentIntentId');
      print('🔍 DEBUG: Response Status: ${response.statusCode}');
      print('🔍 DEBUG: Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData;
      } else if (response.statusCode == 404) {
        throw Exception('Payment confirmation endpoint not found. Please contact support.');
      } else if (response.statusCode == 400) {
        final Map<String, dynamic> errorData = json.decode(response.body);
        throw Exception('Payment confirmation failed: ${errorData['message'] ?? 'Invalid request'}');
      } else {
        throw Exception('Failed to confirm payment: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to confirm payment: $e');
    }
  }

  /// Confirm downgrade and update subscription status
  Future<Map<String, dynamic>> confirmDowngradePayment({
    required String paymentId,
    required String paymentIntentId,
  }) async {
    try {
      final token = await _secureStorage.getToken();
      if (token == null) throw Exception('Authentication token not found');

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.confirmDowngrade}'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'paymentId': paymentId,
          'paymentIntentId': paymentIntentId,
          'status': 'succeeded',
          'type': 'downgrade',
        }),
      );

      print('🔍 DEBUG: Confirm Downgrade Request URL: ${ApiConfig.baseUrl}${ApiConfig.confirmDowngrade}');
      print('🔍 DEBUG: Payment ID: $paymentId');
      print('🔍 DEBUG: Payment Intent ID: $paymentIntentId');
      print('🔍 DEBUG: Response Status: ${response.statusCode}');
      print('🔍 DEBUG: Response Body: ${response.body}');

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData;
      } else if (response.statusCode == 404) {
        throw Exception('Downgrade confirmation endpoint not found. Please contact support.');
      } else if (response.statusCode == 400) {
        final Map<String, dynamic> errorData = json.decode(response.body);
        throw Exception('Downgrade confirmation failed: ${errorData['message'] ?? 'Invalid request'}');
      } else {
        throw Exception('Failed to confirm downgrade: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to confirm downgrade: $e');
    }
  }

  /// Handle payment failure and update status
  Future<Map<String, dynamic>> handleUpgradePaymentFailure({
    required String paymentId,
    required String reason,
  }) async {
    try {
      final token = await _secureStorage.getToken();
      if (token == null) throw Exception('Authentication token not found');

      final response = await http.post(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.subscriptions}/payment/handle-failure'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
        body: json.encode({
          'paymentId': paymentId,
          'status': 'failed',
          'reason': reason,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData;
      } else {
        throw Exception('Failed to handle payment failure: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to handle payment failure: $e');
    }
  }

  /// Check payment status
  Future<Map<String, dynamic>> checkPaymentStatus(String paymentId) async {
    try {
      final token = await _secureStorage.getToken();
      if (token == null) throw Exception('Authentication token not found');

      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}${ApiConfig.subscriptions}/payment/status/$paymentId'),
        headers: {
          ...ApiConfig.defaultHeaders,
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> responseData = json.decode(response.body);
        return responseData;
      } else {
        throw Exception('Failed to check payment status: HTTP ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to check payment status: $e');
    }
  }
}

